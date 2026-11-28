--!strict
-- Drill-Shop-Vorrat (Felix 2026-11-28, D-116): je Drill-Sorte gibt es pro Spieler StockPerType Stück,
-- alle RestockSeconds wird für alle gleichzeitig aufgefüllt (feste Zeitfenster ab Unix-Zeit 0).
-- Gemeinsame Regeln für Server (Kauf) und Client (Anzeige, Countdown).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BalanceConfig = require(ReplicatedStorage:WaitForChild("Shared").Config.BalanceConfig)

local DrillShopLogic = {}

local cfg = BalanceConfig.DrillShop
DrillShopLogic.StockPerType = cfg.StockPerType
DrillShopLogic.RestockSeconds = cfg.RestockSeconds

-- Nummer des aktuellen Zeitfensters
function DrillShopLogic.window(now: number): number
	return math.floor(now / cfg.RestockSeconds)
end

-- Sekunden bis zum nächsten Auffüllen
function DrillShopLogic.secondsLeft(now: number): number
	return math.max(0, (DrillShopLogic.window(now) + 1) * cfg.RestockSeconds - now)
end

-- Noch kaufbar von einer Sorte (gekaufte Anzahl gilt nur im gespeicherten Fenster)
function DrillShopLogic.remaining(savedWindow: number?, bought: { [string]: number }?, typeId: string, now: number): number
	if savedWindow ~= DrillShopLogic.window(now) or not bought then
		return cfg.StockPerType
	end
	return math.max(0, cfg.StockPerType - (bought[typeId] or 0))
end

-- „07:32“
function DrillShopLogic.format(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", s // 60, s % 60)
end

return table.freeze(DrillShopLogic)
