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
-- Test in Studio ohne Gamepass: Attribut "TestRobux" = true an ServerStorage (alle Pässe).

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

local DataService = require(script.Parent.DataService)
local RemoteService = require(script.Parent.RemoteService)
local SellingService = require(script.Parent.SellingService)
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

local RobuxService = {
	-- (player, productId), sobald der Besitz feststeht (Beitritt oder Kauf)
	PassOwned = Signal.new() :: Signal.Signal<Player, string>,
}

local owned: { [Player]: { [string]: boolean } } = {}
local pending: { [Player]: { Cash: number, XP: number, Since: number } } = {}

local function setOwned(player: Player, productId: string)
	local list = owned[player]
	if not list or list[productId] then
		return
	end
	list[productId] = true
	player:SetAttribute(`Owns_{productId}`, true)
	Log.info(TAG, `{player.Name} besitzt {productId}`)
	RobuxService.PassOwned:Fire(player, productId)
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
							setOwned(player, product.Id)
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
				setOwned(player, product.Id)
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
				setOwned(player, product.Id)
				return
			end
			-- Roblox braucht manchmal einen Moment, bis der Kauf sichtbar ist
			for _, seconds in { 0, 1, 3, 5, 10, 20 } do
				task.wait(seconds)
				if player.Parent ~= Players then
					return
				end
				if askRoblox(player, passId) then
					setOwned(player, product.Id)
					return
				end
			end
			Log.warn(TAG, `Kauf von {product.Id} durch {player.Name} nicht bestätigt (wird beim nächsten Beitritt erneut geprüft)`)
		end
	end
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
