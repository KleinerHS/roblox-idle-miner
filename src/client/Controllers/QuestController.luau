--!strict
-- Aufgabenbalken (D-147): oben in der Mitte steht immer die aktuelle Aufgabe mit Fortschritt
-- und Belohnung; eine leuchtende Punktspur am Boden und eine Markierung zeigen zum Ziel.
-- Welche Aufgabe aktiv ist, entscheidet nur der Server (QuestService, Attribute am Spieler).
-- Das Ziel „claim“ übernimmt der ClaimGuideController.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UITheme = require(Shared.Config.UITheme)
local LayoutConfig = require(Shared.Config.LayoutConfig)
local NumberFormat = require(Shared.Util.NumberFormat)

local Create = require(script.Parent.Parent.UI.Create)
local Strings = require(script.Parent.Parent.UI.Strings)
local PlotController = require(script.Parent.PlotController)
local ElevatorController = require(script.Parent.ElevatorController)

local TEXT = Strings.Quest

local QuestController = {}

local player = Players.LocalPlayer

local GOLD = Color3.fromRGB(255, 206, 84)
local GREEN = Color3.fromRGB(88, 214, 120)
local DOT_COLOR = Color3.fromRGB(255, 214, 90)
local DOT_SPACING = 4
local MAX_DOTS = 220
local DOT_SIZE = 0.55
-- näher als das: keine Spur mehr, nur noch die Markierung
local NEAR = 9
-- Abstand der Ladenfront (wie beim Teleporter)
local SHOP_FRONT = 9
local SURFACE = "surface"
local SURFACE_TARGETS = { sell = true, laptop = true, elevator = true, ["shop:pickaxe"] = true, ["shop:backpack"] = true, ["shop:machine"] = true }

local frame: Frame
local stepLabel: TextLabel
local textLabel: TextLabel
local rewardLabel: TextLabel
local progressBack: Frame
local progressFill: Frame
local progressLabel: TextLabel
local stroke: UIStroke

local folder: Folder? = nil
local marker: BasePart? = nil
local dots: { BasePart } = {}
local dotDistance: { number } = {}
local lastPath = 0
local lastCode = ""

-- Anzeige ---------------------------------------------------------------------------------------

local function attr(name: string): any
	return player:GetAttribute(name)
end

local function fill(template: string): string
	local values: { [string]: string } = {
		Name = tostring(attr("QuestName") or ""),
		Price = NumberFormat.withSeparators(attr("QuestPrice") or 0),
		Level = tostring(attr("QuestLevel") or 0),
		Goal = NumberFormat.withSeparators(attr("QuestGoal") or 0),
	}
	return (template:gsub("{(%w+)}", function(key: string)
		return values[key] or ""
	end))
end

local function build()
	local gui = Create("ScreenGui", {
		Name = "QuestBar",
		ResetOnSpawn = false,
		DisplayOrder = 12,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	frame = Create("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(500, 66),
		BackgroundColor3 = UITheme.Colors.Background,
		BackgroundTransparency = 0.12,
		Parent = gui,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 14) }),
	})
	-- Größe regelt der UIPolishController (UIScale am Fenster); neue Aufgabe = Rand blitzt auf
	stroke = Create("UIStroke", { Color = GOLD, Thickness = 2, Transparency = 0.25, Parent = frame })
	stepLabel = Create("TextLabel", {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.fromOffset(120, 16),
		BackgroundTransparency = 1,
		Font = UITheme.FontBold,
		TextSize = 13,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		Parent = frame,
	})
	rewardLabel = Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 6),
		Size = UDim2.fromOffset(120, 16),
		BackgroundTransparency = 1,
		Font = UITheme.FontBold,
		TextSize = 13,
		TextColor3 = GREEN,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "",
		Parent = frame,
	})
	textLabel = Create("TextLabel", {
		Position = UDim2.fromOffset(14, 22),
		Size = UDim2.new(1, -28, 0, 24),
		BackgroundTransparency = 1,
		Font = UITheme.FontBold,
		TextScaled = true,
		TextColor3 = UITheme.Colors.TextPrimary,
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "",
		Parent = frame,
	}, { Create("UITextSizeConstraint", { MaxTextSize = 20, MinTextSize = 10 }) })
	progressBack = Create("Frame", {
		Position = UDim2.new(0, 14, 1, -15),
		Size = UDim2.new(1, -28, 0, 8),
		BackgroundColor3 = UITheme.Colors.SurfaceRaised,
		Parent = frame,
	}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	progressFill = Create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = GOLD,
		Parent = progressBack,
	}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	progressLabel = Create("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -1),
		Size = UDim2.fromOffset(200, 12),
		BackgroundTransparency = 1,
		Font = UITheme.Font,
		TextSize = 11,
		TextColor3 = UITheme.Colors.TextSecondary,
		Text = "",
		Visible = false,
		Parent = progressBack,
	})
