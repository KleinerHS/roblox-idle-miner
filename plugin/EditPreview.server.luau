--!strict
-- Studio-Plugin "Idle Miner Preview": baut die Spielwelt im Bearbeitungsmodus auf und entfernt
-- sie wieder. Nutzt dieselben World-Builder wie der Server (src/server/World), damit die
-- Vorschau immer dem Code entspricht. Kein Spielcode: wird nur als lokales Plugin gebaut
-- (plugin.project.json) und nie ins Spiel gespeichert.
--
-- Die Vorschau liegt in Workspace.EditPreview mit Archivable = false:
--   - wird nicht in die Place-Datei gespeichert,
--   - wird beim Play nicht mitkopiert (der Server baut die echte Welt selbst).
--
-- Frische Module bei jedem Aufbau: require() cached pro ModuleScript-Instanz. Deshalb
-- werden World und Shared geklont und die Klone required. Die Builder finden Shared über
-- ReplicatedStorage:WaitForChild("Shared"); in den World-Klonen wird das auf den Shared-Klon
-- in ServerStorage umgeschrieben (Originale bleiben unangetastet, Rojo wird nicht gestört).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local PREVIEW_NAME = "EditPreview"
-- Plot, der in der Vorschau voll ausgebaut gezeigt wird (alle anderen leer)
local SHOWCASE_PLOT = 1

-- Plugin läuft auch im Play-Modus mit; dort nichts anzeigen
if RunService:IsRunning() then
	return
end

local toolbar = plugin:CreateToolbar("Idle Miner")
local button = toolbar:CreateButton(
	"IdleMinerWorldPreview",
	"Baut die Spielwelt im Bearbeitungsmodus auf bzw. entfernt sie wieder",
	"",
	"World Preview"
)
button.ClickableWhenViewportHidden = true
local layoutButton = toolbar:CreateButton(
	"IdleMinerHallLayout",
	"Legt Workspace.HallLayout an: die Halle von Plot 1 zum freien Verschieben (wird gespeichert und im Spiel übernommen)",
	"",
	"Hall Layout"
)
layoutButton.ClickableWhenViewportHidden = true

local function existing(): Instance?
	return workspace:FindFirstChild(PREVIEW_NAME)
end

-- Archivable = false auf allen Teilen: nichts davon landet in der Place-Datei
local function makeNonArchivable(root: Instance)
	root.Archivable = false
	for _, child in root:GetDescendants() do
		child.Archivable = false
	end
end

-- Versatz von der Plot-Lage zur Lage von Workspace.HallLayout (LayoutOrigin bzw. Attribut Origin)
local function layoutDelta(plotCFrame: CFrame): CFrame?
	local layout = workspace:FindFirstChild("HallLayout")
	if not layout then
		return nil
	end
	local marker = layout:FindFirstChild("LayoutOrigin")
	local origin: any = if marker and marker:IsA("BasePart") then marker.CFrame else layout:GetAttribute("Origin")
	if typeof(origin) ~= "CFrame" then
		return nil
	end
	return origin * plotCFrame:Inverse()
end

