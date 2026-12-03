--!strict
-- Robux-Gegenstände (D-142): wer einen der Gamepässe für Hypercar, Huckleberry's Pickaxe, Drill
-- Pickaxe, Black Hole Backpack oder Futonen Drill besitzt, hat den Gegenstand immer im Spielstand.
-- Fehlt er (neuer Kauf, neues Profil, nach Prestige), wird er hier angelegt. Neu gekaufte Hacken und
-- Rucksäcke werden direkt ausgerüstet. Ob der Pass besessen wird, weiß nur der RobuxService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobuxProducts = require(Shared.Definitions.RobuxProducts)
local Pickaxes = require(Shared.Definitions.Pickaxes)
local Backpacks = require(Shared.Definitions.Backpacks)
local Drills = require(Shared.Definitions.Drills)
local Vehicles = require(Shared.Definitions.Vehicles)
local Log = require(Shared.Util.Log)

local DataService = require(script.Parent.DataService)
local RobuxService = require(script.Parent.RobuxService)
local MiningService = require(script.Parent.MiningService)
local BackpackVisualService = require(script.Parent.BackpackVisualService)
local VehicleService = require(script.Parent.VehicleService)
local DrillService = require(script.Parent.DrillService)
local RemoteService = require(script.Parent.RemoteService)

local TAG = "RobuxItemService"

local RobuxItemService = {}

-- Fehlende Robux-Gegenstände anlegen. Gibt die Namen der neu angelegten zurück.
function RobuxItemService.Ensure(player: Player): { string }
	local granted: { string } = {}
	local data = DataService.Get(player)
	if not data then
		return granted
	end
	local pickaxeChanged, backpackChanged, vehicleChanged, drillChanged = false, false, false, false
	for _, product in RobuxProducts.List do
		if not RobuxService.Owns(player, product.Id) then
			continue
		end
		local pickaxe = product.PickaxeId and Pickaxes.Get(product.PickaxeId)
		local backpack = product.BackpackId and Backpacks.Get(product.BackpackId)
		local drill = product.DrillId and Drills.Get(product.DrillId)
		local vehicle = product.VehicleId and Vehicles.Get(product.VehicleId)
		if pickaxe and not data.Equipment.OwnedPickaxes[pickaxe.Id] then
			DataService.Mutate(player, function(d)
				d.Equipment.OwnedPickaxes[pickaxe.Id] = true
				d.Equipment.EquippedPickaxe = pickaxe.Id
			end)
			pickaxeChanged = true
			table.insert(granted, pickaxe.DisplayName)
		elseif backpack and not data.Equipment.OwnedBackpacks[backpack.Id] then
			DataService.Mutate(player, function(d)
				d.Equipment.OwnedBackpacks[backpack.Id] = true
				d.Equipment.EquippedBackpack = backpack.Id
			end)
			backpackChanged = true
			table.insert(granted, backpack.DisplayName)
		elseif drill then
			local has = false
			for _, record in data.Machines.Drills do
				if record.Type == drill.Id then
					has = true
				end
			end
			if not has then
				DataService.Mutate(player, function(d)
					d.Machines.Seq += 1
					local id = `d{d.Machines.Seq}`
					d.Machines.Drills[id] = { Id = id, Type = drill.Id }
				end)
				drillChanged = true
				table.insert(granted, drill.DisplayName)
			end
		elseif vehicle then
			local has = false
			for _, record in data.Vehicles.Owned do
				if record.Type == vehicle.Id then
					has = true
				end
			end
			if not has then
				-- ohne Stellplatz wie ein gekauftes Fahrzeug: am Autohaus mit SPAWN ausparken
				DataService.Mutate(player, function(d)
					d.Vehicles.Seq += 1
					local id = `v{d.Vehicles.Seq}`
					d.Vehicles.Owned[id] = { Id = id, Type = vehicle.Id, Cargo = {} }
				end)
				vehicleChanged = true
				table.insert(granted, vehicle.DisplayName)
			end
		end
	end
	if #granted == 0 then
		return granted
	end
	if pickaxeChanged then
		MiningService.RefreshPickaxe(player)
	end
	if backpackChanged then
		BackpackVisualService.Refresh(player)
	end
	if vehicleChanged then
		VehicleService.VehiclesChanged:Fire(player)
	end
	if drillChanged then
		DrillService.DrillsChanged:Fire(player)
	end
	DataService.RequestSave(player)
	Log.info(TAG, `{player.Name} erhält {table.concat(granted, ", ")}`)
	return granted
end

local function ensureAndTell(player: Player)
	for _, name in RobuxItemService.Ensure(player) do
		RemoteService.FireClient("Notify", player, { Kind = "Special", Code = "ROBUX_ITEM_GRANTED", Args = { Name = name } })
	end
end

function RobuxItemService.Init() end

function RobuxItemService.Start()
	-- Besitz kann vor oder nach dem Laden des Spielstands feststehen: beides abfangen
	RobuxService.PassOwned:Connect(function(player)
		ensureAndTell(player)
	end)
	DataService.ProfileLoaded:Connect(function(player)
		ensureAndTell(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(ensureAndTell, player)
	end
end

return RobuxItemService
