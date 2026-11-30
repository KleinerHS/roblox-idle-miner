--!strict
-- Robux-Stand (D-128, Felix 2026-11-30: „ein kleiner Straßenstand … kein geschlossenes Haus“).
-- Offener Marktstand am großen Parkplatz, an der Stelle von Holzhütte 2 (LayoutConfig.RobuxStand).
-- Erster Wurf: reine Optik, noch keine Käufe und kein Prompt. Kein Robux-Logo, eigener Edelstein
-- als Symbol (D-026).
--
-- build(parent, cf): cf = Bodenpunkt in der Mitte, Vorderseite = -Z (zur Gasse des Parkplatzes).

local ShopDecor = require(script.Parent.ShopDecor)
local ShopInterior = require(script.Parent.ShopInterior)

local RobuxStandBuilder = {}

local WOOD = Color3.fromRGB(150, 106, 66)
local WOOD_DARK = Color3.fromRGB(98, 68, 44)
local WOOD_LIGHT = Color3.fromRGB(186, 140, 92)
local PAVING = Color3.fromRGB(184, 176, 164)
local GREEN = Color3.fromRGB(36, 150, 92)
local GREEN_DARK = Color3.fromRGB(22, 84, 56)
local GEM = Color3.fromRGB(38, 206, 124)
local CREAM = Color3.fromRGB(246, 240, 224)
local GOLD = Color3.fromRGB(236, 186, 66)
local LAMP = Color3.fromRGB(255, 226, 160)

-- Maße: Breite, Tiefe des überdachten Bereichs
local W, D = 14, 8
local DECK = 0.5 -- Oberkante der Holzplattform
local FRONT_H, BACK_H = 9.2, 10.8 -- Dachhöhe vorne/hinten

