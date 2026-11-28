--!strict
-- Datenschema v15: zentrales Default-Profil und Migrationen (docs/14 §3, §20).
-- Regeln:
--  * Defaults gibt es nur hier.
--  * Jede Strukturänderung erhöht CURRENT_VERSION und bekommt eine Migration
--    in MIGRATIONS[alteVersion] (alteVersion → alteVersion + 1).
--  * Migrationen ändern nur Struktur, nie Werte "nach Gefühl".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BalanceConfig = require(Shared.Config.BalanceConfig)
local Pickaxes = require(Shared.Definitions.Pickaxes)
local Backpacks = require(Shared.Definitions.Backpacks)
local Mines = require(Shared.Definitions.Mines)
local Drills = require(Shared.Definitions.Drills)
local Types = require(Shared.Types)
local Leveling = require(Shared.Util.Leveling)

local CURRENT_VERSION = 16

local DataSchema = {
	CurrentVersion = CURRENT_VERSION,
}

-- XP-Kurve bis D-087 (abschnittsweise Potenzkurve, D-042). Nur für die Migration v13 → v14,
-- um den Fortschritt im aktuellen Level anteilig zu übernehmen.
local OLD_XP_SEGMENTS = {
	{ UpTo = 10, Exponent = 1.5 },
	{ UpTo = 25, Exponent = 4.6 },
	{ UpTo = 50, Exponent = 6.9 },
	{ UpTo = 100, Exponent = 0 },
	{ UpTo = math.huge, Exponent = 2 },
}
local function oldXPRequired(level: number): number
	local value, from = 100, 1
	for _, segment in OLD_XP_SEGMENTS do
		local upTo = math.min(level, segment.UpTo)
		value *= (upTo / from) ^ segment.Exponent
		from = upTo
		if level <= segment.UpTo then
			break
		end
	end
	return math.max(1, math.floor(value))
end

-- Vorlage für neue Spieler. Wird auch genutzt, um fehlende Felder alter Profile zu
-- ergänzen (Reconcile), deshalb keine zeitabhängigen Werte hier.
local TEMPLATE: Types.PlayerData = {
	DataVersion = CURRENT_VERSION,

	Cash = BalanceConfig.StartCash,
	MiningLevel = 1,
	MiningXP = 0,

	Prestige = {
		Count = 0,
	},

	Company = {
		Created = false,
		Name = "",
		LogoId = "",
		ColorId = "",
	},

	Equipment = {
		OwnedPickaxes = { [Pickaxes.StarterId] = true },
		EquippedPickaxe = Pickaxes.StarterId,
		OwnedBackpacks = { [Backpacks.StarterId] = true },
		EquippedBackpack = Backpacks.StarterId,
		LuckLevel = 0,
	},

	Backpack = {},
	Buildings = {},
	UnlockedMines = { [Mines.StartMineId] = true },
	Entitlements = {},

	-- Firmenlager (v2): ein gemeinsamer Bestand über alle Materialien (docs/06 §13–14)
	Storage = {
		Crates = BalanceConfig.Storage.StartCrates,
		Capacity = BalanceConfig.Storage.StartCrates * BalanceConfig.Storage.CrateSize,
		Items = {},
	},

	-- Worker (v3): angestellte Mitarbeiter je Arbeitsplatz (docs/05 §21)
	Workers = {},
	WorkerSeq = 0,

	-- Produktionspuffer (v3): Erz an den Mining-Slots je Mine und im Elevator (docs/06 §20)
	Production = {
		MineBuffers = {},
		ElevatorBuffer = {},
		ElevatorCapacity = BalanceConfig.Elevator.StartCapacity,
	},

	-- Maschinen (v4): gekaufte Drills mit Instanz-ID, platziert oder im Inventar (docs/10 §38)
	Machines = {
		Drills = {},
		-- Förderbänder (v7) mit Instanz-ID, eingesetzt an einem festen Platz oder im Inventar
		Conveyors = {},
		Seq = 0,
		-- je Maschinentyp einmal gekauft (v15, Vorgänger-Regel D-088)
		BoughtTypes = {},
		-- Drill-Shop-Vorrat (v16, D-116)
		ShopWindow = 0,
		ShopBought = {},
	},

	-- Offline-Upgrades (D-088): gekaufte Stufen Effizienz und Dauer
	Offline = {
		EfficiencyLevel = 0,
		DurationLevel = 0,
	},

	-- Fahrzeuge (v5): Fuhrpark, Ladung je Fahrzeug, Garagen-Stellplatz (D-009, D-016)
	Vehicles = {
		Owned = {},
		Seq = 0,
	},

	-- Schmelzer (v6): Einfülltrichter, Barrenablage, Priorität ("" = wertvollstes zuerst, D-011)
	Smelter = {
		Input = {},
		Output = {},
		Priority = "",
	},

	-- Einstellungen (v8): Handelsanfragen erlauben (docs/13 §12)
	Settings = {
		TradeRequests = true,
	},

	Stats = {
		FirstJoinTime = 0,
		JoinCount = 0,
		PlotClaimed = false,
	},

	LastValidTime = 0,
}

