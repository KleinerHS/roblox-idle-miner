--!strict
-- Große Orientierungs-Schriften, nur lokal (Felix 2026-12-06):
--   * „YOUR PLOT ▼“ über dem eigenen Plot (D-151), damit man ihn immer wiederfindet
--   * „SELL ▼“ über der Map-Mitte (D-152), vom Plot aus sichtbar; verschwindet, sobald man der
--     Mitte näher als SELL_HIDE_DISTANCE kommt
--   * dreht die Büste des besten Spielers über der Mitte langsam (D-153, TopPlayerService)
-- Eigene Anker im Workspace (nicht im Plot-Modell, StreamingEnabled), durch Wände sichtbar
-- (AlwaysOnTop), in der Mine ausgeblendet.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutConfig = require(Shared.Config.LayoutConfig)

local Strings = require(script.Parent.Parent.UI.Strings)
local PlotController = require(script.Parent.PlotController)
local ElevatorController = require(script.Parent.ElevatorController)

local SURFACE = "surface"
-- Höhe über dem Hallenboden (Wände sind HallWallHeight hoch)
local HEIGHT_ABOVE_WALLS = 34
-- SELL schwebt so hoch über der Mitte und verschwindet innerhalb dieses Abstands (Studs, waagerecht)
local SELL_HEIGHT = 110
local SELL_HIDE_DISTANCE = 320
-- Büste: Umdrehungen pro Sekunde und Schweben (Studs)
local BUST_SPIN = 0.08
local BUST_BOB = 1.5
local GOLD = Color3.fromRGB(255, 205, 60)
local GREEN = Color3.fromRGB(90, 230, 110)
local STROKE = Color3.fromRGB(30, 34, 42)

local player = Players.LocalPlayer

local PlotMarkerController = {}

local plotAnchor: Part? = nil
local sellAnchor: Part? = nil

local function plotCFrame(id: number): CFrame?
	local angleDeg = LayoutConfig.PlotAngles[id]
	if not angleDeg then
		return nil
	end
	local angle = math.rad(angleDeg)
	local center = LayoutConfig.MapCenter
	local position = center + Vector3.new(math.cos(angle), 0, -math.sin(angle)) * LayoutConfig.PlotRingRadius
	position = Vector3.new(position.X, LayoutConfig.GroundY, position.Z)
	return CFrame.lookAt(position, Vector3.new(center.X, LayoutConfig.GroundY, center.Z))
end

local function label(parent: Instance, name: string, text: string, y: number, h: number, color: Color3)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Position = UDim2.fromScale(0, y)
	l.Size = UDim2.fromScale(1, h)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = color
	l.TextStrokeColor3 = STROKE
	l.TextStrokeTransparency = 0.2
	l.Text = text
	l.Parent = parent
end

local function makeSign(name: string, text: string, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)

	local g = Instance.new("BillboardGui")
	g.Name = "Display"
	-- Studs-Anteil wächst beim Näherkommen, Pixel-Anteil hält es aus der Ferne lesbar
	g.Size = UDim2.new(44, 220, 12, 60)
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.MaxDistance = 100000
	g.ResetOnSpawn = false
	g.Adornee = p
	g.Parent = p
	label(g, "Title", text, 0, 0.72, color)
	label(g, "Arrow", "▼", 0.68, 0.32, color)
	return p
end

local function show(p: Part?, cf: CFrame?)
	if not p then
		return
	end
	if not cf then
		p.Parent = nil
		return
	end
	p.CFrame = cf
	if p.Parent ~= workspace then
		p.Parent = workspace
	end
end

local function update()
	local surface = ElevatorController.GetLocation() == SURFACE
	local id = PlotController.GetPlotId()
	-- eigener Plot
	local cf: CFrame? = nil
	if surface and id then
		cf = plotCFrame(id)
	end
	if cf then
		local y = LayoutConfig.HallFloorTop + LayoutConfig.HallWallHeight + HEIGHT_ABOVE_WALLS
		cf = cf * CFrame.new(LayoutConfig.HallOffset.X, y, LayoutConfig.HallOffset.Y)
	end
	show(plotAnchor, cf)
	-- SELL über der Mitte, nah dran aus
	local center = LayoutConfig.MapCenter
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local far = false
	if root and root:IsA("BasePart") then
		far = (Vector3.new(root.Position.X - center.X, 0, root.Position.Z - center.Z)).Magnitude > SELL_HIDE_DISTANCE
	end
	show(sellAnchor, if surface and id and far then CFrame.new(center.X, LayoutConfig.GroundY + SELL_HEIGHT, center.Z) else nil)
end

function PlotMarkerController.Init()
	plotAnchor = makeSign("YourPlotMarker", Strings.PlotMarker.Title, GOLD)
	sellAnchor = makeSign("SellMarker", Strings.PlotMarker.Sell, GREEN)
end

-- Büste des besten Spielers: Ausgangslage merken, lokal drehen und schweben lassen
local bustBase: { [Model]: CFrame } = {}
local function spinBust()
	local display = workspace:FindFirstChild("TopPlayerDisplay")
	local bust = display and display:FindFirstChild("Bust")
	if not bust or not bust:IsA("Model") then
		return
	end
	local base = bustBase[bust]
	if not base then
		base = bust:GetPivot()
		bustBase = { [bust] = base }
	end
	local t = os.clock()
	bust:PivotTo(base * CFrame.new(0, math.sin(t * 1.2) * BUST_BOB, 0) * CFrame.Angles(0, t * BUST_SPIN * math.pi * 2, 0))
end

function PlotMarkerController.Start()
	RunService.RenderStepped:Connect(spinBust)
	PlotController.Assigned:Connect(update)
	update()
	task.spawn(function()
		while true do
			task.wait(0.25)
			update()
		end
	end)
end

return PlotMarkerController
