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

-- Bausteine für flache, moderne Symbole: gezeichnet in der XY-Ebene, Vorderseite +Z.
local function face(m: Model, d: number, h: number, x: number, y: number, z: number, color: Color3, material: Enum.Material?): Part
	return part(m, Vector3.new(h, d, d), CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(90), 0), color, material, Enum.PartType.Cylinder)
end

-- Bogen von Winkel a0 bis a1 (Grad), Farbe läuft von c0 nach c1
local function arc(m: Model, radius: number, a0: number, a1: number, n: number, width: number, depth: number, at: CFrame, c0: Color3, c1: Color3, material: Enum.Material?)
	local step = (a1 - a0) / n
	local len = 2 * radius * math.tan(math.rad(math.abs(step)) / 2) + width * 0.3
	for i = 1, n do
		local a = math.rad(a0 + (i - 0.5) * step)
		local cf = at * CFrame.new(math.cos(a) * radius, math.sin(a) * radius, 0) * CFrame.Angles(0, 0, a)
		part(m, Vector3.new(width, len, depth), cf, c0:Lerp(c1, (i - 0.5) / n), material)
	end
end

-- Dreieck mit der Spitze nach +Y (Grundseite auf y = 0), aus zwei Keilen
local function triangle(m: Model, width: number, height: number, depth: number, at: CFrame, color: Color3, material: Enum.Material?)
	for _, side in { -1, 1 } do
		local w = Instance.new("WedgePart")
		w.Anchored = true
		w.Size = Vector3.new(depth, height, width / 2)
		-- hohe Seite der Keile liegt in der Mitte
		w.CFrame = at * CFrame.new(side * width / 4, height / 2, 0) * CFrame.Angles(0, math.rad(side * -90), 0)
		w.Color = color
		w.Material = material or PLASTIC
		w.Parent = m
	end
end

-- Zwei Kreispfeile („automatisch“) um die Mitte
local function cycle(m: Model, radius: number, width: number, z: number, c0: Color3, c1: Color3)
	for _, turn in { 0, 180 } do
		local at = CFrame.new(0, 0, z) * CFrame.Angles(0, 0, math.rad(turn))
		arc(m, radius, 20, 138, 12, width, 0.5, at, c0, c1)
		local a = math.rad(138)
		triangle(m, width * 2.5, width * 2, 0.52, at * CFrame.new(math.cos(a) * radius, math.sin(a) * radius, 0) * CFrame.Angles(0, 0, a), c1)
	end
end