-- Tiefe Kopie (für neue Profile, damit die Vorlage nie verändert wird).
local function deepCopy<T>(value: T): T
	if typeof(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value :: any do
		copy[k] = deepCopy(v)
	end
	return copy :: any
end

function DataSchema.getTemplate(): Types.PlayerData
	return deepCopy(TEMPLATE)
end

-- MIGRATIONS[n] überführt ein Profil von Version n nach n + 1.
local MIGRATIONS: { [number]: (data: { [string]: any }) -> () } = {
	-- v1 → v2: Firmenlager ergänzt (Phase 4)
	[1] = function(data)
		if typeof(data.Storage) ~= "table" then
			data.Storage = { Capacity = 1000, Items = {} } -- damaliger Startwert (docs/06 §14)
		end
	end,
	-- v2 → v3: Worker und Produktionspuffer ergänzt (Phase 4b)
	[2] = function(data)
		if typeof(data.Workers) ~= "table" then
			data.Workers = {}
		end
		if typeof(data.WorkerSeq) ~= "number" then
			data.WorkerSeq = 0
		end
		if typeof(data.Production) ~= "table" then
			data.Production = { MineBuffers = {}, ElevatorBuffer = {}, ElevatorCapacity = BalanceConfig.Elevator.StartCapacity }
		end
	end,
	-- v3 → v4: Maschinen-Inventar (Drills) ergänzt (Phase 5)
	[3] = function(data)
		if typeof(data.Machines) ~= "table" then
			data.Machines = { Drills = {}, Seq = 0 }
		end
	end,
	-- v4 → v5: Fahrzeuge ergänzt (Phase 6)
	[4] = function(data)
		if typeof(data.Vehicles) ~= "table" then
			data.Vehicles = { Owned = {}, Seq = 0 }
		end
	end,
	-- v5 → v6: Schmelzer ergänzt (Phase 7)
	[5] = function(data)
		if typeof(data.Smelter) ~= "table" then
			data.Smelter = { Input = {}, Output = {}, Priority = "" }
		end
	end,
	-- v6 → v7: Förderbänder ergänzt (Phase 7b)
	[6] = function(data)
		if typeof(data.Machines) == "table" and typeof(data.Machines.Conveyors) ~= "table" then
			data.Machines.Conveyors = {}
		end
	end,
	-- v7 → v8: Einstellungen ergänzt (Phase 9)
	[7] = function(data)
		if typeof(data.Settings) ~= "table" then
			data.Settings = { TradeRequests = true }
		end
	end,
	-- v8 → v9: Lager aus Kisten (D-037). Bisherige Kapazität bleibt als Kistenzahl erhalten,
	-- mindestens so viele Kisten, wie der vorhandene Bestand belegt.
	[8] = function(data)
		local size = BalanceConfig.Storage.CrateSize
		local storage = data.Storage
		local crates = math.ceil((storage.Capacity or 0) / size)
		local used = 0
		for _, n in storage.Items or {} do
			if n > 0 then
				used += math.ceil(n / size)
			end
		end
		crates = math.clamp(math.max(crates, used), 0, BalanceConfig.Storage.MaxCrates)
		storage.Crates = crates
		storage.Capacity = crates * size
	end,
	-- v9 → v10: Transport-Worker entfallen (Felix 2026-10-18, D-041). Vorhandene werden entlassen,
	-- die Einstellungskosten gibt es voll zurück.
	[9] = function(data)
		local refund = 0
		for id, worker in data.Workers or {} do
			if worker.Role == "Transport" then
				data.Workers[id] = nil
				refund += BalanceConfig.Workers.Transport.HireCost
			end
		end
		data.Cash = (data.Cash or 0) + refund
	end,
	-- v10 → v11: Mining Luck (D-007)
	[10] = function(data)
		data.Equipment = data.Equipment or {}
		data.Equipment.LuckLevel = data.Equipment.LuckLevel or 0
	end,
	-- v11 → v12: neue Spitzhacken-Stufen (D-071), alte IDs auf die Stufe mit denselben Werten
	[11] = function(data)
		local eq = data.Equipment
		if typeof(eq) ~= "table" then
			return
		end
		local owned = {}
		for id, v in eq.OwnedPickaxes or {} do
			owned[Pickaxes.LegacyIds[id] or id] = v
		end
		eq.OwnedPickaxes = owned
		if typeof(eq.EquippedPickaxe) == "string" then
			eq.EquippedPickaxe = Pickaxes.LegacyIds[eq.EquippedPickaxe] or eq.EquippedPickaxe
		end
	end,
	-- v13 → v14: Neubalancing (D-087). Das erreichte Level bleibt, der Fortschritt im Level wird
	-- anteilig auf den neuen XP-Bedarf umgerechnet (sonst würde alte Rest-XP mehrere Level
	-- auf einmal freischalten). Die Elevator-Kapazität wird auf die höchste neue Stufe gesetzt,
	-- die nicht größer als die bisherige ist (gekaufte Stufen bleiben, nichts wird verschenkt).
	[13] = function(data)
		local level = if typeof(data.MiningLevel) == "number" then math.max(1, math.floor(data.MiningLevel)) else 1
		local xp = if typeof(data.MiningXP) == "number" then math.max(0, data.MiningXP) else 0
		local fraction = math.clamp(xp / oldXPRequired(level), 0, 1)
		local newRequired = Leveling.xpRequired(level)
		data.MiningXP = math.min(math.floor(fraction * newRequired), newRequired - 1)

		local production = data.Production
		if typeof(production) == "table" and typeof(production.ElevatorCapacity) == "number" then
			local old = production.ElevatorCapacity
			local best = BalanceConfig.Elevator.StartCapacity
			for _, tier in BalanceConfig.Elevator.Upgrades do
				if tier.Capacity <= old and tier.Capacity > best then
					best = tier.Capacity
				end
			end
			production.ElevatorCapacity = best
		end
	end,
	-- v12 → v13: neue Rucksack-Stufen (D-074), alte IDs auf die Stufe mit denselben Werten
	[12] = function(data)
		local eq = data.Equipment
		if typeof(eq) ~= "table" then
			return
		end
		local owned = {}
		for id, v in eq.OwnedBackpacks or {} do
			owned[Backpacks.LegacyIds[id] or id] = v
		end
		eq.OwnedBackpacks = owned
		if typeof(eq.EquippedBackpack) == "string" then
			eq.EquippedBackpack = Backpacks.LegacyIds[eq.EquippedBackpack] or eq.EquippedBackpack
		end
	end,
	-- v14 → v15: Vorgänger-Regel für Drills (D-088). Alle Typen bis zum höchsten besessenen gelten als
	-- gekauft, damit bestehende Spieler nicht nachkaufen müssen.
	[14] = function(data)
		local machines = data.Machines
		if typeof(machines) ~= "table" then
			return
		end
		local bought = {}
		local highest = 0
		for _, record in machines.Drills or {} do
			local def = typeof(record) == "table" and Drills.Get(record.Type)
			if def then
				highest = math.max(highest, def.Tier)
			end
		end
		for _, def in Drills.List do
			if def.Tier <= highest then
				bought[def.Id] = true
			end
		end
		for _, record in machines.Conveyors or {} do
			if typeof(record) == "table" and typeof(record.Type) == "string" then
				bought[record.Type] = true
			end
		end
		machines.BoughtTypes = bought
	end,
	-- v15 → v16: Drill-Shop-Vorrat (D-116), anfangs nichts gekauft
	[15] = function(data)
		local machines = data.Machines
		if typeof(machines) ~= "table" then
			return
		end
		machines.ShopWindow = 0
		machines.ShopBought = {}
	end,
}

-- Bringt ein geladenes Profil auf CURRENT_VERSION. Gibt false zurück, wenn das Profil
-- von einer neueren Spielversion stammt (dann darf dieser Server es nicht beschreiben).
function DataSchema.migrate(data: { [string]: any }): (boolean, string?)
	local version = data.DataVersion
	if typeof(version) ~= "number" then
		-- Profil ohne Version = frisch angelegt aus der Vorlage
		data.DataVersion = CURRENT_VERSION
		return true, nil
	end
	if version > CURRENT_VERSION then
		return false, `Profil-Version {version} ist neuer als Server-Version {CURRENT_VERSION}`
	end
	while version < CURRENT_VERSION do
		local step = MIGRATIONS[version]
		if not step then
			return false, `Keine Migration von Version {version}`
		end
		step(data)
		version += 1
		data.DataVersion = version
	end
	return true, nil
end

return table.freeze(DataSchema)
