--!strict
-- Belohnungsbalken im Robux-Stand (D-136, D-144): zählt die echten Robux-Käufe dieses Spiels und
-- vergibt die festen Belohnungen aus RobuxProducts.SpendRewards automatisch, sobald die Summe
-- erreicht ist. Alles bleibt bei Prestige (Stats).
--   * Stats.RobuxSpent    – insgesamt ausgegebene Robux
--   * Stats.CountedPasses – Gamepässe, die schon gezählt sind (ein Pass zählt genau einmal)
--   * Stats.SpendClaimed  – erhaltene Belohnungen (Index als Text)
--   * Ein geschenkter Drill trägt Gift = true. Bei KeepOnPrestige kommt er nach Prestige wieder.
-- Geldpakete zählt der RobuxService direkt beim Gutschreiben (gleiche Änderung, keine Doppelzählung).
-- Gamepässe meldet der RobuxService hier, sobald Roblox den Besitz bestätigt; TestRobux zählt nie.
-- Der Client sieht die Summe als Attribut "RobuxSpent" am Spieler (nur Anzeige).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobuxProducts = require(Shared.Definitions.RobuxProducts)
local Drills = require(Shared.Definitions.Drills)
local Log = require(Shared.Util.Log)

local DataService = require(script.Parent.DataService)
local DrillService = require(script.Parent.DrillService)
local RemoteService = require(script.Parent.RemoteService)

local TAG = "RobuxSpendService"

local RobuxSpendService = {}

-- bestätigte Gamepässe, die noch gezählt werden müssen (Spielstand evtl. noch nicht geladen)
local pendingPasses: { [Player]: { [string]: number } } = {}

local function showSpent(player: Player)
	local data = DataService.Get(player)
	if data then
		player:SetAttribute("RobuxSpent", data.Stats.RobuxSpent or 0)
	end
end

local function hasGiftDrill(data: any, drillId: string): boolean
	for _, record in data.Machines.Drills do
		if record.Type == drillId and record.Gift == true then
			return true
		end
	end
	return false
end

-- Erreichte Belohnungen vergeben, KeepOnPrestige-Drills nach Prestige wieder anlegen
function RobuxSpendService.Ensure(player: Player)
	local data = DataService.Get(player)
	if not data then
		return
	end
	local spent = data.Stats.RobuxSpent or 0
	local granted: { string } = {}
	local drillChanged = false
	for i, reward in RobuxProducts.SpendRewards do
		local key = tostring(i)
		local claimed = data.Stats.SpendClaimed ~= nil and data.Stats.SpendClaimed[key] == true
		local drill = reward.DrillId and Drills.Get(reward.DrillId)
		if not claimed and spent >= reward.Robux then
			DataService.Mutate(player, function(d)
				local list = d.Stats.SpendClaimed or {}
				d.Stats.SpendClaimed = list
				if list[key] then
					return
				end
				list[key] = true
				if reward.CashAmount then
					d.Cash += reward.CashAmount
				end
				if drill and not hasGiftDrill(d, drill.Id) then
					d.Machines.Seq += 1
					local id = `d{d.Machines.Seq}`
					d.Machines.Drills[id] = { Id = id, Type = drill.Id, Gift = true }
					drillChanged = true
				end
				table.insert(granted, reward.DisplayName)
			end)
		elseif claimed and drill and reward.KeepOnPrestige and not hasGiftDrill(data, drill.Id) then
			DataService.Mutate(player, function(d)
				if hasGiftDrill(d, drill.Id) then
					return
				end
				d.Machines.Seq += 1
				local id = `d{d.Machines.Seq}`
				d.Machines.Drills[id] = { Id = id, Type = drill.Id, Gift = true }
				drillChanged = true
			end)
		end
	end
	if drillChanged then
		DrillService.DrillsChanged:Fire(player)
	end
	if #granted > 0 then
		DataService.RequestSave(player)
		for _, name in granted do
			Log.info(TAG, `{player.Name} erhält Belohnung {name} ({spent} Robux)`)
			RemoteService.FireClient("Notify", player, { Kind = "Special", Code = "SPEND_REWARD", Args = { Name = name } })
		end
	end
	showSpent(player)
end

-- Bestätigte Gamepässe zählen, sobald der Spielstand da ist
local function flush(player: Player)
	local list = pendingPasses[player]
	if not list or not DataService.IsLoaded(player) then
		return
	end
	pendingPasses[player] = nil
	local added = 0
	DataService.Mutate(player, function(d)
		local counted = d.Stats.CountedPasses or {}
		d.Stats.CountedPasses = counted
		for productId, robux in list do
			if not counted[productId] then
				counted[productId] = true
				d.Stats.RobuxSpent = (d.Stats.RobuxSpent or 0) + robux
				added += robux
			end
		end
	end)
	if added > 0 then
		Log.info(TAG, `{player.Name}: +{added} Robux gezählt (Gamepass)`)
		DataService.RequestSave(player)
	end
	RobuxSpendService.Ensure(player)
end

-- Vom RobuxService: Roblox hat den Besitz dieses Passes bestätigt
function RobuxSpendService.PassConfirmed(player: Player, productId: string)
	local product = RobuxProducts.ById[productId]
	local robux = product and product.PriceRobux
	if not robux or robux <= 0 then
		return
	end
	local list = pendingPasses[player] or {}
	pendingPasses[player] = list
	list[productId] = robux
	flush(player)
end

function RobuxSpendService.Init() end

function RobuxSpendService.Start()
	DataService.ProfileLoaded:Connect(function(player)
		flush(player)
		RobuxSpendService.Ensure(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(RobuxSpendService.Ensure, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		pendingPasses[player] = nil
	end)
end

return RobuxSpendService
