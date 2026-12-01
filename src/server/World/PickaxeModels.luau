--!strict
-- Zugriff auf die 3D-Vorlagen aus Felix' Pickaxe-Pack (D-071) in ServerStorage.Vendor.Pickaxes.
-- Jede Vorlage ist ein Model aus verankerten MeshParts, Pivot = Mitte der Unterkante, Kopf oben (+Y).
-- Fehlt eine Vorlage (z. B. Place ohne Vendor-Ordner), geben die Funktionen nil zurück und der
-- Aufrufer baut den alten Platzhalter aus Parts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Pickaxes = require(ReplicatedStorage:WaitForChild("Shared").Definitions.Pickaxes)

local PickaxeModels = {}

local function folder(): Instance?
	local vendor = ServerStorage:FindFirstChild("Vendor")
	return vendor and vendor:FindFirstChild("Pickaxes")
end

-- Kopie der Vorlage, verankert, ohne Kollision. Pivot unverändert (Unterkante Mitte).
function PickaxeModels.clone(def: Pickaxes.PickaxeDefinition): Model?
	local f = folder()
	local template = f and f:FindFirstChild(def.Model or def.Id)
	if def.Id == "robux_pickaxe_huckleberry" then
		template = ReplicatedStorage:FindFirstChild("HuckelberrysPickaxe")
	elseif def.Id == "robux_pickaxe_drill" then
		template = ReplicatedStorage:FindFirstChild("DrillPickaxe")
	end
	if not template or not template:IsA("Model") then
		return nil
	end
	local m = template:Clone()
	m.Name = def.Id
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		end
	end
	return m
end

-- Höhe der Vorlage (Bounding Box entlang Y)
function PickaxeModels.height(m: Model): number
	local _, size = m:GetBoundingBox()
	return size.Y
end

-- Kopie auf eine Zielhöhe skaliert und mit der Unterkante an cf gesetzt
function PickaxeModels.place(def: Pickaxes.PickaxeDefinition, parent: Instance, cf: CFrame, height: number): Model?
	local m = PickaxeModels.clone(def)
	if not m then
		return nil
	end
	local h = PickaxeModels.height(m)
	if h > 0 then
		m:ScaleTo(m:GetScale() * height / h)
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

-- Höhere Spitzhacken leuchten (Felix 2026-11-29, D-120): jede Hacke mit Leucht-Element (ab
-- Nature) bekommt am Kopf ein Licht in dessen Farbe, je höher die Stufe, desto heller.
-- Gilt für die Ladenwand und die Hacke in der Hand. Gibt den (verankerten) Lichtträger zurück.
function PickaxeModels.addGlow(m: Model, def: Pickaxes.PickaxeDefinition): BasePart?
	if def.Id == "robux_pickaxe_huckleberry" then
		local heart = m:FindFirstChild("GeodeHeart", true)
		return if heart then heart:FindFirstAncestorWhichIsA("BasePart") else nil
	end
	local neon: BasePart? = nil
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Material == Enum.Material.Neon then
			neon = d
			break
		end
	end
	if not neon then
		return nil
	end
	local tier, count = 1, #Pickaxes.List
	for i, other in Pickaxes.List do
		if other.Id == def.Id then
			tier = i
		end
	end
	local cf, size = m:GetBoundingBox()
	local anchor = Instance.new("Part")
	anchor.Name = "GlowAnchor"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.CastShadow = false
	anchor.Massless = true
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	-- obere Hälfte (Kopf)
	anchor.CFrame = cf * CFrame.new(0, size.Y * 0.2, 0)
	anchor.Parent = m
	local t = math.clamp(tier / count, 0, 1)
	local light = Instance.new("PointLight")
	light.Name = "Glow"
	light.Color = (neon :: BasePart).Color
	light.Range = 5 + 4 * t
	light.Brightness = 0.6 + 2 * t
	light.Shadows = false
	light.Parent = anchor
	return anchor
end

return table.freeze(PickaxeModels)
