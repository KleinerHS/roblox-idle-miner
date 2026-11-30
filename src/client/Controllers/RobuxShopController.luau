--!strict
-- Menü des Robux-Stands (D-129): öffnet über den Prompt am Stand (Attribut "RobuxShop"), schließt
-- mit X, Esc oder beim Weggehen. Das Aussehen liegt in UI/RobuxShopView, der Inhalt in
-- Definitions/RobuxProducts. Noch ohne Käufe: Preise und Funktionen folgen.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local RobuxShopView = require(script.Parent.Parent.UI.RobuxShopView)

local RobuxShopController = {}

local player = Players.LocalPlayer

-- Ab dieser Entfernung zum Stand schließt sich das Menü
local CLOSE_DISTANCE = 18

local gui: ScreenGui
local page: ScrollingFrame
local filled = false
local anchor: BasePart? = nil

local function close()
	gui.Enabled = false
	anchor = nil
end

local function open(part: BasePart)
	anchor = part
	-- Karten (3D-Symbole) erst beim ersten Öffnen bauen
	if not filled then
		filled = true
		RobuxShopView.fill(page)
	end
	page.CanvasPosition = Vector2.zero
	gui.Enabled = true
end

function RobuxShopController.Init()
	gui, page = RobuxShopView.create(close)
	gui.Parent = player:WaitForChild("PlayerGui")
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
