--!strict
-- Automatisches Beladen am Verladeturm (docs/07 §9–12, D-008, D-009, D-025).
-- Seit Phase 18b (D-052) gibt es einen Verladerüssel über der Durchfahr-Verladestraße.
-- Steht ein eigenes Fahrzeug still unter dem Rüssel, speist der Turm direkt aus dem
-- Firmenlager in die Ladefläche: alles Verkaufbare, wertvollstes Material zuerst, bis das
-- Fahrzeug voll ist. Keine Bedienung nötig (D-025: manuelles Beladen entfällt).
-- D-030 (Felix): Geladen wird nur, wenn der Spieler im Fahrzeug sitzt (ein nur geparktes
-- Fahrzeug leert das Lager nicht), und solange ein Schmelzer gebaut ist, bleibt schmelzbares
-- Erz im Lager für den Schmelzer.
-- Jeder Transfer ist eine einzige Profiländerung (Lager − n / Fahrzeug + n), ohne Yield
-- dazwischen → keine Duplikation (docs/07 §11). Die Ladung gehört zur Fahrzeug-ID.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BalanceConfig = require(Shared.Config.BalanceConfig)
local LayoutConfig = require(Shared.Config.LayoutConfig)
local Materials = require(Shared.Definitions.Materials)
local Vehicles = require(Shared.Definitions.Vehicles)
local Types = require(Shared.Types)
local NumberFormat = require(Shared.Util.NumberFormat)
local SmelterLogic = require(Shared.Util.SmelterLogic)
local CrateLogic = require(Shared.Util.CrateLogic)

local GarageTemplate = require(script.Parent.Parent.World.GarageTemplate)
local DataService = require(script.Parent.DataService)
local BuildingService = require(script.Parent.BuildingService)
local VehicleService = require(script.Parent.VehicleService)
local RemoteService = require(script.Parent.RemoteService)

-- Felix 2026-12-06 (D-149): schneller reagieren, größerer Bereich
local TICK_SECONDS = 0.2
-- Ladefläche muss so genau unter dem Rüssel stehen (studs, längs / quer), sonst Hinweis
local ALIGN_ALONG = 6
local ALIGN_SIDE = 5
-- Rüssel endet so weit über der Ladung bzw. der leeren Ladefläche
local SPOUT_CLEARANCE = 0.6
-- Fahrzeug gilt als "steht", wenn es langsamer ist als das (studs/s)
-- D-156 (Felix 2026-12-09: „lädt auch, wenn man sich bewegt“): wieder 2 wie vor D-149 (dort 4) und
-- zusätzlich so lange ununterbrochen stehen, bevor geladen wird
local STANDSTILL_SPEED = 2
local STANDSTILL_SECONDS = 0.3
-- Ein- und Ausfahren des Rüssels (Sekunden)
local CHUTE_TWEEN = 0.35

local LoadingService = {}

type BayState = { state: string, vehicleId: string?, extended: boolean, hint: string?, bottomY: number? }
-- [player][Rüssel] = letzter Zustand (für Anzeige/Schurre/Meldung nur bei Änderung)
local bayStates: { [Player]: { [number]: BayState } } = {}

local function sum(items: Types.ItemCounts): number
	local total = 0
	for _, amount in items do
		total += amount
	end
	return total
end

-- Schmelzbares Erz bleibt für den Ofen im Lager (D-030), aber nur solange es dorthin kann
-- (D-088, Felix' Balancing-Entwurf: Verarbeitung hat Vorrang, Rest bei Rückstau verladen):
-- Ofen gebaut, Förderband Lager → Ofen eingesetzt und im Ofen-Eingangslager Platz für diese Sorte.
local function reservedForSmelter(data: Types.PlayerData, id: string): boolean
	if not data.Buildings.build_smelter or not SmelterLogic.IsSmeltable(id) then
		return false
	end
	local hasConveyor = false
	for _, record in data.Machines.Conveyors do
		if record.Slot == "StorageToSmelter" then
			hasConveyor = true
			break
		end
	end
	return hasConveyor and CrateLogic.freeFor(data.Smelter.Input, BalanceConfig.Smelter.InputCrates, id) > 0
end

-- Verkaufbare Materialien im Lager, wertvollstes zuerst (D-025), ohne für den Ofen reserviertes Erz
local function loadOrder(data: Types.PlayerData): { string }
	local storage = data.Storage.Items
	local ids = {}
	for id, amount in storage do
		local material = Materials.Get(id)
		if amount > 0 and material and material.SellValue and not reservedForSmelter(data, id) then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a, b)
		local ma, mb = Materials.Get(a), Materials.Get(b)
		local va, vb = (ma and ma.SellValue or 0) :: number, (mb and mb.SellValue or 0) :: number
		if va ~= vb then
			return va > vb
		end
		return a < b
	end)
	return ids
