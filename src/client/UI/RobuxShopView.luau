--!strict
-- Aussehen des Robux-Menüs (D-129, D-131): bunt und verspielt, eine Seite zum Runterscrollen.
-- Überstehender Titel mit Symbol, links Sprungknöpfe, je Kategorie eine gestreifte Tafel mit großen
-- Karten, dicken Umrissen und wippenden 3D-Symbolen. Reine Darstellung ohne Spiellogik, genutzt vom
-- RobuxShopController und vom Studio-Plugin (Knopf „Robux UI“, D-130).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobuxProducts = require(Shared.Definitions.RobuxProducts)
local NumberFormat = require(Shared.Util.NumberFormat)

local Create = require(script.Parent.Create)
local RobuxIcon = require(script.Parent.Components.RobuxIcon)
local Strings = require(script.Parent.Strings)

local TEXT = Strings.RobuxShop

local RobuxShopView = {}

local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.new(0, 0, 0)
local INK = Color3.fromRGB(38, 30, 62) -- dunkle Umrisse
local BODY_TOP = Color3.fromRGB(74, 214, 168)
local BODY_BOTTOM = Color3.fromRGB(22, 132, 140)
local GOLD = Color3.fromRGB(255, 206, 58)
local GOLD_DARK = Color3.fromRGB(246, 150, 28)
local RED = Color3.fromRGB(255, 84, 92)
local RED_DARK = Color3.fromRGB(206, 36, 62)
local GREEN = Color3.fromRGB(126, 232, 92)
local GREEN_DARK = Color3.fromRGB(34, 164, 62)

-- Maße (Pixel vor der Skalierung)
local SIDE = 96 -- Platz für die Sprungknöpfe
local TOP = 40 -- so weit ragt der Titel über das Fenster
local GAP = 18
local HEADING = 62
local CARD_HEIGHT = 286
local WIDE_HEIGHT = 196
local BAR = 130 -- Höhe des Belohnungsbalkens

