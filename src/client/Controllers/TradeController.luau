--!strict
-- Handel auf dem Client (docs/13 §5–12), seit D-122 Rucksack → Rucksack und kinderfreundlich:
--   * Eigener "Trade"-Prompt am eigenen Charakter wird lokal ausgeblendet (T bei anderen).
--   * Eingehende Anfrage: kleines Fenster mit YES! / NO (läuft automatisch ab).
--   * Handelsfenster: zwei große Karten „YOU GIVE“ (blau) und „YOU GET“ (grün) mit Erz-Kacheln,
--     darunter der eigene Rucksack als Kachel-Raster mit +1 / +10 / ALL. Antippen einer eigenen
--     Kachel im Angebot nimmt sie wieder heraus. Anzeige, wie viel noch in den anderen Rucksack
--     passt; mehr lässt sich nicht hinzufügen (Server prüft ebenfalls).
--   * I'M READY (Sperren) → kurze Wartezeit → TRADE! Jede Änderung setzt READY zurück.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UITheme = require(Shared.Config.UITheme)
local Materials = require(Shared.Definitions.Materials)
local NumberFormat = require(Shared.Util.NumberFormat)

local Net = require(script.Parent.Parent.Net)
local Create = require(script.Parent.Parent.UI.Create)
local OreIcon = require(script.Parent.Parent.UI.Components.OreIcon)
local Strings = require(script.Parent.Parent.UI.Strings)
local StateController = require(script.Parent.StateController)
local NotificationController = require(script.Parent.NotificationController)

local TEXT = Strings.Trade

local TradeController = {}

local player = Players.LocalPlayer

-- Kinderfreundliche Farben und runde Schrift
local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local INK = Color3.fromRGB(34, 38, 52)
local WHITE = Color3.fromRGB(255, 255, 255)
local PANEL = Color3.fromRGB(255, 248, 232)
local HEADER = Color3.fromRGB(255, 159, 28)
local GIVE = Color3.fromRGB(64, 140, 255)
local GIVE_LIGHT = Color3.fromRGB(222, 236, 255)
local GET = Color3.fromRGB(46, 184, 92)
local GET_LIGHT = Color3.fromRGB(220, 246, 228)
local BAG = Color3.fromRGB(255, 233, 196)
local RED = Color3.fromRGB(236, 82, 82)
local GREY = Color3.fromRGB(190, 194, 204)
local YELLOW = Color3.fromRGB(255, 214, 64)

-- Anfrage-Fenster
local requestGui: ScreenGui
local requestLabel: TextLabel
local currentRequest: string? = nil
local requestExpires = 0

-- Handelsfenster
local gui: ScreenGui
local titleLabel: TextLabel
local statusLabel: TextLabel
local giveGrid: ScrollingFrame
local getGrid: ScrollingFrame
local giveBadge: TextLabel
local getBadge: TextLabel
local roomLabel: TextLabel
local bagGrid: ScrollingFrame
local readyButton: TextButton
local tradeButton: TextButton
local state: any = nil
local confirmReadyAt = 0
-- eigenes Angebot (lokale Kopie, wird komplett an den Server geschickt)
local myMaterials: { [string]: number } = {}
local busy = false

local function call(remote: string, ...: any): boolean
	if busy then
		return false
	end
	busy = true
	local result = Net.invoke(remote, ...)
	busy = false
	if not result.success then
		NotificationController.Show("Warning", result.code)
	end
	return result.success
end

local function sendOffer()
	call("TradeSetOffer", myMaterials)
end

local function clear(frame: Instance)
	for _, child in frame:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function corner(radius: number): Instance
	return Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function label(props: { [string]: any }): TextLabel
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.FontFace = FONT
	props.TextColor3 = props.TextColor3 or INK
	return Create("TextLabel", props)
end

