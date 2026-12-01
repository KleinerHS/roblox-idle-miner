--!strict
-- Einheitliche Rückgabewerte für Services und Remotes (docs/15 §19).
-- Die UI übersetzt Codes in Text; Services liefern nie Fließtext an den Client.

export type Ok<T> = { success: true, value: T }
export type Err = { success: false, code: string }
export type Result<T> = Ok<T> | Err

local Codes = table.freeze({
	OK = "OK",
	INVALID_ARGUMENT = "INVALID_ARGUMENT",
	RATE_LIMITED = "RATE_LIMITED",
	DATA_NOT_LOADED = "DATA_NOT_LOADED",
	NOT_OWNER = "NOT_OWNER",
	NO_PLOT = "NO_PLOT",
	NOT_ENOUGH_MONEY = "NOT_ENOUGH_MONEY",
	LEVEL_TOO_LOW = "LEVEL_TOO_LOW",
	-- Vorgänger muss erst gekauft werden (D-088)
	PREDECESSOR_REQUIRED = "PREDECESSOR_REQUIRED",
	-- Drill-Shop: Vorrat dieser Sorte für das aktuelle Zeitfenster aufgebraucht (D-116)
	OUT_OF_STOCK = "OUT_OF_STOCK",
	-- Spawnplatz vor dem Laden ist von fremden Fahrzeugen belegt (D-117)
	SPAWN_BLOCKED = "SPAWN_BLOCKED",
	-- Handel: passt nicht in den Rucksack des Empfängers (D-122)
	TRADE_NO_ROOM = "TRADE_NO_ROOM",
	-- Teleporter geht nicht im Fahrzeug (D-139)
	LEAVE_VEHICLE = "LEAVE_VEHICLE",
	NOT_AVAILABLE = "NOT_AVAILABLE",
	ALREADY_DONE = "ALREADY_DONE",
	NAME_INVALID = "NAME_INVALID",
	NAME_FILTERED = "NAME_FILTERED",
	FILTER_FAILED = "FILTER_FAILED",
	BACKPACK_FULL = "BACKPACK_FULL",
	TOO_FAR = "TOO_FAR",
	NOT_IN_MINE = "NOT_IN_MINE",
	COOLDOWN = "COOLDOWN",
	NO_PICKAXE = "NO_PICKAXE",
	NOTHING_TO_SELL = "NOTHING_TO_SELL",
	NOT_OWNED = "NOT_OWNED",
	STORAGE_FULL = "STORAGE_FULL",
	SLOT_TAKEN = "SLOT_TAKEN",
	STORAGE_REQUIRED = "STORAGE_REQUIRED",
	GARAGE_REQUIRED = "GARAGE_REQUIRED",
	BAYS_FULL = "BAYS_FULL",
	VEHICLE_FULL = "VEHICLE_FULL",
	NOTHING_TO_LOAD = "NOTHING_TO_LOAD",
	SMELTER_FULL = "SMELTER_FULL",
	TRADE_BUSY = "TRADE_BUSY",
	TRADE_DISABLED = "TRADE_DISABLED",
	IN_VEHICLE = "IN_VEHICLE",
	INTERNAL_ERROR = "INTERNAL_ERROR",
})

local Result = {
	Codes = Codes,
}

function Result.ok<T>(value: T): Ok<T>
	return { success = true, value = value }
end

function Result.err(code: string): Err
	return { success = false, code = code }
end

return table.freeze(Result)