local function corner(radius: number): Instance
	return Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function outline(thickness: number, color: Color3?): Instance
	return Create("UIStroke", {
		Color = color or INK,
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function gradient(top: Color3, bottom: Color3): Instance
	return Create("UIGradient", { Color = ColorSequence.new(top, bottom), Rotation = 90 })
end

-- Schräge Bonbon-Streifen als Farbverlauf
local function stripes(a: Color3, b: Color3): Instance
	local keys = {}
	local bands = 8
	for i = 0, bands - 1 do
		local color = if i % 2 == 0 then a else b
		table.insert(keys, ColorSequenceKeypoint.new(i / bands + (if i == 0 then 0 else 0.002), color))
		table.insert(keys, ColorSequenceKeypoint.new((i + 1) / bands, color))
	end
	return Create("UIGradient", { Color = ColorSequence.new(keys), Rotation = 25 })
end

-- Dicke weiße Schrift mit dunklem Umriss
local function label(maxSize: number, stroke: number, props: { [string]: any }): TextLabel
	props.BackgroundTransparency = 1
	props.FontFace = FONT
	props.TextColor3 = props.TextColor3 or WHITE
	props.TextScaled = true
	return Create("TextLabel", props, {
		Create("UITextSizeConstraint", { MinTextSize = 6, MaxTextSize = maxSize }),
		Create("UIStroke", { Color = INK, Thickness = stroke }),
	})
end

-- Symbol, das sanft auf und ab wippt
local function bob(target: GuiObject, delay: number)
	local goal = target.Position - UDim2.fromOffset(0, 8)
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, delay)
	TweenService:Create(target, info, { Position = goal }):Play()
end

-- Heller Schein aus zwei Kreisen hinter dem Symbol
local function icon(parent: Instance, product: RobuxProducts.RobuxProduct, center: UDim2, size: number, order: number)
	for k, f in { 1.02, 0.78 } do
		Create("Frame", {
			Name = `Glow{k}`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = center,
			Size = UDim2.fromOffset(size * f, size * f),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.72,
			Parent = parent,
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	end
	local view = RobuxIcon.create(product.Icon, product.Color, size)
	view.AnchorPoint = Vector2.new(0.5, 0.5)
	view.Position = center + UDim2.fromOffset(0, 4)
	view.ZIndex = 2
	view.Parent = parent
	bob(view, (order % 4) * 0.25)
end

-- Knopf unten auf der Karte. Ohne Wirkung („COMING SOON“), bis refresh() ihn scharf stellt.
local function buyButton(parent: Instance, product: RobuxProducts.RobuxProduct, position: UDim2, size: UDim2, onClick: ((string) -> ())?)
	local button: TextButton = Create("TextButton", {
		Name = "Buy",
		Position = position,
		Size = size,
		BackgroundColor3 = WHITE,
		AutoButtonColor = false,
		Active = false,
		Text = "",
		Parent = parent,
	}, { corner(16), outline(3), gradient(GOLD, GOLD_DARK) })
	-- Glanzkante oben
	Create("Frame", {
		Position = UDim2.new(0, 8, 0, 5),
		Size = UDim2.new(1, -16, 0, 9),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.6,
		Parent = button,
	}, { corner(6) })
	label(25, 2.5, {
		Name = "Label",
		Position = UDim2.fromOffset(8, 5),
		Size = UDim2.new(1, -16, 1, -10),
		ZIndex = 2,
		Text = if product.PriceRobux then string.format(TEXT.PriceSoon, product.PriceRobux) else TEXT.ComingSoon,
		Parent = button,
	})
	button.Activated:Connect(function()
		if button.Active and onClick then
			onClick(product.Id)
		end
	end)
end

local function badge(parent: Instance, text: string)
	local tag = Create("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 8, 0, -8),
		Size = UDim2.fromOffset(112, 36),
		Rotation = 6,
		BackgroundColor3 = WHITE,
		ZIndex = 4,
		Parent = parent,
	}, { corner(12), outline(3), gradient(RED, RED_DARK) })
	label(22, 2, {
		Position = UDim2.fromOffset(6, 4),
		Size = UDim2.new(1, -12, 1, -8),
		ZIndex = 5,
		Text = text,
		Parent = tag,
	})
end

local function productCard(parent: Instance, product: RobuxProducts.RobuxProduct, color: Color3, order: number, wide: boolean, onClick: ((string) -> ())?)
	local card = Create("Frame", {
		Name = product.Id,
		BackgroundColor3 = WHITE,
		LayoutOrder = order,
		Parent = parent,
	}, { corner(22), outline(4), gradient(color:Lerp(WHITE, 0.5), color:Lerp(BLACK, 0.18)) })
	-- helle Innenkante
	Create("Frame", {
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 1, -10),
		BackgroundTransparency = 1,
		Parent = card,
	}, { corner(18), Create("UIStroke", { Color = WHITE, Thickness = 2.5, Transparency = 0.45 }) })

	local title = if product.CashAmount then "$" .. NumberFormat.withSeparators(product.CashAmount) else product.DisplayName
	if wide then
		icon(card, product, UDim2.new(0.22, 0, 0.5, 0), 158, order)
		label(36, 3, {
			Position = UDim2.new(0.43, 0, 0, 16),
			Size = UDim2.new(0.57, -18, 0, 48),
			Text = title,
			Parent = card,
		})
		label(21, 2, {
			Position = UDim2.new(0.43, 0, 0, 66),
			Size = UDim2.new(0.57, -18, 0, 44),
			TextWrapped = true,
			Text = product.Description,
			Parent = card,
		})
		buyButton(card, product, UDim2.new(0.43, 0, 1, -72), UDim2.new(0.57, -20, 0, 54), onClick)
	else
		icon(card, product, UDim2.new(0.5, 0, 0, 84), 136, order)
		label(30, 3, {
			Position = UDim2.new(0, 10, 0, 156),
			Size = UDim2.new(1, -20, 0, 38),
			Text = title,
			Parent = card,
		})
		label(19, 2, {
			Position = UDim2.new(0, 12, 0, 194),
			Size = UDim2.new(1, -24, 0, 26),
			Text = product.Description,
			Parent = card,
		})
		buyButton(card, product, UDim2.new(0, 14, 1, -62), UDim2.new(1, -28, 0, 48), onClick)
	end
	if product.Badge then
		badge(card, product.Badge)
	end
end

-- Bunte Tafel einer Kategorie; gibt ihre Höhe zurück
local function section(page: Instance, category: RobuxProducts.RobuxCategory, order: number, onClick: ((string) -> ())?): number
	local products = {}
	for _, product in RobuxProducts.List do
		if product.Category == category.Id then
			table.insert(products, product)
		end
	end
	-- fünf Karten als 3 + 2 (mittig), damit keine allein in der Zeile steht
	local columns = if #products == 5 then 3 else math.min(math.max(#products, 1), 4)
	local wide = columns <= 2
	local cardHeight = if wide then WIDE_HEIGHT else CARD_HEIGHT
	local rows = math.ceil(#products / columns)
	local height = HEADING + 10 + rows * cardHeight + (rows - 1) * GAP + 20

	local board = Create("Frame", {
		Name = category.Id,
		LayoutOrder = order,
		Size = UDim2.new(1, -30, 0, height),
		BackgroundColor3 = WHITE,
		Parent = page,
	}, { corner(26), outline(4), stripes(category.Color, category.Color:Lerp(WHITE, 0.14)) })
	-- Überschrift mit Unterzeile
	label(44, 4, {
		Position = UDim2.fromOffset(22, 6),
		Size = UDim2.new(0.55, -22, 0, HEADING - 8),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = category.Title,
		Parent = board,
	})
	label(25, 2.5, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 14),
		Size = UDim2.new(0.45, -22, 0, HEADING - 24),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = GOLD,
		Text = category.Subtitle,
		Parent = board,
	})
	-- Abzug je Karte für die Abstände: aufgerundet und 1 Pixel Reserve, sonst bricht die letzte Karte
	-- um (halbe Pixel kennt UDim nicht, BUG-023)
	local shrink = if columns > 1 then math.ceil(GAP * (columns - 1) / columns) + 1 else 0
	local cards = Create("Frame", {
		Name = "Cards",
		Position = UDim2.fromOffset(20, HEADING + 10),
		Size = UDim2.new(1, -40, 1, -HEADING - 30),
		BackgroundTransparency = 1,
		Parent = board,
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.new(1 / columns, -shrink, 0, cardHeight),
			CellPadding = UDim2.fromOffset(GAP, GAP),
			FillDirectionMaxCells = columns,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, product in products do
		productCard(cards, product, category.CardColor, i, wide, onClick)
	end
	return height
end

-- Sprungknopf links neben dem Fenster
local function jumpButton(parent: Instance, page: ScrollingFrame, category: RobuxProducts.RobuxCategory, order: number)
	local b: TextButton = Create("TextButton", {
		Name = category.Id,
		LayoutOrder = order,
		Size = UDim2.fromOffset(82, 92),
		BackgroundColor3 = WHITE,
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}, { corner(20), outline(4), gradient(category.Color:Lerp(WHITE, 0.35), category.Color) })
	local view = RobuxIcon.create(category.Icon, category.CardColor, 60)
	view.AnchorPoint = Vector2.new(0.5, 0)
	view.Position = UDim2.new(0.5, 0, 0, 4)
	view.Parent = b
	label(19, 2, {
		Position = UDim2.new(0, 4, 1, -30),
		Size = UDim2.new(1, -8, 0, 26),
		Text = category.Title,
		Parent = b,
	})
	b.Activated:Connect(function()
		local board = page:FindFirstChild(category.Id)
		if board and board:IsA("GuiObject") then
			local y = board.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 10
			TweenService:Create(page, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				CanvasPosition = Vector2.new(0, math.max(0, y)),
			}):Play()
		end
	end)
end

-- Belohnungsbalken über der Seite (D-136): alle festen Belohnungen stehen als Geschenke auf dem
-- Balken, gleichmäßig verteilt; der Balken füllt sich von Geschenk zu Geschenk.
local function spendBar(parent: Instance)
	local box = Create("Frame", {
		Name = "SpendBar",
		Position = UDim2.fromOffset(26, 58),
		Size = UDim2.new(1, -52, 0, BAR),
		BackgroundColor3 = WHITE,
		Parent = parent,
	}, { corner(24), outline(4), gradient(Color3.fromRGB(128, 78, 228), Color3.fromRGB(74, 38, 160)) })
	label(26, 2.5, {
		Name = "Goal",
		Position = UDim2.fromOffset(22, 6),
		Size = UDim2.new(0.66, -22, 0, 34),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Parent = box,
	})
	label(22, 2, {
		Name = "Progress",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 8),
		Size = UDim2.new(0.34, -22, 0, 30),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = GOLD,
		Text = "",
		Parent = box,
	})
	local track = Create("Frame", {
		Name = "Track",
		Position = UDim2.fromOffset(22, 64),
		Size = UDim2.new(1, -140, 0, 26),
		BackgroundColor3 = INK,
		Parent = box,
	}, { corner(13), outline(3) })
	local fill = Create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = WHITE,
		Visible = false,
		Parent = track,
	}, { corner(13), gradient(GOLD, GOLD_DARK) })
	Create("Frame", {
		Position = UDim2.new(0, 8, 0, 4),
		Size = UDim2.new(1, -16, 0, 6),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.6,
		Parent = fill,
	}, { corner(3) })
	local count = #RobuxProducts.SpendRewards
	for i, reward in RobuxProducts.SpendRewards do
		local x = i / count
		local gift = RobuxIcon.create("Gift", GOLD, 68)
		gift.Name = `Gift{i}`
		gift.AnchorPoint = Vector2.new(0.5, 0.5)
		gift.Position = UDim2.new(x, 0, 0.5, 2)
		gift.ZIndex = 3
		gift.Parent = track
		bob(gift, (i % 4) * 0.25)
		label(21, 2, {
			Name = `Reward{i}`,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(x, 0, 1, 10),
			Size = UDim2.new(1 / count, 10, 0, 26),
			ZIndex = 4,
			Text = string.format(TEXT.SpendMark, NumberFormat.withSeparators(reward.Robux), reward.DisplayName),
			Parent = track,
		})
	end
