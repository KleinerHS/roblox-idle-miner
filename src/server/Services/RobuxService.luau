--!strict
-- Robux-Käufe (D-137): Besitz der Gamepässe und deren Wirkung. Bisher Auto Sell und Auto Clicker.
--   * Wer einen Pass besitzt, weiß Roblox selbst (UserOwnsGamePassAsync). Es wird nichts davon im
--     Spielstand gespeichert, der Besitz übersteht also Prestige und Datenverlust.
--   * Dem Ende des Kaufdialogs wird nicht vertraut (das Signal lässt sich vom Client fälschen): der
--     Server fragt Roblox danach noch einmal. Nur in Studio (Testkäufe) zählt das Signal.
--   * Der Client bekommt den Zustand als Attribute am Spieler, nur zur Anzeige:
--     "Owns_<ProduktId>" = true, "On_<ProduktId>" = true/false (schaltbare Pässe).
--   * Auto Sell verkauft jede Sekunde den Rucksack, mit denselben Werten wie der Verkaufskreis.
--   * Auto Clicker (D-138) schlägt auf dem Client (MiningController), jeder Schlag wird wie ein
--     normaler vom MiningService geprüft. Hier liegen nur Besitz und Schalter.
--   * Geldpakete (Developer Products, D-143) laufen über ProcessReceipt: Geld und Kauf-ID werden
--     zusammen ins Profil geschrieben, erst nach bestätigtem Speichern meldet der Server Roblox den
--     Kauf als erledigt. Jede Kauf-ID zählt nur einmal, auch wenn Roblox sie erneut schickt.
-- Test in Studio ohne Gamepass: Attribut "TestRobux" = true an ServerStorage (alle Pässe).
-- Geldpakete sind in Studio Testkäufe ohne echte Robux.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobuxProducts = require(Shared.Definitions.RobuxProducts)
local Result = require(Shared.Util.Result)
local Signal = require(Shared.Util.Signal)
local Log = require(Shared.Util.Log)
local NumberFormat = require(Shared.Util.NumberFormat)

local DataService = require(script.Parent.DataService)
local RemoteService = require(script.Parent.RemoteService)
local SellingService = require(script.Parent.SellingService)
local RobuxSpendService = require(script.Parent.RobuxSpendService)
local TradeService = require(script.Parent.TradeService)

local TAG = "RobuxService"
local AUTO_SELL = "robux_auto_sell"
-- schaltbare Pässe und ihr Feld in Settings (fehlt = an)
local TOGGLES: { [string]: string } = {
	robux_auto_sell = "AutoSellOff",
	robux_auto_clicker = "AutoClickerOff",
}
local SELL_INTERVAL = 1
-- Verkaufsmeldung gebündelt, sonst blinkt jede Sekunde eine auf
local POPUP_INTERVAL = 5
-- Wartezeiten, falls Roblox beim Nachfragen nicht antwortet
local RETRY_SECONDS = { 2, 5, 10, 30, 60 }
-- Geldpakete: so viele Kauf-IDs bleiben im Profil, Wartezeiten in Sekunden
local MAX_RECEIPTS = 100
local PROFILE_WAIT = 30
local SAVE_WAIT = 20

local RobuxService = {
	-- (player, productId), sobald der Besitz feststeht (Beitritt oder Kauf)
	PassOwned = Signal.new() :: Signal.Signal<Player, string>,
}

local owned: { [Player]: { [string]: boolean } } = {}
local pending: { [Player]: { Cash: number, XP: number, Since: number } } = {}

-- Zählen echte Käufe für den Belohnungsbalken? In Studio nur mit UseMockData (Testkäufe sollen
-- keinen echten Spielstand verändern).
local function countsRobux(): boolean
	return not RunService:IsStudio() or DataService.IsMock()
end

-- real = Roblox hat den Besitz bestätigt (nicht TestRobux): dann zählt der Pass für den Balken
local function setOwned(player: Player, productId: string, real: boolean)
	local list = owned[player]
	if not list or list[productId] then
		return
	end
	list[productId] = true
	player:SetAttribute(`Owns_{productId}`, true)
	Log.info(TAG, `{player.Name} besitzt {productId}`)
	RobuxService.PassOwned:Fire(player, productId)
	if real and countsRobux() then
		RobuxSpendService.PassConfirmed(player, productId)
	end
end

function RobuxService.Owns(player: Player, productId: string): boolean
	local list = owned[player]
	return list ~= nil and list[productId] == true
