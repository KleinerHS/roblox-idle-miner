--!strict
-- Teleporter (Gamepass, D-139): Klick mit dem Werkzeug öffnet ein kleines Menü mit allen Läden und
-- der eigenen Base. Weglegen des Werkzeugs, X oder Esc schließt es. Teleportieren macht der Server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TeleportTargets = require(Shared.Definitions.TeleportTargets)

local Net = require(script.Parent.Parent.Net)
local Create = require(script.Parent.Parent.UI.Create)
local Strings = require(script.Parent.Parent.UI.Strings)
local NotificationController = require(script.Parent.NotificationController)

local TEXT = Strings.Teleporter

local TeleporterController = {}

local player = Players.LocalPlayer
local TOOL_NAME = "Teleporter"

local FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.new(0, 0, 0)
local INK = Color3.fromRGB(38, 30, 62)
local TOP = Color3.fromRGB(128, 78, 228)
local BOTTOM = Color3.fromRGB(44, 150, 200)
local RED = Color3.fromRGB(255, 84, 92)

local gui: ScreenGui
local busy = false

local function corner(radius: number): Instance
	return Create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function outline(thickness: number): Instance
	return Create("UIStroke", { Color = INK, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function label(maxSize: number, stroke: number, props: { [string]: any }): TextLabel
	props.BackgroundTransparency = 1
	props.FontFace = FONT
	props.TextColor3 = WHITE
	props.TextScaled = true
	return Create("TextLabel", props, {
		Create("UITextSizeConstraint", { MinTextSize = 6, MaxTextSize = maxSize }),
		Create("UIStroke", { Color = INK, Thickness = stroke }),
	})
end

local function gradient(top: Color3, bottom: Color3): Instance
	return Create("UIGradient", { Color = ColorSequence.new(top, bottom), Rotation = 90 })
end

local function close()
	gui.Enabled = false
end

local function go(targetId: string)
	if busy then
		return
	end
	busy = true
	local result = Net.invoke("TeleporterGo", targetId)
	busy = false
	if result.success then
		close()
	else
		NotificationController.Show("Warning", result.code)
	end
end

local function build()
	gui = Create("ScreenGui", {
		Name = "Teleporter",
		ResetOnSpawn = false,
		Enabled = false,
		DisplayOrder = 35,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local panel = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(500, 366),
		BackgroundColor3 = WHITE,
		Active = true,
		Parent = gui,
	}, { corner(28), outline(6), gradient(TOP, BOTTOM) })
	label(38, 4, {
		Position = UDim2.fromOffset(24, 10),
		Size = UDim2.new(1, -110, 0, 50),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = TEXT.Title,
		Parent = panel,
	})
	local x: TextButton = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 10, 0, -10),
		Size = UDim2.fromOffset(56, 56),
		BackgroundColor3 = RED,
		AutoButtonColor = true,
		Text = "",
		Parent = panel,
	}, { corner(18), outline(4) })
	label(36, 3, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), Text = "X", Parent = x })
	x.Activated:Connect(close)

	local grid = Create("Frame", {
		Position = UDim2.fromOffset(20, 70),
		Size = UDim2.new(1, -40, 1, -90),
		BackgroundTransparency = 1,
		Parent = panel,
	}, {
		Create("UIGridLayout", {
			CellSize = UDim2.new(0.5, -7, 1 / 3, -10),
			CellPadding = UDim2.fromOffset(14, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, target in TeleportTargets.List do
		local id = target.Id
		local b: TextButton = Create("TextButton", {
			Name = id,
			LayoutOrder = i,
			BackgroundColor3 = WHITE,
			AutoButtonColor = true,
			Text = "",
			Parent = grid,
		}, { corner(20), outline(4), gradient(target.Color:Lerp(WHITE, 0.35), target.Color:Lerp(BLACK, 0.1)) })
		label(27, 2.5, {
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.new(1, -24, 1, -16),
			TextWrapped = true,
			Text = target.Title,
			Parent = b,
		})
		b.Activated:Connect(function()
			go(id)
		end)
	end
end

local function watchTool(tool: Instance)
	if tool:IsA("Tool") and tool.Name == TOOL_NAME and not tool:GetAttribute("TeleporterHooked") then
		tool:SetAttribute("TeleporterHooked", true)
		tool.Activated:Connect(function()
			gui.Enabled = not gui.Enabled
		end)
		tool.Unequipped:Connect(close)
	end
end

local function onCharacter(character: Model)
	close()
	for _, child in character:GetChildren() do
		watchTool(child)
	end
	character.ChildAdded:Connect(watchTool)
end

function TeleporterController.Init()
	build()
end

function TeleporterController.Start()
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.Escape and gui.Enabled then
			close()
		end
	end)
end

return TeleporterController
