--!strict
-- Fahrbare Gabelstapler (Felix 2026-12-09, D-161: „man soll den Gabelstapler fahren können, er soll
-- nichts machen müssen“). D-162: nur der eine Gabelstapler in der Lagerhalle (Gebäude mit
-- BuildStepId "build_storage", Modell aus HallLayout oder HallTemplates – deshalb Erkennung über
-- Name + SeatBase statt über einen Tag aus dem ForkliftBuilder). Er wird beim Erscheinen
-- zu einem einfachen Fahrzeug umgebaut: alle Teile an das Fahrgestell geschweißt, eine unsichtbare,
-- reibungsfreie Bodenplatte trägt ihn, ein VehicleSeat auf dem Fahrersitz. Gefahren wird über
-- Constraints (LinearVelocity waagerecht, AngularVelocity um die Hochachse, AlignOrientation hält ihn
-- aufrecht); der Server setzt die Zielwerte aus Throttle/Steer des Sitzes, die Physik besitzt der
-- Fahrer. Einsteigen mit F (wie bei den Autos), nur der Besitzer des Plots. Keine Spielfunktion.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ForkliftService = {}

local TAG = "Forklift"
local MAX_SPEED = 19 -- Studs/s vorwärts (D-164: vorher 16)
local REVERSE_SPEED = 10 -- D-164: vorher 8
local TURN_RATE = 1.6 -- rad/s bei vollem Einschlag
local ACCEL = 18 -- Studs/s² Annäherung an die Zielgeschwindigkeit

type Rig = {
	model: Model,
	base: BasePart,
	seat: VehicleSeat,
	linear: LinearVelocity,
	angular: AngularVelocity,
	speed: number,
}

local rigs: { [Model]: Rig } = {}

local function plotOwner(model: Model): number?
	local node: Instance? = model.Parent
	while node and node ~= workspace do
		local owner = node:GetAttribute("OwnerUserId")
		if typeof(owner) == "number" then
			return owner
		end
		node = node.Parent
	end
	return nil
end

local function rig(model: Model)
	if rigs[model] or not model:IsDescendantOf(workspace) then
		return
	end
	local chassis = model.PrimaryPart
	local seatBase = model:FindFirstChild("SeatBase", true)
	if not chassis or not (seatBase and seatBase:IsA("BasePart")) then
		return
	end
	local bboxCF, bboxSize = model:GetBoundingBox()
	local bottomY = bboxCF.Position.Y - bboxSize.Y / 2
	local _, yaw = chassis.CFrame:ToOrientation()
	local flat = CFrame.new(chassis.Position.X, bottomY, chassis.Position.Z) * CFrame.Angles(0, yaw, 0)

	-- Bodenplatte: trägt den Stapler, rutscht ohne Reibung (Fahren macht LinearVelocity)
	local base = Instance.new("Part")
	base.Name = "DriveBase"
	base.Size = Vector3.new(4.4, 1, 7)
	base.CFrame = flat * CFrame.new(0, 0.5, 0.3)
	base.Transparency = 1
	base.CanTouch = false
	base.CustomPhysicalProperties = PhysicalProperties.new(2, 0, 0, 100, 1)

	-- Fahrersitz
	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriveSeat"
	seat.Size = Vector3.new(2, 0.4, 1.8)
	seat.CFrame = seatBase.CFrame * CFrame.new(0, 0.35, 0)
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false -- nur über den Hinweis einsteigen
	seat.MaxSpeed = 0
	seat.Torque = 0
	seat.HeadsUpDisplay = false

	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	base.Parent = model
	seat.Parent = model

	-- Lenkrad sitzt senkrecht auf der Lenksäule, zum Fahrer gekippt (D-163; vorher zeigte es nach vorne)
	local column = model:FindFirstChild("SteeringColumn", true)
	local steeringWheel = model:FindFirstChild("SteeringWheel", true)
	if column and column:IsA("BasePart") and steeringWheel and steeringWheel:IsA("BasePart") then
		local half = column.Size.Z / 2
		local a, b = (column.CFrame * CFrame.new(0, 0, half)).Position, (column.CFrame * CFrame.new(0, 0, -half)).Position
		local top, bottom = if a.Y > b.Y then a else b, if a.Y > b.Y then b else a
		local axis = (top - bottom).Unit
		local up = axis:Cross(base.CFrame.RightVector)
		if up.Magnitude > 0.01 then
			steeringWheel.CFrame = CFrame.fromMatrix(top + axis * 0.12, axis, up.Unit)
		end
	end

	-- Räder (Reifen + Felge, Nabe, Muttern) und Lenkrad hängen an Motor6D, damit der Client sie drehen
	-- und die Hinterräder einlenken kann (ForkliftController); alles andere fest an der Bodenplatte
	local function wheelGroup(name: string): string?
		return string.match(name, "^FrontWheel%-?1") or string.match(name, "^RearWheel%-?1")
	end
	local mains: { [string]: BasePart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			local group = wheelGroup(d.Name)
			if group and d.Name == group then
				mains[group] = d
			end
		end
	end
	local function motor(part: BasePart, kind: string)
		local m = Instance.new("Motor6D")
		m.Name = `Motor_{part.Name}`
		m.Part0 = base
		m.Part1 = part
		m.C0 = base.CFrame:ToObjectSpace(part.CFrame)
		m.C1 = CFrame.identity
		m:SetAttribute("Kind", kind)
		m:SetAttribute("Radius", part.Size.Y / 2)
		m.Parent = base
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d ~= base then
			local group = wheelGroup(d.Name)
			local main = group and mains[group]
			if main == d then
				motor(d, if string.sub(d.Name, 1, 4) == "Rear" then "RearWheel" else "FrontWheel")
			elseif d == steeringWheel then
				motor(d, "SteeringWheel")
			else
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = main or base
				weld.Part1 = d
				weld.Parent = base
			end
		end
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "DriveAttachment"
	attachment.Parent = base
	local linear = Instance.new("LinearVelocity")
	linear.Attachment0 = attachment
	linear.RelativeTo = Enum.ActuatorRelativeTo.World
	linear.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	linear.PrimaryTangentAxis = Vector3.xAxis
	linear.SecondaryTangentAxis = Vector3.zAxis
	linear.PlaneVelocity = Vector2.zero
	linear.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	linear.MaxForce = 4e5
	linear.Parent = base
	local angular = Instance.new("AngularVelocity")
	angular.Attachment0 = attachment
	angular.RelativeTo = Enum.ActuatorRelativeTo.World
	angular.AngularVelocity = Vector3.zero
	angular.MaxTorque = 4e5
	angular.Parent = base
	-- aufrecht halten (nur Hochachse), Drehen um Y bleibt frei
	local upright = Instance.new("AlignOrientation")
	upright.Mode = Enum.OrientationAlignmentMode.OneAttachment
	upright.Attachment0 = attachment
	upright.AlignType = Enum.AlignType.PrimaryAxisParallel
	upright.PrimaryAxis = Vector3.yAxis
	upright.MaxTorque = 1e6
	upright.Responsiveness = 50
	upright.Parent = base
	attachment.Axis = Vector3.yAxis
	attachment.SecondaryAxis = Vector3.xAxis

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "EnterPrompt"
	prompt.ActionText = "Drive"
	prompt.ObjectText = "Forklift"
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonY
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat
	prompt.Triggered:Connect(function(who)
		local owner = plotOwner(model)
		if owner ~= nil and owner ~= 0 and owner ~= who.UserId then
			return
		end
		local humanoid = who.Character and who.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 and not seat.Occupant then
			if humanoid.SeatPart then
				humanoid.Sit = false
				task.wait()
			end
			seat:Sit(humanoid)
		end
	end)

	local entry: Rig = { model = model, base = base, seat = seat, linear = linear, angular = angular, speed = 0 }
	rigs[model] = entry
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seat.Occupant
		local driver = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
		prompt.Enabled = occupant == nil
		pcall(function()
			base:SetNetworkOwner(driver)
		end)
	end)

	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
		end
	end
	pcall(function()
		base:SetNetworkOwner(nil)
	end)
