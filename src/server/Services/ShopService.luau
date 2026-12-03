--!strict
-- Shops (docs/10 §21–23, §42–43, §71). Phase 3: Equipment-Shop mit Pickaxes und Backpacks.
-- Phase 6: Fahrzeughaus. Je Fahrzeugtyp ein Exemplar (Fuhrpark), nur mit gebauter Garage;
-- gekaufte Fahrzeuge sind eingelagert und werden am Garagenring ausgeparkt (D-016).
-- Phase 5: Machine-Shop mit Drills. Drills sind mehrfach kaufbar und bekommen je Exemplar
-- eine Instanz-ID (docs/10 §38–39, §64); sie landen unplatziert im Inventar (docs/10 §30).
-- Preis, Level und Stats kommen ausschließlich aus den Definitionen; der Client schickt nur
-- Kategorie und Item-ID. Pickaxes/Backpacks werden einmal besessen und danach ausgerüstet
-- (docs/10 §62). Gekauftes wird direkt ausgerüstet.
-- Machine- und Vehicle-Shop hängen sich später als weitere Kategorien ein.

local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutConfig = require(Shared.Config.LayoutConfig)
local Pickaxes = require(Shared.Definitions.Pickaxes)
local Backpacks = require(Shared.Definitions.Backpacks)
local Drills = require(Shared.Definitions.Drills)
local Conveyors = require(Shared.Definitions.Conveyors)
local Vehicles = require(Shared.Definitions.Vehicles)
local Types = require(Shared.Types)
local BalanceConfig = require(Shared.Config.BalanceConfig)
local DrillShopLogic = require(Shared.Util.DrillShopLogic)
local Result = require(Shared.Util.Result)
local Log = require(Shared.Util.Log)
local RareDropLogic = require(Shared.Util.RareDropLogic)

local EquipmentShopBuilder = require(script.Parent.Parent.World.EquipmentShopBuilder)
local MachineShopBuilder = require(script.Parent.Parent.World.MachineShopBuilder)
local VehicleShopBuilder = require(script.Parent.Parent.World.VehicleShopBuilder)
local TruckShopBuilder = require(script.Parent.Parent.World.TruckShopBuilder)
local ShowcaseItems = require(script.Parent.Parent.World.ShowcaseItems)
local VehicleService = require(script.Parent.VehicleService)
local DataService = require(script.Parent.DataService)
local MiningService = require(script.Parent.MiningService)
local BackpackVisualService = require(script.Parent.BackpackVisualService)
local WorkerService = require(script.Parent.WorkerService)
local RemoteService = require(script.Parent.RemoteService)

local TAG = "ShopService"

local ShopService = {}

type ItemDef = { Id: string, DisplayName: string, RequiredLevel: number, Price: number, Available: boolean?, RobuxOnly: boolean? }

-- Kategorie → Definitionen und Speicherorte im Profil
type Category = {
	shopId: string,
	get: (id: string) -> ItemDef?,
	owned: (data: Types.PlayerData) -> { [string]: boolean },
	equip: (data: Types.PlayerData, id: string) -> (),
	equipped: (data: Types.PlayerData) -> string,
}

local CATEGORIES: { [string]: Category } = {
	pickaxe = {
		shopId = "equipment",
		get = function(id)
			return Pickaxes.Get(id)
		end,
		owned = function(data)
			return data.Equipment.OwnedPickaxes
		end,
		equip = function(data, id)
			data.Equipment.EquippedPickaxe = id
		end,
		equipped = function(data)
			return data.Equipment.EquippedPickaxe
		end,
	},
	backpack = {
		shopId = "equipment",
		get = function(id)
			return Backpacks.Get(id)
		end,
		owned = function(data)
			return data.Equipment.OwnedBackpacks
		end,
		equip = function(data, id)
			data.Equipment.EquippedBackpack = id
		end,
		equipped = function(data)
			return data.Equipment.EquippedBackpack
		end,
	},
}

-- Kassen je Shop (der Pickaxe-Shop hat seit D-074 zwei: Spitzhacken und Rucksäcke)
local counters: { [string]: { BasePart } } = {}