end

-- Abstand Ladefläche ↔ Rüssel längs/quer (im Rahmen der Ladefläche)
local function offsetOf(point: BasePart, bed: BasePart): (number, number)
	local d = Vector3.new(point.Position.X - bed.Position.X, 0, point.Position.Z - bed.Position.Z)
	local forward = Vector3.new(bed.CFrame.LookVector.X, 0, bed.CFrame.LookVector.Z).Unit
	local right = Vector3.new(-forward.Z, 0, forward.X)
	return d:Dot(forward), d:Dot(right)
end

-- Lange Ladeflächen (Anhänger) dürfen weiter versetzt stehen
local function alongTolerance(bed: BasePart): number
	return math.max(ALIGN_ALONG, bed.Size.Z / 2 - 4)
end

-- Eigenes Fahrzeug, das still unter dem Rüssel steht; dazu die Ladefläche darunter und ihre
-- Nummer (Lastzug: Anhänger in Fahrtrichtung) und Anzahl
-- [Fahrzeugmodell] = os.clock(), seit dem es ununterbrochen steht
local stillSince: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

local function isStill(model: Model, chassis: BasePart): boolean
	local now = os.clock()
	if chassis.AssemblyLinearVelocity.Magnitude >= STANDSTILL_SPEED then
		stillSince[model] = nil
		return false
	end
	local since = stillSince[model]
	if not since then
		stillSince[model] = now
		return false
	end
	return now - since >= STANDSTILL_SECONDS
end

