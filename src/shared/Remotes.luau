--!strict
-- Zentrale Liste aller Remotes (docs/15 §8). Nur der Server erzeugt die Instanzen
-- (ReplicatedStorage.Remotes), der Client greift nur über diese Namen zu.
-- Neue Remotes ausschließlich hier eintragen.
--
-- Direction:
--   ServerToClient: nur FireClient/FireAllClients, Server ignoriert Client-Aufrufe
--   ClientToServer: Client-Anfrage, Server validiert jede Eingabe
-- RateLimit: max. Count Aufrufe pro Window Sekunden und Spieler (nur ClientToServer); der
-- RemoteService erlaubt immer mindestens 20 pro Sekunde (D-146), darüber nur Hack-Tempo

export type RemoteKind = "Event" | "Function"
export type RemoteDirection = "ServerToClient" | "ClientToServer"
export type RemoteDefinition = {
	Kind: RemoteKind,
	Direction: RemoteDirection,
	RateLimit: { Count: number, Window: number }?,
}

local Remotes: { [string]: RemoteDefinition } = {
	-- Vollständiger, für die Anzeige nötiger Spielerzustand (nach Laden und bei Änderungen).
	StateSnapshot = { Kind = "Event", Direction = "ServerToClient" },
	-- Client fragt den aktuellen Zustand an (z. B. nach eigenem Start).
	GetState = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },

	-- Plot-Zuweisung: PlotId des eigenen Grundstücks.
	PlotAssigned = { Kind = "Event", Direction = "ServerToClient" },
	GetMyPlot = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },

	-- Prestige ausführen (docs/12 §50–64): () -> Result<{ Count }>; Bestätigung macht der Client
	Prestige = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 2, Window = 10 } },

	-- Lager-Kiste kaufen (Laptop STORAGE, D-037): () -> Result<{ Crates, Price }>
	BuyStorageCrate = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },

	-- Offline-Zusammenfassung nach dem Login (OfflineSimulation.Summary, docs/14 §15)
	OfflineSummary = { Kind = "Event", Direction = "ServerToClient" },

	-- Kurze Meldung an den Spieler: { Kind = "Info"|"Success"|"Warning"|"Special", Code, Args? }
	Notify = { Kind = "Event", Direction = "ServerToClient" },

	-- Ersteinrichtung der Firma: (name: string, logoId: string, colorId: string) -> Result
	SubmitCompanySetup = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 30 } },

	-- Elevator: Server öffnet die Auswahl nach gültigem Prompt: { Location: string }
	OpenElevatorMenu = { Kind = "Event", Direction = "ServerToClient" },
	-- Fahrtwunsch: (destination: "surface" | mineId) -> Result
	RequestTravel = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Mine kaufen (ab Mine 03): (mineId: string) -> Result<mineId>
	BuyMine = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Übergangsanimation starten: { Title: string, Subtitle: string }
	ElevatorTransition = { Kind = "Event", Direction = "ServerToClient" },
	-- Aktueller Ort des Spielers: { Location: "surface" | mineId }
	LocationChanged = { Kind = "Event", Direction = "ServerToClient" },

	-- Manuelles Mining: (slotIndex: number) -> Result<{ OreId, Amount, Total, Capacity }>
	MineHit = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 12, Window = 5 } },

	-- Automatischer Verkauf im grünen Verkaufskreis (D-056): { Cash: number, XP: number }
	Sold = { Kind = "Event", Direction = "ServerToClient" },

	-- Shops: Server öffnet den Shop nach gültigem Prompt: { ShopId: string }
	OpenShop = { Kind = "Event", Direction = "ServerToClient" },
	-- Kaufen: (category: "pickaxe" | "backpack", itemId: string) -> Result
	BuyItem = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Ausrüsten eines besessenen Items: (category, itemId) -> Result
	EquipItem = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 10, Window = 10 } },
	-- Maschine kaufen (Drill oder Förderband, mehrfach möglich, landet im Inventar): (typeId: string) -> Result<instanceId>
	BuyMachine = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Fahrzeug kaufen (je Typ einmal, landet eingelagert im Fuhrpark): (vehicleTypeId: string) -> Result<vehicleId>
	BuyVehicle = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Robux-Stand (D-137): Kaufdialog öffnen (productId: string); Pass schalten (productId: string, enabled: boolean)
	RobuxBuy = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Teleporter (D-139): (targetId: string) -> Result
	TeleporterGo = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	RobuxToggle = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 10, Window = 10 } },
	-- gekauftes Fahrzeug am Laden spawnen (D-117)
	SpawnVehicle = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },

	-- Firmenlager: Server öffnet das Lagerfenster nach gültigem Prompt
	OpenStorage = { Kind = "Event", Direction = "ServerToClient" },
	-- Rucksack ins Lager abladen: () -> Result<{ Moved: number }>
	StorageDeposit = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Material aus dem Lager in den Rucksack: (oreId: string, amount: number) -> Result<{ Moved: number }>
	StorageWithdraw = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 10, Window = 10 } },

	-- Laptop: Server öffnet den Laptop nach gültigem Prompt (nur Besitzer)
	OpenLaptop = { Kind = "Event", Direction = "ServerToClient" },
	-- Worker einstellen: (mineId: string, role: "Mining" | "Transport", slot: number) -> Result
	HireWorker = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Worker entlassen: (workerId: string) -> Result
	FireWorker = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Laufzeitstatus: { [workerId]: "Working" | "Waiting" | "Unpaid", [drillId]: "Running" | "OutputFull" }
	WorkerStatus = { Kind = "Event", Direction = "ServerToClient" },
	-- Drills (Phase 5b): Server öffnet das Slot-Fenster nach gültigem Prompt: { MineId, Slot }
	OpenSlotMenu = { Kind = "Event", Direction = "ServerToClient" },
	-- Drill platzieren: (mineId: string, slot: number, drillTypeId: string) -> Result<drillId>
	PlaceDrill = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Drill entfernen (in der Mine oder am Laptop): (drillId: string) -> Result<drillId>
	RemoveDrill = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Nächstes Mining-Luck-Level kaufen (Equipment-Shop, D-007): () -> Result<newLevel>
	BuyLuck = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Offline-Upgrade kaufen (D-088): ("efficiency" | "duration") -> Result<neue Stufe>
	BuyOfflineUpgrade = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Platzierten Drill ein Level aufwerten (Laptop, D-043: Level 1–10, MK bleibt): (drillId: string) -> Result<newLevel>
	UpgradeDrill = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Garage (Phase 6): Server öffnet die Fahrzeugauswahl nach Betreten des Leuchtrings
	OpenGarage = { Kind = "Event", Direction = "ServerToClient" },
	-- Ausparken/Einsteigen: (vehicleId: string) -> Result<vehicleId>
	DriveVehicle = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Einparken (Stellplatz frei, Ladung bleibt): (vehicleId: string) -> Result<vehicleId>
	StoreVehicle = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Fahrzeug zurück auf den Stellplatz: (vehicleId: string) -> Result<vehicleId>
	ResetVehicle = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 3, Window = 10 } },
	-- Schmelzer (Phase 7a): Server öffnet das Schmelzer-Fenster am Terminal
	OpenSmelter = { Kind = "Event", Direction = "ServerToClient" },
	-- Erz aus dem Lager einfüllen: (oreId: string?, amount: number?) -> Result<{ Moved }>
	SmelterFeed = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 10, Window = 10 } },
	-- Barren ins Lager holen: () -> Result<{ Moved }>
	SmelterCollect = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 10, Window = 10 } },
	-- Bevorzugtes Erz ("" = automatisch): (oreId: string) -> Result
	SmelterPriority = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Förderbänder (Phase 7b): Server öffnet das Platz-Fenster: { Slot }
	OpenConveyorSlot = { Kind = "Event", Direction = "ServerToClient" },
	-- Einsetzen: (slot: string, conveyorTypeId: string) -> Result<conveyorId>
	PlaceConveyor = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Entfernen (zurück ins Inventar): (conveyorId: string) -> Result<conveyorId>
	RemoveConveyor = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Handel (Phase 9, docs/13): Anfrage an einen Spieler: (targetUserId: number) -> Result<requestId>
	TradeRequest = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 4, Window = 10 } },
	-- Anfrage erhalten: { RequestId, FromName, Timeout }
	TradeRequestReceived = { Kind = "Event", Direction = "ServerToClient" },
	-- Anfrage beantworten: (requestId: string, accept: boolean) -> Result
	TradeRespond = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Eigenes Angebot aus dem Rucksack setzen (D-122): (materials: {[id]=n}) -> Result
	-- (höheres Limit: Kinder tippen +1 schnell hintereinander)
	TradeSetOffer = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 30, Window = 10 } },
	-- Angebot sperren/entsperren: (locked: boolean) -> Result
	TradeLock = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 10, Window = 10 } },
	-- Bestätigen (nach der kurzen Bestätigungsphase): () -> Result<boolean>
	TradeConfirm = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Abbrechen: () -> Result
	TradeCancel = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
	-- Zustand der Sitzung an beide: { TradeId, PartnerName, Mine, Theirs, MyLocked, TheirLocked, MyConfirmed, TheirConfirmed, ConfirmIn, MyRoom, TheirRoom }
	TradeUpdate = { Kind = "Event", Direction = "ServerToClient" },
	-- Sitzung beendet: { Reason: "Completed" | "Cancelled" }
	TradeClosed = { Kind = "Event", Direction = "ServerToClient" },
	-- Handelsanfragen erlauben: (enabled: boolean) -> Result
	SetTradeRequests = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 5, Window = 10 } },
	-- Kapazitäts-Upgrade am Laptop: (kind: "storage" | "elevator") -> Result<{ Capacity: number }>
	BuyUpgrade = { Kind = "Function", Direction = "ClientToServer", RateLimit = { Count = 6, Window = 10 } },
}

return table.freeze(Remotes)
