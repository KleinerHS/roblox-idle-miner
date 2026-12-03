--!strict
-- Menü des Robux-Stands (D-129): öffnet über den Prompt am Stand (Attribut "RobuxShop"), schließt
-- mit X, Esc oder beim Weggehen. Das Aussehen liegt in UI/RobuxShopView, der Inhalt in
-- Definitions/RobuxProducts. Kauf und Wirkung macht der Server (RobuxService, D-137); der Zustand
-- kommt als Attribute am Spieler und dient hier nur der Anzeige.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Net = require(script.Parent.Parent.Net)
local NotificationController = require(script.Parent.NotificationController)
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

-- Pässe mit ON/OFF-Schalter
local TOGGLES = { "robux_auto_sell", "robux_auto_clicker" }
local busy = false

local function refresh()
	if not filled then
		return
	end
	local state: { [string]: string } = {}
	for name, value in player:GetAttributes() do
		local id = string.match(name, "^Owns_(.+)$")
		if id and value == true then
			state[id] = "owned"
		end
	end
	for _, id in TOGGLES do
		if state[id] then
			state[id] = if player:GetAttribute(`On_{id}`) == false then "off" else "on"
		end
	end
	RobuxShopView.refresh(page, state)
	local spent = player:GetAttribute("RobuxSpent")
	RobuxShopView.setSpent(gui, if typeof(spent) == "number" then spent else 0)
end

local function onClick(productId: string)
	if busy then
		return
	end
	busy = true
	local result
	if table.find(TOGGLES, productId) and player:GetAttribute(`Owns_{productId}`) == true then
		result = Net.invoke("RobuxToggle", productId, player:GetAttribute(`On_{productId}`) == false)
	else
		result = Net.invoke("RobuxBuy", productId)
	end
	busy = false
	if not result.success then
		NotificationController.Show("Warning", result.code)
	end
end

local function open(part: BasePart)
	anchor = part
	-- Karten (3D-Symbole) erst beim ersten Öffnen bauen
	if not filled then
		filled = true
		RobuxShopView.fill(page, onClick)
	end
	refresh()
	page.CanvasPosition = Vector2.zero
	gui.Enabled = true
end

function RobuxShopController.Init()
	gui, page = RobuxShopView.create(close)
	gui.Parent = player:WaitForChild("PlayerGui")
end

function RobuxShopController.Start()
	player.AttributeChanged:Connect(refresh)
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
