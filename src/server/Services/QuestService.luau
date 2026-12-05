--!strict
-- Aufgabenbalken (D-147): bestimmt die aktive Aufgabe aus dem Spielstand und zeigt sie dem
-- Client als Attribute am Spieler (nur Anzeige). Aktiv ist immer die erste Aufgabe aus
-- Definitions/Quests, die noch nicht erfüllt ist; danach führt sie zur jeweils nächsten Mine.
--   * Ereignis-Aufgaben (in die Mine fahren, Erz abbauen, verkaufen) bleiben erledigt
--     (Stats.QuestDone). Die anderen werden live geprüft, nach Prestige also wieder aktiv.
--   * Jede Aufgabe gibt ihre Belohnung genau einmal (Stats.QuestRewarded, bleibt bei Prestige).
--     Was beim ersten Laden schon erfüllt ist, gilt als belohnt (kein Geldregen für alte Profile).
--   * Kostet der nächste Schritt Geld oder Level, lautet die Aufgabe „Farm $X …“ bzw.
--     „Reach Mining Level X …“ mit Fortschritt.
--
-- Attribute: QuestIndex, QuestCode, QuestName, QuestPrice, QuestLevel, QuestProgress, QuestGoal,
-- QuestTarget, QuestReward. Ziele für den Wegweiser: "claim", "build:<StepId>", "elevator",
-- "mine", "sell", "laptop", "shop:pickaxe", "shop:backpack", "shop:machine", "" (keins).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BalanceConfig = require(Shared.Config.BalanceConfig)
local Quests = require(Shared.Definitions.Quests)
local BuildSteps = require(Shared.Definitions.BuildSteps)
local Pickaxes = require(Shared.Definitions.Pickaxes)
local Backpacks = require(Shared.Definitions.Backpacks)
local Mines = require(Shared.Definitions.Mines)
local Drills = require(Shared.Definitions.Drills)
local WorkerRoles = require(Shared.Definitions.WorkerRoles)
local Types = require(Shared.Types)
local Log = require(Shared.Util.Log)

local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)
local ElevatorService = require(script.Parent.ElevatorService)
local SellingService = require(script.Parent.SellingService)
local RemoteService = require(script.Parent.RemoteService)

local TAG = "QuestService"
-- Ab diesem Füllstand des Rucksacks zeigt „Farm …“ zum Verkaufskreis statt in die Mine
local SELL_SHARE = 0.8

type Descriptor = {
	Code: string,
	Name: string?,
	Price: number?,
	Level: number?,
	Progress: number?,
	Goal: number?,
	Target: string?,
}

local QuestService = {}

local initialized: { [Player]: boolean } = {}
local queued: { [Player]: boolean } = {}

local function backpackTotal(data: Types.PlayerData): number
	local total = 0
	for _, n in data.Backpack do
		total += n
	end
	return total
end

local function farmTarget(data: Types.PlayerData): string
	local backpack = Backpacks.Get(data.Equipment.EquippedBackpack)
	local capacity = if backpack then backpack.Capacity else 0
	if capacity > 0 and backpackTotal(data) >= capacity * SELL_SHARE then
		return "sell"
	end
	return "mine"
end

-- Level und Geld vor der eigentlichen Handlung
local function gate(data: Types.PlayerData, name: string, price: number, level: number?, code: string, target: string, extra: Descriptor?): Descriptor
	if level and data.MiningLevel < level then
		return { Code = "Level", Name = name, Level = level, Progress = data.MiningLevel, Goal = level, Target = farmTarget(data) }
	end
	if price > 0 and data.Cash < price then
		return { Code = "Farm", Name = name, Price = price, Progress = math.floor(data.Cash), Goal = price, Target = farmTarget(data) }
	end
	local d: Descriptor = extra or { Code = code }
	d.Code = code
	d.Name = d.Name or name
	d.Price = price
	d.Target = target
	return d
end

local function miningWorkers(data: Types.PlayerData): number
	local n = 0
	for _, w in data.Workers do
		if w.Role == "Mining" then
			n += 1
		end
	end
	return n
end

-- freie Mining-Slots in zugänglichen Minen (Worker und Drills teilen sich die Slots)
local function freeSlots(data: Types.PlayerData): number
	local used: { [string]: number } = {}
	for _, w in data.Workers do
		used[w.MineId] = (used[w.MineId] or 0) + 1
	end
	for _, d in data.Machines.Drills do
		if d.MineId then
			used[d.MineId] = (used[d.MineId] or 0) + 1
		end
	end
	local free = 0
	for _, mine in Mines.List do
		if Mines.IsAccessible(mine, data.MiningLevel, data.UnlockedMines) then
			free += math.max(0, WorkerRoles.SlotsPerRole - (used[mine.Id] or 0))
		end
	end
	return free