local function isNearShop(player: Player, shopId: string): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return false
	end
	for _, counter in counters[shopId] or {} do
		if (root.Position - counter.Position).Magnitude <= LayoutConfig.ShopCounterDistance then
			return true
		end
	end
	return false
end

local function afterEquip(player: Player, categoryName: string)
	if categoryName == "pickaxe" then
		MiningService.RefreshPickaxe(player)
	elseif categoryName == "backpack" then
		BackpackVisualService.Refresh(player)
	end
end

local function validate(player: Player, categoryName: unknown, itemId: unknown): (Category?, ItemDef?, Types.PlayerData?, string?)
	if typeof(categoryName) ~= "string" or typeof(itemId) ~= "string" then
		return nil, nil, nil, Result.Codes.INVALID_ARGUMENT
	end
	local category = CATEGORIES[categoryName]
	local item = category and category.get(itemId)
	if not category or not item then
		return nil, nil, nil, Result.Codes.INVALID_ARGUMENT
	end
	local data = DataService.Get(player)
	if not data then
		return nil, nil, nil, Result.Codes.DATA_NOT_LOADED
	end
	if not isNearShop(player, category.shopId) then
		return nil, nil, nil, Result.Codes.TOO_FAR
	end
	return category, item, data, nil
end

-- ID des Vorgängers in einer Stufenliste (nil = erste Stufe)
local function previousOf(list: { { Id: string } }, id: string): string?
	for i, def in list do
		if def.Id == id then
			return if i > 1 then list[i - 1].Id else nil
		end
	end
	return nil
end

local function buy(player: Player, categoryName: unknown, itemId: unknown)
	local category, item, data, code = validate(player, categoryName, itemId)
	if code or not category or not item or not data then
		return Result.err(code or Result.Codes.INTERNAL_ERROR)
	end
	if category.owned(data)[item.Id] then
		return Result.err(Result.Codes.ALREADY_DONE)
	end
	-- Robux-Hacken und -Rucksäcke gibt es nie für Spielgeld (D-142)
	if item.Available == false or item.RobuxOnly then
		return Result.err(Result.Codes.NOT_AVAILABLE)
	end
	-- Spitzhacken ohne Level-Sperre (Felix 2026-11-19, D-095): nur Vorgänger und Geld zählen
	if categoryName ~= "pickaxe" and data.MiningLevel < item.RequiredLevel then
		return Result.err(Result.Codes.LEVEL_TOO_LOW)
	end
	-- Spitzhacken und Rucksäcke: Vorgänger muss besessen werden (D-088)
	local previous = previousOf(if categoryName == "pickaxe" then Pickaxes.List else Backpacks.List, item.Id)
	if previous and not category.owned(data)[previous] then
		return Result.err(Result.Codes.PREDECESSOR_REQUIRED)
	end
	if data.Cash < item.Price then
		return Result.err(Result.Codes.NOT_ENOUGH_MONEY)
	end

	-- Prüfung und Änderung ohne Yield dazwischen → kein Doppelkauf durch Remote-Spam
	DataService.Mutate(player, function(d)
		d.Cash -= item.Price
		category.owned(d)[item.Id] = true
		category.equip(d, item.Id)
	end)
	afterEquip(player, categoryName :: string)
	DataService.RequestSave(player)
	Log.debug(TAG, `{player.Name} kauft {item.Id} für {item.Price}`)
	RemoteService.FireClient("Notify", player, { Kind = "Success", Code = "ITEM_PURCHASED", Args = { Name = item.DisplayName } })
	return Result.ok(item.Id)
end

local function equip(player: Player, categoryName: unknown, itemId: unknown)
	local category, item, data, code = validate(player, categoryName, itemId)
	if code or not category or not item or not data then
		return Result.err(code or Result.Codes.INTERNAL_ERROR)
	end
	if not category.owned(data)[item.Id] then
		return Result.err(Result.Codes.NOT_OWNED)
	end
	if category.equipped(data) == item.Id then
		return Result.err(Result.Codes.ALREADY_DONE)
	end
	DataService.Mutate(player, function(d)
		category.equip(d, item.Id)
	end)
	afterEquip(player, categoryName :: string)
	return Result.ok(item.Id)