end

local function refresh()
	local code = attr("QuestCode")
	if typeof(code) ~= "string" or code == "" then
		(frame.Parent :: ScreenGui).Enabled = false
		return
	end
	(frame.Parent :: ScreenGui).Enabled = true
	local index = attr("QuestIndex") or 0
	local template = (TEXT :: any)[code]
	textLabel.Text = if typeof(template) == "string" then fill(template) else ""
	local reward = attr("QuestReward") or 0
	rewardLabel.Text = if reward > 0 then string.format(TEXT.Reward, NumberFormat.withSeparators(reward)) else ""
	-- nach den festen Aufgaben: „NEXT GOAL“ statt Nummer
	local fixed = code ~= "Done" and code ~= "UnlockMine" and code ~= "Farm" and code ~= "Level"
	stepLabel.Text = if reward > 0 or fixed then string.format(TEXT.Task, index) else TEXT.NextGoal

	local progress = attr("QuestProgress") or 0
	local goal = attr("QuestGoal") or 0
	if goal > 0 then
		progressBack.Visible = true
		progressFill.Size = UDim2.fromScale(math.clamp(progress / goal, 0, 1), 1)
		progressLabel.Visible = true
		if code == "Farm" then
			progressLabel.Text = string.format(TEXT.ProgressMoney, NumberFormat.withSeparators(math.min(progress, goal)), NumberFormat.withSeparators(goal))
		elseif code == "Level" then
			progressLabel.Text = string.format(TEXT.ProgressLevel, progress, goal)
		else
			progressLabel.Text = string.format(TEXT.ProgressCount, NumberFormat.withSeparators(math.min(progress, goal)), NumberFormat.withSeparators(goal))
		end
	else
		progressBack.Visible = false
		progressLabel.Visible = false
	end
	frame.Size = UDim2.fromOffset(500, if goal > 0 then 66 else 54)

	-- neue Aufgabe: Rand blitzt kurz auf
	local key = `{index}:{code}`
	if key ~= lastCode then
		if lastCode ~= "" then
			stroke.Thickness = 6
			stroke.Transparency = 0
			TweenService:Create(stroke, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Thickness = 2, Transparency = 0.25 }):Play()
		end
		lastCode = key
	end
end

-- Ziel in der Welt --------------------------------------------------------------------------------

local function plotCFrame(): CFrame?
	local plotId = PlotController.GetPlotId()
	local angleDeg = plotId and LayoutConfig.PlotAngles[plotId]
	if not angleDeg then
		return nil
	end
	local angle = math.rad(angleDeg)
	local center = LayoutConfig.MapCenter
	local position = center + Vector3.new(math.cos(angle), 0, -math.sin(angle)) * LayoutConfig.PlotRingRadius
	position = Vector3.new(position.X, LayoutConfig.GroundY, position.Z)
	return CFrame.lookAt(position, Vector3.new(center.X, LayoutConfig.GroundY, center.Z))
end

local function plotPoint(local2: Vector2): Vector3?
	local cf = plotCFrame()
	return if cf then (cf * CFrame.new(local2.X, LayoutConfig.HallFloorTop, local2.Y)).Position else nil
end

local function shopFront(key: string): Vector3?
	local shop = (LayoutConfig :: any)[key]
	if not shop then
		return nil
	end
	local c = LayoutConfig.MapCenter
	local pos = Vector3.new(c.X + shop.Offset.X, LayoutConfig.GroundY + 1, c.Z + shop.Offset.Y)
	local a = math.rad(shop.SectorAngle)
	local frameCF = CFrame.lookAt(pos, pos - Vector3.new(math.cos(a), 0, -math.sin(a)))
	return (frameCF * CFrame.new(0, 0, -shop.Size.Z / 2 - SHOP_FRONT)).Position
end

