--!strict
-- Einfache Fahrphysik (D-168, Werte in DrivingConfig). Zwei Aufgaben:
--   1. Fahren: Sitzt der lokale Spieler am Steuer eines Fahrzeugs mit Attribut SimpleDrive,
--      rechnet dieser Client jeden Physikschritt Zielgeschwindigkeit und Ausrichtung des
--      unsichtbaren Blocks "Chassis" aus und setzt sie in LinearVelocity "Drive" und
--      AlignOrientation "Align" (die Physik gehört dem Fahrer, VehicleService).
--        * 4 Bodenfühler an den Radpositionen: Block schwebt auf fester Höhe ("RideHeight") und
--          neigt sich wie die Fahrbahn. Kein Boden darunter → fällt mit normaler Schwerkraft.
--        * W/S: beschleunigen bis MaxSpeed, gegen die Fahrtrichtung kräftig bremsen, dann
--          rückwärts. Ohne Gas rollt das Fahrzeug aus. Kein Rutschen zur Seite.
--        * A/D: Lenkwinkel wird mit der Geschwindigkeit kleiner; Drehung wie ein echtes Auto
--          aus Radstand und Tempo (im Stand keine Drehung).
--        * Aufprall: Geschwindigkeit wird jedes Mal aus der echten Bewegung übernommen, ein
--          Fahrzeug an der Wand schiebt also nicht weiter.
--   2. Optik für alle Fahrzeuge in der Nähe: Räder drehen sich passend zum Tempo, Vorderräder
--      lenken ein (Motor6D.Transform, rein lokal).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config.DrivingConfig)

local SimpleDriveController = {}

local player = Players.LocalPlayer
local VISUAL_RANGE = 400

type Drive = {
	model: Model,
	seat: VehicleSeat,
	chassis: BasePart,
	drive: LinearVelocity,
	align: AlignOrientation,
	yaw: number,
	steer: number,
	up: Vector3,
	params: RaycastParams,
}

local active: Drive? = nil

-- Lenkzustand je Fahrzeug für die Radoptik: [Model] = { steer, spin[motor] }
type Visual = { steer: number, spin: { [Motor6D]: number } }
local visuals: { [Model]: Visual } = {}

local function attr(part: Instance, name: string, default: number): number
	local v = part:GetAttribute(name)
	return if typeof(v) == "number" then v else default
end

local function yawOf(look: Vector3): number
	return math.atan2(-look.X, -look.Z)
end

local function moveToward(value: number, target: number, step: number): number
	if value < target then
		return math.min(value + step, target)
	end
	return math.max(value - step, target)
end

local function steerAngle(speed: number, maxSpeed: number): number
	local t = math.clamp(math.abs(speed) / math.max(1, maxSpeed), 0, 1)
	return math.rad(Config.SteerSlow + (Config.SteerFast - Config.SteerSlow) * t)
end