end

-- Drill kaufen (mehrfach möglich): (drillTypeId) -> Result<instanceId>
-- Maschine kaufen: Drill (Phase 5) oder Förderband (Phase 7b), mehrfach möglich
local function buyMachine(player: Player, typeId: unknown)
	if typeof(typeId) ~= "string" then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local drill = Drills.Get(typeId :: string)
	local conveyor = Conveyors.Get(typeId :: string)
	local def: { Id: string, DisplayName: string, RequiredLevel: number, Price: number }? = drill or conveyor
	if not def then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	-- Robux-Drill gibt es nie für Spielgeld (D-142)
	if drill and drill.RobuxOnly then
		return Result.err(Result.Codes.NOT_AVAILABLE)
	end
	local data = DataService.Get(player)
	if not data then
		return Result.err(Result.Codes.DATA_NOT_LOADED)
	end
	if not isNearShop(player, "machine") then
		return Result.err(Result.Codes.TOO_FAR)
	end
	-- Drills alle ab einem gemeinsamen Level, Förderbänder je Stufe (D-097)
	local requiredLevel = if drill then BalanceConfig.DrillShopLevel else def.RequiredLevel
	if data.MiningLevel < requiredLevel then
		return Result.err(Result.Codes.LEVEL_TOO_LOW)
	end
	-- Drills: Typ-Vorgänger muss einmal gekauft worden sein (D-088)
	if drill then
		local previous = previousOf(Drills.List, drill.Id)
		if previous and not data.Machines.BoughtTypes[previous] then
			return Result.err(Result.Codes.PREDECESSOR_REQUIRED)
		end
	end
	-- Drill-Vorrat: StockPerType Stück je Sorte und Zeitfenster (D-116)
	local now = os.time()
	if drill and DrillShopLogic.remaining(data.Machines.ShopWindow, data.Machines.ShopBought, def.Id, now) <= 0 then
		return Result.err(Result.Codes.OUT_OF_STOCK)
	end
	if data.Cash < def.Price then
		return Result.err(Result.Codes.NOT_ENOUGH_MONEY)
	end

	-- Prüfung und Änderung ohne Yield dazwischen → kein Doppelkauf durch Remote-Spam
	local newId = ""
	DataService.Mutate(player, function(d)
		d.Cash -= def.Price
		d.Machines.BoughtTypes[def.Id] = true
		if drill then
			local window = DrillShopLogic.window(now)
			if d.Machines.ShopWindow ~= window or not d.Machines.ShopBought then
				d.Machines.ShopWindow = window
				d.Machines.ShopBought = {}
			end
			d.Machines.ShopBought[def.Id] = (d.Machines.ShopBought[def.Id] or 0) + 1
		end
		d.Machines.Seq += 1
		if conveyor then
			newId = `c{d.Machines.Seq}`
			d.Machines.Conveyors[newId] = { Id = newId, Type = def.Id }
		else
			newId = `d{d.Machines.Seq}`
			d.Machines.Drills[newId] = { Id = newId, Type = def.Id }
		end
	end)
	DataService.RequestSave(player)
	Log.debug(TAG, `{player.Name} kauft {def.Id} ({newId}) für {def.Price}`)
	RemoteService.FireClient("Notify", player, { Kind = "Success", Code = if conveyor then "CONVEYOR_PURCHASED" else "DRILL_PURCHASED", Args = { Name = def.DisplayName } })
	return Result.ok(newId)
end