end

-- nächste noch nicht zugängliche Mine (nil = alle offen oder noch nicht gebalanced)
local function nextMine(data: Types.PlayerData): Mines.MineDefinition?
	for _, mine in Mines.List do
		if not Mines.IsAccessible(mine, data.MiningLevel, data.UnlockedMines) then
			return if mine.RequiredLevel ~= nil then mine else nil
		end
	end
	return nil
end

local function mineQuest(data: Types.PlayerData, mine: Mines.MineDefinition): Descriptor
	return gate(data, Mines.Label(mine), mine.UnlockCost, mine.RequiredLevel, "UnlockMine", "elevator")
end

local function isDone(player: Player, data: Types.PlayerData, q: Quests.QuestDefinition): boolean
	local kind = q.Kind
	if kind == "Claim" then
		return PlotService.GetPlot(player) ~= nil
	elseif kind == "Build" then
		return data.Buildings[q.Step :: string] == true
	elseif kind == "Company" then
		return data.Company.Created
	elseif kind == "EnterMine" or kind == "Mine" or kind == "Sell" then
		local done = data.Stats.QuestDone
		if done and done[q.Id] then
			return true
		end
		if kind == "EnterMine" then
			return ElevatorService.GetLocation(player) ~= "surface"
		elseif kind == "Mine" then
			return backpackTotal(data) >= (q.Count or 1)
		end
		return false
	elseif kind == "Hire" then
		return miningWorkers(data) >= (q.Count or 1)
	elseif kind == "Pickaxe" then
		return data.Equipment.OwnedPickaxes[q.Item :: string] == true
	elseif kind == "Backpack" then
		return data.Equipment.OwnedBackpacks[q.Item :: string] == true
	elseif kind == "UnlockMine" then
		local mine = Mines.Get(q.Item :: string)
		return mine == nil or Mines.IsAccessible(mine, data.MiningLevel, data.UnlockedMines)
	elseif kind == "Drill" then
		return next(data.Machines.Drills) ~= nil
	end
	return false
end

local function describe(data: Types.PlayerData, q: Quests.QuestDefinition): Descriptor
	local kind = q.Kind
	if kind == "Claim" then
		return { Code = "Claim", Target = "claim" }
	elseif kind == "Build" then
		local step = BuildSteps.Get(q.Step :: string)
		if not step then
			return { Code = "Done" }
		end
		return gate(data, step.DisplayName, step.Price, step.RequiredLevel, if step.Price <= 0 then "BuildFree" else "Build", `build:{step.Id}`)
	elseif kind == "Company" then
		return { Code = "Company", Target = "" }
	elseif kind == "EnterMine" then
		return { Code = "EnterMine", Target = "elevator" }
	elseif kind == "Mine" then
		return { Code = "Mine", Progress = backpackTotal(data), Goal = q.Count, Target = "mine" }
	elseif kind == "Sell" then
		return { Code = "Sell", Target = "sell" }
	elseif kind == "Hire" then
		if freeSlots(data) <= 0 then
			local mine = nextMine(data)
			if mine then
				return mineQuest(data, mine)
			end
		end
		local role = WorkerRoles.Get("Mining")
		local have = miningWorkers(data)
		return gate(data, "Miner", if role then role.HireCost else 0, nil, "Hire", "laptop", {
			Code = "Hire",
			Progress = have,
			Goal = q.Count,
		})
	elseif kind == "Pickaxe" then
		local def = Pickaxes.Get(q.Item :: string)
		if not def then
			return { Code = "Done" }
		end
		return gate(data, def.DisplayName, def.Price, def.RequiredLevel, "Pickaxe", "shop:pickaxe")
	elseif kind == "Backpack" then
		local def = Backpacks.Get(q.Item :: string)
		if not def then
			return { Code = "Done" }
		end
		return gate(data, def.DisplayName, def.Price, def.RequiredLevel, "Backpack", "shop:backpack")
	elseif kind == "UnlockMine" then
		local mine = Mines.Get(q.Item :: string)
		if not mine then
			return { Code = "Done" }
		end
		return mineQuest(data, mine)
	elseif kind == "Drill" then
		local def = Drills.List[1]
		return gate(data, def.DisplayName, def.Price, def.RequiredLevel, "Drill", "shop:machine")
	end
	return { Code = "Done" }
end

local function setAttributes(player: Player, index: number, d: Descriptor, reward: number)
	player:SetAttribute("QuestIndex", index)
	player:SetAttribute("QuestCode", d.Code)
	player:SetAttribute("QuestName", d.Name or "")
	player:SetAttribute("QuestPrice", d.Price or 0)
	player:SetAttribute("QuestLevel", d.Level or 0)
	player:SetAttribute("QuestProgress", d.Progress or 0)
	player:SetAttribute("QuestGoal", d.Goal or 0)
	player:SetAttribute("QuestTarget", d.Target or "")
	player:SetAttribute("QuestReward", reward)