local function partIn(container: Instance?, name: string): BasePart?
	local found = container and container:FindFirstChild(name, true)
	return if found and found:IsA("BasePart") then found else nil
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function resolveTarget(target: string, from: Vector3): Vector3?
	if target == "" or target == "claim" or not PlotController.GetPlotId() then
		return nil
	end
	local plotId = PlotController.GetPlotId()
	local location = ElevatorController.GetLocation()
	local inMine = location ~= SURFACE
	local isSurface = SURFACE_TARGETS[target] == true or string.sub(target, 1, 6) == "build:"
	if inMine and target == "elevator" then
		return nil
	end
	if inMine and isSurface then
		-- erst zurück nach oben: Aufzug im eigenen Minenraum
		local shafts = workspace:FindFirstChild("MineShafts")
		local room = shafts and shafts:FindFirstChild(`MineShaft_{plotId}`)
		local part = partIn(room, "ElevatorPromptPart")
		return if part then part.Position else nil
	end
	if target == "mine" then
		if not inMine then
			target = "elevator"
		else
			local best, bestD = nil, math.huge
			for _, zone in CollectionService:GetTagged("MiningSlot") do
				if zone:IsA("BasePart") and zone:GetAttribute("PlotId") == plotId then
					local d = (zone.Position - from).Magnitude
					if d < bestD then
						best, bestD = zone.Position, d
					end
				end
			end
			return best
		end
	end
	local plot = PlotController.GetPlotModel()
	if target == "elevator" then
		local part = partIn(plot, "ElevatorPromptPart")
		return if part then part.Position else plotPoint(LayoutConfig.HallZones.Elevator.Center)
	elseif target == "laptop" then
		for _, laptop in CollectionService:GetTagged("Laptop") do
			if plot and laptop:IsDescendantOf(plot) then
				local pivot = if laptop:IsA("Model") then laptop:GetPivot().Position elseif laptop:IsA("BasePart") then laptop.Position else nil
				if pivot then
					return pivot
				end
			end
		end
		return plotPoint(LayoutConfig.HallZones.Office.Center)
	elseif target == "sell" then
		local c = LayoutConfig.MapCenter
		return Vector3.new(c.X, LayoutConfig.GroundY + 1, c.Z)
	elseif target == "shop:pickaxe" or target == "shop:backpack" then
		return shopFront("EquipmentShop")
	elseif target == "shop:machine" then
		return shopFront("MachineShop")
	elseif string.sub(target, 1, 6) == "build:" then
		local spot = LayoutConfig.BuildButtons[string.sub(target, 7)]
		return if spot then plotPoint(spot) else nil
	end
	return nil
end

local function getFolder(): Folder
	local f = folder
	if not f or not f.Parent then
		f = Instance.new("Folder")
		f.Name = "QuestGuide"
		f.Parent = workspace
		folder = f
	end
	return f :: Folder
end

-- schwebender Pfeil über dem Ziel (lokales Teil, daher auch auf große Entfernung sichtbar)
local function getMarker(): BasePart
	local m = marker
	if not m or not m.Parent then
		local p = Instance.new("Part")
		p.Name = "QuestMarker"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Transparency = 1
		p.Size = Vector3.one
		p.Parent = getFolder()
		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.fromOffset(60, 70)
		billboard.AlwaysOnTop = true
		billboard.LightInfluence = 0
		billboard.Parent = p
		local arrow = Instance.new("TextLabel")
		arrow.Name = "Arrow"
		arrow.BackgroundTransparency = 1
		arrow.Size = UDim2.fromScale(1, 1)
		arrow.Font = Enum.Font.GothamBlack
		arrow.Text = "▼"
		arrow.TextScaled = true
		arrow.TextColor3 = DOT_COLOR
		arrow.Parent = billboard
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = Color3.fromRGB(60, 40, 0)
		stroke.Parent = arrow
		m = p
		marker = p
	end
	return m :: BasePart
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function groundY(x: number, z: number, refY: number): number
	local exclude: { Instance } = { getFolder() }
	if player.Character then
		table.insert(exclude, player.Character)
	end
	local vehicles = workspace:FindFirstChild("Vehicles")
	if vehicles then
		table.insert(exclude, vehicles)
	end
	rayParams.FilterDescendantsInstances = exclude
	-- knapp über Kopfhöhe starten, damit in der Mine nicht die Decke getroffen wird
	local hit = workspace:Raycast(Vector3.new(x, refY + 8, z), Vector3.new(0, -60, 0), rayParams)
	return if hit then hit.Position.Y else refY - 3
end

local function hideDots(from: number)
	for i = from, #dots do
		dots[i].Transparency = 1
	end
	for i = from, #dotDistance do
		dotDistance[i] = nil
	end
