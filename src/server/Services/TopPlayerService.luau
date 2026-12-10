--!strict
-- „Best company in town“ (Felix 2026-12-06, D-153): Über der Map-Mitte schweben Kopf und Schultern
-- des besten Spielers auf diesem Server, darunter sein Firmenname und „Best company in town“.
-- Bester = höchste Prestige-Zahl, dann höchstes Mining-Level, dann meistes Geld (nur Spieler mit
-- eingerichteter Firma). Die Büste kommt aus dem aktuellen Avatar (GetAppliedDescription), damit es
-- auch in Studio ohne Web-Abfrage geht. Drehen macht der Client (PlotMarkerController).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutConfig = require(Shared.Config.LayoutConfig)
local Log = require(Shared.Util.Log)

local DataService = require(script.Parent.DataService)

local TAG = "TopPlayerService"
local CHECK_SECONDS = 10
-- Büste: Größe (Faktor zum Avatar) und Höhe der Büstenmitte über dem Boden der Mitte
local BUST_SCALE = 9
local BUST_HEIGHT = 72
-- Schrift unter der Büste
local TEXT_HEIGHT = 50
local GOLD = Color3.fromRGB(255, 205, 60)
local STROKE = Color3.fromRGB(30, 34, 42)
-- Nur diese Teile bleiben (Kopf und Schultern)
local KEEP = { Head = true, UpperTorso = true, LeftUpperArm = true, RightUpperArm = true, Torso = true }

local TopPlayerService = {}

local folder: Model? = nil
local currentUserId: number? = nil
local currentName: string? = nil

local function score(data: any): (number, number, number)
	return data.Prestige.Count or 0, data.MiningLevel or 0, data.Cash or 0
end

local function better(a: any, b: any): boolean
	local a1, a2, a3 = score(a)
	local b1, b2, b3 = score(b)
	if a1 ~= b1 then
		return a1 > b1
	end
	if a2 ~= b2 then
		return a2 > b2
	end
	return a3 > b3
end

local function findBest(): (Player?, string?)
	local best: Player? = nil
	local bestData: any = nil
	for _, player in Players:GetPlayers() do
		local data = DataService.Get(player)
		if data and data.Company.Created and data.Company.Name ~= "" then
			if not bestData or better(data, bestData) or (not better(bestData, data) and player.UserId < (best :: Player).UserId) then
				best, bestData = player, data
			end
		end
	end
	return best, if bestData then bestData.Company.Name else nil
end

local function getFolder(): Model
	local f = folder
	if f and f.Parent then
		return f
	end
	local m = Instance.new("Model")
	m.Name = "TopPlayerDisplay"
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	m.Parent = workspace
	folder = m
	return m
end

local function center(): Vector3
	local c = LayoutConfig.MapCenter
	return Vector3.new(c.X, LayoutConfig.GroundY, c.Z)
end

local function setText(companyName: string)
	local root = getFolder()
	local anchor = root:FindFirstChild("Caption")
	if not anchor then
		local p = Instance.new("Part")
		p.Name = "Caption"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Transparency = 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.CFrame = CFrame.new(center() + Vector3.new(0, TEXT_HEIGHT, 0))
		p.Parent = root
		local gui = Instance.new("BillboardGui")
		gui.Name = "Display"
		gui.Size = UDim2.new(60, 0, 14, 0)
		gui.LightInfluence = 0
		gui.MaxDistance = 2000
		gui.Parent = p
		for i, line in { { Name = "Company", Y = 0, H = 0.62, Color = Color3.fromRGB(250, 250, 248) }, { Name = "Subtitle", Y = 0.62, H = 0.38, Color = GOLD } } do
			local l = Instance.new("TextLabel")
			l.Name = line.Name
			l.Position = UDim2.fromScale(0, line.Y)
			l.Size = UDim2.fromScale(1, line.H)
			l.BackgroundTransparency = 1
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.TextColor3 = line.Color
			l.TextStrokeColor3 = STROKE
			l.TextStrokeTransparency = 0.2
			l.Text = if i == 2 then "Best company in town" else ""
			l.LayoutOrder = i
			l.Parent = gui
		end
		anchor = p
	end
	local gui = (anchor :: Instance):FindFirstChild("Display")
	local label = gui and gui:FindFirstChild("Company")
	if label and label:IsA("TextLabel") then
		label.Text = companyName
	end