local function button(text: string, color: Color3, props: { [string]: any }): TextButton
	props.BackgroundColor3 = color
	props.FontFace = FONT
	props.Text = text
	props.TextColor3 = props.TextColor3 or WHITE
	props.AutoButtonColor = true
	local b: TextButton = Create("TextButton", props, {
		corner(12),
		Create("UIStroke", { Color = color:Lerp(Color3.new(0, 0, 0), 0.25), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
	return b
end

local function sum(m: { [string]: number }): number
	local total = 0
	for _, n in m do
		total += n
	end
	return total
end

local function sortedIds(m: { [string]: number }): { string }
	local ids = {}
	for id, n in m do
		if n > 0 then
			table.insert(ids, id)
		end
	end
	Materials.SortIds(ids)
	return ids
end

local function emptyHint(parent: Instance, text: string)
	label({
		Size = UDim2.new(1, 0, 0, 60),
		TextSize = 18,
		TextColor3 = Color3.fromRGB(120, 126, 140),
		TextWrapped = true,
		Text = text,
		Parent = parent,
	})
end

-- Kachel mit großem Erz-Icon und Menge (Angebot). onTap = herausnehmen (nur eigene Seite)
local function offerTile(parent: Instance, order: number, materialId: string, amount: number, light: Color3, onTap: (() -> ())?)
	local tile: TextButton = Create("TextButton", {
		Size = UDim2.fromOffset(84, 92),
		BackgroundColor3 = WHITE,
		Text = "",
		AutoButtonColor = onTap ~= nil,
		LayoutOrder = order,
		Parent = parent,
	}, { corner(14), Create("UIStroke", { Color = light:Lerp(Color3.new(0, 0, 0), 0.15), Thickness = 2 }) })
	local icon = OreIcon.create(materialId, 50)
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.new(0.5, 0, 0, 6)
	icon.Parent = tile
	label({
		Position = UDim2.new(0, 0, 1, -30),
		Size = UDim2.new(1, 0, 0, 26),
		TextSize = 20,
		Text = `×{NumberFormat.withSeparators(amount)}`,
		Parent = tile,
	})
	if onTap then
		local x = label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 4, 0, -4),
			Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 0,
			BackgroundColor3 = RED,
			TextColor3 = WHITE,
			TextSize = 14,
			Text = "X",
			Parent = tile,
		})
		corner(12).Parent = x
		tile.Activated:Connect(onTap)
	end
end

local function offerGrid(grid: ScrollingFrame, offer: { [string]: number }, light: Color3, mine: boolean)
	clear(grid)
	local ids = sortedIds(offer)
	for i, id in ids do
		local materialId = id
		offerTile(grid, i, id, offer[id], light, if mine
			then function()
				myMaterials[materialId] = nil
				sendOffer()
			end
			else nil)
	end
	if #ids == 0 then
		emptyHint(grid, if mine then TEXT.NothingMine else TEXT.NothingTheirs)
	end
end

-- Wie viel darf ich noch dazulegen? (Rucksack des anderen)
local function roomLeft(): number
	if not state then
		return 0
	end
	return math.max(0, (state.TheirRoom or 0) - sum(myMaterials))
end

local function addMaterial(materialId: string, want: number, have: number)
	local already = myMaterials[materialId] or 0
	local amount = math.min(want, have - already, roomLeft())
	if amount <= 0 then
		if roomLeft() <= 0 then
			NotificationController.Show("Warning", "TRADE_NO_ROOM")
		end
		return
	end
	myMaterials[materialId] = already + amount
	sendOffer()
end

-- Eigener Rucksack als Kachel-Raster mit +1 / +10 / ALL
local function bagRows()
	clear(bagGrid)
	local snapshot = StateController.Get()
	if not snapshot then
		return
	end
	local ids = {}
	for id, n in snapshot.Backpack do
		-- Sonderfunde sind vorerst nicht handelbar (D-088)
		if n > 0 and Materials.IsTradable(id) then
			table.insert(ids, id)
		end
	end
	Materials.SortIds(ids)
	for i, id in ids do
		local have = snapshot.Backpack[id]
		local left = have - (myMaterials[id] or 0)
		local m = Materials.Get(id)
		local tile = Create("Frame", {
			Size = UDim2.fromOffset(150, 112),
			BackgroundColor3 = WHITE,
			LayoutOrder = i,
			Parent = bagGrid,
		}, { corner(14), Create("UIStroke", { Color = Color3.fromRGB(232, 196, 140), Thickness = 2 }) })
		local icon = OreIcon.create(id, 42)
		icon.Position = UDim2.fromOffset(8, 6)
		icon.Parent = tile
		label({
			Position = UDim2.fromOffset(58, 8),
			Size = UDim2.new(1, -64, 0, 24),
			TextSize = 17,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = if m then m.DisplayName else id,
			Parent = tile,
		})
		label({
			Position = UDim2.fromOffset(58, 32),
			Size = UDim2.new(1, -64, 0, 20),
			TextSize = 15,
			TextColor3 = Color3.fromRGB(110, 116, 130),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = string.format(TEXT.Have, NumberFormat.withSeparators(math.max(0, left))),
			Parent = tile,
		})
		local row = Create("Frame", {
			Position = UDim2.new(0, 6, 1, -44),
			Size = UDim2.new(1, -12, 0, 36),
			BackgroundTransparency = 1,
			Parent = tile,
		}, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
		local materialId = id
		for k, def in { { TEXT.Add1, 1 }, { TEXT.Add10, 10 }, { TEXT.AddAll, math.huge } } do
			local enabled = left > 0
			local b = button(def[1] :: string, if enabled then GIVE else GREY, {
				Size = UDim2.new(1 / 3, -4, 1, 0),
				TextSize = 18,
				LayoutOrder = k,
				Parent = row,
			})
			local want = def[2] :: number
			b.Activated:Connect(function()
				if enabled then
					addMaterial(materialId, want, have)
				end
			end)
		end
	end
	if #ids == 0 then
		emptyHint(bagGrid, TEXT.NoStock)
	end
end

local function render()
	if not state then
		return
	end
	local partner = state.PartnerName or "?"
	titleLabel.Text = string.format(TEXT.Title, string.upper(partner))
	offerGrid(giveGrid, state.Mine.Materials, GIVE_LIGHT, true)
	offerGrid(getGrid, state.Theirs.Materials, GET_LIGHT, false)
	giveBadge.Visible = state.MyLocked == true
	getBadge.Visible = state.TheirLocked == true
	local room = roomLeft()
	roomLabel.Text = if room > 0 then string.format(TEXT.Room, NumberFormat.withSeparators(room)) else TEXT.RoomFull
	roomLabel.TextColor3 = if room > 0 then INK else RED
	bagRows()
	readyButton.Text = if state.MyLocked then TEXT.NotReady else TEXT.Ready
	readyButton.BackgroundColor3 = if state.MyLocked then GREY else GIVE
	readyButton.TextColor3 = if state.MyLocked then INK else WHITE
	local status
	if state.MyConfirmed and not state.TheirConfirmed then
		status = string.format(TEXT.WaitingConfirm, partner)
	elseif state.TheirConfirmed then
		status = string.format(TEXT.TheyConfirmed, partner)
	elseif state.MyLocked and state.TheirLocked then
		status = TEXT.BothLocked
	elseif state.TheirLocked then
		status = string.format(TEXT.TheyLocked, partner)
	elseif state.MyLocked then
		status = string.format(TEXT.WaitingLock, partner)
	else
		status = TEXT.Editing
	end
	statusLabel.Text = status
end

local function closeTrade()
	gui.Enabled = false
	state = nil
	table.clear(myMaterials)
end

-- Große Karte „YOU GIVE“ / „YOU GET“ mit Kachel-Raster und READY-Abzeichen
local function card(parent: Instance, x: number, title: string, color: Color3, light: Color3): (ScrollingFrame, TextLabel)
	local frame = Create("Frame", {
		Position = UDim2.new(x, if x > 0 then 6 else 0, 0, 104),
		Size = UDim2.new(0.5, -6, 0.32, 0),
		BackgroundColor3 = light,
		Parent = parent,
	}, { corner(18), Create("UIStroke", { Color = color, Thickness = 3 }) })
	local head = label({
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 0,
		BackgroundColor3 = color,
		TextColor3 = WHITE,
		TextSize = 24,
		Text = title,
		Parent = frame,
	})
	corner(18).Parent = head
	local badge = label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0, 20),
		Size = UDim2.fromOffset(96, 28),
		BackgroundTransparency = 0,
		BackgroundColor3 = YELLOW,
		TextSize = 17,
		Text = "✔ " .. TEXT.ReadyBadge,
		Visible = false,
		Parent = frame,
	})
	corner(14).Parent = badge
	local grid: ScrollingFrame = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 48),
		Size = UDim2.new(1, -20, 1, -56),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = frame,
	}, {
		Create("UIGridLayout", { CellSize = UDim2.fromOffset(84, 92), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4) }),
	})
	return grid, badge
