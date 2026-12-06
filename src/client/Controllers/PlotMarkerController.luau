--!strict
-- Großes „YOUR PLOT“ über dem eigenen Plot (Felix 2026-12-06, D-151), damit man ihn immer
-- wiederfindet. Nur lokal beim Besitzer, nicht im Plot-Modell (StreamingEnabled): eigener Anker im
-- Workspace, Position aus der Plot-Formel. Sichtbar durch Wände (AlwaysOnTop), in der Mine aus.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutConfig = require(Shared.Config.LayoutConfig)

local Strings = require(script.Parent.Parent.UI.Strings)
local PlotController = require(script.Parent.PlotController)
local ElevatorController = require(script.Parent.ElevatorController)

local SURFACE = "surface"
-- Höhe über dem Hallenboden (Wände sind HallWallHeight hoch)
local HEIGHT_ABOVE_WALLS = 34
local GOLD = Color3.fromRGB(255, 205, 60)
local STROKE = Color3.fromRGB(30, 34, 42)

local PlotMarkerController = {}

local anchor: Part? = nil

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

local function build()
	local p = Instance.new("Part")
	p.Name = "YourPlotMarker"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor = p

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

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.fromScale(1, 0.72)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = GOLD
	title.TextStrokeColor3 = STROKE
	title.TextStrokeTransparency = 0.2
	title.Text = Strings.PlotMarker.Title
	title.Parent = g

	local arrow = Instance.new("TextLabel")
	arrow.Name = "Arrow"
	arrow.Position = UDim2.fromScale(0, 0.68)
	arrow.Size = UDim2.fromScale(1, 0.32)
	arrow.BackgroundTransparency = 1
	arrow.Font = Enum.Font.FredokaOne
	arrow.TextScaled = true
	arrow.TextColor3 = GOLD
	arrow.TextStrokeColor3 = STROKE
	arrow.TextStrokeTransparency = 0.2
	arrow.Text = "▼"
	arrow.Parent = g
end

local function update()
	local p = anchor
	if not p then
		return
	end
	local id = PlotController.GetPlotId()
	local cf = id and plotCFrame(id)
	if not cf or ElevatorController.GetLocation() ~= SURFACE then
		p.Parent = nil
		return
	end
	local y = LayoutConfig.HallFloorTop + LayoutConfig.HallWallHeight + HEIGHT_ABOVE_WALLS
	p.CFrame = cf * CFrame.new(LayoutConfig.HallOffset.X, y, LayoutConfig.HallOffset.Y)
	if p.Parent ~= workspace then
		p.Parent = workspace
	end
end

function PlotMarkerController.Init()
	build()
end

function PlotMarkerController.Start()
	PlotController.Assigned:Connect(update)
	update()
	task.spawn(function()
		while true do
			task.wait(0.5)
			update()
		end
	end)
end

return PlotMarkerController