local function step(dt: number)
	local d = active
	if not d then
		return
	end
	local chassis = d.chassis
	if not d.model.Parent or chassis.Anchored then
		return
	end
	dt = math.min(dt, 1 / 20)
	local cf = chassis.CFrame
	local vel = chassis.AssemblyLinearVelocity
	local ride = attr(chassis, "RideHeight", 2)
	local track = attr(chassis, "Track", 3)
	local frontZ = attr(chassis, "FrontZ", -5)
	local rearZ = attr(chassis, "RearZ", 5)
	local wheelBase = attr(chassis, "WheelBase", 10)
	local maxSpeed = attr(chassis, "MaxSpeed", 50)
	local accel = Config.Accel * attr(chassis, "Acceleration", 1)

	-- Bodenfühler an den vier Radpositionen
	local probe = Vector3.new(0, -(ride + Config.ProbeExtra), 0)
	local corners = {
		Vector3.new(-track, 0, frontZ),
		Vector3.new(track, 0, frontZ),
		Vector3.new(-track, 0, rearZ),
		Vector3.new(track, 0, rearZ),
	}
	local points: { Vector3? } = {}
	local sumDist, hits = 0, 0
	local normalSum = Vector3.zero
	for i, c in corners do
		local origin = cf:PointToWorldSpace(c)
		local result = workspace:Raycast(origin, probe, d.params)
		if result and result.Normal.Y >= Config.MinGroundUp then
			points[i] = result.Position
			sumDist += origin.Y - result.Position.Y
			normalSum += result.Normal
			hits += 1
		end
	end
	local grounded = hits >= 2

	-- Neigung der Fahrbahn: aus den vier Aufsetzpunkten, sonst aus den Flächennormalen
	local upTarget = Vector3.yAxis
	if hits == 4 then
		local fl, fr, rl, rr = points[1] :: Vector3, points[2] :: Vector3, points[3] :: Vector3, points[4] :: Vector3
		local forward = ((fl + fr) / 2 - (rl + rr) / 2)
		local right = ((fr + rr) / 2 - (fl + rl) / 2)
		local n = right:Cross(forward)
		if n.Magnitude > 1e-3 then
			upTarget = n.Unit
		end
	elseif hits > 0 then
		upTarget = normalSum.Unit
	end
	if upTarget.Y < Config.MinGroundUp then
		upTarget = Vector3.yAxis
	end
	d.up = d.up:Lerp(upTarget, math.clamp(dt * (if grounded then 12 else 2), 0, 1)).Unit

	-- Richtung: eigene Gierwinkel-Führung; weicht die echte Lage stark ab (Aufprall), übernehmen
	local actualYaw = yawOf(cf.LookVector)
	local diff = (d.yaw - actualYaw + math.pi) % (2 * math.pi) - math.pi
	if math.abs(diff) > 0.35 then
		d.yaw = actualYaw
	end
	local flatLook = Vector3.new(-math.sin(d.yaw), 0, -math.cos(d.yaw))
	local look = flatLook - d.up * flatLook:Dot(d.up)
	look = if look.Magnitude > 1e-3 then look.Unit else flatLook
	local right = look:Cross(d.up).Unit

	-- Tempo entlang der Fahrtrichtung aus der echten Bewegung (Wand = langsamer)
	local speed = vel:Dot(look)
	local throttle = d.seat.ThrottleFloat
	local steerInput = d.seat.SteerFloat
	d.steer = moveToward(d.steer, steerInput, dt * Config.SteerResponse)

	local target: Vector3
	if grounded then
		local reverseMax = maxSpeed * Config.ReverseSpeedFactor
		if throttle > 0.05 then
			if speed < -0.5 then
				speed = moveToward(speed, 0, Config.Brake * dt)
			elseif speed > maxSpeed then
				speed = moveToward(speed, maxSpeed, Config.Coast * dt)
			else
				speed = math.min(speed + accel * throttle * dt, maxSpeed)
			end
		elseif throttle < -0.05 then
			if speed > 0.5 then
				speed = moveToward(speed, 0, Config.Brake * dt)
			else
				speed = math.max(speed - accel * Config.ReverseAccelFactor * -throttle * dt, -reverseMax)
			end
		else
			speed = moveToward(speed, 0, Config.Coast * dt)
		end
		-- Lenken: Drehung aus Radstand und Tempo (rechts lenken = Gierwinkel kleiner)
		local angle = d.steer * steerAngle(speed, maxSpeed)
		d.yaw -= speed * math.tan(angle) / wheelBase * dt
		-- Höhe halten: Abstand zur Fahrbahn auf RideHeight ziehen
		local err = ride - sumDist / hits
		local lift = math.clamp(err * Config.HoverStiffness, -Config.HoverMaxDown, Config.HoverMaxUp)
		target = look * speed + Vector3.yAxis * lift
	else
		-- In der Luft: weiterfliegen mit Schwerkraft, keine Steuerung
		target = vel - Vector3.yAxis * workspace.Gravity * dt
	end

	d.drive.MaxForce = chassis.AssemblyMass * workspace.Gravity * Config.ForceFactor
	d.drive.VectorVelocity = target
	d.align.Responsiveness = Config.AlignResponsiveness
	d.align.CFrame = CFrame.fromMatrix(Vector3.zero, right, d.up)
end

local function stopDriving()
	active = nil
end