end

-- Stand des Belohnungsbalkens zeigen: `spent` = bisher im Stand ausgegebene Robux (zählt insgesamt)
function RobuxShopView.setSpent(gui: ScreenGui, spent: number)
	local box = gui:FindFirstChild("SpendBar", true)
	local track = box and box:FindFirstChild("Track")
	if not (box and track) then
		return
	end
	local rewards = RobuxProducts.SpendRewards
	local share, previous = 0, 0
	local nextReward: RobuxProducts.SpendReward? = nil
	for i, reward in rewards do
		if spent < reward.Robux then
			nextReward = reward
			share = (i - 1 + (spent - previous) / (reward.Robux - previous)) / #rewards
			break
		end
		share = i / #rewards
		previous = reward.Robux
	end
	local goal = box:FindFirstChild("Goal") :: TextLabel
	local progress = box:FindFirstChild("Progress") :: TextLabel
	if nextReward then
		local robux = NumberFormat.withSeparators(nextReward.Robux)
		goal.Text = string.format(TEXT.SpendGoal, robux, nextReward.DisplayName)
		-- noch nicht aktiv: sagt ehrlich, dass der Balken erst mit den Käufen kommt
		progress.Text = string.format(TEXT.SpendProgress, NumberFormat.withSeparators(spent), robux) .. "  ·  " .. TEXT.ComingSoon
	else
		goal.Text = TEXT.SpendDone
		progress.Text = ""
	end
	local fill = track:FindFirstChild("Fill") :: Frame
	fill.Visible = share > 0
	fill.Size = UDim2.fromScale(math.max(share, 0.03), 1)
