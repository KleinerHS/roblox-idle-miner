--!strict
-- Manuelles Mining auf Client-Seite (docs/03 §4, docs/09 §16): Klick mit ausgerüsteter
-- Spitzhacke → Schlag-Animation → Hit-Anfrage an den Server → nur bei bestätigtem Ergebnis
-- Feedback (Brocken, "+1 Coal"). Der Client berechnet keine Erzmenge.

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)
local Mines = require(Shared.Definitions.Mines)
local Ores = require(Shared.Definitions.Ores)
local Materials = require(Shared.Definitions.Materials)
local Pickaxes = require(Shared.Definitions.Pickaxes)
local PrestigeLogic = require(Shared.Util.PrestigeLogic)

local Net = require(script.Parent.Parent.Net)
local Strings = require(script.Parent.Parent.UI.Strings)
local StateController = require(script.Parent.StateController)
local PlotController = require(script.Parent.PlotController)
local ElevatorController = require(script.Parent.ElevatorController)
local NotificationController = require(script.Parent.NotificationController)
local HudController = require(script.Parent.HudController)
local SoundController = require(script.Parent.SoundController)
local AmbienceConfig = require(Shared.Config.AmbienceConfig)

local MiningController = {}

-- Spitzhacken erkennt man am Attribut "PickaxeId" (mehrere möglich, D-145)
local function isPickaxe(tool: Instance?): boolean
	return tool ~= nil and tool:IsA("Tool") and typeof(tool:GetAttribute("PickaxeId")) == "string"
end
-- Zeit vom Klick bis zum "Aufprall" der Hacke (passt zur Standard-Slash-Animation)
local IMPACT_DELAY = 0.22

local player = Players.LocalPlayer
local busyUntil = 0

local function distanceToBox(point: Vector3, box: BasePart): number
	local localPoint = box.CFrame:PointToObjectSpace(point)
	local half = box.Size / 2
	local clamped = Vector3.new(
		math.clamp(localPoint.X, -half.X, half.X),
		math.clamp(localPoint.Y, -half.Y, half.Y),
		math.clamp(localPoint.Z, -half.Z, half.Z)
	)
	return (localPoint - clamped).Magnitude
end

-- Nächste eigene Abbauzone und Abstand dazu
local function nearestSlot(position: Vector3): (BasePart?, number)
	local plotId = PlotController.GetPlotId()
	local best: BasePart? = nil
	local bestDistance = math.huge
	for _, zone in CollectionService:GetTagged("MiningSlot") do
		if zone:IsA("BasePart") and zone:GetAttribute("PlotId") == plotId then
			local d = distanceToBox(position, zone)
			if d < bestDistance then
				best, bestDistance = zone, d
			end
		end
	end
	return best, bestDistance
end

-- Nächster Erzbrocken in der Wand als Trefferpunkt für Effekte
local function nearestOrePart(zone: BasePart, position: Vector3): BasePart?
	local slotFolder = zone.Parent
	local vein = slotFolder and slotFolder:FindFirstChild("OreVein")
	if not vein then
		return nil
	end
	local best: BasePart? = nil
	local bestDistance = math.huge
	for _, p in vein:GetChildren() do
		if p:IsA("BasePart") then
			local d = (p.Position - position).Magnitude
			if d < bestDistance then
				best, bestDistance = p, d
			end
		end
	end
	return best
end

local function spawnDebris(at: Vector3, color: Color3)
	for _ = 1, 6 do
		local chip = Instance.new("Part")
		chip.Size = Vector3.one * (0.25 + math.random() * 0.35)
		chip.Color = color
		chip.Material = Enum.Material.Slate
		chip.CanCollide = true
		chip.CanQuery = false
		chip.CanTouch = false
		chip.CFrame = CFrame.new(at) * CFrame.Angles(math.random() * 3, math.random() * 3, math.random() * 3)
		chip.AssemblyLinearVelocity = Vector3.new(math.random(-8, 8), math.random(6, 14), math.random(-8, 8))
		chip.Parent = workspace
		Debris:AddItem(chip, 1.2)
	end
