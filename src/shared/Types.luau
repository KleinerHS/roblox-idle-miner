--!strict
-- Gemeinsame Typen für Server und Client.

-- Menge je ID, z. B. { ore_coal = 12 }
export type ItemCounts = { [string]: number }

-- Angestellter Worker (docs/05 §21: fest an Mine + Slot gebunden)
export type WorkerRole = "Mining" | "Transport"
export type WorkerRecord = {
	Id: string,
	Role: WorkerRole,
	MineId: string,
	Slot: number,
}

-- Gekaufter Drill (docs/10 §38–39, §64): eigene Instanz-ID je Exemplar.
-- MineId/Slot gesetzt = platziert, nil = im Inventar verfügbar.
export type DrillRecord = {
	Id: string,
	Type: string,
	MineId: string?,
	Slot: number?,
	-- Upgrade-Level am Laptop (D-043), nil = 1
	Level: number?,
	-- Geschenk des Belohnungsbalkens (D-144)
	Gift: boolean?,
}

-- Gekauftes Förderband (docs/10 §38–39): Slot gesetzt = eingesetzt, nil = im Inventar
export type ConveyorRecord = {
	Id: string,
	Type: string,
	Slot: string?,
}

-- Gekauftes Fahrzeug (docs/07 §48, D-009, D-016): Ladung gehört zur Fahrzeug-ID.
-- Bay gesetzt = steht auf diesem Garagen-Stellplatz (1/2), nil = eingelagert.
export type VehicleRecord = {
	Id: string,
	Type: string,
	Cargo: ItemCounts,
	Bay: number?,
}

-- Schmelzer-Zustand (docs/06 §34–35, D-011)
export type SmelterState = {
	Input: ItemCounts,
	Output: ItemCounts,
	Priority: string,
}