end

-- Baut das Fenster (noch ohne Karten, ausgeschaltet, ohne Parent)
function RobuxShopView.create(onClose: () -> ()): (ScreenGui, ScrollingFrame)
	local gui: ScreenGui = Create("ScreenGui", {
		Name = "RobuxShop",
		ResetOnSpawn = false,
		Enabled = false,
		DisplayOrder = 36,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	-- Unsichtbarer Rahmen um alles (Fenster, Titel, Sprungknöpfe), wird als Ganzes skaliert
	local panel = Create("Frame", {
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.96, 0.92),
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		Create("UISizeConstraint", { MaxSize = Vector2.new(1120, 760) }),
	})
	local body = Create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(SIDE, TOP),
		Size = UDim2.new(1, -SIDE - 20, 1, -TOP),
		BackgroundColor3 = WHITE,
		Active = true,
		Parent = panel,
	}, { corner(34), outline(7), gradient(BODY_TOP, BODY_BOTTOM) })
	Create("Frame", {
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -12),
		BackgroundTransparency = 1,
		Parent = body,
	}, { corner(28), Create("UIStroke", { Color = WHITE, Thickness = 4, Transparency = 0.25 }) })

	spendBar(body)

	-- Eine Seite zum Runterscrollen (es kommen später weitere Angebote dazu)
	local page: ScrollingFrame = Create("ScrollingFrame", {
		Name = "Page",
		Position = UDim2.fromOffset(16, 62 + BAR + 10),
		Size = UDim2.new(1, -32, 1, -78 - BAR - 10),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 12,
		ScrollBarImageColor3 = GOLD,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		Parent = body,
	}, {
		Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, GAP),
		}),
		Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 14) }),
	})

	-- Titel ragt oben heraus, leicht schräg, mit großem Symbol
	local titleIcon = RobuxIcon.create("Money4", GOLD, 128)
	titleIcon.Name = "TitleIcon"
	titleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	titleIcon.Position = UDim2.fromOffset(SIDE + 50, 50)
	titleIcon.ZIndex = 5
	titleIcon.Parent = panel
	label(70, 6, {
		Name = "Title",
		Position = UDim2.fromOffset(SIDE + 112, 2),
		Size = UDim2.new(1, -SIDE - 250, 0, 86),
		Rotation = -1.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Text = TEXT.Title,
		Parent = panel,
	})

	-- Rotes X ragt an der Ecke heraus
	local closeButton: TextButton = Create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -2, 0, 16),
		Size = UDim2.fromOffset(68, 68),
		BackgroundColor3 = WHITE,
		AutoButtonColor = true,
		Text = "",
		ZIndex = 6,
		Parent = panel,
	}, { corner(20), outline(5), gradient(RED, RED_DARK) })
	label(46, 3.5, {
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -12),
		ZIndex = 7,
		Text = "X",
		Parent = closeButton,
	})
	closeButton.Activated:Connect(onClose)

	-- Sprungknöpfe zu den Kategorien
	local side = Create("Frame", {
		Name = "Side",
		Position = UDim2.fromOffset(4, TOP + 70),
		Size = UDim2.new(0, 84, 1, -TOP - 80),
		BackgroundTransparency = 1,
		Parent = panel,
	}, {
		Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 16) }),
	})
	for i, category in RobuxProducts.Categories do
		jumpButton(side, page, category, i)
	end
	-- bis es echte Käufe gibt, steht der Balken immer auf 0
	RobuxShopView.setSpent(gui, 0)
	return gui, page