-- Fahrzeug kaufen (je Typ einmal): (vehicleTypeId) -> Result<vehicleId>
local function buyVehicle(player: Player, typeId: unknown)
	if typeof(typeId) ~= "string" then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local def = Vehicles.Get(typeId)
	if not def then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	-- Robux-Fahrzeuge gibt es nie für Spielgeld (D-132)
	if def.Available == false or def.RobuxOnly then
		return Result.err(Result.Codes.NOT_AVAILABLE)
	end
	local data = DataService.Get(player)
	if not data then
		return Result.err(Result.Codes.DATA_NOT_LOADED)
	end
	if not isNearShop(player, if def.Dealer == "truck" then "truck" else "vehicle") then
		return Result.err(Result.Codes.TOO_FAR)
	end
	for _, owned in data.Vehicles.Owned do
		if owned.Type == def.Id then
			return Result.err(Result.Codes.ALREADY_DONE)
		end
	end
	if not data.Buildings.build_garage then
		return Result.err(Result.Codes.GARAGE_REQUIRED)
	end
	-- Fahrzeuge ohne Level-Sperre (Felix 2026-11-19, D-097)
	if data.Cash < def.Price then
		return Result.err(Result.Codes.NOT_ENOUGH_MONEY)
	end

	-- Prüfung und Änderung ohne Yield dazwischen → kein Doppelkauf durch Remote-Spam
	local newId = ""
	DataService.Mutate(player, function(d)
		d.Cash -= def.Price
		d.Vehicles.Seq += 1
		newId = `v{d.Vehicles.Seq}`
		d.Vehicles.Owned[newId] = { Id = newId, Type = def.Id, Cargo = {} }
	end)
	DataService.RequestSave(player)
	Log.debug(TAG, `{player.Name} kauft {def.Id} ({newId}) für {def.Price}`)
	-- LKW stehen nach dem Kauf auf der Zufahrt vor dem LKW-Laden (Felix 2026-10-27). Ist die
	-- Zufahrt belegt (anderes Fahrzeug) oder der Platz in der Garage voll, wartet er in der Garage.
	if def.Dealer == "truck" then
		task.spawn(function()
			local spawnCF = TruckShopBuilder.spawnCFrame()
			local model = if VehicleService.IsAreaFree(TruckShopBuilder.spawnArea()) then VehicleService.SpawnPurchased(player, newId, spawnCF) else nil
			local code = if model then "TRUCK_PURCHASED" else "VEHICLE_PURCHASED"
			RemoteService.FireClient("Notify", player, { Kind = "Success", Code = code, Args = { Name = def.DisplayName } })
		end)
	else
		RemoteService.FireClient("Notify", player, { Kind = "Success", Code = "VEHICLE_PURCHASED", Args = { Name = def.DisplayName } })
	end
	return Result.ok(newId)
end

-- Gekauftes Fahrzeug am Laden spawnen (Felix 2026-11-28, D-117): (typeId) -> Result<vehicleId>.
-- Das bisher ausgeparkte Fahrzeug wird dabei eingeparkt.
local function spawnVehicle(player: Player, typeId: unknown)
	if typeof(typeId) ~= "string" then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local def = Vehicles.Get(typeId)
	if not def then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local data = DataService.Get(player)
	if not data then
		return Result.err(Result.Codes.DATA_NOT_LOADED)
	end
	local isTruck = def.Dealer == "truck"
	if not isNearShop(player, if isTruck then "truck" else "vehicle") then
		return Result.err(Result.Codes.TOO_FAR)
	end
	if not data.Buildings.build_garage then
		return Result.err(Result.Codes.GARAGE_REQUIRED)
	end
	local vehicleId: string? = nil
	for id, record in data.Vehicles.Owned do
		if record.Type == def.Id then
			vehicleId = id
		end
	end
	if not vehicleId then
		return Result.err(Result.Codes.NOT_OWNED)
	end
	local spawnCF = if isTruck then TruckShopBuilder.spawnCFrame() else VehicleShopBuilder.spawnCFrame()
	local areaCF, areaSize
	if isTruck then
		areaCF, areaSize = TruckShopBuilder.spawnArea()
	else
		areaCF, areaSize = VehicleShopBuilder.spawnArea()
	end
	if not VehicleService.IsAreaFreeFor(player, areaCF, areaSize) then
		return Result.err(Result.Codes.SPAWN_BLOCKED)
	end
	local model = VehicleService.SpawnFromShop(player, vehicleId, spawnCF)
	if not model then
		return Result.err(Result.Codes.BAYS_FULL)
	end
	Log.debug(TAG, `{player.Name} spawnt {def.Id} ({vehicleId}) am Laden`)
	RemoteService.FireClient("Notify", player, { Kind = "Success", Code = "VEHICLE_SPAWNED", Args = { Name = def.DisplayName } })
	return Result.ok(vehicleId)