local function build(folder: Folder, world: Instance, shared: Instance)
	local GameConfig = require(shared:FindFirstChild("Config"):FindFirstChild("GameConfig") :: ModuleScript) :: any
	local BuildSteps = require(shared:FindFirstChild("Definitions"):FindFirstChild("BuildSteps") :: ModuleScript) :: any
	local Mines = require(shared:FindFirstChild("Definitions"):FindFirstChild("Mines") :: ModuleScript) :: any
	local PlotBuilder = require(world:FindFirstChild("PlotBuilder") :: ModuleScript) :: any
	local BuildTemplates = require(world:FindFirstChild("BuildTemplates") :: ModuleScript) :: any
	local MineShaftBuilder = require(world:FindFirstChild("MineShaftBuilder") :: ModuleScript) :: any
	local SellingBuilder = require(world:FindFirstChild("SellingBuilder") :: ModuleScript) :: any
	local EquipmentShopBuilder = require(world:FindFirstChild("EquipmentShopBuilder") :: ModuleScript) :: any
	local MachineShopBuilder = require(world:FindFirstChild("MachineShopBuilder") :: ModuleScript) :: any
	local VehicleShopBuilder = require(world:FindFirstChild("VehicleShopBuilder") :: ModuleScript) :: any
	local TruckShopBuilder = require(world:FindFirstChild("TruckShopBuilder") :: ModuleScript) :: any
	local CenterBuilder = require(world:FindFirstChild("CenterBuilder") :: ModuleScript) :: any

	-- Plots (wie PlotService), Plot 1 mit allen Bauschritten (wie BuildingService)
	local plots = Instance.new("Folder")
	plots.Name = "Plots"
	plots.Parent = folder
	for plotId = 1, GameConfig.MaxPlots do
		local plot = PlotBuilder.build(plots, plotId)
		if plotId == SHOWCASE_PLOT then
			PlotBuilder.setSign(plot, "⛏", `Plot {plotId}\nPreview Mining Co.`, nil)
			local buildings = plot:FindFirstChild("Buildings") or plot
			-- Mit Workspace.HallLayout zeigt Plot 1 die Halle aus dem Layout (nicht doppelt bauen)
			local hasLayout = workspace:FindFirstChild("HallLayout") ~= nil
			if hasLayout then
				local exterior = plot:FindFirstChild("Exterior")
				if exterior then
					exterior:Destroy()
				end
				-- Das Layout darf woanders bzw. gedreht liegen (z. B. gerade zum Raster): Plot 1 dorthin
				-- setzen, wo das Layout liegt, sonst überlagern sich zwei verdrehte Hallen
				local delta = layoutDelta(PlotBuilder.getPlotCFrame(plotId))
				if delta then
					plot:PivotTo(delta * plot:GetPivot())
				end
			end
			for _, step in (if hasLayout then {} else BuildSteps.List) do
				local model = BuildTemplates.build(step.Id, PlotBuilder.getPlotCFrame(plotId))
				if model then
					model.Parent = buildings
				end
			end
		else
			PlotBuilder.setSign(plot, "", `Plot {plotId}\nFree`, nil)
		end
	end
	PlotBuilder.buildCenterPlaceholder(plots)
	local environment = require(world:FindFirstChild("EnvironmentBuilder") :: ModuleScript).build(folder)
	-- Gestaltung der Map-Mitte wie PlotService (D-057)
	CenterBuilder.build(environment)

	-- Stadtmitte (wie SellingService/ShopService: Verkaufskreis, Equipment, Machines, Vehicles, Trucks)
	local center = Instance.new("Folder")
	center.Name = "Center"
	center.Parent = folder
	SellingBuilder.build(center)
	EquipmentShopBuilder.build(center)
	MachineShopBuilder.build(center)
	VehicleShopBuilder.build(center)
	TruckShopBuilder.build(center)

	-- Minenräume unter den Plots (wie ElevatorService), mit Mine 01 eingerichtet
	local shafts = Instance.new("Folder")
	shafts.Name = "MineShafts"
	shafts.Parent = folder
	local first = Mines.GetByNumber(1)
	for plotId = 1, GameConfig.MaxPlots do
		local room = MineShaftBuilder.build(shafts, plotId, PlotBuilder.getPlotCFrame(plotId))
		if first then
			MineShaftBuilder.configure(room, first)
		end
	end
end