function RobuxStandBuilder.build(parent: Instance, cf: CFrame): Model
	local m = Instance.new("Model")
	m.Name = "RobuxStand"

	local function part(name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		return ShopDecor.part(m, name, size, cf * at, color, material)
	end
	-- Deko ohne Kollision
	local function deco(name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		local p = part(name, size, at, color, material)
		p.CanCollide = false
		return p
	end
	local function ball(name: string, d: number, at: CFrame, color: Color3, material: Enum.Material): Part
		local p = deco(name, Vector3.new(d, d, d), at, color, material)
		p.Shape = Enum.PartType.Ball
		p.CastShadow = false
		return p
	end
	-- Edelstein: zwei verdrehte Würfel auf der Spitze
	local function gem(name: string, s: number, at: CFrame)
		for k, turn in { 0, 45 } do
			deco(`{name}_{k}`, Vector3.new(s, s, s), at * CFrame.Angles(0, math.rad(turn), 0) * CFrame.Angles(math.rad(45), 0, math.rad(35.3)), GEM, Enum.Material.SmoothPlastic).Reflectance = 0.12
		end
	end

	-- Pflaster und Holzplattform
	part("Paving", Vector3.new(22, 0.16, 23), CFrame.new(0, 0.08, -2.5), PAVING, Enum.Material.Pavement)
	part("Deck", Vector3.new(W + 1.4, DECK - 0.16, D + 1.4), CFrame.new(0, (DECK + 0.16) / 2, 0), WOOD_DARK, Enum.Material.WoodPlanks)

	-- Vier Pfosten und Querbalken
	local px, pz = W / 2 - 0.4, D / 2 - 0.4
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local h = (if sz < 0 then FRONT_H else BACK_H) - DECK
			part(`Post{sx}_{sz}`, Vector3.new(0.6, h, 0.6), CFrame.new(sx * px, DECK + h / 2, sz * pz), WOOD_DARK, Enum.Material.Wood)
		end
	end
	deco("BeamFront", Vector3.new(W - 1.4, 0.5, 0.5), CFrame.new(0, FRONT_H - 0.45, -pz), WOOD, Enum.Material.Wood)
	deco("BeamBack", Vector3.new(W - 1.4, 0.5, 0.5), CFrame.new(0, BACK_H - 0.45, pz), WOOD, Enum.Material.Wood)

	-- Schräges Stoffdach in Streifen, vorne mit rundem Saum
	local roofW, roofD = W + 2, D + 2.6
	local slope = math.atan2(BACK_H - FRONT_H, 2 * pz)
	local roof = CFrame.new(0, (FRONT_H + BACK_H) / 2 + 0.2, 0) * CFrame.Angles(-slope, 0, 0)
	local stripes = 9
	local sw = roofW / stripes
	for i = 1, stripes do
		local x = -roofW / 2 + (i - 0.5) * sw
		local color = if i % 2 == 1 then GREEN else CREAM
		deco(`Roof{i}`, Vector3.new(sw, 0.22, roofD), roof * CFrame.new(x, 0, 0), color, Enum.Material.Fabric)
		local edge = roof * CFrame.new(x, 0, -roofD / 2 + 0.1)
		local hang = CFrame.new(edge.Position)
		deco(`Valance{i}`, Vector3.new(sw, 0.7, 0.16), hang * CFrame.new(0, -0.35, 0), color, Enum.Material.Fabric)
		deco(`Scallop{i}`, Vector3.new(0.14, sw, sw), hang * CFrame.new(0, -0.7, 0) * CFrame.Angles(0, math.rad(90), 0), color, Enum.Material.Fabric).Shape = Enum.PartType.Cylinder
	end

	-- Tresen vorne: Korpus, Latten, Deckplatte
	local counterZ = -pz + 0.9
	part("Counter", Vector3.new(11.4, 2.7, 1.5), CFrame.new(0, DECK + 1.35, counterZ), WOOD, Enum.Material.Wood)
	for i = 1, 9 do
		local color = if i % 2 == 1 then GREEN else WOOD_LIGHT
		deco(`Slat{i}`, Vector3.new(1.16, 2.5, 0.14), CFrame.new(-5.6 + (i - 0.5) * (11.2 / 9), DECK + 1.3, counterZ - 0.8), color, Enum.Material.WoodPlanks)
	end
	part("CounterTop", Vector3.new(12, 0.28, 2.1), CFrame.new(0, DECK + 2.84, counterZ), WOOD_LIGHT, Enum.Material.Wood)
	local top = DECK + 2.98
	-- unsichtbare Sperre: Figuren laufen sonst von vorne auf den Tresen hinauf
	local block = part("CounterBlock", Vector3.new(12, 4, 1.5), CFrame.new(0, top + 2, counterZ), WOOD, Enum.Material.SmoothPlastic)
	block.Transparency = 1
	block.CanQuery = false
	block.CastShadow = false

	-- Auslage: Kisten mit Edelsteinen, Geldkassette
	for k, x in { -4.4, -1.9, 4.2 } do
		deco(`Crate{k}`, Vector3.new(1.7, 0.6, 1.3), CFrame.new(x, top + 0.3, counterZ), WOOD_DARK, Enum.Material.WoodPlanks)
		for g, o in { Vector2.new(-0.42, -0.2), Vector2.new(0.4, -0.15), Vector2.new(0, 0.25) } do
			gem(`CrateGem{k}_{g}`, 0.42, CFrame.new(x + o.X, top + 0.68, counterZ + o.Y))
		end
	end
	deco("CashBox", Vector3.new(1.3, 0.7, 0.9), CFrame.new(1.4, top + 0.35, counterZ), GREEN_DARK, Enum.Material.Metal)
	deco("CashBoxTrim", Vector3.new(1.34, 0.12, 0.94), CFrame.new(1.4, top + 0.5, counterZ), GOLD, Enum.Material.Metal)

	-- Niedriges offenes Regal hinten (der Stand bleibt rundum offen)
	local shelfZ = pz - 0.5
	for _, x in { -5, 5 } do
		part(`ShelfSide{x}`, Vector3.new(0.3, 3.4, 1.2), CFrame.new(x, DECK + 1.7, shelfZ), WOOD_DARK, Enum.Material.Wood)
	end
	for k, y in { 0.5, 1.9, 3.3 } do
		part(`Shelf{k}`, Vector3.new(9.7, 0.2, 1.2), CFrame.new(0, DECK + y, shelfZ), WOOD, Enum.Material.Wood)
	end
	for k, x in { -3.6, -1.2, 1.2, 3.6 } do
		local color = if k % 2 == 1 then GREEN else GOLD
		deco(`BoxLow{k}`, Vector3.new(1.6, 0.9, 0.9), CFrame.new(x, DECK + 1.05, shelfZ), color, Enum.Material.SmoothPlastic)
		deco(`BoxLowBand{k}`, Vector3.new(0.3, 0.92, 0.92), CFrame.new(x, DECK + 1.05, shelfZ), CREAM, Enum.Material.SmoothPlastic)
		gem(`ShelfGem{k}`, 0.6, CFrame.new(x, DECK + 2.62, shelfZ))
	end

	-- Dachschild mit eigenem Edelstein-Symbol
	local signCF = CFrame.new(0, FRONT_H + 2.3, -pz - 0.2)
	for _, x in { -4, 4 } do
		deco(`SignPost{x}`, Vector3.new(0.3, 1.6, 0.24), signCF * CFrame.new(x, -2.1, 0.1), WOOD_DARK, Enum.Material.Wood)
	end
	deco("SignFrame", Vector3.new(11.6, 2.8, 0.3), signCF * CFrame.new(0, 0, 0.1), GOLD, Enum.Material.SmoothPlastic)
	local sign = deco("Sign", Vector3.new(11.1, 2.3, 0.3), signCF * CFrame.new(0, 0, -0.05), GREEN_DARK, Enum.Material.SmoothPlastic)
	ShopDecor.text(sign, "ROBUX SHOP", CREAM)
	local back = deco("SignBack", Vector3.new(11.1, 2.3, 0.1), signCF * CFrame.new(0, 0, 0.26), GREEN_DARK, Enum.Material.SmoothPlastic)
	ShopDecor.text(back, "ROBUX SHOP", CREAM, Enum.NormalId.Back)
	for _, board in { sign, back } do
		local label = board:FindFirstChildWhichIsA("TextLabel", true)
		if label then
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.Position = UDim2.fromScale(0.5, 0.5)
			label.Size = UDim2.fromScale(0.9, 0.86)
		end
	end
	gem("SignGem", 1.1, signCF * CFrame.new(0, 2.35, 0.1))

	-- Lichterkette unter der Dachkante und zwei Laternen
	for i = 1, 9 do
		local t = (i - 0.5) / 9 * 2 - 1
		ball(`Bulb{i}`, 0.28, CFrame.new(t * (px - 0.5), FRONT_H - 1.05 - 0.35 * (1 - t * t), -pz), LAMP, Enum.Material.Neon)
	end
	for _, sx in { -1, 1 } do
		deco(`LanternHook{sx}`, Vector3.new(0.1, 0.5, 0.1), CFrame.new(sx * 3.5, FRONT_H - 0.1, 0), WOOD_DARK, Enum.Material.Metal)
		local lantern = deco(`Lantern{sx}`, Vector3.new(0.6, 0.8, 0.6), CFrame.new(sx * 3.5, FRONT_H - 0.75, 0), LAMP, Enum.Material.Neon)
		lantern.CastShadow = false
		local light = Instance.new("PointLight")
		light.Color = LAMP
		light.Range = 14
		light.Brightness = 0.9
		light.Shadows = false
		light.Parent = lantern
	end

	-- Pflanzkübel seitlich und Fass mit Kiste neben dem Stand
	for _, sx in { -1, 1 } do
		ShopDecor.planter(m, `Planter{sx}`, cf * CFrame.new(sx * 9, 0.16, -D / 2 - 1), 1.8)
	end
	part("Barrel", Vector3.new(2.4, 1.8, 1.8), CFrame.new(9, 1.36, 2.6) * CFrame.Angles(0, 0, math.rad(90)), WOOD, Enum.Material.WoodPlanks).Shape = Enum.PartType.Cylinder
	for k, y in { 0.75, 1.95 } do
		deco(`BarrelBand{k}`, Vector3.new(0.16, 1.88, 1.88), CFrame.new(9, y, 2.6) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Metal).Shape = Enum.PartType.Cylinder
	end
	part("SideCrate", Vector3.new(2, 2, 2), CFrame.new(-9, 1.16, 2.4) * CFrame.Angles(0, math.rad(12), 0), WOOD_LIGHT, Enum.Material.WoodPlanks)

	-- Verkäufer hinter dem Tresen, Blick zum Kunden
	ShopInterior.clerk(m, "Clerk", cf * CFrame.new(0, DECK, 0.4), GREEN)

	m.Parent = parent
	return m
end

return table.freeze(RobuxStandBuilder)
