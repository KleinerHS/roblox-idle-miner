--!strict
-- Aussehen des Robux-Menüs (D-129): eine Seite zum Runterscrollen, je Kategorie eine farbige
-- Überschrift und Karten mit 3D-Symbol, Name und kurzem Satz. Reine Darstellung ohne Spiellogik,
-- genutzt vom RobuxShopController und vom Studio-Plugin (Knopf „Robux UI“, D-130).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobuxProducts = require(Shared.Definitions.RobuxProducts)
local NumberFormat = require(Shared.Util.NumberFormat)

local Create = require(script.Parent.Create)
local RobuxIcon = require(script.Parent.Components.RobuxIcon)
local Strings = require(script.Parent.Strings)

local TEXT = Strings.RobuxShop

local RobuxShopView = {}

-- Farben passend zum Stand: Grün und Creme
local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local INK = Color3.fromRGB(44, 48, 60)
local SOFT = Color3.fromRGB(112, 116, 130)
local WHITE = Color3.fromRGB(255, 255, 255)
local PANEL = Color3.fromRGB(255, 250, 238)
local HEADER = Color3.fromRGB(36, 160, 98)
local RED = Color3.fromRGB(236, 82, 82)
local BUTTON_OFF = Color3.fromRGB(230, 230, 234)

local function corner(radius: number): Instance
	return Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

-- Text, der sich der Fläche anpasst, aber nie größer als maxSize wird
local function label(maxSize: number, props: { [string]: any }): TextLabel
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.FontFace = FONT
	props.TextColor3 = props.TextColor3 or INK
	props.TextScaled = true
	return Create("TextLabel", props, {
		Create("UITextSizeConstraint", { MinTextSize = 8, MaxTextSize = maxSize }),
	})
end

local function productCard(parent: Instance, product: RobuxProducts.RobuxProduct, color: Color3, order: number)
	local card = Create("Frame", {
		Name = product.Id,
		BackgroundColor3 = WHITE,
		LayoutOrder = order,
		Parent = parent,
	}, { corner(22), Create("UIStroke", { Color = color:Lerp(WHITE, 0.55), Thickness = 3 }) })
	-- Bühne in zarter Farbe mit großem Symbol
	local stage = Create("Frame", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -20, 0, 132),
		BackgroundColor3 = color:Lerp(WHITE, 0.82),
		Parent = card,
	}, { corner(16) })
	local icon = RobuxIcon.create(product.Icon, product.Color, 124)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Parent = stage

	label(25, {
		Position = UDim2.fromOffset(12, 148),
		Size = UDim2.new(1, -24, 0, 32),
		Text = if product.CashAmount then "$" .. NumberFormat.withSeparators(product.CashAmount) else product.DisplayName,
		Parent = card,
	})
	label(17, {
		Position = UDim2.fromOffset(12, 180),
		Size = UDim2.new(1, -24, 0, 24),
		TextColor3 = SOFT,
		Text = product.Description,
		Parent = card,
	})
	-- Noch kein Kauf möglich: bewusst kein Knopf
	local soon = label(21, {
		Position = UDim2.new(0, 12, 1, -56),
		Size = UDim2.new(1, -24, 0, 44),
		BackgroundTransparency = 0,
		BackgroundColor3 = BUTTON_OFF,
		TextColor3 = SOFT,
		Text = TEXT.ComingSoon,
		Parent = card,
	})
	corner(16).Parent = soon
end

-- Überschrift einer Kategorie und darunter ihre Karten
local function section(page: Instance, category: RobuxProducts.RobuxCategory, order: number)
	local heading = label(26, {
		Name = `{category.Id}Title`,
		LayoutOrder = order * 2 - 1,
		Size = UDim2.new(1, -20, 0, 46),
		BackgroundTransparency = 0,
		BackgroundColor3 = category.Color,
		TextColor3 = WHITE,
		Text = category.Title,
		Parent = page,
	})
	corner(18).Parent = heading
	local cards = Create("Frame", {
		Name = category.Id,
		LayoutOrder = order * 2,
		Size = UDim2.new(1, -20, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = page,
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(212, 276),
			CellPadding = UDim2.fromOffset(16, 16),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 12) }),
	})
	for i, product in RobuxProducts.List do
		if product.Category == category.Id then
			productCard(cards, product, category.Color, i)
		end
	end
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
	local panel = Create("Frame", {
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.94, 0.92),
		BackgroundColor3 = PANEL,
		Parent = gui,
	}, {
		corner(28),
		Create("UIStroke", { Color = HEADER, Thickness = 5 }),
		Create("UISizeConstraint", { MaxSize = Vector2.new(980, 680) }),
	})

	-- Kopf: Titel und großes rotes X
	local header = Create("Frame", {
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.new(1, -28, 0, 64),
		BackgroundColor3 = HEADER,
		Parent = panel,
	}, { corner(20) })
	label(38, {
		Position = UDim2.fromOffset(24, 8),
		Size = UDim2.new(1, -110, 1, -16),
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = TEXT.Title,
		Parent = header,
	})
	local closeButton: TextButton = Create("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(50, 50),
		BackgroundColor3 = RED,
		FontFace = FONT,
		TextSize = 28,
		TextColor3 = WHITE,
		Text = "X",
		Parent = header,
	}, { corner(16) })
	closeButton.Activated:Connect(onClose)

	-- Eine Seite zum Runterscrollen (es kommen später weitere Angebote dazu)
	local page: ScrollingFrame = Create("ScrollingFrame", {
		Name = "Page",
		Position = UDim2.fromOffset(14, 90),
		Size = UDim2.new(1, -28, 1, -104),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = HEADER,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = panel,
	}, {
		Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 10),
		}),
		Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) }),
	})
	return gui, page
end

-- Alle Kategorien mit Karten in die Seite setzen
function RobuxShopView.fill(page: ScrollingFrame)
	for i, category in RobuxProducts.Categories do
		section(page, category, i)
	end
end

return table.freeze(RobuxShopView)