-- Führt `fn(worldClone, sharedClone)` mit frischen Modul-Klonen aus (siehe Kopfkommentar)
local function withModules(fn: (Instance, Instance) -> ()): (boolean, any)
	local world = ServerScriptService:FindFirstChild("World")
	local original = ReplicatedStorage:FindFirstChild("Shared")
	if not (world and original) then
		return false, "ServerScriptService.World oder ReplicatedStorage.Shared fehlt – ist Rojo verbunden?"
	end

	-- Klone für frische Module (siehe Kopfkommentar). Das Original wird NICHT umgehängt (das
	-- störte die Rojo-Synchronisierung): Der Shared-Klon liegt in ServerStorage, und in den
	-- World-Klonen wird der Verweis auf ReplicatedStorage.Shared auf diesen Klon umgeschrieben.
	local holder = Instance.new("Folder")
	holder.Name = "_PreviewModules"
	holder.Archivable = false
	local sharedClone = original:Clone()
	sharedClone.Name = "_PreviewShared"
	local worldClone = world:Clone()
	worldClone.Parent = holder
	for _, d in worldClone:GetDescendants() do
		if d:IsA("ModuleScript") then
			d.Source = d.Source:gsub('ReplicatedStorage:WaitForChild%("Shared"%)', 'game:GetService("ServerStorage"):WaitForChild("_PreviewShared")')
		end
	end
	sharedClone.Parent = game:GetService("ServerStorage")
	holder.Parent = game:GetService("ServerStorage")
	local ok, err = pcall(fn, worldClone, sharedClone)
	sharedClone:Destroy()
	holder:Destroy()
	return ok, err
end

local function create()
	local folder = Instance.new("Folder")
	folder.Name = PREVIEW_NAME
	local recording = ChangeHistoryService:TryBeginRecording("Idle Miner World Preview")
	local ok, err = withModules(function(worldClone, sharedClone)
		build(folder, worldClone, sharedClone)
	end)

	if ok then
		makeNonArchivable(folder)
		folder.Parent = workspace
		print("[Idle Miner Preview] Welt aufgebaut (Workspace.EditPreview, wird nicht gespeichert)")
	else
		folder:Destroy()
		warn(`[Idle Miner Preview] Aufbau fehlgeschlagen: {err}`)
	end

	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
end

local function remove()
	local folder = existing()
	if folder then
		folder:Destroy()
		print("[Idle Miner Preview] Welt entfernt")
	end
end

local function refreshButton()
	button:SetActive(existing() ~= nil)
end

-- Automatische Vorschau (Felix 2026-10-27): ist sie eingeschaltet, steht die Welt beim Öffnen
-- von Studio sofort da und wird neu gebaut, sobald neuer Code ankommt (Rojo ändert Skripte in
-- ServerScriptService.World oder ReplicatedStorage.Shared). Der Knopf schaltet sie an/aus; die
-- Einstellung bleibt über Studio-Neustarts erhalten.
local AUTO_SETTING = "IdleMinerAutoPreview"
local auto = plugin:GetSetting(AUTO_SETTING)
if auto == nil then
	auto = true
end

local function rebuild()
	remove()
	create()
	refreshButton()
end

button.Click:Connect(function()
	if existing() then
		auto = false
		remove()
	else
		auto = true
		create()
	end
	plugin:SetSetting(AUTO_SETTING, auto)
	refreshButton()
end)

-- Code-Änderungen beobachten und gesammelt (nach kurzer Ruhe) neu bauen
local pending = false
local lastChange = 0
local function onCodeChanged()
	if not auto then
		return
	end
	lastChange = os.clock()
	if pending then
		return
	end
	pending = true
	task.spawn(function()
		while os.clock() - lastChange < 1.5 do
			task.wait(0.5)
		end
		pending = false
		if auto and not RunService:IsRunning() then
			print("[Idle Miner Preview] Neuer Code erkannt – Welt wird neu aufgebaut")
			rebuild()
		end
	end)
end

local watched: { [Instance]: boolean } = {}
local function watchScript(d: Instance)
	if d:IsA("LuaSourceContainer") and not watched[d] then
		watched[d] = true
		d:GetPropertyChangedSignal("Source"):Connect(onCodeChanged)
	end
end
local function watchRoot(root: Instance)
	for _, d in root:GetDescendants() do
		watchScript(d)
	end
	root.DescendantAdded:Connect(function(d)
		watchScript(d)
		onCodeChanged()
	end)
	root.DescendantRemoving:Connect(onCodeChanged)
end