end

local function unrig(model: Model)
	rigs[model] = nil
end

local function step(dt: number)
	for model, r in rigs do
		if not model.Parent then
			rigs[model] = nil
			continue
		end
		local driving = r.seat.Occupant ~= nil
		local throttle = if driving then r.seat.ThrottleFloat else 0
		local steer = if driving then r.seat.SteerFloat else 0
		local target = if throttle > 0 then throttle * MAX_SPEED else throttle * REVERSE_SPEED
		local delta = math.clamp(target - r.speed, -ACCEL * dt * 2, ACCEL * dt)
		if target == 0 then
			delta = math.clamp(-r.speed, -ACCEL * dt * 2, ACCEL * dt * 2)
		end
		r.speed += delta
		local look = r.base.CFrame.LookVector
		local forward = Vector3.new(look.X, 0, look.Z)
		forward = if forward.Magnitude > 0.01 then forward.Unit else Vector3.zAxis
		local v = forward * r.speed
		r.linear.PlaneVelocity = Vector2.new(v.X, v.Z)
		-- Lenken nur in Fahrt; rückwärts dreht sich die Lenkung wie beim Auto um
		local factor = math.clamp(math.abs(r.speed) / 4, 0, 1) * (if r.speed < 0 then -1 else 1)
		r.angular.AngularVelocity = Vector3.new(0, -steer * TURN_RATE * factor, 0)
	end
end

function ForkliftService.Init() end

-- Der (erste) Gabelstapler im Lagergebäude eines Plots
local function isHallForklift(inst: Instance): boolean
	if not (inst:IsA("Model") and string.match(inst.Name, "^Forklift") and inst:FindFirstChild("SeatBase", true)) then
		return false
	end
	local building: Instance? = inst.Parent
	while building and building ~= workspace and building:GetAttribute("BuildStepId") == nil do
		building = building.Parent
	end
	if not building or building == workspace or building:GetAttribute("BuildStepId") ~= "build_storage" then
		return false
	end
	for _, other in CollectionService:GetTagged(TAG) do
		if other ~= inst and other:IsDescendantOf(building) then
			return false
		end
	end
	return true
end

local function consider(inst: Instance)
	if not CollectionService:HasTag(inst, TAG) and isHallForklift(inst) then
		CollectionService:AddTag(inst, TAG)
	end
end

local function watch(inst: Instance)
	if not inst:IsA("Model") then
		return
	end
	local model = inst :: Model
	task.defer(rig, model)
end

function ForkliftService.Start()
	CollectionService:GetInstanceAddedSignal(TAG):Connect(watch)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(inst)
		if inst:IsA("Model") then
			unrig(inst)
		end
	end)
	for _, inst in CollectionService:GetTagged(TAG) do
		watch(inst)
	end
	-- Gebäude werden geklont/gebaut und danach in den Plot gesetzt
	workspace.DescendantAdded:Connect(function(inst)
		if inst:IsA("Model") and string.match(inst.Name, "^Forklift") then
			task.defer(consider, inst)
		end
	end)
	for _, inst in workspace:GetDescendants() do
		if inst:IsA("Model") and string.match(inst.Name, "^Forklift") then
			consider(inst)
		end
	end
	RunService.Heartbeat:Connect(step)
end

return ForkliftService