local function vehicleUnder(player: Player, data: Types.PlayerData, point: BasePart): (string?, Model?, BasePart?, number, number)
	for id in data.Vehicles.Owned do
		local model = VehicleService.GetModel(player, id)
		local chassis = model and model.PrimaryPart
		if model and chassis and isStill(model, chassis) then
			local fills = VehicleService.GetCargoFills(player, id)
			local best, bestIndex, bestDist = nil, 0, math.huge
			for k, bed in fills do
				local along, side = offsetOf(point, bed)
				local dist = math.max(0, math.abs(along) - alongTolerance(bed) + ALIGN_ALONG) + math.abs(side)
				if dist < bestDist then
					best, bestIndex, bestDist = bed, k, dist
				end
			end
			local ref = if best then best.Position else chassis.Position
			local flat = Vector3.new(point.Position.X - ref.X, 0, point.Position.Z - ref.Z)
			local reach = LayoutConfig.Garage.LoadDistance + (if best then best.Size.Z / 2 else 0)
			if flat.Magnitude <= reach then
				return id, model, best, bestIndex, math.max(1, #fills)
			end
		end
	end
	return nil, nil, nil, 0, 0
end

local function setChute(garage: Model, bay: number, bottomY: number?)
	for part, goal in GarageTemplate.chuteGoals(garage, bay, bottomY) do
		TweenService:Create(part, TweenInfo.new(CHUTE_TWEEN, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), goal):Play()
	end
end

-- Ein Takt für einen Stellplatz; gibt den neuen Zustand zurück
local function tickBay(player: Player, data: Types.PlayerData, garage: Model, bay: number): BayState
	local point = garage:FindFirstChild(`LoadPoint{bay}`, true)
	if not (point and point:IsA("BasePart")) then
		return { state = "Idle", vehicleId = nil, extended = false }
	end
	local vehicleId, model, bed, bedIndex, bedCount = vehicleUnder(player, data, point)
	local record = vehicleId and data.Vehicles.Owned[vehicleId]
	local def = record and Vehicles.Get(record.Type)
	if not (vehicleId and model and record and def) then
		return { state = "Idle", vehicleId = nil, extended = false }
	end
	local loaded = sum(record.Cargo)
	local free = def.Capacity - loaded
	if free <= 0 then
		return { state = "Full", vehicleId = vehicleId, extended = false }
	end
	-- Lastzug: jeder Anhänger trägt seinen Anteil, der vordere wird zuerst voll (Phase 18c)
	if bedCount > 1 then
		local share = def.Capacity / bedCount
		local limit = math.floor(share * bedIndex)
		if loaded >= limit then
			return { state = "Align", vehicleId = vehicleId, extended = false, hint = "Trailer full · move forward" }
		end
		free = math.min(free, limit - loaded)
	end
	-- Ladefläche mittig unter dem Rüssel? Sonst Hinweis zum Rangieren (Felix 2026-10-13)
	if bed then
		local along, side = offsetOf(point, bed)
		local tol = alongTolerance(bed)
		if math.abs(along) > tol or math.abs(side) > ALIGN_SIDE then
			local hint = if math.abs(along) > tol then (if along > 0 then "Move forward" else "Move back") else "Center under the chute"
			return { state = "Align", vehicleId = vehicleId, extended = false, hint = hint }
		end
	end
	-- Nur beladen, wenn der Spieler am Steuer sitzt (D-030)
	if VehicleService.GetDriven(player) ~= vehicleId then
		return { state = "Parked", vehicleId = vehicleId, extended = false }
	end
	-- Jedes Fahrzeug in höchstens FullLoadSeconds voll (D-046)
	local rate = math.max(BalanceConfig.Loading.UnitsPerSecond, def.Capacity / BalanceConfig.Loading.FullLoadSeconds)
	local budget = math.min(free, math.floor(rate * TICK_SECONDS))
	local plan: { [string]: number } = {}
	local total = 0
	for _, id in loadOrder(data) do
		local take = math.min(data.Storage.Items[id], budget - total)
		if take > 0 then
			plan[id] = take
			total += take
		end
		if total >= budget then
			break
		end
	end
	if total <= 0 then
		return { state = "NoStock", vehicleId = vehicleId, extended = false }
	end
	local id = vehicleId
	DataService.MutateQuiet(player, function(d)
		local cargo = d.Vehicles.Owned[id].Cargo
		for material, n in plan do
			d.Storage.Items[material] -= n
			if d.Storage.Items[material] <= 0 then
				d.Storage.Items[material] = nil
			end
			cargo[material] = (cargo[material] or 0) + n
		end
	end)
	VehicleService.RefreshCargo(player, id)
	-- Rüssel bis kurz über die Ladung (bzw. die leere Ladefläche), wächst mit der Ladung mit
	local bottomY: number? = nil
	local fill = bed
	if fill then
		local surface = fill.Position.Y - fill.Size.Y / 2
		-- Geschlossener Aufbau (CargoHidden): Rüssel stoppt über dem Dach (Oberkante CargoFill)
		local top = if fill.Transparency < 1 or fill:GetAttribute("CargoHidden") then fill.Position.Y + fill.Size.Y / 2 else surface
		bottomY = top + SPOUT_CLEARANCE
	end
	return { state = "Loading", vehicleId = vehicleId, extended = true, bottomY = bottomY }
end

local function tickPlayer(player: Player)
	local data = DataService.Get(player)
	local garage = BuildingService.GetModel(player, "build_garage")
	if not (data and garage and data.Buildings.build_storage) then
		return
	end
	local states = bayStates[player] or {}
	bayStates[player] = states
	for bay = 1, LayoutConfig.Garage.ChuteCount do
		local new = tickBay(player, data, garage, bay)
		local old = states[bay]
		-- Anzeige
		local record = new.vehicleId and data.Vehicles.Owned[new.vehicleId]
		local def = record and Vehicles.Get(record.Type)
		-- freundliche, schwebende Schrift (Felix 2026-10-13): normale Groß-/Kleinschreibung
		local title = if def then `Loading · {def.DisplayName}` else "Loading"
		local value = "Drive under the chute & stop"
		if record and def then
			local fill = `{NumberFormat.withSeparators(sum(record.Cargo))} / {NumberFormat.withSeparators(def.Capacity)}`
			value = if new.state == "Full" then `Full · {fill}`
				elseif new.state == "NoStock" then "Storage is empty"
				elseif new.state == "Parked" then `Hop in to load · {fill}`
				elseif new.state == "Align" then new.hint or "Center under the chute"
				else fill
		end
		GarageTemplate.setBayState(garage, bay, new.state, title, value)
		-- Rüssel nur bei Zustandswechsel oder spürbar höherer Ladung bewegen
		local moved = not old or old.extended ~= new.extended or old.vehicleId ~= new.vehicleId
		if not moved and new.extended and old and old.bottomY and new.bottomY then
			moved = math.abs(old.bottomY - new.bottomY) > 0.3
		end
		if moved then
			setChute(garage, bay, if new.extended then new.bottomY else nil)
		else
			new.bottomY = old and old.bottomY or new.bottomY
		end
		-- Meldung, wenn ein Fahrzeug voll geworden ist
		if new.state == "Full" and old and old.state == "Loading" and old.vehicleId == new.vehicleId then
			RemoteService.FireClient("Notify", player, { Kind = "Success", Code = "VEHICLE_LOADED" })
		end
		states[bay] = new
	end
end

function LoadingService.Init() end

function LoadingService.Start()
	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(tickPlayer, player)
				if not ok then
					warn(`[Server][LoadingService] Tick-Fehler {player.Name}: {err}`)
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		bayStates[player] = nil
	end)
	-- Neu gebaute Garage: Anzeige/Schurren neu aufbauen
	BuildingService.ModelBuilt:Connect(function(player, stepId)
		if stepId == "build_garage" then
			bayStates[player] = nil
		end
	end)
end

return LoadingService