end

local function build()
	local playerGui = player:WaitForChild("PlayerGui")
	-- Anfrage
	requestGui = Create("ScreenGui", { Name = "TradeRequest", ResetOnSpawn = false, Enabled = false, DisplayOrder = 40, Parent = playerGui })
	local req = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 90),
		Size = UDim2.fromOffset(380, 120),
		BackgroundColor3 = PANEL,
		Parent = requestGui,
	}, { corner(18), Create("UIStroke", { Color = HEADER, Thickness = 4 }) })
	requestLabel = label({
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -28, 0, 44),
		TextSize = 22,
		TextWrapped = true,
		Text = "",
		Parent = req,
	})
	for i, def in { { TEXT.Accept, GET, true }, { TEXT.Decline, RED, false } } do
		local b = button(def[1] :: string, def[2] :: Color3, {
			Position = UDim2.new(if i == 1 then 0 else 0.5, if i == 1 then 14 else 6, 0, 62),
			Size = UDim2.new(0.5, -20, 0, 46),
			TextSize = 24,
			Parent = req,
		})
		local accept = def[3]
		b.Activated:Connect(function()
			local id = currentRequest
			requestGui.Enabled = false
			currentRequest = nil
			if id then
				call("TradeRespond", id, accept)
			end
		end)
	end

	-- Handelsfenster
	gui = Create("ScreenGui", { Name = "Trade", ResetOnSpawn = false, Enabled = false, DisplayOrder = 38, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playerGui })
	local panel = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.94, 0.9),
		BackgroundColor3 = PANEL,
		Parent = gui,
	}, {
		corner(22),
		Create("UIStroke", { Color = HEADER, Thickness = 4 }),
		Create("UISizeConstraint", { MaxSize = Vector2.new(860, 660) }),
		Create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
	})
	-- Kopfzeile: Titel und rotes X
	local header = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundColor3 = HEADER,
		Parent = panel,
	}, { corner(16) })
	titleLabel = label({
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -80, 1, 0),
		TextSize = 28,
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
		Parent = header,
	})
	local closeButton = button("X", RED, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		TextSize = 24,
		Parent = header,
	})
	-- Sprechblase mit dem nächsten Schritt
	local bubble = Create("Frame", {
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = WHITE,
		Parent = panel,
	}, { corner(19), Create("UIStroke", { Color = YELLOW, Thickness = 3 }) })
	statusLabel = label({
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		TextSize = 19,
		TextWrapped = true,
		Text = "",
		Parent = bubble,
	})
	giveGrid, giveBadge = card(panel, 0, TEXT.YouGive, GIVE, GIVE_LIGHT)
	getGrid, getBadge = card(panel, 0.5, TEXT.YouGet, GET, GET_LIGHT)
	-- Platz im anderen Rucksack
	roomLabel = label({
		Position = UDim2.new(0, 0, 0.32, 108),
		Size = UDim2.new(1, 0, 0, 24),
		TextSize = 18,
		Text = "",
		Parent = panel,
	})
	-- eigener Rucksack
	local bag = Create("Frame", {
		Position = UDim2.new(0, 0, 0.32, 136),
		Size = UDim2.new(1, 0, 0.68, -206),
		BackgroundColor3 = BAG,
		Parent = panel,
	}, { corner(18), Create("UIStroke", { Color = Color3.fromRGB(232, 180, 110), Thickness = 3 }) })
	label({
		Position = UDim2.fromOffset(14, 4),
		Size = UDim2.new(1, -28, 0, 30),
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "🎒  " .. TEXT.YourBackpack,
		Parent = bag,
	})
	bagGrid = Create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, 38),
		Size = UDim2.new(1, -20, 1, -46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = bag,
	}, {
		Create("UIGridLayout", { CellSize = UDim2.fromOffset(150, 112), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2) }),
	})
	-- große Knöpfe unten
	local buttons = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1,
		Parent = panel,
	}, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 14) }) })
	readyButton = button(TEXT.Ready, GIVE, { Size = UDim2.new(0.42, 0, 1, 0), TextSize = 28, LayoutOrder = 1, Parent = buttons })
	tradeButton = button(TEXT.Trade, GREY, { Size = UDim2.new(0.42, 0, 1, 0), TextSize = 28, LayoutOrder = 2, Parent = buttons })
	readyButton.Activated:Connect(function()
		if state then
			call("TradeLock", not state.MyLocked)
		end
	end)
	tradeButton.Activated:Connect(function()
		if state and state.MyLocked and state.TheirLocked and os.clock() >= confirmReadyAt then
			call("TradeConfirm")
		end
	end)
	closeButton.Activated:Connect(function()
		call("TradeCancel")
	end)

	RunService.Heartbeat:Connect(function()
		if requestGui.Enabled and os.clock() > requestExpires then
			requestGui.Enabled = false
			currentRequest = nil
		end
		if gui.Enabled and state then
			local ready = state.MyLocked and state.TheirLocked and not state.MyConfirmed
			local wait = confirmReadyAt - os.clock()
			local active = ready and wait <= 0
			tradeButton.AutoButtonColor = active
			tradeButton.BackgroundColor3 = if active then GET else GREY
			tradeButton.TextColor3 = if active then WHITE else INK
			tradeButton.Text = if ready and wait > 0 then string.format(TEXT.TradeIn, math.ceil(wait)) elseif state.MyConfirmed then TEXT.Waiting else TEXT.Trade
		end
	end)
	StateController.Changed:Connect(function()
		if gui.Enabled then
			bagRows()
		end
	end)
