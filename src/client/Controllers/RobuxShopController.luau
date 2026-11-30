--!strict
-- Menü des Robux-Stands (D-129, Felix 2026-11-30: „sehr kinderfreundlich und clean“).
-- Öffnet über den Prompt am Stand (Attribut "RobuxShop"). Oben vier große Reiter, darunter Karten
-- mit 3D-Symbol, Name und kurzem Satz. Noch ohne Käufe: Preise und Funktionen folgen, alle Karten
-- zeigen „COMING SOON“ und lösen nichts aus. Inhalt: Definitions/RobuxProducts.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local RobuxProducts = require(Shared.Definitions.RobuxProducts)
local NumberFormat = require(Shared.Util.NumberFormat)

local Create = require(script.Parent.Parent.UI.Create)
local RobuxIcon = require(script.Parent.Parent.UI.Components.RobuxIcon)
local Strings = require(script.Parent.Parent.UI.Strings)

local TEXT = Strings.RobuxShop

local RobuxShopController = {}

local player = Players.LocalPlayer

-- Farben passend zum Stand: Grün und Creme
local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local INK = Color3.fromRGB(44, 48, 60)
local SOFT = Color3.fromRGB(112, 116, 130)
local WHITE = Color3.fromRGB(255, 255, 255)
local PANEL = Color3.fromRGB(255, 250, 238)
local HEADER = Color3.fromRGB(36, 160, 98)
local RED = Color3.fromRGB(236, 82, 82)
local TAB_OFF = Color3.fromRGB(238, 230, 212)
local BUTTON_OFF = Color3.fromRGB(230, 230, 234)

-- Ab dieser Entfernung zum Stand schließt sich das Menü
local CLOSE_DISTANCE = 18

local gui: ScreenGui
local grid: ScrollingFrame
local tabs: { [string]: TextButton } = {}
local currentTab = RobuxProducts.Categories[1].Id
local anchor: BasePart? = nil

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

local function productCard(product: RobuxProducts.RobuxProduct, color: Color3, order: number)
	local card = Create("Frame", {
		Name = product.Id,
		BackgroundColor3 = WHITE,
		LayoutOrder = order,
		Parent = grid,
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

local function render()
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	grid.CanvasPosition = Vector2.zero
	for _, category in RobuxProducts.Categories do
		local active = category.Id == currentTab
		local tab = tabs[category.Id]
		tab.BackgroundColor3 = if active then category.Color else TAB_OFF
		tab.TextColor3 = if active then WHITE else SOFT
		if active then
			for order, product in RobuxProducts.List do
				if product.Category == category.Id then
					productCard(product, category.Color, order)
				end
			end
		end
	end
end

local function close()
	gui.Enabled = false
	anchor = nil
end

local function open(part: BasePart)
	anchor = part
	render()
	gui.Enabled = true
end

local function build()
	gui = Create("ScreenGui", {
		Name = "RobuxShop",
		ResetOnSpawn = false,
		Enabled = false,
		DisplayOrder = 36,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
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
		Create("UISizeConstraint", { MaxSize = Vector2.new(980, 480) }),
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
	closeButton.Activated:Connect(close)

	-- Vier große Reiter
	local tabRow = Create("Frame", {
		Position = UDim2.fromOffset(14, 90),
		Size = UDim2.new(1, -28, 0, 54),
		BackgroundTransparency = 1,
		Parent = panel,
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		}),
	})
	local count = #RobuxProducts.Categories
	for i, category in RobuxProducts.Categories do
		local id = category.Id
		local tab: TextButton = Create("TextButton", {
			Name = id,
			LayoutOrder = i,
			Size = UDim2.new(1 / count, -10 * (count - 1) / count, 1, 0),
			BackgroundColor3 = TAB_OFF,
			AutoButtonColor = true,
			FontFace = FONT,
			TextScaled = true,
			Text = category.Title,
			Parent = tabRow,
		}, {
			corner(18),
			Create("UITextSizeConstraint", { MinTextSize = 8, MaxTextSize = 26 }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		})
		tab.Activated:Connect(function()
			currentTab = id
			render()
		end)
		tabs[id] = tab
	end

	-- Karten, scrollbar (es kommen später weitere Angebote dazu)
	grid = Create("ScrollingFrame", {
		Name = "Cards",
		Position = UDim2.fromOffset(14, 156),
		Size = UDim2.new(1, -28, 1, -170),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = HEADER,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = panel,
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.fromOffset(212, 276),
			CellPadding = UDim2.fromOffset(16, 16),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Create("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
	})
end

function RobuxShopController.Init()
	build()
end

function RobuxShopController.Start()
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if prompt:GetAttribute("RobuxShop") ~= true then
			return
		end
		local part = prompt.Parent
		if part and part:IsA("BasePart") then
			open(part)
		end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.Escape and gui.Enabled then
			close()
		end
	end)
	RunService.Heartbeat:Connect(function()
		if not gui.Enabled then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not (anchor and anchor.Parent) or not (root and root:IsA("BasePart")) or (root.Position - (anchor :: BasePart).Position).Magnitude > CLOSE_DISTANCE then
			close()
		end
	end)
end

return RobuxShopController