end

local function rewardOf(id: string): number
	return (BalanceConfig.Quests.Rewards :: { [string]: number })[id] or 0
end

local function evaluate(player: Player)
	local data = DataService.Get(player)
	if not data or player.Parent ~= Players then
		return
	end
	-- wer schon ein Grundstück hatte, bekommt es beim Beitritt automatisch: bis dahin warten,
	-- sonst gälten Büro, Elevator … beim Zuweisen als „gerade erledigt“
	if data.Stats.PlotClaimed and not PlotService.GetPlot(player) then
		return
	end
	local first = not initialized[player]
	initialized[player] = true

	local latch: { string } = {}
	local pay: { Quests.QuestDefinition } = {}
	local silent: { string } = {}
	local current: Quests.QuestDefinition? = nil
	local index = #Quests.List + 1
	for i, q in Quests.List do
		local done = isDone(player, data, q)
		-- alte Profile: wer schon ein Lager hat, war längst in der Mine und hat verkauft
		if not done and first and data.Buildings.build_storage and (q.Kind == "EnterMine" or q.Kind == "Mine" or q.Kind == "Sell") then
			done = true
		end
		if not done then
			current = q
			index = i
			break
		end
		if (q.Kind == "EnterMine" or q.Kind == "Mine" or q.Kind == "Sell") and not (data.Stats.QuestDone and data.Stats.QuestDone[q.Id]) then
			table.insert(latch, q.Id)
		end
		if not (data.Stats.QuestRewarded and data.Stats.QuestRewarded[q.Id]) then
			if first then
				table.insert(silent, q.Id)
			else
				table.insert(pay, q)
			end
		end
	end

	if #latch > 0 or #pay > 0 or #silent > 0 then
		local cash = 0
		for _, q in pay do
			cash += rewardOf(q.Id)
		end
		DataService.Mutate(player, function(d)
			local done = d.Stats.QuestDone or {}
			d.Stats.QuestDone = done
			for _, id in latch do
				done[id] = true
			end
			local rewarded = d.Stats.QuestRewarded or {}
			d.Stats.QuestRewarded = rewarded
			for _, id in silent do
				rewarded[id] = true
			end
			for _, q in pay do
				rewarded[q.Id] = true
			end
			d.Cash += cash
		end)
		for _, q in pay do
			local reward = rewardOf(q.Id)
			Log.debug(TAG, `{player.Name} erledigt {q.Id} (+{reward})`)
			RemoteService.FireClient("Notify", player, { Kind = "Success", Code = "QUEST_DONE", Args = { Reward = reward } })
		end
		if #pay > 0 then
			DataService.RequestSave(player)
		end
	end

	if current then
		local reward = if data.Stats.QuestRewarded and data.Stats.QuestRewarded[current.Id] then 0 else rewardOf(current.Id)
		setAttributes(player, index, describe(data, current), reward)
	else
		-- nach dem Einstieg: immer die nächste Mine
		local mine = nextMine(data)
		setAttributes(player, index, if mine then mineQuest(data, mine) else { Code = "Done" }, 0)
	end
end

-- gebündelt: mehrere Änderungen im selben Frame ergeben eine Auswertung
local function queue(player: Player)
	if queued[player] then
		return
	end
	queued[player] = true
	task.defer(function()
		queued[player] = nil
		local ok, err = pcall(evaluate, player)
		if not ok then
			Log.warn(TAG, `Auswertung fehlgeschlagen ({player.Name}): {err}`)
		end
	end)
end

local function latch(player: Player, questId: string)
	local data = DataService.Get(player)
	if not data or (data.Stats.QuestDone and data.Stats.QuestDone[questId]) then
		return
	end
	DataService.Mutate(player, function(d)
		local done = d.Stats.QuestDone or {}
		d.Stats.QuestDone = done
		done[questId] = true
	end)
end

function QuestService.Init() end

function QuestService.Start()
	DataService.ProfileLoaded:Connect(queue)
	DataService.Changed:Connect(queue)
	ElevatorService.LocationChanged:Connect(function(player, location)
		if location ~= "surface" then
			latch(player, "q_enter_mine")
		end
		queue(player)
	end)
	SellingService.Sold:Connect(function(player)
		latch(player, "q_sell")
		queue(player)
	end)
	PlotService.PlotAssigned:Connect(function(player)
		queue(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		initialized[player] = nil
		queued[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		queue(player)
	end
end

return QuestService