end

-- Eigenen Trade-Prompt lokal ausblenden
local function hideOwnPrompt(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local prompt = root and root:WaitForChild("TradePrompt", 10)
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = false
	end
end

function TradeController.Init()
	build()
	Net.on("TradeRequestReceived", function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		currentRequest = payload.RequestId
		requestExpires = os.clock() + (payload.Timeout or 15)
		requestLabel.Text = string.format(TEXT.Request, payload.FromName or "?")
		requestGui.Enabled = true
	end)
	Net.on("TradeUpdate", function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local opening = state == nil
		state = payload
		-- lokale Kopie des eigenen Angebots aus Serverstand übernehmen
		table.clear(myMaterials)
		for id, n in payload.Mine.Materials do
			myMaterials[id] = n
		end
		confirmReadyAt = if payload.ConfirmIn then os.clock() + payload.ConfirmIn else math.huge
		gui.Enabled = true
		if opening then
			requestGui.Enabled = false
		end
		render()
	end)
	Net.on("TradeClosed", function(payload: any)
		local completed = typeof(payload) == "table" and payload.Reason == "Completed"
		closeTrade()
		NotificationController.Show(if completed then "Success" else "Info", if completed then "TRADE_DONE" else "TRADE_CANCELLED")
	end)
end

function TradeController.Start()
	player.CharacterAdded:Connect(function(character)
		task.spawn(hideOwnPrompt, character)
	end)
	if player.Character then
		task.spawn(hideOwnPrompt, player.Character)
	end
end

return TradeController
