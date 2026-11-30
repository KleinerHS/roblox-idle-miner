--!strict
-- Gestaltung der Map-Mitte (D-057, Felix 2026-10-22: „viel schöner und einladender … großer
-- Parkplatz … so ähnlich wie im Bild im Plan“, CENTRAL_AREA_REFERENCE.png). Die echte Mitte bleibt
-- der grüne Verkaufskreis (SellingBuilder, D-056) in der Insel des Kreisverkehrs.
--
-- Aufbau (alles aus LayoutConfig.Center abgeleitet, deterministisch):
--   * Wiese statt grauer Pflasterfläche, Holzzaun am Platzrand (Lücken an den Straßen)
--   * Promenade (Pflasterring) um den Kreisverkehr, je Sektor eine Sitzecke (Bänke, Laternen, Beete)
--   * Gehwege mit Laternen entlang der Speichenstraßen
--   * Parkplätze vor den drei Shops und ein großer Parkplatz in einem freien Sektor
--   * Park mit Teich und Garten mit Pavillon und Picknicktischen in den übrigen Sektoren
--   * viele Bäume, Büsche und Blumen auf den freien Wiesenflächen
-- Reine Optik; keine Spiellogik hängt davon ab. Straßen/Kreisverkehr baut EnvironmentBuilder.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutConfig = require(Shared.Config.LayoutConfig)
local GameConfig = require(Shared.Config.GameConfig)

local EnvironmentBuilder = require(script.Parent.EnvironmentBuilder)
local TruckShopBuilder = require(script.Parent.TruckShopBuilder)
local RobuxStandBuilder = require(script.Parent.RobuxStandBuilder)

local CenterBuilder = {}

local TOP = LayoutConfig.GroundY + 1

local GRASS = Color3.fromRGB(98, 146, 72)
local PAVING = Color3.fromRGB(184, 176, 164)
local PAVING_DARK = Color3.fromRGB(148, 140, 130)
local COBBLE = Color3.fromRGB(170, 160, 146)
local GRAVEL = Color3.fromRGB(196, 182, 150)
local ASPHALT = Color3.fromRGB(62, 64, 68)
local LINE_WHITE = Color3.fromRGB(236, 236, 232)
local WOOD = Color3.fromRGB(128, 88, 56)
local WOOD_DARK = Color3.fromRGB(96, 66, 42)
local SOIL = Color3.fromRGB(86, 62, 44)
local LEAF = { Color3.fromRGB(64, 120, 58), Color3.fromRGB(78, 136, 62), Color3.fromRGB(56, 108, 52) }
local FLOWERS = {
	Color3.fromRGB(226, 72, 84),
	Color3.fromRGB(246, 204, 70),
	Color3.fromRGB(236, 128, 186),
	Color3.fromRGB(150, 104, 214),
	Color3.fromRGB(250, 250, 244),
	Color3.fromRGB(244, 146, 62),
}
local WATER = Color3.fromRGB(70, 140, 176)
local SAND = Color3.fromRGB(204, 186, 140)
local STEEL = Color3.fromRGB(58, 62, 68)
local GLASS = Color3.fromRGB(176, 214, 230)

-- ---------------------------------------------------------------------------------------------
-- Bausteine

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanTouch = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

-- Flache Bodenplatte (nicht kollidierend, damit Fahrzeuge nicht hängen bleiben)
local function flat(parent: Instance, name: string, size: Vector2, cf: CFrame, topY: number, color: Color3, material: Enum.Material): Part
	local p = part(parent, name, Vector3.new(size.X, 0.1, size.Y), cf.Rotation + Vector3.new(cf.X, topY - 0.05, cf.Z), color, material)
	p.CanCollide = false
	p.CanQuery = false
	return p
end

local function disc(parent: Instance, name: string, radius: number, thickness: number, pos: Vector3, topY: number, color: Color3, material: Enum.Material): Part
	return part(parent, name, Vector3.new(thickness, radius * 2, radius * 2), CFrame.new(pos.X, topY - thickness / 2, pos.Z) * CFrame.Angles(0, 0, math.rad(90)), color, material, Enum.PartType.Cylinder)
end

-- Ring aus tangentialen Segmenten (Oberkante topY)
local function annulus(parent: Instance, name: string, inner: number, outer: number, topY: number, color: Color3, material: Enum.Material, segments: number)
	local c = LayoutConfig.MapCenter
	local mid = (inner + outer) / 2
	local segLen = 2 * math.pi * outer / segments + 0.4
	for i = 1, segments do
		local a = (i - 0.5) / segments * math.pi * 2
		local cf = CFrame.new(c.X + math.cos(a) * mid, 0, c.Z + math.sin(a) * mid) * CFrame.Angles(0, -a, 0)
		flat(parent, `{name}{i}`, Vector2.new(outer - inner, segLen), cf, topY, color, material)
	end
end