end

-- Knöpfe an den Zustand anpassen. state[ProduktId] = "owned" (gekauft), "on"/"off" (gekauft und
-- schaltbar) oder nil (noch nicht gekauft)
function RobuxShopView.refresh(page: ScrollingFrame, state: { [string]: string })
	for _, product in RobuxProducts.List do
		local card = page:FindFirstChild(product.Id, true)
		local button = card and card:FindFirstChild("Buy")
		local text = button and button:FindFirstChild("Label")
		local fill = button and button:FindFirstChildOfClass("UIGradient")
		if not (button and button:IsA("TextButton") and text and text:IsA("TextLabel") and fill) then
			continue
		end
		local s = state[product.Id]
		local top, bottom, caption, active = GOLD, GOLD_DARK, TEXT.ComingSoon, false
		if s == "on" then
			top, bottom, caption, active = GREEN, GREEN_DARK, TEXT.On, true
		elseif s == "off" then
			top, bottom, caption, active = RED, RED_DARK, TEXT.Off, true
		elseif s == "owned" then
			top, bottom, caption = GREEN, GREEN_DARK, TEXT.Owned
		elseif product.PriceRobux and ((product.GamePassId and product.GamePassId > 0) or (product.DeveloperProductId and product.DeveloperProductId > 0)) then
			top, bottom, caption, active = GREEN, GREEN_DARK, string.format(TEXT.Price, product.PriceRobux), true
		elseif product.PriceRobux then
			caption = string.format(TEXT.PriceSoon, product.PriceRobux)
		end
		fill.Color = ColorSequence.new(top, bottom)
		text.Text = caption
		button.Active = active
		button.AutoButtonColor = active
	end
end

-- Alle Kategorien mit Karten in die Seite setzen; onClick(ProduktId) bei aktiven Knöpfen
function RobuxShopView.fill(page: ScrollingFrame, onClick: ((string) -> ())?)
	local total = 24
	for i, category in RobuxProducts.Categories do
		total += section(page, category, i, onClick) + GAP
	end
	page.CanvasSize = UDim2.fromOffset(0, total - GAP)
end

return table.freeze(RobuxShopView)
