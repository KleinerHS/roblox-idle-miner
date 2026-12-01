--!strict
-- Teleporter als Roblox-Tool (D-139): kleines Handgerät mit leuchtendem Portalring. Ohne Scripts:
-- das Menü öffnet der TeleporterController (Client), teleportiert wird vom TeleporterService.

local TeleporterTool = {}

TeleporterTool.ToolName = "Teleporter"

local DARK = Color3.fromRGB(40, 44, 60)
local CYAN = Color3.fromRGB(60, 225, 255)
local VIOLET = Color3.fromRGB(176, 84, 255)
local WHITE = Color3.fromRGB(240, 244, 250)

function TeleporterTool.build(): Tool
	local tool = Instance.new("Tool")
	tool.Name = TeleporterTool.ToolName
	tool.ToolTip = "Teleporter"
	tool.CanBeDropped = false
	tool.RequiresHandle = true

	local handle: Part? = nil
	local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, shape: Enum.PartType?): Part
		local p = Instance.new("Part")
		p.Name = name
		if shape then
			p.Shape = shape
		end
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = tool
		if handle then
			local w = Instance.new("WeldConstraint")
			w.Part0 = handle
			w.Part1 = p
			w.Parent = p
		end
		return p
	end

	handle = part("Handle", Vector3.new(0.4, 1.2, 0.4), CFrame.new(), DARK, Enum.Material.SmoothPlastic)
	part("Grip", Vector3.new(0.46, 0.2, 0.46), CFrame.new(0, 0.45, 0), CYAN, Enum.Material.Neon)
	part("Head", Vector3.new(0.6, 0.4, 0.6), CFrame.new(0, 0.8, 0), WHITE, Enum.Material.SmoothPlastic)
	-- Portalring aus zwölf Stücken
	for i = 0, 11 do
		local a = math.rad(i * 30)
		local cf = CFrame.new(0, 1.65, 0) * CFrame.new(math.cos(a) * 0.62, math.sin(a) * 0.62, 0) * CFrame.Angles(0, 0, a)
		part(`Ring{i}`, Vector3.new(0.2, 0.38, 0.24), cf, CYAN:Lerp(VIOLET, math.abs(i - 6) / 6), Enum.Material.Neon)
	end
	local core = part("Core", Vector3.new(0.06, 1.1, 1.1), CFrame.new(0, 1.65, 0) * CFrame.Angles(0, math.rad(90), 0), VIOLET, Enum.Material.Neon, Enum.PartType.Cylinder)
	core.Transparency = 0.45
	local light = Instance.new("PointLight")
	light.Color = CYAN
	light.Range = 8
	light.Brightness = 1
	light.Shadows = false
	light.Parent = core
	return tool
end

return table.freeze(TeleporterTool)