end

local function layPath(a: Vector3, b: Vector3)
	local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local length = flat.Magnitude
	local dir = if length > 0 then flat / length else Vector3.zero
	local count = math.min(MAX_DOTS, math.floor((length - NEAR / 2) / DOT_SPACING))
	for i = 1, math.max(count, 0) do
		local dot = dots[i]
		if not dot then
			dot = Instance.new("Part")
			dot.Name = "Dot"
			dot.Shape = Enum.PartType.Ball
			dot.Anchored = true
			dot.CanCollide = false
			dot.CanQuery = false
			dot.CanTouch = false
			dot.CastShadow = false
			dot.Material = Enum.Material.Neon
			dot.Color = DOT_COLOR
			dot.Size = Vector3.one * DOT_SIZE
			dot.Parent = getFolder()
			dots[i] = dot
		end
		local d = i * DOT_SPACING
		local x, z = a.X + dir.X * d, a.Z + dir.Z * d
		dot.Position = Vector3.new(x, groundY(x, z, a.Y) + 0.6, z)
		dotDistance[i] = d
	end
	hideDots(math.max(count, 0) + 1)
end

local currentTarget: Vector3? = nil

-- Felix 2026-12-06: Wer im eigenen Fahrzeug mit freier Ladefläche sitzt, wird zum Ladefeld unter
-- dem Rüssel geführt; von außen erst zur Einfahrt der Verladestraße (Seitenöffnung der Halle).
local function loadTarget(from: Vector3): Vector3?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	if not seat or ElevatorController.GetLocation() ~= SURFACE then
		return nil
	end
	local vehicle: Instance? = seat
	while vehicle and not vehicle:GetAttribute("VehicleId") do
		vehicle = vehicle.Parent
	end
	if not vehicle or vehicle:GetAttribute("OwnerUserId") ~= player.UserId then
		return nil
	end
	local capacity = vehicle:GetAttribute("Capacity")
	local cargo = vehicle:GetAttribute("Cargo") or 0
	if typeof(capacity) ~= "number" or typeof(cargo) ~= "number" or cargo >= capacity then
		return nil
	end
	local plot = PlotController.GetPlotModel()
	local cf = plotCFrame()
	if not partIn(plot, "LoadBoxPlate") or not cf then
		return nil
	end
	local garage = LayoutConfig.Garage
	local hallLeft = LayoutConfig.HallOffset.X + LayoutConfig.HallSize.X / 2
	local localFrom = cf:PointToObjectSpace(from)
	if localFrom.X > hallLeft - 2 then
		return plotPoint(Vector2.new(hallLeft + 14, garage.Lane.Z))
	end
	return plotPoint(garage.Chute)
end

local function updateGuide()
	local from = rootPosition()
	local target = attr("QuestTarget")
	local goal = if from then loadTarget(from) else nil
	if from and not goal and typeof(target) == "string" then
		goal = resolveTarget(target, from)
	end
	currentTarget = goal
	if not from or not goal then
		hideDots(1)
		if marker then
			marker.Parent = nil
		end
		return
	end
	local m = getMarker()
	m.Parent = getFolder()
	m.Position = goal + Vector3.new(0, 7, 0)
	if (Vector3.new(goal.X, 0, goal.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude <= NEAR then
		hideDots(1)
	else
		layPath(from, goal)
	end
end

-- Welle wie beim Claim-Wegweiser, Pfeil wippt
local function animate()
	local t = os.clock()
	for i, d in dotDistance do
		local dot = dots[i]
		if dot then
			local wave = 0.5 + 0.5 * math.sin(t * 5 - d * 0.12)
			dot.Size = Vector3.one * (DOT_SIZE * (0.6 + 0.6 * wave))
			dot.Transparency = 0.5 - 0.4 * wave
		end
	end
	local m = marker
	if m and m.Parent and currentTarget then
		m.Position = currentTarget + Vector3.new(0, 7 + math.sin(t * 3) * 0.8, 0)
	end
end

function QuestController.Init()
	build()
end

function QuestController.Start()
	player.AttributeChanged:Connect(function(name)
		if string.sub(name, 1, 5) == "Quest" then
			refresh()
			if name == "QuestTarget" then
				lastPath = 0
			end
		end
	end)
	refresh()
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - lastPath > 0.4 then
			lastPath = now
			updateGuide()
		end
		animate()
	end)
end

return QuestController