end

-- true/false = Antwort von Roblox, nil = keine Antwort
local function askRoblox(player: Player, passId: number): boolean?
	local ok, result = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)
	if not ok then
		Log.warn(TAG, `Gamepass {passId} von {player.Name} nicht abfragbar: {result}`)
		return nil
	end
	return result
end

-- Besitz aller Pässe beim Beitritt; bei Ausfällen von Roblox weiter versuchen
local function loadPasses(player: Player)
	for _, product in RobuxProducts.List do
		local passId = product.GamePassId
		if passId and passId > 0 then
			task.spawn(function()
				local attempt = 0
				while player.Parent == Players do
					local answer = askRoblox(player, passId)
					if answer ~= nil then
						if answer then
							setOwned(player, product.Id, true)
						end
						return
					end
					attempt += 1
					task.wait(RETRY_SECONDS[math.min(attempt, #RETRY_SECONDS)])
				end
			end)
		end
	end
	if RunService:IsStudio() and ServerStorage:GetAttribute("TestRobux") == true then
		for _, product in RobuxProducts.List do
			if product.GamePassId then
				setOwned(player, product.Id, false)
			end
		end
	end
end

local function updateSetting(player: Player)
	local data = DataService.Get(player)
	if data then
		for productId, field in TOGGLES do
			player:SetAttribute(`On_{productId}`, (data.Settings :: any)[field] ~= true)
		end
	end
end

-- Kaufdialog öffnen: (productId) -> Result
local function buy(player: Player, productId: unknown)
	if typeof(productId) ~= "string" then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local product = RobuxProducts.ById[productId]
	if not product then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	if product.DeveloperProductId and product.DeveloperProductId > 0 then
		-- Geldpaket: beliebig oft kaufbar
		if not DataService.IsLoaded(player) then
			return Result.err(Result.Codes.DATA_NOT_LOADED)
		end
		MarketplaceService:PromptProductPurchase(player, product.DeveloperProductId)
		return Result.ok(true)
	end
	if not product.GamePassId or product.GamePassId <= 0 then
		return Result.err(Result.Codes.NOT_AVAILABLE)
	end
	if RobuxService.Owns(player, product.Id) then
		return Result.err(Result.Codes.ALREADY_DONE)
	end
	MarketplaceService:PromptGamePassPurchase(player, product.GamePassId)
	return Result.ok(true)
end

-- Schaltbaren Pass an/aus: (productId, enabled) -> Result<boolean>
local function toggle(player: Player, productId: unknown, enabled: unknown)
	if typeof(productId) ~= "string" or typeof(enabled) ~= "boolean" then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local field = TOGGLES[productId]
	if not field then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	if not RobuxService.Owns(player, productId) then
		return Result.err(Result.Codes.NOT_OWNED)
	end
	local ok = DataService.Mutate(player, function(d)
		(d.Settings :: any)[field] = if enabled then nil else true
	end)
	if not ok then
		return Result.err(Result.Codes.DATA_NOT_LOADED)
	end
	updateSetting(player)
	return Result.ok(enabled)
end

local function onPassPurchased(player: Player, passId: number, purchased: boolean)
	if not purchased then
		return
	end
	for _, product in RobuxProducts.List do
		if product.GamePassId == passId and passId > 0 then
			if RunService:IsStudio() then
				setOwned(player, product.Id, true)
				return
			end
			-- Roblox braucht manchmal einen Moment, bis der Kauf sichtbar ist
			for _, seconds in { 0, 1, 3, 5, 10, 20 } do
				task.wait(seconds)
				if player.Parent ~= Players then
					return
				end
				if askRoblox(player, passId) then
					setOwned(player, product.Id, true)
					return
				end
			end
			Log.warn(TAG, `Kauf von {product.Id} durch {player.Name} nicht bestätigt (wird beim nächsten Beitritt erneut geprüft)`)
		end
	end
end

local productByDevId: { [number]: RobuxProducts.RobuxProduct } = {}
for _, product in RobuxProducts.List do
	if product.DeveloperProductId and product.DeveloperProductId > 0 then
		productByDevId[product.DeveloperProductId] = product
	end
end

-- älteste Kauf-IDs entfernen, damit die Liste nicht wächst
local function pruneReceipts(receipts: { [string]: number })
	local ids = {}
	for id in receipts do
		table.insert(ids, id)
	end
	if #ids <= MAX_RECEIPTS then
		return
	end
	table.sort(ids, function(a, b)
		return receipts[a] < receipts[b]
	end)
	for i = 1, #ids - MAX_RECEIPTS do
		receipts[ids[i]] = nil
	end
end

local function processReceipt(info: { [string]: any }): Enum.ProductPurchaseDecision
	local product = productByDevId[info.ProductId]
	local amount = product and product.CashAmount
	if not product or not amount then
		Log.warn(TAG, `Unbekanntes Developer Product {info.ProductId} (Kauf {info.PurchaseId})`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		-- Roblox versucht es beim nächsten Beitritt erneut
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local waited = 0
	while not DataService.IsLoaded(player) and player.Parent == Players and waited < PROFILE_WAIT do
		task.wait(1)
		waited += 1
	end
	local data = DataService.Get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local purchaseId = tostring(info.PurchaseId)
	local credited = false
	if not (data.Stats.Receipts and data.Stats.Receipts[purchaseId]) then
		DataService.Mutate(player, function(d)
			local receipts = d.Stats.Receipts or {}
			d.Stats.Receipts = receipts
			if receipts[purchaseId] then
				return
			end
			receipts[purchaseId] = os.time()
			d.Cash += amount
			if countsRobux() then
				-- Testkäufe in Studio melden 0, dann zählt der Listenpreis
				local robux = tonumber(info.CurrencySpent) or 0
				if robux <= 0 then
					robux = product.PriceRobux or 0
				end
				d.Stats.RobuxSpent = (d.Stats.RobuxSpent or 0) + robux
			end
			pruneReceipts(receipts)
			credited = true
		end)
	end
	local saved = DataService.SaveAndWait(player, function(savedData)
		local stats = savedData.Stats
		return stats ~= nil and stats.Receipts ~= nil and stats.Receipts[purchaseId] ~= nil
	end, SAVE_WAIT)
	if credited then
		Log.info(TAG, `{player.Name} kauft {product.Id}: +{amount} (Kauf {purchaseId})`)
		RemoteService.FireClient("Notify", player, {
			Kind = "Success",
			Code = "CASH_PURCHASED",
			Args = { Amount = NumberFormat.withSeparators(amount) },
		})
		RobuxSpendService.Ensure(player)
	end
	if not saved then
		-- Geld ist im Profil; Roblox fragt erneut, dann zählt nur noch das Speichern
		Log.warn(TAG, `Kauf {purchaseId} von {player.Name} noch nicht gespeichert`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function autoSell(player: Player)
	if not RobuxService.Owns(player, AUTO_SELL) then
		return
	end
	local data = DataService.Get(player)
	-- Während eines Handels bleibt der Rucksack unangetastet, sonst verschwindet das Angebot
	if data and data.Settings.AutoSellOff ~= true and not TradeService.IsTrading(player) then
		local result = SellingService.AutoSellBackpack(player)
		if result then
			local p = pending[player]
			if not p then
				p = { Cash = 0, XP = 0, Since = os.clock() }
				pending[player] = p
			end
			p.Cash += result.Cash
			p.XP += result.XP
		end
	end
	local p = pending[player]
	if p and os.clock() - p.Since >= POPUP_INTERVAL then
		pending[player] = nil
		RemoteService.FireClient("Sold", player, { Cash = p.Cash, XP = p.XP })
	end
end

function RobuxService.Init()
	RemoteService.OnInvoke("RobuxBuy", buy)
	RemoteService.OnInvoke("RobuxToggle", toggle)
end

function RobuxService.Start()
	local function onPlayer(player: Player)
		if owned[player] then
			return
		end
		owned[player] = {}
		loadPasses(player)
		updateSetting(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	DataService.ProfileLoaded:Connect(function(player)
		updateSetting(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
		pending[player] = nil
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onPassPurchased)
	MarketplaceService.ProcessReceipt = function(info)
		local ok, decision = pcall(processReceipt, info)
		if not ok then
			Log.warn(TAG, `ProcessReceipt fehlgeschlagen: {decision}`)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		return decision
	end
	task.spawn(function()
		while true do
			task.wait(SELL_INTERVAL)
			for player in owned do
				local ok, err = pcall(autoSell, player)
				if not ok then
					Log.warn(TAG, `Auto Sell fehlgeschlagen ({player.Name}): {err}`)
				end
			end
		end
	end)
end

return RobuxService