task.spawn(function()
	-- warten, bis Rojo den Code geliefert hat (oder er in der Place liegt)
	local world = ServerScriptService:WaitForChild("World", 60)
	local shared = ReplicatedStorage:WaitForChild("Shared", 60)
	if not (world and shared) then
		return
	end
	watchRoot(world)
	watchRoot(shared)
	task.wait(2)
	if auto and not existing() then
		rebuild()
	end
end)

-- Hallen-Layout anlegen: kompletter Ausbau von Plot 1 (je Bauschritt ein Model, Außenbereich als
-- Folder "Exterior") in Workspace.HallLayout, speicherbar. Im Spiel übernimmt der Server dieses
-- Layout für alle Plots (World/HallLayout). Gibt es schon eins, wird es NICHT überschrieben.
local function createLayout()
	if workspace:FindFirstChild("HallLayout") then
		warn("[Idle Miner] Workspace.HallLayout gibt es schon – zum Neuaufbau erst löschen")
		return
	end
	-- Folder: in Studio wählt ein Klick dann das einzelne Objekt statt der ganzen Halle
	local layout = Instance.new("Folder")
	layout.Name = "HallLayout"
	local recording = ChangeHistoryService:TryBeginRecording("Idle Miner Hall Layout")
	local ok, err = withModules(function(worldClone, sharedClone)
		local BuildSteps = require(sharedClone:FindFirstChild("Definitions"):FindFirstChild("BuildSteps") :: ModuleScript) :: any
		local PlotBuilder = require(worldClone:FindFirstChild("PlotBuilder") :: ModuleScript) :: any
		local BuildTemplates = require(worldClone:FindFirstChild("BuildTemplates") :: ModuleScript) :: any
		local PlotExterior = require(worldClone:FindFirstChild("PlotExterior") :: ModuleScript) :: any
		local HallLayout = require(worldClone:FindFirstChild("HallLayout") :: ModuleScript) :: any
		local origin = PlotBuilder.getPlotCFrame(SHOWCASE_PLOT)
		layout:SetAttribute("Origin", origin)
		HallLayout.makeOrigin(layout, origin)
		for _, step in BuildSteps.List do
			local model = BuildTemplates.build(step.Id, origin)
			if model then
				HallLayout.toLayoutForm(model).Parent = layout
			end
		end
		local holder = Instance.new("Model")
		PlotExterior.build(holder, origin)
		local exterior = holder:FindFirstChild("Exterior")
		if exterior then
			exterior.Parent = layout
		end
		holder:Destroy()
	end)
	if ok then
		layout.Parent = workspace
		print("[Idle Miner] Workspace.HallLayout angelegt – Objekte verschieben und Place speichern")
	else
		layout:Destroy()
		warn(`[Idle Miner] Hallen-Layout fehlgeschlagen: {err}`)
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
end

layoutButton.Click:Connect(function()
	createLayout()
	layoutButton:SetActive(false)
end)

workspace.ChildAdded:Connect(refreshButton)
workspace.ChildRemoved:Connect(refreshButton)
refreshButton()

-- UI-Vorschau (D-130, Felix 2026-11-30): Knopf „Robux UI“ zeigt das Robux-Menü ohne Spieltest.
-- Liegt in CoreGui: wird nicht gespeichert und nicht ins Spiel kopiert. Neuer Code baut die offene
-- Vorschau neu auf. Gleiche Ansicht wie im Spiel (UI/RobuxShopView), gleiche Skalierung wie
-- UIPolishController.
local UI_PREVIEW_NAME = "IdleMinerUiPreview"
local UI_SHARED_NAME = "_PreviewUiShared"
local CoreGui = game:GetService("CoreGui")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local uiButton = toolbar:CreateButton(
	"IdleMinerRobuxUi",
	"Zeigt das Robux-Menü direkt in Studio an bzw. blendet es aus (ohne Spieltest)",
	"",
	"Robux UI"
)
uiButton.ClickableWhenViewportHidden = true

local uiGui: ScreenGui? = nil
local uiConnection: RBXScriptConnection? = nil