local function startDriving(model: Model, seat: VehicleSeat)
	local chassis = model:FindFirstChild("Chassis")
	local drive = chassis and chassis:FindFirstChild("Drive")
	local align = chassis and chassis:FindFirstChild("Align")
	if not (chassis and chassis:IsA("BasePart") and drive and drive:IsA("LinearVelocity") and align and align:IsA("AlignOrientation")) then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model, player.Character :: Instance }
	params.CollisionGroup = "Vehicles"
	params.RespectCanCollide = true
	params.IgnoreWater = true
	active = {
		model = model,
		seat = seat,
		chassis = chassis,
		drive = drive,
		align = align,
		yaw = yawOf(chassis.CFrame.LookVector),
		steer = 0,
		up = chassis.CFrame.UpVector,
		params = params,
	}
end

-- Radoptik aller Fahrzeuge mit einfacher Physik in der Nähe
local function updateVisuals(dt: number)
	local folder = workspace:FindFirstChild("Vehicles")
	local camera = workspace.CurrentCamera
	if not (folder and camera) then
		return
	end
	local camPos = camera.CFrame.Position
	for _, model in folder:GetChildren() do
		if not (model:IsA("Model") and model:GetAttribute("SimpleDrive")) then
			continue
		end
		local chassis = model:FindFirstChild("Chassis")
		if not (chassis and chassis:IsA("BasePart")) or (chassis.Position - camPos).Magnitude > VISUAL_RANGE then
			continue
		end
		local state = visuals[model]
		if not state then
			state = { steer = 0, spin = {} }
			visuals[model] = state
		end
		local speed = chassis.AssemblyLinearVelocity:Dot(chassis.CFrame.LookVector)
		local maxSpeed = attr(chassis, "MaxSpeed", 50)
		-- Lenkeinschlag: eigener Wagen aus der Eingabe, fremde aus der Drehung zurückgerechnet
		local steerTarget = 0
		local d = active
		if d and d.model == model then
			steerTarget = d.steer
		elseif math.abs(speed) > 2 then
			local wheelBase = attr(chassis, "WheelBase", 10)
			local yawRate = chassis.AssemblyAngularVelocity:Dot(chassis.CFrame.UpVector)
			local angle = math.atan(-yawRate * wheelBase / speed)
			steerTarget = math.clamp(angle / steerAngle(speed, maxSpeed), -1, 1)
		end
		state.steer += (steerTarget - state.steer) * math.clamp(dt * 10, 0, 1)
		local yaw = -state.steer * steerAngle(speed, maxSpeed)
		for _, m in chassis:GetChildren() do
			if not m:IsA("Motor6D") then
				continue
			end
			local r = attr(m, "Radius", 1.5)
			-- vorwärts (Richtung −Z) rollt das Rad mit negativem Winkel um seine Achse (X)
			local angle = ((state.spin[m] or 0) - speed / math.max(0.2, r) * dt) % (math.pi * 2)
			state.spin[m] = angle
			local steers = m:GetAttribute("Steers") == true
			m.Transform = CFrame.Angles(0, if steers then yaw else 0, 0) * CFrame.Angles(angle, 0, 0)
		end
	end
	for model in visuals do
		if not model.Parent then
			visuals[model] = nil
		end
	end
end

local function onCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not (humanoid and humanoid:IsA("Humanoid")) then
		return
	end
	humanoid.Seated:Connect(function(isSeated, seatPart)
		stopDriving()
		if isSeated and seatPart and seatPart:IsA("VehicleSeat") and seatPart.Name == "DriveSeat" then
			local model = seatPart.Parent
			if model and model:IsA("Model") and model:GetAttribute("SimpleDrive") and model:GetAttribute("OwnerUserId") == player.UserId then
				startDriving(model, seatPart)
			end
		end
	end)
end

function SimpleDriveController.Init() end

function SimpleDriveController.Start()
	RunService.PreSimulation:Connect(step)
	RunService.RenderStepped:Connect(updateVisuals)
	player.CharacterAdded:Connect(function(character)
		stopDriving()
		onCharacter(character)
	end)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

return SimpleDriveController