local builders: { [string]: (Model, Color3) -> () } = {
	AutoSell = function(m, _color)
		-- glänzende Münze mit Dollarzeichen, umkreist von zwei grünen Pfeilen
		local green, mint = Color3.fromRGB(20, 170, 90), Color3.fromRGB(130, 255, 160)
		cycle(m, 2.5, 0.55, 0, green, mint)
		face(m, 3.6, 0.6, 0, 0, 0, GOLD_DARK)
		face(m, 3.2, 0.1, 0, 0, 0.31, GOLD)
		face(m, 2.6, 0.1, 0, 0, 0.36, Color3.fromRGB(255, 226, 120))
		local ink = Color3.fromRGB(196, 116, 20)
		for _, b in {
			{ 0, 0.62, 1.15, 0.3 }, { 0, 0, 1.15, 0.3 }, { 0, -0.62, 1.15, 0.3 }, -- waagerecht
			{ -0.43, 0.31, 0.3, 0.6 }, { 0.43, -0.31, 0.3, 0.6 }, -- senkrecht
			{ 0, 0, 0.24, 2 }, -- Strich
		} do
			part(m, Vector3.new(b[3], b[4], 0.2), CFrame.new(b[1], b[2], 0.45), ink)
		end
		-- Glanzpunkt
		part(m, Vector3.new(0.28, 0.9, 0.1), CFrame.new(-1.05, 0.8, 0.42) * CFrame.Angles(0, 0, math.rad(-38)), WHITE, NEON)
	end,
	Teleporter = function(m, _color)
		-- leuchtendes Portal mit Wirbel auf einer Bodenplatte
		local cyan, violet = Color3.fromRGB(60, 225, 255), Color3.fromRGB(176, 84, 255)
		local deep = Color3.fromRGB(34, 20, 84)
		face(m, 3.9, 0.2, 0, 0, -0.1, deep)
		arc(m, 2.15, -90, 90, 14, 0.5, 0.6, CFrame.new(), violet, cyan, NEON)
		arc(m, 2.15, 90, 270, 14, 0.5, 0.6, CFrame.new(), cyan, violet, NEON)
		arc(m, 2.5, 0, 360, 28, 0.22, 0.5, CFrame.new(0, 0, -0.1), WHITE, WHITE)
		-- drei Wirbelarme, die zur Mitte hin enger werden
		for k = 0, 2 do
			for i = 0, 8 do
				local t = i / 8
				local a = math.rad(k * 120 + t * 170)
				local r = 1.65 - t * 1.3
				part(m, Vector3.new(0.55 - t * 0.2, 0.34 - t * 0.14, 0.14), CFrame.new(math.cos(a) * r, math.sin(a) * r, 0.08 + t * 0.12) * CFrame.Angles(0, 0, a + math.rad(115)), violet:Lerp(cyan, t), NEON)
			end
		end
		face(m, 0.62, 0.2, 0, 0, 0.28, WHITE, NEON)
		-- Bodenplatte und Funken
		part(m, Vector3.new(3.4, 0.4, 1.5), CFrame.new(0, -2.65, 0.1), DARK)
		part(m, Vector3.new(2.8, 0.14, 1.52), CFrame.new(0, -2.5, 0.12), cyan, NEON)
		for _, p in { Vector3.new(2.5, 1.9, 0.3), Vector3.new(-2.55, 1.5, 0.3), Vector3.new(-2.35, -1.6, 0.4) } do
			part(m, Vector3.new(0.34, 0.34, 0.12), CFrame.new(p) * CFrame.Angles(0, 0, math.rad(45)), WHITE, NEON)
		end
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
	AutoClicker = function(m, _color)
		-- Mauszeiger mit dunklem Umriss auf einem Klickring, umkreist von zwei Pfeilen
		local blue, sky = Color3.fromRGB(30, 110, 255), Color3.fromRGB(110, 225, 255)
		local orange, yellow = Color3.fromRGB(255, 120, 40), Color3.fromRGB(255, 220, 70)
		cycle(m, 2.5, 0.5, -0.2, blue, sky)
		face(m, 3.4, 0.3, 0, 0, -0.25, Color3.fromRGB(255, 244, 220))
		arc(m, 1.35, 0, 360, 24, 0.28, 0.2, CFrame.new(0, 0, -0.1), yellow, orange)
		-- Strahlen um die Klickstelle
		for i = 0, 4 do
			local a = math.rad(50 + i * 42)
			part(m, Vector3.new(0.6, 0.2, 0.16), CFrame.new(-0.35 + math.cos(a) * 0.95, 0.45 + math.sin(a) * 0.95, 0.1) * CFrame.Angles(0, 0, a), orange, NEON)
		end
		-- Zeiger: Spitze oben links, erst der Umriss, davor die weiße Fläche
		local tip = CFrame.new(-0.45, 0.6, 0) * CFrame.Angles(0, 0, math.rad(28))
		local ink = Color3.fromRGB(28, 30, 54)
		part(m, Vector3.new(0.82, 1.6, 0.3), tip * CFrame.new(0, -2.45, 0.2), ink)
		triangle(m, 2.3, 2.45, 0.3, tip * CFrame.new(0, -2.2, 0.2), ink)
		part(m, Vector3.new(0.48, 1.4, 0.3), tip * CFrame.new(0, -2.35, 0.32), WHITE)
		triangle(m, 1.6, 1.75, 0.3, tip * CFrame.new(0, -1.95, 0.32), WHITE)
	end,
	Gift = function(m, _color)
		-- Geschenk mit Schleife
		local box, lid = Color3.fromRGB(255, 92, 120), Color3.fromRGB(255, 130, 150)
		part(m, Vector3.new(2.6, 2, 2.6), CFrame.new(0, 0, 0), box)
		part(m, Vector3.new(3, 0.7, 3), CFrame.new(0, 1.25, 0), lid)
		part(m, Vector3.new(0.55, 2.02, 2.66), CFrame.new(0, 0, 0), GOLD)
		part(m, Vector3.new(2.66, 2.02, 0.55), CFrame.new(0, 0, 0), GOLD)
		part(m, Vector3.new(0.55, 0.74, 3.06), CFrame.new(0, 1.25, 0), GOLD)
		part(m, Vector3.new(3.06, 0.74, 0.55), CFrame.new(0, 1.25, 0), GOLD)
		for _, sx in { -1, 1 } do
			part(m, Vector3.new(1.2, 0.7, 0.5), CFrame.new(sx * 0.6, 1.95, 0) * CFrame.Angles(0, 0, math.rad(sx * 28)), GOLD)
		end
		part(m, Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, 1.85, 0), GOLD_DARK, PLASTIC, Enum.PartType.Ball)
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
	Money5 = function(m)
		coins(m, { Vector3.new(0, -0.6, 14), Vector3.new(1.4, -0.4, 11), Vector3.new(-1.4, -0.3, 11), Vector3.new(0.6, 0.9, 8), Vector3.new(-0.8, 1, 7), Vector3.new(2, 0.9, 5), Vector3.new(-2.2, 0.9, 5) })
	end,
}

-- Flache Symbole sieht die Kamera fast gerade von vorne
local FRONT: { [string]: boolean } = { AutoSell = true, AutoClicker = true, Teleporter = true }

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
	local view = ModelIcon.frame(model, size, "RobuxIcon", 0.95)
	if FRONT[icon] and model then
		local bounds, extents = model:GetBoundingBox()
		local camera = view.CurrentCamera :: Camera
		local distance = math.max(extents.X, extents.Y) * 0.56 / math.tan(math.rad(camera.FieldOfView / 2)) + extents.Z / 2
		camera.CFrame = CFrame.lookAt(bounds.Position + Vector3.new(0.22, 0.16, 1).Unit * distance, bounds.Position)
	end
	return view
end

return table.freeze(RobuxIcon)
