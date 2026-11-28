--!strict
-- Kisten-Lager (Phase 13b-2, Felix 2026-10-10): Das Firmenlager und die beiden Ofen-Lager bestehen
-- aus Palettenboxen; jede gekaufte Kiste erhöht die Kapazität um CrateSize Einheiten.
-- Seit D-114 (Felix 2026-11-28: „der Platz im Lager soll einfach allgemein sein, die Kisten sind nur
-- Optik“) ist der Platz gemeinsam für alle Sorten: Kapazität = Kisten × CrateSize, egal wie die
-- Sorten verteilt sind. Die Kisten zeigen die Füllung nur noch an.
-- Gemeinsame Regeln für Server (Logik) und Client (Anzeige).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BalanceConfig = require(ReplicatedStorage:WaitForChild("Shared").Config.BalanceConfig)
local Types = require(ReplicatedStorage:WaitForChild("Shared").Types)

local CrateLogic = {}

CrateLogic.Size = BalanceConfig.Storage.CrateSize

-- Kisten, die eine Menge einer Sorte belegt
function CrateLogic.cratesFor(amount: number): number
	if amount <= 0 then
		return 0
	end
	return math.ceil(amount / CrateLogic.Size)
end

local function total(items: Types.ItemCounts): number
	local n = 0
	for _, amount in items do
		if amount > 0 then
			n += amount
		end
	end
	return n
end

-- Gefüllte Kisten (Anzeige): Gesamtmenge / Kistengröße, aufgerundet
function CrateLogic.used(items: Types.ItemCounts): number
	return CrateLogic.cratesFor(total(items))
end

-- Wie viel von `id` passt noch hinein (bei `crates` Kisten insgesamt)? Gemeinsamer Platz (D-114)
function CrateLogic.freeFor(items: Types.ItemCounts, crates: number, id: string): number
	local _ = id
	return math.max(0, crates * CrateLogic.Size - total(items))
end

-- Passen alle Zugänge gleichzeitig hinein (z. B. Handel, Rucksack abladen)?
function CrateLogic.fits(items: Types.ItemCounts, crates: number, additions: { [string]: number }): boolean
	return total(items) + total(additions) <= crates * CrateLogic.Size
end

-- Ist kein Platz mehr für irgendetwas Neues?
function CrateLogic.isFull(items: Types.ItemCounts, crates: number): boolean
	return total(items) >= crates * CrateLogic.Size
end

-- Preis der n-ten Kiste des Firmenlagers (Felix: 1. $100, 2. $500, 3. $1.000, danach ×1,5)
function CrateLogic.price(n: number): number
	local cfg = BalanceConfig.Storage
	if n <= #cfg.CratePrices then
		return cfg.CratePrices[n]
	end
	local last = cfg.CratePrices[#cfg.CratePrices]
	return math.floor(last * cfg.CrateGrowth ^ (n - #cfg.CratePrices) + 0.5)
end

return table.freeze(CrateLogic)
