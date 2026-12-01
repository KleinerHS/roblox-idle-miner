--!strict
-- Teleporter (Gamepass, D-139): wer den Pass besitzt, hat dauerhaft das Werkzeug „Teleporter“ im
-- Inventar (auch nach Respawn). Das Ziel wählt der Client, Besitz, Zustand und Position prüft und
-- setzt nur der Server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LayoutConfig = require(Shared.Config.LayoutConfig)
local TeleportTargets = require(Shared.Definitions.TeleportTargets)
local Result = require(Shared.Util.Result)
local Log = require(Shared.Util.Log)

local TeleporterTool = require(script.Parent.Parent.World.TeleporterTool)
local ElevatorService = require(script.Parent.ElevatorService)
local PlotService = require(script.Parent.PlotService)
local RemoteService = require(script.Parent.RemoteService)
local RobuxService = require(script.Parent.RobuxService)
local TradeService = require(script.Parent.TradeService)

local TAG = "TeleporterService"
local PRODUCT = "robux_teleporter"
-- Höhe der Figur über dem Boden beim Absetzen
local STAND_HEIGHT = 4
local COOLDOWN = 3

local TeleporterService = {}

local lastUse: { [Player]: number } = {}

-- Werkzeug geben, falls es fehlt (genau eins)
local function giveTool(player: Player)
	if not RobuxService.Owns(player, PRODUCT) then
		return
	end
	local backpack = player:FindFirstChildOfClass("Backpack")
	local character = player.Character
	if not backpack or not character then
		return
	end
	if backpack:FindFirstChild(TeleporterTool.ToolName) or character:FindFirstChild(TeleporterTool.ToolName) then
		return
	end
	TeleporterTool.build().Parent = backpack
end

-- Platz vor der Ladenfront, Blick zum Laden (gleicher Rahmen wie in den Shop-Buildern)
local function frontOf(shopKey: string, distance: number): CFrame?
	local shop = (LayoutConfig :: any)[shopKey]
	if not shop then
		return nil
	end
	local c = LayoutConfig.MapCenter
	local pos = Vector3.new(c.X + shop.Offset.X, LayoutConfig.GroundY + 1, c.Z + shop.Offset.Y)
	local a = math.rad(shop.SectorAngle)
	local frame = CFrame.lookAt(pos, pos - Vector3.new(math.cos(a), 0, -math.sin(a)))
	local at = (frame * CFrame.new(0, STAND_HEIGHT, -shop.Size.Z / 2 - distance)).Position
	return CFrame.lookAt(at, Vector3.new(pos.X, at.Y, pos.Z))
end

local function destination(player: Player, target: TeleportTargets.TeleportTarget): (CFrame?, string?)
	if target.Id == "base" then
		local plot = PlotService.GetPlot(player)
		local spawnPoint = plot and plot:FindFirstChild("SpawnPoint")
		if spawnPoint and spawnPoint:IsA("BasePart") then
			return spawnPoint.CFrame + Vector3.new(0, 3, 0), nil
		end
		return nil, Result.Codes.NO_PLOT
	elseif target.Id == "robux" then
		local environment = workspace:FindFirstChild("Environment")
		local area = environment and environment:FindFirstChild("CenterArea")
		local stand = area and area:FindFirstChild("RobuxStand")
		local deck = stand and stand:FindFirstChild("Deck")
		if deck and deck:IsA("BasePart") then
			-- vor dem Tresen, Blick zum Stand (Vorderseite = -Z)
			return deck.CFrame * CFrame.new(0, STAND_HEIGHT, -10) * CFrame.Angles(0, math.rad(180), 0), nil
		end
	elseif target.Shop then
		local cf = frontOf(target.Shop, target.Distance or 9)
		if cf then
			return cf, nil
		end
	end
	return nil, Result.Codes.NOT_AVAILABLE
end

local function go(player: Player, targetId: unknown)
	if typeof(targetId) ~= "string" then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	local target = TeleportTargets.ById[targetId]
	if not target then
		return Result.err(Result.Codes.INVALID_ARGUMENT)
	end
	if not RobuxService.Owns(player, PRODUCT) then
		return Result.err(Result.Codes.NOT_OWNED)
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") then
		return Result.err(Result.Codes.NOT_AVAILABLE)
	end
	-- Werkzeug muss in der Hand sein; im Fahrzeug würde man das Auto mitreißen
	if not character:FindFirstChild(TeleporterTool.ToolName) then
		return Result.err(Result.Codes.NOT_AVAILABLE)
	end
	if humanoid.SeatPart then
		return Result.err(Result.Codes.LEAVE_VEHICLE)
	end
	if TradeService.IsTrading(player) then
		return Result.err(Result.Codes.TRADE_BUSY)
	end
	if lastUse[player] and os.clock() - lastUse[player] < COOLDOWN then
		return Result.err(Result.Codes.RATE_LIMITED)
	end
	local cf, code = destination(player, target)
	if not cf then
		return Result.err(code or Result.Codes.NOT_AVAILABLE)
	end
	lastUse[player] = os.clock()
	if not ElevatorService.TeleportToSurface(player, cf) then
		return Result.err(Result.Codes.RATE_LIMITED)
	end
	Log.debug(TAG, `{player.Name} teleportiert zu {target.Id}`)
	return Result.ok(target.Id)
end

function TeleporterService.Init()
	RemoteService.OnInvoke("TeleporterGo", go)
end

function TeleporterService.Start()
	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function()
			-- Nach dem Respawn ist das Backpack neu; einen Frame warten, bis es steht
			task.defer(giveTool, player)
		end)
		giveTool(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	RobuxService.PassOwned:Connect(function(player, productId)
		if productId == PRODUCT then
			giveTool(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		lastUse[player] = nil
	end)
end

return TeleporterService
