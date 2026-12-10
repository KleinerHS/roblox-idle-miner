--!strict
-- Gabelstapler-Optik beim Fahren (D-163, Felix 2026-12-10): Räder drehen sich passend zur
-- Geschwindigkeit, die Hinterräder lenken ein (Hecklenkung), das Lenkrad dreht mit. Nur lokale
-- Anzeige über Motor6D.Transform; die Motoren legt der ForkliftService an (Attribut Kind).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local TAG = "Forklift"
local MAX_REAR_STEER = math.rad(35)
local STEERING_WHEEL_TURN = math.rad(220)
local TURN_RATE = 1.6 -- wie ForkliftService
local STEER_SMOOTH = 10

local player = Players.LocalPlayer

local ForkliftController = {}

type State = { spin: { [Motor6D]: number }, steer: number }
local states: { [Model]: State } = {}

local function steerInput(model: Model, base: BasePart, speed: number): number
	local seat = model:FindFirstChild("DriveSeat")
	if seat and seat:IsA("VehicleSeat") then
		local occupant = seat.Occupant
		if occupant and player.Character and occupant.Parent == player.Character then
			return seat.SteerFloat
		end
		if not occupant then
			return 0
		end
	end
	-- andere Fahrer: aus der Drehung zurückrechnen
	local factor = math.clamp(math.abs(speed) / 4, 0, 1)
	if factor < 0.05 then
		return 0
	end
	return math.clamp(-base.AssemblyAngularVelocity.Y / (TURN_RATE * factor) * (if speed < 0 then -1 else 1), -1, 1)
end

local function update(dt: number)
	for _, inst in CollectionService:GetTagged(TAG) do
		if not inst:IsA("Model") or not inst:IsDescendantOf(workspace) then
			continue
		end
		local model = inst :: Model
		local base = model:FindFirstChild("DriveBase")
		if not (base and base:IsA("BasePart")) then
			continue
		end
		local state = states[model]
		if not state then
			state = { spin = {}, steer = 0 }
			states[model] = state
		end
		local look = base.CFrame.LookVector
		local speed = base.AssemblyLinearVelocity:Dot(look)
		local target = steerInput(model, base, speed)
		state.steer += (target - state.steer) * math.clamp(dt * STEER_SMOOTH, 0, 1)
		for _, m in base:GetChildren() do
			if not m:IsA("Motor6D") then
				continue
			end
			local kind = m:GetAttribute("Kind")
			if kind == "SteeringWheel" then
				m.Transform = CFrame.Angles(-state.steer * STEERING_WHEEL_TURN, 0, 0)
			elseif kind == "FrontWheel" or kind == "RearWheel" then
				local radius = m:GetAttribute("Radius")
				local r = if typeof(radius) == "number" and radius > 0 then radius else 1
				-- vorwärts (Richtung -Z) rollt das Rad mit negativem Winkel um seine Achse (X)
				local angle = ((state.spin[m] or 0) - speed / r * dt) % (math.pi * 2)
				state.spin[m] = angle
				local yaw = if kind == "RearWheel" then state.steer * MAX_REAR_STEER else 0
				m.Transform = CFrame.Angles(0, yaw, 0) * CFrame.Angles(angle, 0, 0)
			end
		end
	end
	for model in states do
		if not model.Parent then
			states[model] = nil
		end
	end
end

function ForkliftController.Init() end

function ForkliftController.Start()
	RunService.RenderStepped:Connect(update)
end

return ForkliftController
