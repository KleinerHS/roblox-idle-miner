--!strict
-- Lagerarbeitsplatz. Die Bedienseite zeigt in lokaler -Z-Richtung zum Gang.
local StorageDesk = {}

local STEEL = Color3.fromRGB(48, 66, 77)
local BLUE = Color3.fromRGB(46, 84, 100)
local GRAPHITE = Color3.fromRGB(29, 35, 39)
local SILVER = Color3.fromRGB(158, 166, 164)
local AMBER = Color3.fromRGB(233, 168, 61)
local MINT = Color3.fromRGB(138, 223, 194)
local PAPER = Color3.fromRGB(226, 218, 192)

local function surface(part: BasePart, face: Enum.NormalId, width: number, height: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = Vector2.new(width, height)
	gui.LightInfluence = 0.3
	gui.MaxDistance = 45
	gui.Parent = part
	return gui
end

local function rect(parent: Instance, x: number, y: number, w: number, h: number, color: Color3): Frame
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(w, h)
	frame.Parent = parent
	return frame
end

local function caption(parent: Instance, words: string, x: number, y: number, w: number, h: number, color: Color3)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromOffset(x, y)
	label.Size = UDim2.fromOffset(w, h)
	label.Font = Enum.Font.GothamBold
	label.TextSize = math.floor(h * 0.72)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextColor3 = color
	label.Text = words
	label.Parent = parent
end

function StorageDesk.build(terminal: Model, floor: CFrame)
	local desk = Instance.new("Model")
	desk.Name = "DispatchDesk"
	local function box(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = floor * cf
		p.Color = color
		p.Material = material or Enum.Material.Metal
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = desk
		return p
	end

	local v, at = Vector3.new, CFrame.new
	local pl = Enum.Material.SmoothPlastic
	-- Kompakte Werkbank mit Stahlkufen, Holzplatte und hängendem Schubladenblock.
	for _, side in {-1, 1} do
		local x = side * 2.65
		box("Runner", v(0.32, 0.17, 2.56), at(x, 0.085, 0), GRAPHITE)
		for _, z in {-1.04, 1.04} do
			box("Upright", v(0.23, 2.7, 0.23), at(x, 1.5, z), STEEL)
		end
	end
	box("RearBrace", v(5.3, 0.23, 0.14), at(0, 0.8, 1.04), BLUE)
	box("Apron", v(5.8, 0.27, 2.6), at(0, 2.82, 0), STEEL)
	local top = box("Worktop", v(6.12, 0.24, 2.88), at(0, 3.075, 0), Color3.fromRGB(166, 123, 76), Enum.Material.Wood)
	top.CanCollide = true
	top.CanQuery = true
	box("DrawerCase", v(1.62, 1.45, 2.18), at(-1.78, 1.97, 0.04), STEEL)
	for _, y in {1.65, 2.28} do
		box("Drawer", v(1.48, 0.56, 0.08), at(-1.78, y, -1.09), BLUE)
		box("Pull", v(0.57, 0.07, 0.12), at(-1.78, y + 0.11, -1.18), SILVER)
	end

	local base = at(0.12, 3.26, -0.13)
	box("Notebook", v(2.24, 0.13, 1.54), base, GRAPHITE)
	local keys = box("Keyboard", v(1.89, 0.025, 0.7), base * at(0, 0.078, 0.13), GRAPHITE, pl)
	local keyboard = surface(keys, Enum.NormalId.Top, 240, 84)
	for row = 0, 2 do
		for col = 0, 11 do
			rect(keyboard, 3 + col * 20, 4 + row * 23, 15, 17, STEEL)
		end
	end
	box("Trackpad", v(0.62, 0.018, 0.34), base * at(0, 0.076, -0.47), STEEL)
	box("Hinge", v(1.78, 0.14, 0.16), base * at(0, 0.1, 0.67), SILVER)
	local lid = base * at(0, 0.11, 0.67) * CFrame.Angles(math.rad(13), 0, 0) * at(0, 0.7, 0)
	box("Lid", v(2.24, 1.4, 0.11), lid, GRAPHITE)
	local panel = box("InventoryScreen", v(2.07, 1.20, 0.025), lid * at(0, 0.015, -0.065), Color3.fromRGB(21, 40, 47), pl)
	local gui = surface(panel, Enum.NormalId.Front, 360, 208)
	rect(gui, 0, 0, 360, 7, MINT)
	caption(gui, "Inventory", 18, 18, 285, 51, Color3.new(1, 1, 1))
	for index, word in {"Deposit", "Withdraw"} do
		local y = 83 + (index - 1) * 56
		rect(gui, 18, y, 324, 47, STEEL)
		rect(gui, 18, y, 6, 47, if index == 1 then MINT else AMBER)
		caption(gui, word, 39, y + 4, 280, 38, Color3.fromRGB(233, 240, 236))
	end

	-- Lieferschein und Handscanner auf seiner Ladeschale.
	local board = at(-2, 3.24, -0.18) * CFrame.Angles(0, math.rad(-12), 0)
	box("Clipboard", v(0.91, 0.08, 1.22), board, Color3.fromRGB(94, 68, 45), Enum.Material.Wood)
	box("Manifest", v(0.81, 0.02, 1.07), board * at(0, 0.05, 0), PAPER, pl)
	box("Clip", v(0.40, 0.05, 0.14), board * at(0, 0.08, 0.46), SILVER)
	for i = 0, 3 do
		box("FormLine", v(if i == 0 then 0.34 else 0.58, 0.01, 0.026), board * at(0, 0.066, 0.24 - i * 0.14), BLUE, pl)
	end
	local dock = at(2.12, 3.29, 0.08) * CFrame.Angles(0, math.rad(15), 0)
	box("ChargingDock", v(0.86, 0.18, 0.8), dock, GRAPHITE, pl)
	box("ScannerGrip", v(0.22, 0.52, 0.25), dock * at(0, 0.3, 0) * CFrame.Angles(math.rad(-18), 0, 0), BLUE, pl)
	box("Scanner", v(0.54, 0.28, 0.65), dock * at(0, 0.57, -0.06), AMBER, pl)
	box("ScanWindow", v(0.36, 0.12, 0.03), dock * at(0, 0.57, -0.39), GRAPHITE, pl)
	desk.Parent = terminal
end

-- Ältere, in Studio verschobene Hallenvorlagen behalten Standort, Schrift und Prompt.
function StorageDesk.upgrade(storage: Instance)
	local terminal = storage:FindFirstChild("Terminal")
	if not (terminal and terminal:IsA("Model")) then
		return
	end
	local post = terminal:FindFirstChild("TerminalPost")
	if post and post:IsA("BasePart") then
		StorageDesk.build(terminal, post.CFrame * CFrame.new(0, -post.Size.Y / 2, 0))
		post:Destroy()
		local screen = terminal:FindFirstChild("TerminalScreen")
		if screen then
			screen:Destroy()
		end
	end
end

return table.freeze(StorageDesk)