end

function ShopService.Init()
	local center = workspace:FindFirstChild("Center")
	if not center then
		center = Instance.new("Folder")
		center.Name = "Center"
		center.Parent = workspace
	end
	-- Vorlagen für die Podium-Ansicht (D-070)
	ShowcaseItems.build()
	local shop = EquipmentShopBuilder.build(center :: Instance)
	counters.equipment = { shop:FindFirstChild("CounterPromptPart") :: BasePart, shop:FindFirstChild("BackpackPromptPart") :: BasePart }
	local machineShop = MachineShopBuilder.build(center :: Instance)
	counters.machine = { machineShop:FindFirstChild("CounterPromptPart") :: BasePart }
	local vehicleShop = VehicleShopBuilder.build(center :: Instance)
	counters.vehicle = { vehicleShop:FindFirstChild("CounterPromptPart") :: BasePart }
	local truckShop = TruckShopBuilder.build(center :: Instance)
	counters.truck = { truckShop:FindFirstChild("CounterPromptPart") :: BasePart }

	RemoteService.OnInvoke("BuyLuck", function(player: Player)
		-- Nächstes Mining-Luck-Level am Laptop (D-045, Felix 2026-10-18: „in den Laptop verschieben“)
		local data = DataService.Get(player)
		if not data then
			return Result.err(Result.Codes.DATA_NOT_LOADED)
		end
		if not WorkerService.IsNearLaptop(player) then
			return Result.err(Result.Codes.TOO_FAR)
		end
		local level = data.Equipment.LuckLevel or 0
		local price, requiredLevel = RareDropLogic.NextLuck(level)
		if not price or not requiredLevel then
			return Result.err(Result.Codes.ALREADY_DONE)
		end
		if data.MiningLevel < requiredLevel then
			return Result.err(Result.Codes.LEVEL_TOO_LOW)
		end
		if data.Cash < price then
			return Result.err(Result.Codes.NOT_ENOUGH_MONEY)
		end
		DataService.Mutate(player, function(d)
			d.Cash -= price :: number
			d.Equipment.LuckLevel = level + 1
		end)
		DataService.RequestSave(player)
		Log.debug(TAG, `{player.Name} kauft Mining Luck {level + 1} für {price}`)
		RemoteService.FireClient("Notify", player, { Kind = "Success", Code = "LUCK_PURCHASED", Args = { Level = level + 1 } })
		return Result.ok(level + 1)
	end)
	RemoteService.OnInvoke("BuyItem", buy)
	RemoteService.OnInvoke("EquipItem", equip)
	RemoteService.OnInvoke("BuyMachine", buyMachine)
	RemoteService.OnInvoke("BuyVehicle", buyVehicle)
	RemoteService.OnInvoke("SpawnVehicle", spawnVehicle)
end

function ShopService.Start()
	-- Countdown am Drill-Shop (D-116): bis zum nächsten Auffüllen des Vorrats
	task.spawn(function()
		local CollectionService = game:GetService("CollectionService")
		while true do
			local text = DrillShopLogic.format(DrillShopLogic.secondsLeft(os.time()))
			for _, sign in CollectionService:GetTagged("DrillRestockSign") do
				local gui = sign:FindFirstChild("RestockGui")
				local timer = gui and gui:FindFirstChild("Timer")
				if timer and timer:IsA("TextLabel") then
					timer.Text = text
				end
			end
			task.wait(1)
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, player: Player)
		local shopId = prompt:GetAttribute("ShopId")
		if typeof(shopId) ~= "string" then
			return
		end
		if DataService.IsLoaded(player) and isNearShop(player, shopId) then
			local tab = prompt:GetAttribute("Tab")
			RemoteService.FireClient("OpenShop", player, { ShopId = shopId, Tab = if typeof(tab) == "string" then tab else nil })
		end
	end)
end

return ShopService