-- Persistentes Spielerprofil. Struktur-Änderungen nur mit neuer DataVersion und
-- Migration (src/server/Data/DataSchema.luau, docs/14 §3).
export type PlayerData = {
	DataVersion: number,

	Cash: number,
	MiningLevel: number,
	-- XP innerhalb des aktuellen Levels
	MiningXP: number,

	Prestige: {
		Count: number,
	},

	Company: {
		Created: boolean,
		Name: string,
		LogoId: string,
		ColorId: string,
	},

	Equipment: {
		OwnedPickaxes: { [string]: boolean },
		EquippedPickaxe: string,
		OwnedBackpacks: { [string]: boolean },
		EquippedBackpack: string,
		-- Mining Luck (D-007), 0 = nichts gekauft
		LuckLevel: number,
	},

	-- Inhalt des Rucksacks
	Backpack: ItemCounts,

	-- Gekaufte Tycoon-Bauschritte (BuildSteps-IDs)
	Buildings: { [string]: boolean },

	-- Freigeschaltete Minen (Mines-IDs)
	UnlockedMines: { [string]: boolean },

	-- Robux-Käufe, bleiben bei Prestige (docs/14 §21)
	Entitlements: { [string]: boolean },

	-- Firmenlager (ab DataVersion 2): Gesamtkapazität und Bestand je Material
	Storage: {
		-- gekaufte Kisten (ab DataVersion 9); Capacity = Crates × CrateSize (abgeleitet)
		Crates: number,
		Capacity: number,
		Items: ItemCounts,
	},

	-- Worker (ab DataVersion 3)
	Workers: { [string]: WorkerRecord },
	WorkerSeq: number,

	-- Produktionspuffer (ab DataVersion 3)
	Production: {
		MineBuffers: { [string]: number },
		ElevatorBuffer: ItemCounts,
		ElevatorCapacity: number,
	},

	-- Maschinen (ab DataVersion 4): gekaufte Drills mit Instanz-ID
	Machines: {
		Drills: { [string]: DrillRecord },
		-- ab DataVersion 7
		Conveyors: { [string]: ConveyorRecord },
		Seq: number,
		-- ab DataVersion 14: je Maschinentyp einmal gekauft (Vorgänger-Regel, D-088)
		BoughtTypes: { [string]: boolean },
		-- ab DataVersion 16: Drill-Shop-Vorrat (D-116) – Zeitfenster und gekaufte Stück je Sorte darin
		ShopWindow: number,
		ShopBought: { [string]: number },
	},

	-- Offline-Upgrades (D-088), 0 = nichts gekauft, bei Prestige zurückgesetzt
	Offline: {
		EfficiencyLevel: number,
		DurationLevel: number,
	},

	-- Fahrzeuge (ab DataVersion 5): Fuhrpark mit Ladung je Fahrzeug
	Vehicles: {
		Owned: { [string]: VehicleRecord },
		Seq: number,
	},

	-- Schmelzer (ab DataVersion 6): Erz im Trichter, fertige Barren, bevorzugtes Erz ("" = auto)
	Smelter: SmelterState,

	-- Einstellungen (ab DataVersion 8)
	Settings: {
		-- Auto Sell (D-137) abgeschaltet; fehlt = an. Optional, deshalb keine neue DataVersion
		AutoSellOff: boolean?,
		-- Auto Clicker (D-138) abgeschaltet; fehlt = an
		AutoClickerOff: boolean?,
		TradeRequests: boolean,
	},

	Stats: {
		FirstJoinTime: number,
		JoinCount: number,
		-- Hat schon einmal ein Grundstück geclaimt (D-090): dann bekommt er beim Join automatisch
		-- einen freien Plot und spawnt im Büro, sonst vor dem Autohaus beim Starterauto
		PlotClaimed: boolean?,
		-- Gutgeschriebene Developer-Product-Käufe (D-143): PurchaseId -> os.time, die letzten 100.
		-- Verhindert doppelte Gutschrift, bleibt bei Prestige. Optional, keine neue DataVersion.
		Receipts: { [string]: number }?,
		-- Belohnungsbalken (D-144): ausgegebene Robux, gezählte Gamepässe, erhaltene Belohnungen
		RobuxSpent: number?,
		CountedPasses: { [string]: boolean }?,
		SpendClaimed: { [string]: boolean }?,
		-- Aufgabenbalken (D-147): erledigte Ereignis-Aufgaben und schon belohnte Aufgaben
		QuestDone: { [string]: boolean }?,
		QuestRewarded: { [string]: boolean }?,
	},

	-- Letzter gültiger Serverzeitpunkt (os.time) für Offline-Berechnung (docs/14 §7)
	LastValidTime: number,
}

-- Was der Client zur Anzeige bekommt (docs/15 §9). Keine serverinternen Felder.
export type StateSnapshot = {
	Cash: number,
	MiningLevel: number,
	MiningXP: number,
	MiningXPRequired: number,
	Company: {
		Created: boolean,
		Name: string,
		LogoId: string,
		ColorId: string,
	},
	EquippedPickaxe: string,
	EquippedBackpack: string,
	OwnedPickaxes: { [string]: boolean },
	OwnedBackpacks: { [string]: boolean },
	LuckLevel: number,
	Backpack: ItemCounts,
	BackpackCapacity: number,
	StorageCapacity: number,
	StorageCrates: number,
	StorageItems: ItemCounts,
	Workers: { [string]: WorkerRecord },
	Drills: { [string]: DrillRecord },
	Conveyors: { [string]: ConveyorRecord },
	Vehicles: { [string]: VehicleRecord },
	MineBuffers: { [string]: number },
	ElevatorBuffer: ItemCounts,
	ElevatorCapacity: number,
	Buildings: { [string]: boolean },
	UnlockedMines: { [string]: boolean },
	Smelter: SmelterState,
	Settings: { TradeRequests: boolean, AutoSellOff: boolean?, AutoClickerOff: boolean? },
	PrestigeCount: number,
	-- D-088: Vorgänger-Regel im Machine-Shop, Offline-Upgrades im Laptop
	BoughtDrillTypes: { [string]: boolean },
	DrillShopWindow: number,
	DrillShopBought: { [string]: number },
	OfflineEfficiencyLevel: number,
	OfflineDurationLevel: number,
}

return {}