end

-- Staubwolke am Treffpunkt (docs/19 §6)
local function spawnDust(at: Vector3)
	local cfg = AmbienceConfig.MineDust
	local anchor = Instance.new("Attachment")
	anchor.WorldPosition = at
	anchor.Parent = workspace.Terrain
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Color = ColorSequence.new(cfg.Color)
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, cfg.Size * 0.5), NumberSequenceKeypoint.new(1, cfg.Size * 1.6) })
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	dust.Lifetime = NumberRange.new(cfg.Lifetime * 0.7, cfg.Lifetime)
	dust.Speed = NumberRange.new(2, 5)
	dust.SpreadAngle = Vector2.new(70, 70)
	dust.Drag = 3
	dust.Acceleration = Vector3.new(0, -2, 0)
	dust.Rate = 0
	dust.Parent = anchor
	dust:Emit(cfg.Count)
	Debris:AddItem(anchor, cfg.Lifetime + 0.5)
end

local function floatingText(at: Vector3, text: string)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.CFrame = CFrame.new(at + Vector3.new(0, 1.5, 0))
	anchor.Parent = workspace

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 40)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 26
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextStrokeTransparency = 0.4
	label.Text = text
	label.Parent = gui

	TweenService:Create(anchor, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = anchor.CFrame + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(anchor, 1)
end

-- Rare Drop (docs/03 §8, docs/09 §17): großer Schriftzug, Glanz, Funken, Sound – nur nach
-- Bestätigung durch den Server
local RARE_GOLD = Color3.fromRGB(255, 205, 70)
local RARITY_COLOR: { [string]: Color3 } = {
	pristine = Color3.fromRGB(170, 225, 255),
	radiant = Color3.fromRGB(255, 210, 80),
	ancient = Color3.fromRGB(195, 125, 255),
}
local function rareEffect(at: Vector3, rare: any)
	local info = Materials.Get(rare.OreId)
	local color = if info then info.Color else RARE_GOLD
	local name = if info then string.upper(info.DisplayName) else ""
	local kind = rare.Kind
	local isOre = kind == "Ore" or kind == "Special"
	if kind == "Special" then
		-- Sonderfund (D-088): Farbe der Seltenheit, eigener Schriftzug
		color = RARITY_COLOR[if info then info.Rarity or "" else ""] or RARE_GOLD
		HudController.ShowRareDrop(Strings.Hud.SpecialFind, `+{rare.Amount} {name}`, color)
	else
		local title = if isOre then Strings.Hud.RareDrop else Strings.Hud.LuckyDrop
		local line = if isOre then `+{rare.Amount} {name}` else `x{rare.Multiplier} {name}`
		HudController.ShowRareDrop(title, line, if isOre then color:Lerp(Color3.new(1, 1, 1), 0.25) else RARE_GOLD)
	end
	SoundController.Play(if isOre then "RareDrop" else "LuckyDrop", at)

	-- Leuchtender Glanz und Funken an der Erzwand
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.2
	anchor.CFrame = CFrame.new(at)
	anchor.Parent = workspace
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 14
	light.Brightness = 4
	light.Parent = anchor
	TweenService:Create(light, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color, RARE_GOLD)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	sparks.Lifetime = NumberRange.new(0.6, 1.1)
	sparks.Speed = NumberRange.new(6, 12)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag = 2
	sparks.Rate = 0
	sparks.Parent = anchor
	sparks:Emit(if kind == "Special" then 70 elseif isOre then 40 else 25)
	Debris:AddItem(anchor, 1.6)
end

local function shake()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local h = humanoid :: Humanoid
	task.spawn(function()
		for _ = 1, 3 do
			h.CameraOffset = Vector3.new((math.random() - 0.5) * 0.2, (math.random() - 0.5) * 0.2, 0)
			task.wait(0.03)
		end
		h.CameraOffset = Vector3.zero
	end)
end

local function playSwing(tool: Tool)
	-- Standard-Animate-Script spielt bei "toolanim" = "Slash" die Schlag-Animation
	local anim = Instance.new("StringValue")
	anim.Name = "toolanim"
	anim.Value = "Slash"
	anim.Parent = tool
	Debris:AddItem(anim, 1)
end

-- Ein Schlag. Rückgabe: true = Gedrückthalten darf weiterschlagen, false = abbrechen
-- (nicht in der Mine, zu weit weg, Rucksack voll …), damit keine Meldung im Takt wiederholt wird.
local function onActivated(tool: Tool): boolean
	local now = os.clock()
	if now < busyUntil then
		return true
	end
	local snapshot = StateController.Get()
	local pickaxe = snapshot and Pickaxes.Get(snapshot.EquippedPickaxe)
	if not pickaxe then
		return false
	end
	busyUntil = now + 1 / (pickaxe.MiningSpeed * PrestigeLogic.SpeedMultiplier((snapshot :: any).PrestigeCount or 0))

	if not Mines.Get(ElevatorController.GetLocation()) then
		NotificationController.Show("Info", "NOT_IN_MINE")
		return false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return false
	end
	local zone, distance = nearestSlot(root.Position)
	if not zone or distance > GameConfig.Mining.ReachStuds then
		NotificationController.Show("Info", "TOO_FAR")
		return false
	end
	local slotIndex = zone:GetAttribute("SlotIndex")
	if typeof(slotIndex) ~= "number" then
		return false
	end

	-- Zur Erzwand drehen und zuschlagen
	local target = nearestOrePart(zone, root.Position)
	local lookAt = if target then target.Position else zone.Position
	root.CFrame = CFrame.lookAt(root.Position, Vector3.new(lookAt.X, root.Position.Y, lookAt.Z))
	playSwing(tool)
	task.wait(IMPACT_DELAY)

	local result = Net.invoke("MineHit", slotIndex)
	if result.success then
		local value = result.value
		local ore = Ores.Get(value.OreId)
		local hitAt = if target then target.Position else zone.Position
		spawnDebris(hitAt, if ore then ore.Color else Color3.new(0.2, 0.2, 0.2))
		spawnDust(hitAt)
		SoundController.Play("MineHit", hitAt)
		if value.Rare then
			rareEffect(hitAt, value.Rare)
		end
		floatingText(hitAt, Strings.message("MINED", { Amount = value.Amount, Ore = if ore then ore.DisplayName else "" }))
		shake()
	elseif result.code ~= "COOLDOWN" then
		NotificationController.Show(if result.code == "BACKPACK_FULL" then "Warning" else "Info", result.code)
		return false
	end
	return true
end

-- Maustaste gedrückt halten = weiter abbauen im Takt der Spitzhacke (Felix 2026-11-12).
-- Ein einzelner Klick ergibt wie bisher genau einen Schlag.
local holding = false
local holdLoopRunning = false

local function startHold(tool: Tool)
	holding = true
	if holdLoopRunning then
		return
	end
	holdLoopRunning = true
	task.spawn(function()
		while holding and tool.Parent ~= nil and tool.Parent == player.Character do
			local remaining = busyUntil - os.clock()
			if remaining > 0 then
				task.wait(remaining)
			elseif not onActivated(tool) then
				break
			end
		end
		holdLoopRunning = false
	end)
end

local function watchTool(tool: Instance)
	if tool:IsA("Tool") and isPickaxe(tool) and not tool:GetAttribute("MiningHooked") then
		tool:SetAttribute("MiningHooked", true)
		tool.Activated:Connect(function()
			startHold(tool)
		end)
		tool.Deactivated:Connect(function()
			holding = false
		end)
		tool.Unequipped:Connect(function()
			holding = false
		end)
	end
end

-- Im Fahrzeug keine Spitzhacke in der Hand (sie ragte aus dem Auto, Felix 2026-11-19, D-094)
local function inVehicle(humanoid: Humanoid): boolean
	local seat = humanoid.SeatPart
	return seat ~= nil and seat:IsA("VehicleSeat")
end

local function onCharacter(character: Model)
	for _, child in character:GetChildren() do
		watchTool(child)
	end
	local humanoid = character:WaitForChild("Humanoid", 10)
	character.ChildAdded:Connect(function(child)
		watchTool(child)
		if child:IsA("Tool") and humanoid and humanoid:IsA("Humanoid") and inVehicle(humanoid) then
			task.defer(function()
				humanoid:UnequipTools()
			end)
		end
	end)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.Seated:Connect(function(active)
			if active and inVehicle(humanoid) then
				holding = false
				humanoid:UnequipTools()
			end
		end)
	end
end

function MiningController.Init()
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
end

-- Auto Clicker (Gamepass, D-138): steht der Spieler still an einem eigenen Mining-Slot, schlägt die
-- Spitzhacke von selbst, bis er weggeht. Gleiche Schläge, gleiches Tempo und gleiche Serverprüfung
-- wie beim Klicken; die Spitzhacke wird dafür automatisch in die Hand genommen.
local AUTO_CLICKER = "robux_auto_clicker"

local function autoClickTool(): Tool?
	if player:GetAttribute(`Owns_{AUTO_CLICKER}`) ~= true or player:GetAttribute(`On_{AUTO_CLICKER}`) == false then
		return nil
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (character and humanoid and root and root:IsA("BasePart")) or humanoid.Health <= 0 then
		return nil
	end
	-- nur im Stehen, sonst würde die Figur beim Vorbeilaufen zur Wand gedreht
	if humanoid.MoveDirection.Magnitude > 0.05 or humanoid.SeatPart then
		return nil
	end
	if not Mines.Get(ElevatorController.GetLocation()) then
		return nil
	end
	local zone, distance = nearestSlot(root.Position)
	if not zone or distance > GameConfig.Mining.ReachStuds then
		return nil
	end
	-- voller Rucksack: still warten, bis wieder Platz ist (keine Meldung im Takt)
	local snapshot = StateController.Get()
	if not snapshot then
		return nil
	end
	local total = 0
	for _, n in snapshot.Backpack do
		total += n
	end
	if total >= snapshot.BackpackCapacity then
		return nil
	end
	local tool = character:FindFirstChildOfClass("Tool")
	if not isPickaxe(tool) then
		-- anderes Werkzeug in der Hand (Teleporter): nicht wegnehmen
		if tool then
			return nil
		end
		-- ausgerüstete Hacke nehmen, sonst irgendeine
		local backpack = player:FindFirstChildOfClass("Backpack")
		local stored: Tool? = nil
		if backpack then
			for _, child in backpack:GetChildren() do
				if isPickaxe(child) and (stored == nil or child:GetAttribute("PickaxeId") == snapshot.EquippedPickaxe) then
					stored = child :: Tool
				end
			end
		end
		if stored then
			humanoid:EquipTool(stored)
		end
		-- erst beim nächsten Durchgang schlagen, dann kennt auch der Server das Werkzeug
		return nil
	end
	return tool :: Tool
end

function MiningController.Start()
	task.spawn(function()
		while true do
			local tool = if holding then nil else autoClickTool()
			if not tool then
				task.wait(0.25)
				continue
			end
			local remaining = busyUntil - os.clock()
			if remaining > 0 then
				task.wait(remaining)
				continue
			end
			local ok, again = pcall(onActivated, tool)
			-- nach einem abgelehnten Schlag kurz Ruhe geben
			task.wait(if ok and again then 0 else 2)
		end
	end)
end

return MiningController