local function bush(parent: Instance, name: string, pos: Vector3, size: number, rng: Random)
	local b = part(parent, name, Vector3.new(size * 1.3, size, size * 1.2), CFrame.new(pos + Vector3.new(0, size * 0.4, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0), LEAF[rng:NextInteger(1, #LEAF)], Enum.Material.Grass, Enum.PartType.Ball)
	b.CanCollide = false
end

local function flowerPatch(parent: Instance, name: string, pos: Vector3, radius: number, count: number, rng: Random)
	local m = Instance.new("Model")
	m.Name = name
	local color = FLOWERS[rng:NextInteger(1, #FLOWERS)]
	for i = 1, count do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber()) * radius
		local p = pos + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		local stem = part(m, `Leaf{i}`, Vector3.new(0.9, 0.7, 0.9), CFrame.new(p + Vector3.new(0, 0.3, 0)), LEAF[1], Enum.Material.Grass, Enum.PartType.Ball)
		stem.CanCollide = false
		local bloom = part(m, `Bloom{i}`, Vector3.new(0.6, 0.6, 0.6), CFrame.new(p + Vector3.new(0, 0.8, 0)), if rng:NextNumber() < 0.75 then color else FLOWERS[rng:NextInteger(1, #FLOWERS)], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		bloom.CanCollide = false
	end
	m.Parent = parent
end

-- Holzkasten mit Blumen (Länge entlang lokal X)
local function flowerBed(parent: Instance, name: string, cf: CFrame, length: number, depth: number, rng: Random)
	local m = Instance.new("Model")
	m.Name = name
	part(m, "Box", Vector3.new(length, 1.1, depth), cf * CFrame.new(0, 0.55, 0), WOOD, Enum.Material.WoodPlanks)
	part(m, "Soil", Vector3.new(length - 0.5, 0.2, depth - 0.5), cf * CFrame.new(0, 1.1, 0), SOIL, Enum.Material.Ground)
	local n = math.floor(length * depth / 2.2)
	for i = 1, n do
		local p = cf * CFrame.new(rng:NextNumber(-length / 2 + 0.6, length / 2 - 0.6), 1.2, rng:NextNumber(-depth / 2 + 0.6, depth / 2 - 0.6))
		local leaf = part(m, `Leaf{i}`, Vector3.new(1, 0.8, 1), p * CFrame.new(0, 0.3, 0), LEAF[rng:NextInteger(1, #LEAF)], Enum.Material.Grass, Enum.PartType.Ball)
		leaf.CanCollide = false
		local bloom = part(m, `Bloom{i}`, Vector3.new(0.65, 0.65, 0.65), p * CFrame.new(0, 0.85, 0), FLOWERS[rng:NextInteger(1, #FLOWERS)], Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		bloom.CanCollide = false
	end
	m.Parent = parent
end

-- Parkbank, Sitzfläche zeigt nach lokal -Z
local function bench(parent: Instance, name: string, cf: CFrame)
	local m = Instance.new("Model")
	m.Name = name
	part(m, "Seat", Vector3.new(5, 0.3, 1.6), cf * CFrame.new(0, 1.5, 0), WOOD, Enum.Material.Wood)
	part(m, "Back", Vector3.new(5, 1.4, 0.3), cf * CFrame.new(0, 2.3, 0.75), WOOD, Enum.Material.Wood)
	for _, dx in { -2, 2 } do
		part(m, `Leg{dx}`, Vector3.new(0.3, 1.4, 1.4), cf * CFrame.new(dx, 0.7, 0), STEEL, Enum.Material.Metal)
	end
	m.Parent = parent
end

local function picnicTable(parent: Instance, name: string, cf: CFrame)
	local m = Instance.new("Model")
	m.Name = name
	part(m, "Top", Vector3.new(6, 0.3, 2.6), cf * CFrame.new(0, 2.6, 0), WOOD, Enum.Material.WoodPlanks)
	for _, dz in { -2.1, 2.1 } do
		part(m, `Bench{dz}`, Vector3.new(6, 0.25, 1), cf * CFrame.new(0, 1.5, dz), WOOD, Enum.Material.WoodPlanks)
	end
	for _, dx in { -2.4, 2.4 } do
		part(m, `Leg{dx}`, Vector3.new(0.4, 2.5, 4.6), cf * CFrame.new(dx, 1.25, 0), WOOD_DARK, Enum.Material.Wood)
	end
	m.Parent = parent
end

-- Offener Pavillon mit Glasdach (wie im Referenzbild rechts vorne)
local function pavilion(parent: Instance, name: string, cf: CFrame, w: number, d: number, rng: Random)
	local m = Instance.new("Model")
	m.Name = name
	flat(m, "Floor", Vector2.new(w + 2, d + 2), cf, TOP + 0.08, PAVING, Enum.Material.Pavement)
	local h = 9
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			part(m, `Post{sx}{sz}`, Vector3.new(0.8, h, 0.8), cf * CFrame.new(sx * w / 2, h / 2, sz * d / 2), WOOD_DARK, Enum.Material.Wood)
		end
	end
	for _, sz in { -1, 1 } do
		part(m, `Beam{sz}`, Vector3.new(w + 1, 0.6, 0.6), cf * CFrame.new(0, h, sz * d / 2), WOOD_DARK, Enum.Material.Wood)
	end
	for i = -2, 2 do
		part(m, `Rafter{i}`, Vector3.new(0.4, 0.4, d + 1), cf * CFrame.new(i * w / 5, h + 0.4, 0), WOOD, Enum.Material.Wood)
	end
	local roof = part(m, "Roof", Vector3.new(w + 1.6, 0.2, d + 1.6), cf * CFrame.new(0, h + 0.75, 0), GLASS, Enum.Material.Glass)
	roof.Transparency = 0.45
	for i = 1, 2 do
		picnicTable(m, `Table{i}`, cf * CFrame.new((i - 1.5) * w / 2.2, TOP - cf.Y, 0))
	end
	for _, sx in { -1, 1 } do
		flowerBed(m, `Bed{sx}`, cf * CFrame.new(sx * (w / 2 + 2.6), 0, 0) * CFrame.Angles(0, math.rad(90), 0), d, 2, rng)
	end
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------
-- Geometrie: Speichenstraßen, Sektoren, belegte Flächen

-- Speiche: Straßenstück vom Platzrand (tStart) bis zum Kreisverkehr (tEnd) entlang dir
type Spoke = { origin: Vector3, dir: Vector3, tStart: number, tEnd: number }
type Rect = { cf: CFrame, half: Vector2 }

local function plotCFrame(plotId: number): CFrame
	local center = LayoutConfig.MapCenter
	local angle = math.rad(LayoutConfig.PlotAngles[plotId])
	local pos = Vector3.new(center.X + math.cos(angle) * LayoutConfig.PlotRingRadius, TOP, center.Z - math.sin(angle) * LayoutConfig.PlotRingRadius)
	return CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
end

local function flat2(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end

-- erster Schnitt (von außen kommend) einer Speiche mit dem Kreis um die Mitte
local function hitT(origin: Vector3, dir: Vector3, radius: number): number
	local c = LayoutConfig.MapCenter
	local o = flat2(origin) - Vector2.new(c.X, c.Z)
	local d = flat2(dir).Unit
	local b = o:Dot(d)
	local disc0 = b * b - (o:Dot(o) - radius * radius)
	return -b - math.sqrt(math.max(disc0, 0))
end

local spokes: { Spoke } = {}
for plotId = 1, GameConfig.MaxPlots do
	local cf = plotCFrame(plotId)
	local origin = (cf * CFrame.new(LayoutConfig.DoorCenterX, 0, 0)).Position
	local dir = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
	table.insert(spokes, {
		origin = origin,
		dir = dir,
		tStart = hitT(origin, dir, LayoutConfig.CenterPlazaRadius + 20),
		tEnd = hitT(origin, dir, LayoutConfig.RoundaboutOuter - 4),
	})
end

-- Abstand zur nächsten Speichenstraße (nur das echte Straßenstück)
local function spokeDistance(p: Vector3): number
	local best = math.huge
	for _, s in spokes do
		local rel = flat2(p - s.origin)
		local d = flat2(s.dir)
		local along = math.clamp(rel:Dot(d), s.tStart, s.tEnd)
		best = math.min(best, (rel - d * along).Magnitude)
	end
	return best
end

local rects: { Rect } = {}
local function occupy(cf: CFrame, size: Vector2, margin: number)
	table.insert(rects, { cf = cf, half = size / 2 + Vector2.new(margin, margin) })
end
-- `ignore` = Mittelpunkt einer Fläche, die nicht zählen soll (Zaun am früheren Windrad, D-127)
local function inRect(p: Vector3, ignore: Vector3?): boolean
	for _, r in rects do
		if ignore and r.cf.Position == ignore then
			continue
		end
		local l = r.cf:PointToObjectSpace(Vector3.new(p.X, r.cf.Y, p.Z))
		if math.abs(l.X) <= r.half.X and math.abs(l.Z) <= r.half.Y then
			return true
		end
	end
	return false
end

-- Frei für Deko (nicht auf Straße, Kreisverkehr, Promenade, belegter Fläche, außerhalb des Zauns)
local function isFree(p: Vector3, margin: number): boolean
	local cfg = LayoutConfig
	local c = cfg.MapCenter
	local r = flat2(p - c).Magnitude
	if r < cfg.Center.PromenadeOuter + margin or r > cfg.Center.FenceRadius - margin then
		return false
	end
	if spokeDistance(p) < cfg.RoadWidth / 2 + cfg.Center.SidewalkWidth + margin then
		return false
	end
	return not inRect(p)
end

-- Sektorrahmen: Ursprung Platzmitte, LookVector = Richtung des Sektors (Grad wie PlotAngles)
local function sectorFrame(deg: number): CFrame
	local c = LayoutConfig.MapCenter
	local a = math.rad(deg)
	local base = Vector3.new(c.X, TOP, c.Z)
	return CFrame.lookAt(base, base + Vector3.new(math.cos(a), 0, -math.sin(a)))
end

-- Freie Breite zwischen den beiden Straßen eines Sektors in Entfernung r (seitliche Koordinaten
-- im Sektorrahmen, Straßenkante inkl. Gehweg)
local function sectorSpan(frame: CFrame, r: number, margin: number?): (number, number)
	local f, right = flat2(frame.LookVector), flat2(frame.RightVector)
	local o = flat2(frame.Position)
	local lo, hi = -math.huge, math.huge
	for _, s in spokes do
		local d = flat2(s.dir)
		local denom = f:Dot(d)
		local t = if math.abs(denom) > 0.05 then (r - f:Dot(flat2(s.origin) - o)) / denom else math.huge
		if t >= s.tStart and t <= s.tEnd then
			local p = flat2(s.origin) + d * t
			local lat = right:Dot(p - o)
			local edge = LayoutConfig.RoadWidth / 2 + LayoutConfig.Center.SidewalkWidth + (margin or 3)
			if lat > 0 then
				hi = math.min(hi, lat - edge)
			else
				lo = math.max(lo, lat + edge)
			end
		end
	end
	return lo, hi
end

-- ---------------------------------------------------------------------------------------------
-- Teile der Mitte

-- Innenkanten der Gehwege links und rechts im Sektor bei Radius r, exakt senkrecht zur Speiche
-- gemessen (sectorSpan misst seitlich und rechnet mit Sicherheitsabstand). Liefert auch die
-- Richtung der jeweiligen Speiche.
local function sidewalkSpan(frame: CFrame, r: number): (number, number, Vector2, Vector2)
	local f, right = flat2(frame.LookVector), flat2(frame.RightVector)
	local o = flat2(frame.Position)
	local lo, hi = -math.huge, math.huge
	local loDir = Vector2.new(0, 0)
	local hiDir = Vector2.new(0, 0)
	for _, s in spokes do
		local d = flat2(s.dir)
		local denom = f:Dot(d)
		local t = if math.abs(denom) > 0.05 then (r - f:Dot(flat2(s.origin) - o)) / denom else math.huge
		if t >= s.tStart and t <= s.tEnd then
			local p = flat2(s.origin) + d * t
			local lat = right:Dot(p - o)
			local n = Vector2.new(-d.Y, d.X)
			local edge = (LayoutConfig.RoadWidth / 2 + LayoutConfig.Center.SidewalkWidth) / math.max(math.abs(right:Dot(n)), 0.2)
			if lat > 0 then
				if lat - edge < hi then
					hi, hiDir = lat - edge, d
				end
			elseif lat + edge > lo then
				lo, loDir = lat + edge, d
			end
		end
	end
	return lo, hi, loDir, hiDir
end

-- Flaches rechtwinkliges Dreieck (WedgePart liegend): rechter Winkel bei c, Katheten c→a und c→b
local function flatTriangle(parent: Instance, name: string, c: Vector3, a: Vector3, b: Vector3, topY: number, color: Color3, material: Enum.Material): BasePart?
	local u, v = a - c, b - c
	local la, lb = u.Magnitude, v.Magnitude
	if la < 0.05 or lb < 0.05 then
		return nil
	end
	u, v = u.Unit, v.Unit
	-- WedgePart: rechter Winkel bei lokal (-Y/2, +Z/2), Kathete nach -Z und nach +Y
	local zAxis, yAxis = -u, v
	local center = c + u * (la / 2) + v * (lb / 2)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Anchored = true
	w.CanTouch = false
	w.CanCollide = false
	w.CanQuery = false
	w.Size = Vector3.new(0.1, lb, la)
	w.CFrame = CFrame.fromMatrix(Vector3.new(center.X, topY - 0.05, center.Z), yAxis:Cross(zAxis), yAxis, zAxis)
	w.Color = color
	w.Material = material
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = parent
	return w
end

-- Shop-Parkplatz (Felix 2026-10-27): reicht von Gehweg zu Gehweg, von der Promenade bis vor den
-- Vorplatz des Shops; eine Reihe großer Lücken vor dem Shop, davor die Fahrgasse. Je Seite eine
-- Einfahrt über den Gehweg zur Straße. Keine Deko auf der Fläche.
type ShopLotSpec = { frame: CFrame, rIn: number, rOut: number }
local function shopLotSpec(shop: any): ShopLotSpec
	local cc = LayoutConfig.Center
	local deg = shop.SectorAngle
	local frame = sectorFrame(deg)
	local front = frame.LookVector:Dot(Vector3.new(shop.Offset.X, 0, shop.Offset.Y)) - shop.Size.Z / 2
	return { frame = frame, rIn = cc.PromenadeOuter + 0.5, rOut = front - 8 }
end

-- Einfahrt über den Gehweg: Breite entlang der Straße
local DRIVEWAY_WIDTH = 18

-- Mitte der Fahrgasse (radial), dort liegen die Einfahrten
local function shopLotAisle(spec: ShopLotSpec): number
	return (spec.rIn + spec.rOut - LayoutConfig.Center.StallDepth) / 2
end

-- base: ungekürzte Einfahrt, liegt unter dem Pflaster und füllt bis an den runden Promenadenrand
type Driveway = { cf: CFrame, size: Vector2, base: CFrame? }

-- Einfahrten über den Gehweg bei Radius d im Sektor: Mitte auf der Gehweg-Innenkante, quer zum
-- Gehweg bis an die Fahrbahn, entlang der Straße DRIVEWAY_WIDTH breit. sides: -1 links, 1 rechts.
local function drivewaysAt(frame: CFrame, d: number, sides: { number }): { Driveway }
	local lo, hi, loDir, hiDir = sidewalkSpan(frame, d)
	local out = {}
	for _, sgn in sides do
		local x = if sgn < 0 then lo else hi
		local dir = if sgn < 0 then loDir else hiDir
		if dir.Magnitude > 0.5 then
			local p = (frame * CFrame.new(x, 0, -d)).Position
			local n = Vector2.new(-dir.Y, dir.X)
			if n:Dot(flat2(frame.RightVector)) * sgn < 0 then
				n = -n
			end
			local n3 = Vector3.new(n.X, 0, n.Y)
			local depth = LayoutConfig.Center.SidewalkWidth + 0.6
			local center = p + n3 * (depth / 2 - 0.3)
			-- Nicht über das Gehwegende in die Promenade ragen (sonst Asphalt-Kerbe im Pflaster):
			-- beide inneren Ecken müssen außerhalb des Promenadenrands bleiben.
			local dir3 = Vector3.new(dir.X, 0, dir.Y)
			local reach = math.huge
			for _, side in { -1, 1 } do
				local corner = center + n3 * (side * depth / 2)
				reach = math.min(reach, hitT(corner, dir3, LayoutConfig.Center.PromenadeOuter))
			end
			local excess = DRIVEWAY_WIDTH / 2 - reach
			local base: CFrame? = nil
			if excess > 0 then
				base = CFrame.lookAt(center, center + dir3)
				center -= dir3 * excess
			end
			local cf = CFrame.lookAt(center, center + dir3)
			table.insert(out, { cf = cf, size = Vector2.new(depth, DRIVEWAY_WIDTH), base = base })
		end
	end
	return out
end

local function shopLotDriveways(spec: ShopLotSpec): { Driveway }
	return drivewaysAt(spec.frame, shopLotAisle(spec), { -1, 1 })
end

-- Bogen des Vorfelds: Punkte (x, d) auf dem Promenadenrand zwischen den beiden Gehwegkanten
type ApronGeometry = { arc: { Vector2 }, dMin: number }
local function apronGeometry(spec: ShopLotSpec): ApronGeometry
	local cc = LayoutConfig.Center
	local R = cc.PromenadeOuter - 0.8
	local loIn, hiIn = sidewalkSpan(spec.frame, spec.rIn)
	local loOut, hiOut = sidewalkSpan(spec.frame, spec.rOut)
	local depth = spec.rOut - spec.rIn
	local slopeLo = (loIn - loOut) / depth
	local slopeHi = (hiOut - hiIn) / depth
	local function lineLo(d: number): number
		return loIn + slopeLo * (spec.rIn - d)
	end
	local function lineHi(d: number): number
		return hiIn - slopeHi * (spec.rIn - d)
	end
	-- Schnitt Gehwegkante / Kreis per Bisektion
	local function meet(line: (number) -> number): number
		local a, b = 0, spec.rIn
		for _ = 1, 40 do
			local m = (a + b) / 2
			if line(m) ^ 2 + m * m > R * R then
				b = m
			else
				a = m
			end
		end
		return (a + b) / 2
	end
	local dLo, dHi = meet(lineLo), meet(lineHi)
	local xLo, xHi = lineLo(dLo), lineHi(dHi)
	local thLo, thHi = math.atan2(xLo, dLo), math.atan2(xHi, dHi)
	local steps = math.max(4, math.ceil(math.abs(thHi - thLo) / math.rad(1.5)))
	local arc = {}
	for k = 0, steps do
		local th = thLo + (thHi - thLo) * k / steps
		table.insert(arc, Vector2.new(math.sin(th) * R, math.cos(th) * R))
	end
	return { arc = arc, dMin = math.min(dLo, dHi, R * math.cos(math.max(math.abs(thLo), math.abs(thHi)))) }
end

local function occupyShopLot(spec: ShopLotSpec)
	local loIn, hiIn = sidewalkSpan(spec.frame, spec.rIn)
	local loOut, hiOut = sidewalkSpan(spec.frame, spec.rOut)
	local lo, hi = math.min(loIn, loOut), math.max(hiIn, hiOut)
	local depth = spec.rOut - spec.rIn
	occupy(spec.frame * CFrame.new((lo + hi) / 2, 0, -(spec.rIn + depth / 2)), Vector2.new(hi - lo, depth), 1)
	-- Vorfeld bis zur Promenade: keine Bänke/Beete dazwischen
	local apronDepth = spec.rIn - apronGeometry(spec).dMin
	occupy(spec.frame * CFrame.new((loIn + hiIn) / 2, 0, -(spec.rIn - apronDepth / 2)), Vector2.new(hiIn - loIn, apronDepth), 1)
	for _, dw in shopLotDriveways(spec) do
		occupy(dw.cf, dw.size, 1)
	end
end

local function shopLot(parent: Instance, name: string, spec: ShopLotSpec)
	local cc = LayoutConfig.Center
	local m = Instance.new("Model")
	m.Name = name
	local frame = spec.frame
	local function at(x: number, d: number): Vector3
		return (frame * CFrame.new(x, 0, -d)).Position
	end
	local loIn, hiIn = sidewalkSpan(frame, spec.rIn)
	local loOut, hiOut = sidewalkSpan(frame, spec.rOut)
	local depth = spec.rOut - spec.rIn
	-- Mittelfläche (Breite an der schmalsten Stelle), Dreiecke bis genau an die Gehwegkanten
	local mLo, mHi = math.max(loIn, loOut), math.min(hiIn, hiOut)
	flat(m, "Asphalt", Vector2.new(mHi - mLo, depth), frame * CFrame.new((mLo + mHi) / 2, 0, -(spec.rIn + depth / 2)), TOP + 0.06, ASPHALT, Enum.Material.Asphalt)
	local wideR = if loOut < loIn then spec.rOut else spec.rIn
	local narrowR = if wideR == spec.rOut then spec.rIn else spec.rOut
	flatTriangle(m, "Edge1", at(mLo, wideR), at(mLo, narrowR), at(math.min(loIn, loOut), wideR), TOP + 0.06, ASPHALT, Enum.Material.Asphalt)
	wideR = if hiOut > hiIn then spec.rOut else spec.rIn
	narrowR = if wideR == spec.rOut then spec.rIn else spec.rOut
	flatTriangle(m, "Edge2", at(mHi, wideR), at(mHi, narrowR), at(math.max(hiIn, hiOut), wideR), TOP + 0.06, ASPHALT, Enum.Material.Asphalt)
	-- Einfahrten über den Gehweg (liegen knapp über dem Gehweg, unter der Fahrbahn)
	for k, dw in shopLotDriveways(spec) do
		flat(m, `Driveway{k}`, dw.size, dw.cf, TOP + 0.07, ASPHALT, Enum.Material.Asphalt)
		local base = dw.base
		if base then
			-- wie das Vorfeld knapp unter dem Pflaster: runde Kante, kein Grasdreieck
			flat(m, `DrivewayBase{k}`, dw.size, base, TOP + 0.035, ASPHALT, Enum.Material.Asphalt)
		end
	end
	-- Vorfeld bis an den runden Rand der Promenade (Felix 2026-10-27: kein Gras, runde statt
	-- eckige Kante): Fläche zwischen den Gehwegkanten, der Parkplatzkante und dem Kreisbogen,
	-- exakt aus Rechtecken und Dreiecken. Liegt knapp unter dem Pflaster.
	local ap = apronGeometry(spec)
	local yA = TOP + 0.035
	local pts = ap.arc
	for k = 1, #pts - 1 do
		local A, B = pts[k], pts[k + 1]
		local dHi = math.max(A.Y, B.Y)
		if spec.rIn - dHi > 0.01 then
			flat(m, `Apron{k}`, Vector2.new(B.X - A.X + 0.01, spec.rIn - dHi + 0.05), frame * CFrame.new((A.X + B.X) / 2, 0, -(dHi + spec.rIn) / 2), yA, ASPHALT, Enum.Material.Asphalt)
		end
		local hiP = if A.Y > B.Y then A else B
		local loP = if A.Y > B.Y then B else A
		flatTriangle(m, `ApronTri{k}`, at(loP.X, hiP.Y), at(hiP.X, hiP.Y), at(loP.X, loP.Y), yA, ASPHALT, Enum.Material.Asphalt)
	end
	-- Keile entlang der Gehwegkanten (zwischen Bogenende und Parkplatzecke)
	flatTriangle(m, "ApronEdge1", at(pts[1].X, spec.rIn), at(loIn, spec.rIn), at(pts[1].X, pts[1].Y), yA, ASPHALT, Enum.Material.Asphalt)
	flatTriangle(m, "ApronEdge2", at(pts[#pts].X, spec.rIn), at(hiIn, spec.rIn), at(pts[#pts].X, pts[#pts].Y), yA, ASPHALT, Enum.Material.Asphalt)
	-- Lückenreihe vor dem Shop (Fahrzeugfront zum Shop), an den Enden Platz zum Einbiegen
	local rowIn = spec.rOut - cc.StallDepth
	local lo, hi = sidewalkSpan(frame, rowIn)
	local stalls = math.min(cc.ShopLotStalls, math.floor((hi - lo - 16) / cc.StallWidth))
	local width = stalls * cc.StallWidth
	local mid = (lo + hi) / 2
	for i = 0, stalls do
		local lx = mid - width / 2 + i * cc.StallWidth
		flat(m, `Line{i}`, Vector2.new(0.4, cc.StallDepth - 1), frame * CFrame.new(lx, 0, -(rowIn + cc.StallDepth / 2 - 0.3)), TOP + 0.08, LINE_WHITE, Enum.Material.SmoothPlastic)
	end
	flat(m, "RowLine", Vector2.new(width, 0.4), frame * CFrame.new(mid, 0, -(spec.rOut - 0.4)), TOP + 0.08, LINE_WHITE, Enum.Material.SmoothPlastic)
	-- Unsichtbare Marken je Lücke (Mitte auf der Fahrbahn, Blick zum Shop): Startplätze der
	-- Starterautos vor dem Autohaus (D-090)
	for i = 1, stalls do
		local lx = mid - width / 2 + (i - 0.5) * cc.StallWidth
		local p = (frame * CFrame.new(lx, 0, -(rowIn + cc.StallDepth / 2))).Position
		local spot = Instance.new("Part")
		spot.Name = `StallSpot{i}`
		spot.Anchored = true
		spot.CanCollide = false
		spot.CanQuery = false
		spot.CanTouch = false
		spot.Transparency = 1
		spot.Size = Vector3.new(1, 0.2, 1)
		spot.CFrame = CFrame.new(Vector3.new(p.X, TOP + 0.08, p.Z)) * frame.Rotation
		spot.Parent = m
	end
	-- Pfeile in der Fahrgasse (nur Orientierung)
	for j, ax in { mid - width / 4, mid + width / 4 } do
		local arrow = flat(m, `Arrow{j}`, Vector2.new(5, 1.4), frame * CFrame.new(ax, 0, -shopLotAisle(spec)), TOP + 0.08, LINE_WHITE, Enum.Material.SmoothPlastic)
		arrow.Transparency = 0.2
	end
	m.Parent = parent
end

local function promenade(parent: Instance, rng: Random)
	local cfg = LayoutConfig
	local cc = cfg.Center
	local c = cfg.MapCenter
	local folder = Instance.new("Folder")
	folder.Name = "Promenade"
	folder.Parent = parent
	-- Promenade als zwei runde Flächen statt überlappender Stücke (BUG-015: Flackern, Spalt am
	-- Kreisel): dunkle Kante unten, Pflaster darüber; der Kreisel (TOP+0.06) liegt obendrauf.
	local c3 = Vector3.new(c.X, 0, c.Z)
	disc(folder, "Edge", cc.PromenadeOuter + 0.4, 0.1, c3, TOP + 0.015, PAVING_DARK, Enum.Material.Concrete).CanCollide = false
	disc(folder, "Ring", cc.PromenadeOuter - 0.6, 0.1, c3, TOP + 0.04, COBBLE, Enum.Material.Cobblestone).CanCollide = false
	-- Sitzecke je Sektor (D-061): nur in der Sektormitte am äußeren Rand, denn an den Ein- und
	-- Ausfahrten fahren die Anhänger der Lastzüge über die Promenade. Zwei Bänke mit Blick ins
	-- Grüne, Laternen außen, Blumenbeete dahinter auf der Wiese; die Mitte bleibt als Durchgang frei.
	local center = Vector3.new(c.X, TOP, c.Z)
	local rBench = cc.PromenadeOuter - cc.RestSpotInset
	local function onRing(angle: number, r: number): CFrame
		local p = Vector3.new(c.X + math.cos(angle) * r, TOP, c.Z + math.sin(angle) * r)
		return CFrame.lookAt(p, center)
	end
	for i = 1, GameConfig.MaxPlots do
		local frame = sectorFrame(cfg.PlotAngles[i] + 30)
		local lo, hi = sectorSpan(frame, rBench * 0.9)
		local mid = (frame * CFrame.new((lo + hi) / 2, 0, -math.sqrt(math.max(rBench ^ 2 - ((lo + hi) / 2) ^ 2, 0)))).Position
		local a0 = math.atan2(mid.Z - c.Z, mid.X - c.X)
		for _, side in { -1, 1 } do
			local tag = `{i}{if side > 0 then "R" else "L"}`
			local benchCF = onRing(a0 + side * cc.RestSpotSpread / rBench, rBench)
			if not inRect(benchCF.Position) then
				bench(folder, `Bench{tag}`, benchCF * CFrame.Angles(0, math.rad(180), 0))
			end
			local lampCF = onRing(a0 + side * cc.RestSpotLampSpread / rBench, cc.PromenadeOuter - 1)
			if not inRect(lampCF.Position) then
				EnvironmentBuilder.streetLamp(folder, `Lamp{tag}`, lampCF)
			end
			local rBed = cc.PromenadeOuter + 4
			local bedCF = onRing(a0 + side * (cc.RestSpotSpread + 0.5) / rBed, rBed)
			if not inRect(bedCF.Position) then
				flowerBed(folder, `Bed{tag}`, bedCF, 6, 2.4, rng)
				occupy(bedCF, Vector2.new(6, 2.4), 2)
			end
		end
	end
end

-- Gehwege und Laternen entlang der Speichen innerhalb des Platzes
local function sidewalks(parent: Instance)
	local cfg = LayoutConfig
	local c = cfg.MapCenter
	local folder = Instance.new("Folder")
	folder.Name = "Sidewalks"
	folder.Parent = parent
	local w = cfg.Center.SidewalkWidth
	for i, s in spokes do
		local d = s.dir
		-- t-Bereich: vom Platzrand bis zur Promenade
		-- Beginn genau am geraden Ende der Zufahrt (PlotBuilder), sonst bleibt ein Spalt (Felix 2026-10-27)
		local t0, t1 = cfg.PlotRingRadius - cfg.CenterPlazaRadius - 0.5, hitT(s.origin, d, cfg.Center.PromenadeOuter)
		local len = t1 - t0
		local mid = s.origin + d * ((t0 + t1) / 2)
		local cf = CFrame.lookAt(mid, mid + d)
		for _, side in { -1, 1 } do
			flat(folder, `Walk{i}{side}`, Vector2.new(w, len), cf * CFrame.new(side * (cfg.RoadWidth / 2 + w / 2), 0, 0), TOP + 0.03, PAVING, Enum.Material.Pavement)
			local count = math.floor(len / 34)
			for k = 1, count do
				local z = -len / 2 + (k - 0.5) * (len / count) + (if side > 0 then 8 else -8)
				local lampCF = cf * CFrame.new(side * (cfg.RoadWidth / 2 + w - 1), 0, z)
				-- nicht im Bereich, über den die Anhänger beim Abbiegen fahren (D-061)
				if flat2(lampCF.Position - c).Magnitude >= cfg.Center.PromenadeOuter + cfg.Center.SidewalkLampStart and not inRect(lampCF.Position) then
					EnvironmentBuilder.streetLamp(folder, `Lamp{i}{side}{k}`, lampCF * CFrame.Angles(0, math.rad(if side > 0 then 90 else -90), 0))
				end
			end
		end
	end
end

local function fence(parent: Instance)
	local cfg = LayoutConfig
	local c = cfg.MapCenter
	local folder = Instance.new("Folder")
	folder.Name = "Fence"
	folder.Parent = parent
	local R = cfg.Center.FenceRadius
	local segLen = 8
	local segments = math.floor(2 * math.pi * R / segLen)
	-- Windrad ist weg (D-127): der Zaun läuft dort durch, für Deko bleibt die Fläche gesperrt
	local mill = Vector3.new(c.X + cfg.Environment.Windmill.X, TOP, c.Z + cfg.Environment.Windmill.Y)
	for i = 1, segments do
		local a = (i - 0.5) / segments * math.pi * 2
		local p = Vector3.new(c.X + math.cos(a) * R, TOP, c.Z + math.sin(a) * R)
		if spokeDistance(p) < cfg.RoadWidth / 2 + cfg.Center.SidewalkWidth + 2 or inRect(p, mill) then
			continue
		end
		local cf = CFrame.new(p) * CFrame.Angles(0, -a, 0)
		part(folder, `Post{i}`, Vector3.new(0.6, 3.2, 0.6), cf * CFrame.new(0, 1.6, -segLen / 2), WOOD_DARK, Enum.Material.Wood)
		for k, y in { 1.2, 2.5 } do
			part(folder, `Rail{i}_{k}`, Vector3.new(0.3, 0.4, segLen), cf * CFrame.new(0, y, 0), WOOD, Enum.Material.Wood)
		end
	end
end

-- Teich mit Sandufer, Steinen, Schilf und Bänken
local function pond(parent: Instance, name: string, pos: Vector3, radius: number, rng: Random)
	local m = Instance.new("Model")
	m.Name = name
	disc(m, "Shore", radius + 3, 0.12, pos, TOP + 0.06, SAND, Enum.Material.Sand).CanCollide = false
	local water = disc(m, "Water", radius, 0.12, pos, TOP + 0.1, WATER, Enum.Material.Glass)
	water.Transparency = 0.2
	water.Reflectance = 0.15
	water.CanCollide = false
	for i = 1, 9 do
		local a = rng:NextNumber(0, math.pi * 2)
		EnvironmentBuilder.boulder(m, `Stone{i}`, pos + Vector3.new(math.cos(a) * (radius + 2), TOP, math.sin(a) * (radius + 2)) - Vector3.new(0, pos.Y, 0), rng:NextNumber(1.2, 2.6), rng)
	end
	for i = 1, 14 do
		local a = rng:NextNumber(0, math.pi * 2)
		local p = pos + Vector3.new(math.cos(a) * (radius - 1), 0, math.sin(a) * (radius - 1))
		local reed = part(m, `Reed{i}`, Vector3.new(0.25, rng:NextNumber(2, 3.4), 0.25), CFrame.new(p.X, TOP + 1.2, p.Z) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.2, 0.2)), LEAF[3], Enum.Material.Grass)
		reed.CanCollide = false
	end
	for i, a in { 0.6, 2.4, 4.4 } do
		local p = pos + Vector3.new(math.cos(a) * (radius + 6), 0, math.sin(a) * (radius + 6))
		bench(m, `Bench{i}`, CFrame.lookAt(Vector3.new(p.X, TOP, p.Z), Vector3.new(pos.X, TOP, pos.Z)) * CFrame.Angles(0, math.rad(180), 0))
	end
	m.Parent = parent
	occupy(CFrame.new(pos.X, TOP, pos.Z), Vector2.new(radius * 2 + 16, radius * 2 + 16), 0)
end

-- Kiesweg von der Promenade nach außen bis zu einem Ziel
local function path(parent: Instance, name: string, from: Vector3, to: Vector3)
	local mid = (from + to) / 2
	local len = (Vector3.new(to.X, 0, to.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude
	flat(parent, name, Vector2.new(5, len), CFrame.lookAt(Vector3.new(mid.X, TOP, mid.Z), Vector3.new(to.X, TOP, to.Z)), TOP + 0.03, GRAVEL, Enum.Material.Pebble)
end

-- Großer Parkplatz (D-073, Felix 2026-10-28: „die zwei einzelnen Parkplätze zu einem großen mit
-- zwei großen Einfahrten“): eine zusammenhängende Asphaltfläche, die parallel zu den Gehwegen
-- (Grünstreifen BIG_LOT_MARGIN) verläuft, außen vor dem Zaun endet und die Hütte ausspart. Darin
-- vier Lückenreihen mit zwei Fahrgassen; die beiden Mittelreihen enden vor dem Rand, damit beide
-- Gassen verbunden sind. Je Straße eine große Einfahrt (BIG_LOT_ENTRY breit) auf Höhe einer Gasse.
local BIG_LOT_MARGIN = 8
local BIG_LOT_ENTRY = 24
type BigLotBand = { d0: number, d1: number, L0: number, L1: number, H0: number, H1: number }
type BigLotRow = { d0: number, d1: number, lo: number, hi: number, stalls: number, backD: number? }
type BigLotPlan = { frame: CFrame, inner: number, outer: number, bands: { BigLotBand }, rows: { BigLotRow }, aisles: { number }, entries: { Driveway } }
local function bigLotPlan(): BigLotPlan
	local cfg = LayoutConfig
	local cc = cfg.Center
	local c = cfg.MapCenter
	local frame = sectorFrame(cc.BigLotAngle)
	local inner = cc.PromenadeOuter + 10
	local outer = inner + 2 * (2 * cc.StallDepth + cc.LotAisle)
	-- Fläche bleibt mindestens 6 Studs innerhalb des Zauns (Kreisbogen, je Höhe d)
	local fenceR = cc.FenceRadius - 6
	local CAB = 14 -- halbe Hütte (12) + Abstand
	-- Hütten: seitliche Lage x und radialer Bereich d0..d1 der Aussparung. Endet die Aussparung
	-- knapp vor dem Rand der Fläche, reicht sie bis über den Rand (sonst bleibt dort ein dünner
	-- Streifen, der an der Hütte vorbei bis zur Straße läuft).
	local cabins = {}
	for _, pos in cfg.Environment.Cabins do
		local rel = Vector3.new(c.X + pos.X, TOP, c.Z + pos.Y) - frame.Position
		local x: number = rel:Dot(frame.RightVector)
		local y: number = rel:Dot(frame.LookVector)
		local d0, d1 = y - CAB, y + CAB
		if d0 - inner < 4 then
			d0 = inner - 1
		end
		if outer - d1 < 4 then
			d1 = outer + 1
		end
		table.insert(cabins, { X = x, Y = y, d0 = d0, d1 = d1 })
	end
	-- Kanten der Fläche bei d; cabinD entscheidet, welche Hütten-Aussparung gilt
	local function edges(d: number, cabinD: number): (number, number)
		local lo, hi = sidewalkSpan(frame, d)
		local xMax = math.sqrt(math.max(fenceR ^ 2 - d ^ 2, 0))
		local L, H = math.max(lo + BIG_LOT_MARGIN, -xMax), math.min(hi - BIG_LOT_MARGIN, xMax)
		for _, cab in cabins do
			if cabinD > cab.d0 and cabinD < cab.d1 and cab.X + CAB > L and cab.X - CAB < H then
				if cab.X > (L + H) / 2 then
					H = math.min(H, cab.X - CAB)
				else
					L = math.max(L, cab.X + CAB)
				end
			end
		end
		return L, H
	end
	-- Bänder alle 4 Studs (der Zaunbogen wird so als Sehnen angenähert, die innerhalb bleiben)
	-- plus Knickstellen an der Hütten-Aussparung
	local cuts = {}
	local steps = math.ceil((outer - inner) / 4)
	for i = 0, steps do
		table.insert(cuts, inner + (outer - inner) * i / steps)
	end
	for _, cab in cabins do
		for _, d in { cab.d0, cab.d1 } do
			if d > inner and d < outer then
				table.insert(cuts, d)
			end
		end
	end
	table.sort(cuts)
	local bands = {}
	for i = 1, #cuts - 1 do
		local d0, d1 = cuts[i], cuts[i + 1]
		if d1 - d0 > 0.01 then
			local dm = (d0 + d1) / 2
			local L0, H0 = edges(d0, dm)
			local L1, H1 = edges(d1, dm)
			table.insert(bands, { d0 = d0, d1 = d1, L0 = L0, L1 = L1, H0 = H0, H1 = H1 })
		end
	end
	-- Reihen: außen-innen je Block: Reihe, Gasse, Reihe
	local rows, aisles = {}, {}
	local sd, ai = cc.StallDepth, cc.LotAisle
	local spans = {
		{ inner, inner + sd, 1, inner },
		{ inner + sd + ai, inner + 2 * sd + ai, 13, nil },
		{ inner + 2 * sd + ai, inner + 3 * sd + ai, 13, nil },
		{ inner + 3 * sd + 2 * ai, outer, 1, outer },
	}
	aisles = { inner + sd + ai / 2, inner + 3 * sd + 1.5 * ai }
	for _, sp in spans do
		local d0, d1, endGap = sp[1], sp[2], sp[3]
		local lo, hi = -math.huge, math.huge
		for d = d0, d1, 1 do
			local L, H = edges(d, d)
			lo, hi = math.max(lo, L), math.min(hi, H)
		end
		lo, hi = lo + endGap, hi - endGap
		local stalls = math.floor((hi - lo) / cc.StallWidth)
		if stalls >= 1 then
			local mid = (lo + hi) / 2
			local w = stalls * cc.StallWidth
			table.insert(rows, { d0 = d0, d1 = d1, lo = mid - w / 2, hi = mid + w / 2, stalls = stalls, backD = sp[4] })
		end
	end
	-- Einfahrten: links auf Höhe der inneren Gasse, rechts auf Höhe der äußeren
	local entries = {}
	for k, sgn in { -1, 1 } do
		local d = aisles[k]
		local lo, hi, loDir, hiDir = sidewalkSpan(frame, d)
		local x = if sgn < 0 then lo else hi
		local dir = if sgn < 0 then loDir else hiDir
		if dir.Magnitude > 0.5 then
			local n = Vector2.new(-dir.Y, dir.X)
			if n:Dot(flat2(frame.RightVector)) * sgn < 0 then
				n = -n
			end
			local n3 = Vector3.new(n.X, 0, n.Y)
			local dir3 = Vector3.new(dir.X, 0, dir.Y)
			-- Grünstreifen senkrecht gemessen
			local mPerp = BIG_LOT_MARGIN * math.abs(flat2(frame.RightVector):Dot(n))
			local sw = cc.SidewalkWidth
			local depth = mPerp + sw + 1.2
			local p = (frame * CFrame.new(x, 0, -d)).Position
			local center = p + n3 * ((sw + 0.3 - mPerp - 0.9) / 2)
			table.insert(entries, { cf = CFrame.lookAt(center, center + dir3), size = Vector2.new(depth, BIG_LOT_ENTRY) })
		end
	end
	return { frame = frame, inner = inner, outer = outer, bands = bands, rows = rows, aisles = aisles, entries = entries }
end

local function occupyBigLot()
	local plan = bigLotPlan()
	for _, b in plan.bands do
		local lo, hi = math.min(b.L0, b.L1), math.max(b.H0, b.H1)
		occupy(plan.frame * CFrame.new((lo + hi) / 2, 0, -(b.d0 + b.d1) / 2), Vector2.new(hi - lo, b.d1 - b.d0), 2)
	end
	for _, e in plan.entries do
		occupy(e.cf, e.size, 1)
	end
end

function CenterBuilder.build(parent: Instance): Folder
	local cfg = LayoutConfig
	local cc = cfg.Center
	local c = cfg.MapCenter
	local rng = Random.new(cc.Seed)
	local folder = Instance.new("Folder")
	folder.Name = "CenterArea"
	table.clear(rects)

	-- Wiese über der alten Pflasterfläche
	-- Wiese: die Platzfläche selbst ist grün (PlotBuilder.buildCenterPlaceholder, BUG-015)

	-- Belegte Flächen: Shops (Eingang zur Mitte), Hütten, Wahrzeichen
	for _, shop in { cfg.EquipmentShop, cfg.MachineShop, cfg.VehicleShop } do
		local pos = Vector3.new(c.X + shop.Offset.X, TOP, c.Z + shop.Offset.Y)
		local sector = (shop :: any).SectorAngle
		local cf = if typeof(sector) == "number"
			then CFrame.lookAt(pos, pos - sectorFrame(sector).LookVector)
			else CFrame.lookAt(pos, Vector3.new(c.X, TOP, c.Z))
		occupy(cf, Vector2.new(shop.Size.X, shop.Size.Z), 8) -- Rand 8: Kiefernkronen (Radius bis 6,6) sonst in der Wand
		-- Vorplatz mit Blumenkästen links und rechts vom Eingang
		local front = cf * CFrame.new(0, 0, -shop.Size.Z / 2 - 4)
		flat(folder, "Forecourt", Vector2.new(shop.Size.X, 8), front, TOP + 0.04, PAVING, Enum.Material.Pavement)
		for _, sx in { -1, 1 } do
			flowerBed(folder, "ShopBed", front * CFrame.new(sx * (shop.Size.X / 2 - 4), 0, 1), 6, 2, rng)
		end
		occupy(front, Vector2.new(shop.Size.X, 8), 1)
	end
	-- Shop-Parkplätze zuerst belegen, damit Promenaden-Deko, Alleebäume und Zaun sie aussparen
	local shopLots: { ShopLotSpec } = {}
	for _, shop in { cfg.EquipmentShop, cfg.MachineShop, cfg.VehicleShop } do
		local spec = shopLotSpec(shop)
		occupyShopLot(spec)
		table.insert(shopLots, spec)
	end
	-- Zufahrt zum LKW-Laden (D-058) bleibt frei, auch am Zaun
	do
		local t = cfg.TruckShop
		local pos = Vector3.new(c.X + t.Offset.X, TOP, c.Z + t.Offset.Y)
		local o = CFrame.lookAt(pos, pos - sectorFrame(t.SectorAngle).LookVector)
		-- Halle mit Vorplatz und Zufahrt (die Halle steht seit 2026-10-25 innerhalb des Zauns)
		-- Rand 8: Kronen der Kiefern (Radius bis 6,6) ragen sonst durch die Hallenwand
		occupy(o, Vector2.new(t.Size.X, t.Size.Z), 8)
		occupy(o * CFrame.new(0, 0, -t.Size.Z / 2 - t.ApronDepth / 2), Vector2.new(t.Size.X, t.ApronDepth), 3)
		-- Zufahrt bis an den Kreisverkehr: auch Promenaden-Deko bleibt draußen (D-061)
		local len = TruckShopBuilder.drivewayLength()
		-- inkl. Ausrundungen und Ausschwenkkurven
		occupy(o * CFrame.new(0, 0, -t.Size.Z / 2 - t.ApronDepth - len / 2), Vector2.new(t.DrivewayWidth + 2 * t.RingFillet, len), 3)
	end
	for _, pos in cfg.Environment.Cabins do
		occupy(CFrame.new(c.X + pos.X, TOP, c.Z + pos.Y), Vector2.new(24, 24), 6)
	end
	for _, pos in { cfg.Environment.WaterTower, cfg.Environment.Windmill } do
		occupy(CFrame.new(c.X + pos.X, TOP, c.Z + pos.Y), Vector2.new(20, 20), 2)
	end

	-- Großer Parkplatz mit Zufahrten: vor Promenade, Gehweg-Laternen, Zaun und Bäumen belegen
	occupyBigLot()

	promenade(folder, rng)
	sidewalks(folder)
	fence(folder)

	-- Parkplätze vor den Shops: mittig zwischen den Straßen, zwischen Shop und Promenade
	local lots = Instance.new("Folder")
	lots.Name = "Parking"
	lots.Parent = folder
	for i, spec in shopLots do
		shopLot(lots, `ShopLot{i}`, spec)
	end
	-- Großer Parkplatz im freien Sektor: eine Fläche, zwei Einfahrten (D-073)
	do
		local plan = bigLotPlan()
		local frame = plan.frame
		local function at(x: number, d: number): Vector3
			return (frame * CFrame.new(x, 0, -d)).Position
		end
		local m = Instance.new("Model")
		m.Name = "BigLot"
		local y = TOP + 0.05
		for k, b in plan.bands do
			-- Kernrechteck (schmalste Breite im Band), Dreiecke bis an schräge Kanten
			local L, H = math.max(b.L0, b.L1), math.min(b.H0, b.H1)
			flat(m, `Asphalt{k}`, Vector2.new(H - L + 0.05, b.d1 - b.d0 + 0.05), frame * CFrame.new((L + H) / 2, 0, -(b.d0 + b.d1) / 2), y, ASPHALT, Enum.Material.Asphalt)
			if math.abs(b.L0 - b.L1) > 0.01 then
				local wideD = if b.L0 < b.L1 then b.d0 else b.d1
				local narrowD = if wideD == b.d0 then b.d1 else b.d0
				flatTriangle(m, `EdgeL{k}`, at(L, wideD), at(L, narrowD), at(math.min(b.L0, b.L1), wideD), y, ASPHALT, Enum.Material.Asphalt)
			end
			if math.abs(b.H0 - b.H1) > 0.01 then
				local wideD = if b.H0 > b.H1 then b.d0 else b.d1
				local narrowD = if wideD == b.d0 then b.d1 else b.d0
				flatTriangle(m, `EdgeR{k}`, at(H, wideD), at(H, narrowD), at(math.max(b.H0, b.H1), wideD), y, ASPHALT, Enum.Material.Asphalt)
			end
		end
		local lineY = TOP + 0.07
		for r, row in plan.rows do
			for i = 0, row.stalls do
				local x = row.lo + i * cc.StallWidth
				flat(m, `Line{r}_{i}`, Vector2.new(0.3, cc.StallDepth - 0.6), frame * CFrame.new(x, 0, -(row.d0 + row.d1) / 2), lineY, LINE_WHITE, Enum.Material.SmoothPlastic)
			end
			local backD = row.backD
			if backD then
				local z = if backD == row.d0 then backD + 0.3 else backD - 0.3
				flat(m, `Back{r}`, Vector2.new(row.hi - row.lo, 0.3), frame * CFrame.new((row.lo + row.hi) / 2, 0, -z), lineY, LINE_WHITE, Enum.Material.SmoothPlastic)
			end
		end
		-- Trennlinie zwischen den beiden Mittelreihen (Rücken an Rücken)
		local r2, r3 = plan.rows[2], plan.rows[3]
		if r2 and r3 then
			local lo, hi = math.min(r2.lo, r3.lo), math.max(r2.hi, r3.hi)
			flat(m, "BackMid", Vector2.new(hi - lo, 0.3), frame * CFrame.new((lo + hi) / 2, 0, -r2.d1), lineY, LINE_WHITE, Enum.Material.SmoothPlastic)
		end
		-- Pfeile in den Gassen (nur Orientierung)
		for k, d in plan.aisles do
			for j, f in { -0.25, 0.25 } do
				local row = plan.rows[if k == 1 then 1 else 4]
				if row then
					local ax = (row.lo + row.hi) / 2 + f * (row.hi - row.lo)
					local arrow = flat(m, `Arrow{k}_{j}`, Vector2.new(5, 1.4), frame * CFrame.new(ax, 0, -d), lineY, LINE_WHITE, Enum.Material.SmoothPlastic)
					arrow.Transparency = 0.2
				end
			end
		end
		-- Einfahrten über Grünstreifen und Gehweg bis an die Fahrbahn
		for k, e in plan.entries do
			flat(m, `Entry{k}`, e.size, e.cf, TOP + 0.07, ASPHALT, Enum.Material.Asphalt)
		end
		m.Parent = lots
		local b1 = plan.bands[1]
		local signX = if b1 then b1.H0 - 4 else 0
		local sign = part(lots, "BigLotSign", Vector3.new(0.4, 6, 0.4), frame * CFrame.new(signX, 3, -(plan.inner - 3)), STEEL, Enum.Material.Metal)
		local board = part(lots, "BigLotBoard", Vector3.new(4, 4, 0.3), sign.CFrame * CFrame.new(0, 3.5, 0), Color3.fromRGB(40, 92, 170), Enum.Material.SmoothPlastic)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0.5
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Font = Enum.Font.GothamBlack
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = "P"
		label.Parent = gui
	end

	-- Robux-Stand am großen Parkplatz (D-128), parallel zu den Stellplätzen, Front zur Platzmitte
	do
		local pos = cfg.Environment.Cabins[cfg.RobuxStand.CabinIndex]
		local at = Vector3.new(c.X + pos.X, TOP, c.Z + pos.Y)
		RobuxStandBuilder.build(folder, CFrame.lookAt(at, at - sectorFrame(cc.BigLotAngle).LookVector))
	end

	-- Park mit Teich und Garten mit Pavillon
	local parks = Instance.new("Folder")
	parks.Name = "Parks"
	parks.Parent = folder
	do
		local frame = sectorFrame(cc.PondAngle)
		local r = cc.PromenadeOuter + 40
		local lo, hi = sectorSpan(frame, r)
		local pos = (frame * CFrame.new((lo + hi) / 2, 0, -r)).Position
		pond(parks, "Pond", pos, 16, rng)
		path(parks, "PondPath", (frame * CFrame.new((lo + hi) / 2, 0, -cc.PromenadeOuter)).Position, pos)
	end
	do
		local frame = sectorFrame(cc.GardenAngle)
		local r = cc.GardenRadius
		local lo, hi = sectorSpan(frame, r)
		local cf = frame * CFrame.new((lo + hi) / 2, 0, -r)
		pavilion(parks, "Pavilion", cf, 16, 10, rng)
		occupy(cf, Vector2.new(40, 22), 4)
		-- Kiesweg vom Teich (gleicher Sektor) bis zum Pavillon
		path(parks, "GardenPath", (frame * CFrame.new((lo + hi) / 2, 0, -(cc.PromenadeOuter + 40 + 24))).Position, (cf * CFrame.new(0, 0, 7)).Position)
		-- Blumenreihen hinter dem Pavillon
		for k = 1, 3 do
			local bedCF = cf * CFrame.new(0, 0, -14 - k * 6)
			if isFree(bedCF.Position, 2) then
				flowerBed(parks, `GardenBed{k}`, bedCF, 14, 2.4, rng)
				occupy(bedCF, Vector2.new(14, 2.4), 2)
			end
		end
	end

	-- Bäume, Büsche und Blumen auf den freien Wiesenflächen
	local nature = Instance.new("Folder")
	nature.Name = "Nature"
	nature.Parent = folder
	local trees, tries = 0, 0
	local placedTrees: { Vector3 } = {}
	-- Alleen: Baumreihen hinter den Gehwegen, mit Blumen dazwischen
	for i, sp in spokes do
		local t0, t1 = hitT(sp.origin, sp.dir, cc.FenceRadius - 6), hitT(sp.origin, sp.dir, cc.PromenadeOuter + cc.AlleyStart)
		local cf = CFrame.lookAt(sp.origin, sp.origin + sp.dir)
		local lateral = cfg.RoadWidth / 2 + cc.SidewalkWidth + 4
		for _, side in { -1, 1 } do
			local t = t0 + (if side > 0 then 4 else 15)
			local k = 0
			while t < t1 do
				k += 1
				local p = (cf * CFrame.new(side * lateral, 0, -t)).Position
				if not inRect(p) then
					EnvironmentBuilder.pine(nature, 9000 + i * 100 + k * 2 + (side + 1) / 2, p, rng:NextNumber(0.7, 0.9), rng)
					table.insert(placedTrees, p)
					local f = (cf * CFrame.new(side * lateral, 0, -t - cc.AlleySpacing / 2)).Position
					if not inRect(f) then
						flowerPatch(nature, `AlleyFlowers{i}_{side}_{k}`, f, 1.8, 7, rng)
					end
				end
				t += cc.AlleySpacing
			end
		end
	end
	while trees < cc.TreeCount and tries < cc.TreeCount * 30 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber((cc.PromenadeOuter + 6) ^ 2, (cc.FenceRadius - 4) ^ 2))
		local p = Vector3.new(c.X + math.cos(a) * r, TOP, c.Z + math.sin(a) * r)
		if not isFree(p, 4) then
			continue
		end
		local tooClose = false
		for _, q in placedTrees do
			if (q - p).Magnitude < 9 then
				tooClose = true
				break
			end
		end
		if tooClose then
			continue
		end
		trees += 1
		table.insert(placedTrees, p)
		EnvironmentBuilder.pine(nature, 7000 + trees, p, rng:NextNumber(0.6, 1.15), rng)
	end
	local bushes = 0
	tries = 0
	while bushes < cc.BushCount and tries < cc.BushCount * 30 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(cc.PromenadeOuter + 4, cc.FenceRadius - 2)
		local p = Vector3.new(c.X + math.cos(a) * r, TOP, c.Z + math.sin(a) * r)
		if isFree(p, 1.5) then
			bushes += 1
			bush(nature, `Bush{bushes}`, p, rng:NextNumber(2, 3.6), rng)
			if rng:NextNumber() < 0.5 then
				flowerPatch(nature, `Flowers{bushes}`, p + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3)), 1.6, 6, rng)
			end
		end
	end
	local rocks = 0
	tries = 0
	while rocks < cc.RockCount and tries < cc.RockCount * 30 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(cc.FenceRadius - 40, cc.FenceRadius - 6)
		local p = Vector3.new(c.X + math.cos(a) * r, TOP, c.Z + math.sin(a) * r)
		if isFree(p, 3) then
			rocks += 1
			EnvironmentBuilder.boulder(nature, `Rock{rocks}`, p, rng:NextNumber(2.5, 5), rng)
		end
	end

	folder.Parent = parent
	return folder
end

-- Für Planung/Tests: freie seitliche Spanne eines Sektors in Entfernung r
function CenterBuilder.sectorSpan(deg: number, r: number): (number, number)
	return sectorSpan(sectorFrame(deg), r)
end

return table.freeze(CenterBuilder)
