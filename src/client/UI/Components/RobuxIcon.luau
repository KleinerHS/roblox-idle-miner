--!strict
-- 3D-Symbole für das Robux-Menü (D-129), im Stil der Kategorie-Icons. Keine Bild-Assets.

local ModelIcon = require(script.Parent.ModelIcon)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RobuxIcon = {}

local GOLD = Color3.fromRGB(250, 200, 70)
local GOLD_DARK = Color3.fromRGB(224, 160, 48)
local DARK = Color3.fromRGB(44, 48, 60)
local STEEL = Color3.fromRGB(170, 176, 188)
local WOOD = Color3.fromRGB(150, 100, 60)
local WHITE = Color3.fromRGB(250, 250, 250)
local PLASTIC = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon

local function part(m: Model, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or PLASTIC
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = m
	return p
end

-- Scheibe mit senkrechter Achse
local function disc(m: Model, d: number, h: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
	return part(m, Vector3.new(h, d, d), cf * CFrame.Angles(0, 0, math.rad(90)), color, material, Enum.PartType.Cylinder)
end

-- Münzstapel: je Eintrag X, Z und Anzahl
local function coins(m: Model, stacks: { Vector3 })
	for _, s in stacks do
		for i = 0, s.Z - 1 do
			disc(m, 1.3, 0.24, CFrame.new(s.X, i * 0.26, s.Y), if i % 2 == 0 then GOLD else GOLD_DARK)
		end
	end
end

local builders: { [string]: (Model, Color3) -> () } = {
	AutoSell = function(m, color)
		-- Kiste mit Pfeil nach oben und Münzen
		part(m, Vector3.new(2.6, 1.5, 2), CFrame.new(), WOOD)
		part(m, Vector3.new(2.7, 0.25, 2.1), CFrame.new(0, 0.3, 0), color)
		part(m, Vector3.new(0.5, 1.3, 0.5), CFrame.new(0, 1.6, 0), color)
		for _, sx in { -1, 1 } do
			part(m, Vector3.new(1.3, 0.45, 0.52), CFrame.new(sx * 0.38, 2.1, 0) * CFrame.Angles(0, 0, math.rad(-sx * 45)), color)
		end
		coins(m, { Vector3.new(1.9, 1, 3) })
	end,
	Teleporter = function(m, color)
		disc(m, 3.4, 0.4, CFrame.new(), DARK)
		disc(m, 2.8, 0.2, CFrame.new(0, 0.3, 0), color, NEON)
		-- stehender Ring mit leuchtender Fläche
		for i = 0, 11 do
			local a = math.rad(i * 30)
			part(m, Vector3.new(0.82, 0.35, 0.4), CFrame.new(math.cos(a) * 1.4, 2 + math.sin(a) * 1.4, 0) * CFrame.Angles(0, 0, a + math.rad(90)), WHITE)
		end
		disc(m, 2.5, 0.08, CFrame.new(0, 2, 0) * CFrame.Angles(math.rad(90), 0, 0), color, NEON)
	end,
	Car = function(m, color)
		part(m, Vector3.new(2, 0.7, 4.4), CFrame.new(0, 0.6, 0), color)
		part(m, Vector3.new(1.7, 0.6, 1.9), CFrame.new(0, 1.2, -0.2), DARK)
		part(m, Vector3.new(1.6, 0.12, 1.6), CFrame.new(0, 1.55, -0.2), color)
		part(m, Vector3.new(2, 0.12, 0.5), CFrame.new(0, 1.4, -2), color)
		for _, x in { -0.7, 0.7 } do
			part(m, Vector3.new(0.15, 0.5, 0.2), CFrame.new(x, 1.15, -2), DARK)
			part(m, Vector3.new(0.4, 0.2, 0.1), CFrame.new(x, 0.75, 2.2), WHITE, NEON)
			part(m, Vector3.new(0.22, 0.06, 4.42), CFrame.new(x * 0.4, 0.94, 0), WHITE)
		end
		for _, x in { -1, 1 } do
			for _, z in { -1.4, 1.4 } do
				part(m, Vector3.new(0.4, 1, 1), CFrame.new(x, 0.35, z), DARK, PLASTIC, Enum.PartType.Cylinder)
				part(m, Vector3.new(0.44, 0.5, 0.5), CFrame.new(x, 0.35, z), STEEL, PLASTIC, Enum.PartType.Cylinder)
			end
		end
	end,
	Pickaxe = function(m, color)
		local tilt = CFrame.Angles(0, math.rad(30), math.rad(-35))
		part(m, Vector3.new(0.35, 3.8, 0.35), tilt, WOOD)
		part(m, Vector3.new(0.7, 0.7, 0.6), tilt * CFrame.new(0, 1.6, 0), DARK)
		for _, sx in { -1, 1 } do
			part(m, Vector3.new(1.2, 0.45, 0.4), tilt * CFrame.new(sx * 0.8, 1.5, 0) * CFrame.Angles(0, 0, math.rad(-sx * 14)), color)
			part(m, Vector3.new(0.9, 0.28, 0.3), tilt * CFrame.new(sx * 1.65, 1.2, 0) * CFrame.Angles(0, 0, math.rad(-sx * 32)), color:Lerp(WHITE, 0.3))
		end
		-- Beeren am Kopf
		for _, o in { Vector3.new(0, 2.1, 0.1), Vector3.new(0.3, 1.9, 0.35), Vector3.new(-0.3, 1.9, 0.35) } do
			part(m, Vector3.new(0.5, 0.5, 0.5), tilt * CFrame.new(o), color:Lerp(DARK, 0.3), PLASTIC, Enum.PartType.Ball)
		end
	end,
	AutoClicker = function(m, color)
		-- Mauszeiger über einem großen Knopf
		disc(m, 3, 0.5, CFrame.new(0, -0.6, 0), DARK)
		disc(m, 2.4, 0.5, CFrame.new(0, -0.3, 0), color)
		local tilt = CFrame.new(0.2, 1.1, 0.3) * CFrame.Angles(0, math.rad(40), math.rad(25))
		part(m, Vector3.new(0.5, 1.5, 0.4), tilt, WHITE)
		part(m, Vector3.new(1.5, 0.5, 0.42), tilt * CFrame.new(0, 0.7, 0), WHITE)
		part(m, Vector3.new(0.85, 0.85, 0.4), tilt * CFrame.new(0, -0.75, 0) * CFrame.Angles(0, 0, math.rad(45)), WHITE)
	end,
	Money1 = function(m)
		coins(m, { Vector3.new(0, 0, 3) })
	end,
	Money2 = function(m)
		coins(m, { Vector3.new(0, 0, 5), Vector3.new(1.4, 0.3, 3) })
	end,
	Money3 = function(m)
		coins(m, { Vector3.new(0, 0, 7), Vector3.new(1.4, 0.2, 5), Vector3.new(-1.3, 0.5, 4), Vector3.new(0.2, 1.4, 2) })
	end,
	Money4 = function(m)
		coins(m, { Vector3.new(0, -0.6, 11), Vector3.new(1.4, -0.4, 8), Vector3.new(-1.4, -0.3, 8), Vector3.new(0.6, 0.9, 5), Vector3.new(-0.8, 1, 4), Vector3.new(2, 0.9, 3) })
	end,
}

-- Echtes Auto schräg von vorne, so groß wie möglich (Front der Fahrzeuge = -Z)
local function vehicleView(template: Model, size: number): ViewportFrame
	local view = ModelIcon.frame(template, size, "RobuxIcon")
	local clone = view:FindFirstChildOfClass("Model") :: Model
	-- unsichtbare Hilfsteile würden das Bild verkleinern
	for _, name in { "CargoFill", "SeatMarker" } do
		local helper = clone:FindFirstChild(name, true)
		if helper then
			helper:Destroy()
		end
	end
	-- Maße unabhängig von der Pivot-Drehung bestimmen
	clone.PrimaryPart = nil
	clone.WorldPivot = CFrame.new()
	local bounds, extents = clone:GetBoundingBox()
	local camera = view.CurrentCamera :: Camera
	local direction = Vector3.new(-0.8, 0.36, -1).Unit
	local width = extents.X * math.abs(direction.Z) + extents.Z * math.abs(direction.X)
	local distance = width * 0.54 / math.tan(math.rad(camera.FieldOfView / 2)) + extents.X * 0.4
	camera.CFrame = CFrame.lookAt(bounds.Position + direction * distance, bounds.Position)
	return view
end

function RobuxIcon.create(icon: string, color: Color3, size: number): ViewportFrame
	if icon == "BlackHoleBackpack" then
		local template = ReplicatedStorage:WaitForChild(icon) :: Model
		local view = ModelIcon.frame(template, size, "RobuxIcon")
		local pack = view:FindFirstChildOfClass("Model") :: Model
		local bounds, extents = pack:GetBoundingBox()
		local camera = view.CurrentCamera :: Camera
		local distance = math.max(extents.Y, extents.X) * 0.61 / math.tan(math.rad(camera.FieldOfView / 2))
		camera.CFrame = CFrame.lookAt(bounds.Position + Vector3.new(0.14, 0.14, 1).Unit * distance, bounds.Position)
		local animate = require(template:WaitForChild("Orbit") :: ModuleScript)
		animate(pack, view)
		return view
	end
	if icon == "HuckelberrysPickaxe" or icon == "DrillPickaxe" then
		local template = ReplicatedStorage:WaitForChild(icon) :: Model
		local view = ModelIcon.frame(template, size, "RobuxIcon")
		local clone = view:FindFirstChildOfClass("Model") :: Model
		clone:PivotTo(CFrame.Angles(0, math.rad(-10), math.rad(-23)))
		local bounds, extents = clone:GetBoundingBox()
		local camera = view.CurrentCamera :: Camera
		local distance = math.max(extents.X, extents.Y) * 0.61 / math.tan(math.rad(camera.FieldOfView / 2))
		camera.CFrame = CFrame.lookAt(bounds.Position + Vector3.new(0.13, 0.07, 1).Unit * distance, bounds.Position)
		return view
	end
	if icon == "FutonenDrill" then
		local template = ReplicatedStorage:WaitForChild("FutonenDrill") :: Model
		local view = ModelIcon.frame(template, size, "RobuxIcon", 0.92)
		local clone = view:FindFirstChildOfClass("Model") :: Model
		local bounds, extents = clone:GetBoundingBox()
		local camera = view.CurrentCamera :: Camera
		local direction = Vector3.new(-1, 0.55, -0.68).Unit
		local distance = extents.Magnitude * 0.47 / math.tan(math.rad(camera.FieldOfView / 2))
		camera.CFrame = CFrame.lookAt(bounds.Position + direction * distance, bounds.Position)

		-- ViewportFrames zeigen keine Beams. Dieselben Ansatzpunkte zeichnen den Kern
		-- und beide Spiralen auch im kleinen Shopbild aus der richtigen Perspektive.
		local field = clone:FindFirstChild("FutonenField") :: Model
		for _, beam in field:GetChildren() do
			if not beam:IsA("Beam") or not beam.Attachment0 or not beam.Attachment1 then
				continue
			end
			if beam.Name == "Plasma envelope" or beam.Name == "Ion sheath" then
				continue
			end
			local a, b = beam.Attachment0.WorldPosition, beam.Attachment1.WorldPosition
			local width = math.max(beam.Width0, 0.22)
			part(field, Vector3.new((b - a).Magnitude, width, width),
				CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0),
				beam.Color.Keypoints[1].Value, NEON, Enum.PartType.Cylinder)
		end
		return view
	end
	-- „Vehicle:<Id>“: echtes Fahrzeugmodell, sonst das einfache Auto
	local vehicleId = string.match(icon, "^Vehicle:(.+)$")
	if vehicleId then
		local showcase = game:GetService("ReplicatedStorage"):FindFirstChild("ShowcaseModels")
		local folder = showcase and showcase:FindFirstChild("vehicle")
		local template = folder and folder:FindFirstChild(vehicleId)
		if not template then
			-- Studio-Vorschau: ohne Spielstart gibt es nur die Fahrzeugvorlage (auf dem Client im Spiel
			-- ist ServerStorage leer)
			local vendor = game:GetService("ServerStorage"):FindFirstChild("Vendor")
			local bodies = vendor and vendor:FindFirstChild("VehicleBodies")
			template = bodies and bodies:FindFirstChild(vehicleId)
		end
		if template and template:IsA("Model") then
			return vehicleView(template, size)
		end
		icon = "Car"
	end
	local model: Model? = nil
	local build = builders[icon]
	if build then
		local m = Instance.new("Model")
		build(m, color)
		model = m
	end
	return ModelIcon.frame(model, size, "RobuxIcon", 0.95)
end

return table.freeze(RobuxIcon)