local function closeUi()
	if uiConnection then
		uiConnection:Disconnect()
		uiConnection = nil
	end
	if uiGui then
		uiGui:Destroy()
		uiGui = nil
	end
	uiButton:SetActive(false)
end

local function openUi()
	closeUi()
	local scripts = StarterPlayer:FindFirstChild("StarterPlayerScripts")
	local ui = scripts and scripts:FindFirstChild("UI")
	local original = ReplicatedStorage:FindFirstChild("Shared")
	if not (ui and original) then
		warn("[Idle Miner UI] StarterPlayerScripts.UI oder ReplicatedStorage.Shared fehlt – ist Rojo verbunden?")
		return
	end
	-- frische Module wie bei der Welt-Vorschau
	local shared = original:Clone()
	shared.Name = UI_SHARED_NAME
	shared.Archivable = false
	local clone = ui:Clone()
	clone.Name = "_PreviewUi"
	clone.Archivable = false
	local template = clone:FindFirstChild("MineOS_Laptop")
	if template then
		template:Destroy()
	end
	local ok, err = pcall(function()
		for _, root in { clone, shared } do
			for _, d in root:GetDescendants() do
				if d:IsA("ModuleScript") then
					local source = string.gsub(d.Source, 'ReplicatedStorage:WaitForChild%("Shared"%)', `game:GetService("ServerStorage"):WaitForChild("{UI_SHARED_NAME}")`)
					if source ~= d.Source then
						d.Source = source
					end
				end
			end
		end
		shared.Parent = ServerStorage
		clone.Parent = ServerStorage
		local view = require(clone:FindFirstChild("RobuxShopView") :: ModuleScript) :: any
		local gui, page = view.create(closeUi)
		uiGui = gui
		gui.Name = UI_PREVIEW_NAME
		gui.Archivable = false
		view.fill(page)
		-- Skalierung nach Bildschirmhöhe wie im Spiel
		local theme = require(shared:FindFirstChild("Config"):FindFirstChild("UITheme") :: ModuleScript) :: any
		local panel = gui:FindFirstChild("Panel") :: Frame
		local scale = Instance.new("UIScale")
		scale.Parent = panel
		local function rescale()
			local camera = workspace.CurrentCamera
			local height = if camera then camera.ViewportSize.Y else theme.Scale.ReferenceHeight
			scale.Scale = math.clamp(height / theme.Scale.ReferenceHeight, theme.Scale.Min, theme.Scale.Max)
		end
		rescale()
		local camera = workspace.CurrentCamera
		if camera then
			uiConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
		end
		gui.Enabled = true
		gui.Parent = CoreGui
	end)
	clone:Destroy()
	shared:Destroy()
	if ok then
		uiButton:SetActive(true)
	else
		closeUi()
		warn(`[Idle Miner UI] Vorschau fehlgeschlagen: {err}`)
	end
end

uiButton.Click:Connect(function()
	if uiGui then
		closeUi()
	else
		openUi()
	end
end)

-- Offene Vorschau bei neuem Code aktualisieren (gesammelt nach kurzer Ruhe)
local uiPending = false
local function onUiCodeChanged()
	if not uiGui or uiPending then
		return
	end
	uiPending = true
	task.delay(1.5, function()
		uiPending = false
		if uiGui then
			openUi()
		end
	end)
end
local function watchUiRoot(root: Instance?)
	if not root then
		return
	end
	local function watch(d: Instance)
		if d:IsA("LuaSourceContainer") then
			d:GetPropertyChangedSignal("Source"):Connect(onUiCodeChanged)
		end
	end
	for _, d in root:GetDescendants() do
		watch(d)
	end
	root.DescendantAdded:Connect(function(d)
		watch(d)
		onUiCodeChanged()
	end)
end
task.spawn(function()
	local scripts = StarterPlayer:WaitForChild("StarterPlayerScripts", 60)
	watchUiRoot(scripts and scripts:WaitForChild("UI", 60))
	watchUiRoot(ReplicatedStorage:WaitForChild("Shared", 60))
end)

plugin.Unloading:Connect(closeUi)