end

local function clear()
	if folder then
		folder:Destroy()
		folder = nil
	end
	currentUserId, currentName = nil, nil
end

-- Büste aus dem aktuellen Avatar bauen; nil, wenn kein Charakter da ist
local function buildBust(player: Player): Model?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	local ok, model = pcall(function()
		local description = humanoid:GetAppliedDescription()
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		Log.warn(TAG, `Büste für {player.Name} fehlgeschlagen: {model}`)
		return nil
	end
	local bust = model :: Model
	bust.Name = "Bust"
	local h = bust:FindFirstChildOfClass("Humanoid")
	if h then
		h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		h.RequiresNeck = false
		h.BreakJointsOnDeath = false
		h:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	end
	-- Accessoires an Hüfte/Beinen/Unterarmen mit entfernen
	for _, child in bust:GetChildren() do
		if child:IsA("Accessory") then
			local handle = child:FindFirstChild("Handle")
			local weld = handle and handle:FindFirstChildWhichIsA("Weld")
			local attached = weld and (if weld.Part0 == handle then weld.Part1 else weld.Part0)
			if attached and not KEEP[attached.Name] then
				child:Destroy()
			end
		end
	end
	for _, child in bust:GetChildren() do
		if child:IsA("BasePart") and not KEEP[child.Name] then
			child:Destroy()
		end
	end
	-- Nur der Oberkörper ist verankert; Kopf, Arme und Accessoires hängen weiter an ihren Gelenken
	-- (Neck, Shoulder, AccessoryWeld). D-165: Vorher war alles verankert – das frisch erzeugte Modell
	-- hat außerhalb des Workspace aber noch keine aufgelösten Positionen, der Kopf blieb so tausende
	-- Studs entfernt stehen und seine Gesichtsoberfläche zog sich als Strich über die Map.
	local torso = bust:FindFirstChild("UpperTorso") or bust:FindFirstChild("Torso")
	if not (torso and torso:IsA("BasePart")) then
		bust:Destroy()
		return nil
	end
	bust.PrimaryPart = torso
	for _, d in bust:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = d == torso
			d.Massless = d ~= torso
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = false
		end
	end
	bust:ScaleTo(BUST_SCALE)
	bust:PivotTo(CFrame.new(center() + Vector3.new(0, BUST_HEIGHT, 0)))
	return bust
end

local function refresh()
	local best, companyName = findBest()
	if not best or not companyName then
		if folder then
			clear()
		end
		return
	end
	local root = getFolder()
	if currentUserId ~= best.UserId or not root:FindFirstChild("Bust") then
		local bust = buildBust(best)
		if not bust then
			return
		end
		local old = root:FindFirstChild("Bust")
		if old then
			old:Destroy()
		end
		bust.Parent = root
		currentUserId = best.UserId
		Log.info(TAG, `Beste Firma: {companyName} ({best.Name})`)
	end
	if currentName ~= companyName then
		setText(companyName)
		currentName = companyName
	end
	root:SetAttribute("UserId", best.UserId)
end

function TopPlayerService.Init() end

function TopPlayerService.Start()
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh)
			if not ok then
				warn(`[Server][TopPlayerService] {err}`)
			end
			task.wait(CHECK_SECONDS)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if player.UserId == currentUserId then
			task.defer(function()
				currentUserId = nil
				pcall(refresh)
			end)
		end
	end)
end

return TopPlayerService
