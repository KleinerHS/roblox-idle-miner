--!strict
-- Firmenfahrzeuge (docs/07 §5–8, §14, §47). Kapazität ist der wichtigste Progressionswert;
-- große Fahrzeuge sind nicht schneller, sondern schwerer und träger (docs/07 §14).
-- Je Typ besitzt der Spieler höchstens ein Fahrzeug (Fuhrpark). Ladung je Fahrzeug (D-009).
-- PersistenceClass "Permanent": Fahrzeuge bleiben bei Prestige (D-012).
--
-- Fahrwerte (studs/s bzw. Faktoren) werden von VehicleModelBuilder/VehicleController genutzt.

local Pickaxes = require(script.Parent.Pickaxes)
local ContentCurve = require(script.Parent.ContentCurve)

export type VehicleStyle = "Pickup" | "Van" | "BoxTruck" | "Truck" | "Hauler"

export type VehicleDefinition = {
	Id: string,
	DisplayName: string,
	-- 1, 2, 3 … für Reihenfolge und Größe
	Tier: number,
	Style: VehicleStyle,
	RequiredLevel: number,
	Price: number,
	-- Gesamtkapazität über alle Materialien (docs/07 §7–8)
	Capacity: number,
	-- Höchstgeschwindigkeit in Studs pro Sekunde (Anzeige "Speed")
	MaxSpeed: number,
	-- Beschleunigung als Faktor (1 = normal); große Fahrzeuge träger
	Acceleration: number,
	-- Lackfarbe der Karosserie (Firmenfarbe nur als Akzent, docs/07 §36)
	PaintColor: Color3,
	PersistenceClass: Pickaxes.PersistenceClass,
	-- im Autohaus ausgestellt (Felix 2026-10-18: nur die kleinen Fahrzeuge)
	Showroom: boolean?,
	-- fester Drehteller im Autohaus (1–6, siehe VehicleShopBuilder), sonst nächster freier (D-109)
	ShowroomSlot: number?,
	-- false = sichtbar, aber noch nicht kaufbar (Lastzüge warten auf die Anhänger-Technik)
	Available: boolean?,
	-- true = nur über den Robux-Stand zu bekommen, nicht für Spielgeld (D-132)
	RobuxOnly: boolean?,
	-- "truck" = wird im LKW-Laden verkauft und ausgestellt (D-058), sonst im Autohaus
	Dealer: string?,
}

-- Karosserien seit 2026-10-18 aus Felix' Modellen (ServerStorage.Vendor.VehicleBodies, D-048).
-- Namen ohne echte Marken (D-026).

local list: { VehicleDefinition } = {
	{
		Id = "vehicle_pickup",
		DisplayName = "Pickup",
		Tier = 1,
		Style = "Pickup",
		RequiredLevel = 6, -- Balancing 2026-11-11 (D-087)
		Price = 520, -- Balancing 2026-11-11 (D-087)
		Capacity = 6000, -- Balancing 2026-11-11 (D-087)
		Showroom = true,
		MaxSpeed = 55, -- Balancing 2026-11-11 (D-087)
		Acceleration = 1, -- Balancing 2026-11-11 (D-087)
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_van",
		DisplayName = "Cargo Van",
		Tier = 2,
		Style = "Van",
		RequiredLevel = 15, -- Balancing 2026-11-11 (D-087)
		Price = 3900, -- Balancing 2026-11-11 (D-087)
		Capacity = 12000, -- Balancing 2026-11-11 (D-087)
		Showroom = true,
		MaxSpeed = 52, -- Balancing 2026-11-11 (D-087)
		Acceleration = 0.85, -- Balancing 2026-11-11 (D-087)
		PaintColor = Color3.fromRGB(70, 82, 96),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_boxtruck",
		DisplayName = "High-Roof Van",
		Tier = 3,
		Style = "BoxTruck",
		RequiredLevel = 30, -- Balancing 2026-11-11 (D-087)
		Price = 110000, -- Balancing 2026-11-11 (D-087)
		Capacity = 24000, -- Balancing 2026-11-11 (D-087)
		Showroom = true,
		MaxSpeed = 46, -- Balancing 2026-11-11 (D-087)
		Acceleration = 0.65, -- Balancing 2026-11-11 (D-087)
		PaintColor = Color3.fromRGB(196, 60, 46),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-100): Sportlimousine fürs Autohaus, Creator-Store-Modell ohne Markenlogos und
	-- Nummernschild (D-026). Alle Drehteller sind belegt, deshalb nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_sedan",
		DisplayName = "Sport Sedan",
		Tier = 7, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 25, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 120000, -- TODO_BALANCE
		Capacity = 10000, -- TODO_BALANCE
		MaxSpeed = 68, -- TODO_BALANCE
		Acceleration = 1.3, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-101): Sportcoupé fürs Autohaus, Creator-Store-Modell ohne Logos, Aufkleber und
	-- Nummernschild (D-026). Nur im Kauf-Fenster (alle Drehteller belegt). Werte: TODO_BALANCE.
	{
		Id = "vehicle_sportscoupe",
		DisplayName = "Sports Coupe",
		Tier = 8, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 28, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 180000, -- TODO_BALANCE
		Capacity = 9000, -- TODO_BALANCE
		MaxSpeed = 72, -- TODO_BALANCE
		Acceleration = 1.45, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-102): Rennstrecken-Sportwagen fürs Autohaus, Creator-Store-Modell ohne Logos,
	-- Schriftzüge und Nummernschild (D-026). Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_trackcar",
		DisplayName = "Track Car",
		Tier = 9, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 29, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 210000, -- TODO_BALANCE
		Capacity = 8500, -- TODO_BALANCE
		MaxSpeed = 74, -- TODO_BALANCE
		Acceleration = 1.55, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-103): klassischer Sportwagen fürs Autohaus, Creator-Store-Modell ohne Logos und
	-- Kennzeichen (D-026). Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_classicsport",
		DisplayName = "Classic Sports Car",
		Tier = 10, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 29, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 230000, -- TODO_BALANCE
		Capacity = 8000, -- TODO_BALANCE
		MaxSpeed = 74, -- TODO_BALANCE
		Acceleration = 1.5, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-104): Supersportwagen fürs Autohaus, Creator-Store-Modell ohne Logos (D-026).
	-- Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_supercar",
		DisplayName = "Supercar",
		Tier = 11, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 30, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 240000, -- TODO_BALANCE
		Capacity = 8000, -- TODO_BALANCE
		MaxSpeed = 75, -- TODO_BALANCE
		Acceleration = 1.55, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-105): Keil-Supersportwagen fürs Autohaus, Creator-Store-Modell ohne Logos und
	-- Kennzeichen (D-026). Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_wedge",
		DisplayName = "Wedge GT",
		Tier = 12, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 30, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 245000, -- TODO_BALANCE
		Capacity = 8000, -- TODO_BALANCE
		MaxSpeed = 75, -- TODO_BALANCE
		Acceleration = 1.55, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-106): Luxus-SUV fürs Autohaus, Creator-Store-Modell ohne Logos (D-026).
	-- Mehr Platz als die Sportwagen, etwas langsamer. Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_luxurysuv",
		DisplayName = "Luxury SUV",
		Tier = 13, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 30, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 220000, -- TODO_BALANCE
		Capacity = 14000, -- TODO_BALANCE
		MaxSpeed = 68, -- TODO_BALANCE
		Acceleration = 1.25, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-107): Hybrid-Hypercar fürs Autohaus, Creator-Store-Modell (keine Logo-Teile;
	-- D-026). Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_hybridhyper",
		DisplayName = "Hybrid Hypercar",
		Tier = 14, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 30, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 248000, -- TODO_BALANCE
		Capacity = 8000, -- TODO_BALANCE
		MaxSpeed = 75, -- TODO_BALANCE
		Acceleration = 1.6, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		Showroom = true, -- besonderes Auto ausgestellt (Felix 2026-11-28, D-109)
		ShowroomSlot = 5,
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-21 (D-108): fünf weitere Autos fürs Autohaus, Creator-Store-Modelle ohne Logos,
	-- Kennzeichen und Zubehör-Krempel (D-026). Nur im Kauf-Fenster. Werte: TODO_BALANCE.
	{
		Id = "vehicle_hatch",
		DisplayName = "Hot Hatch", -- kleiner Kompaktwagen
		Tier = 15, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 20, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 45000, -- TODO_BALANCE
		Capacity = 7000, -- TODO_BALANCE
		MaxSpeed = 62, -- TODO_BALANCE
		Acceleration = 1.2, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_compact",
		DisplayName = "Compact Coupe", -- Kompakt-Coupé
		Tier = 16, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 20, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 60000, -- TODO_BALANCE
		Capacity = 7500, -- TODO_BALANCE
		MaxSpeed = 63, -- TODO_BALANCE
		Acceleration = 1.2, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_estate",
		DisplayName = "Sport Estate", -- Sport-Kombi mit viel Laderaum
		Tier = 17, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 25, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 140000, -- TODO_BALANCE
		Capacity = 16000, -- TODO_BALANCE
		MaxSpeed = 70, -- TODO_BALANCE
		Acceleration = 1.35, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_grandsuv",
		DisplayName = "Grand SUV", -- großer SUV mit viel Laderaum
		Tier = 18, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 25, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 160000, -- TODO_BALANCE
		Capacity = 18000, -- TODO_BALANCE
		MaxSpeed = 64, -- TODO_BALANCE
		Acceleration = 1.1, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_slotsuper",
		DisplayName = "Supercar Spyder", -- offener Supersportwagen
		Tier = 19, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 30, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 235000, -- TODO_BALANCE
		Capacity = 8000, -- TODO_BALANCE
		MaxSpeed = 75, -- TODO_BALANCE
		Acceleration = 1.55, -- TODO_BALANCE
		PaintColor = Color3.fromRGB(232, 232, 228),
		Showroom = true, -- besonderes Auto ausgestellt (Felix 2026-11-28, D-109)
		ShowroomSlot = 6,
		PersistenceClass = "Permanent",
	},
	-- Felix 2026-11-20 (D-099): Sportwagen fürs Autohaus, Modell aus dem Creator Store ohne Markenlogos
	-- (D-026). Schnell und spritzig, aber wenig Ladung. Werte sind ein Vorschlag: TODO_BALANCE.
	{
		Id = "vehicle_hypercar",
		DisplayName = "Hypercar",
		Tier = 20, -- Sortierung hinter allen Nutzfahrzeugen
		Style = "Pickup",
		RequiredLevel = 30, -- nur Bezug für die Preiskurve (Fahrzeuge ohne Level-Sperre, D-097)
		Price = 250000, -- ungenutzt: gibt es nur noch für Robux (D-132)
		RobuxOnly = true,
		Capacity = 8000, -- TODO_BALANCE
		-- Felix 2026-12-03 (D-142): schnellstes Auto im Spiel, einfach zu fahren. Echte Fahrwerte in
		-- ServerStorage.Vendor.AChassis.Tunes.vehicle_hypercar (Studio, Sicherung assets/AChassis.rbxm)
		MaxSpeed = 95,
		Acceleration = 2,
		PaintColor = Color3.fromRGB(232, 232, 228),
		PersistenceClass = "Permanent",
	},
	-- Phase 12c (docs/07 §6: mittlerer LKW, großer Mining-Truck). Vorschlag Q-028:
	-- Preis ≈ 20.000 × Erzwert auf diesem Level, Modelle vorläufig (Feinschliff am Ende)
	{
		Id = "vehicle_truck",
		DisplayName = "Box Truck",
		Dealer = "truck",
		Tier = 4,
		Style = "Truck",
		RequiredLevel = 45, -- Balancing 2026-11-11 (D-087)
		Price = 770000, -- Balancing 2026-11-11 (D-087)
		Capacity = 110000, -- Balancing 2026-11-11 (D-087)
		MaxSpeed = 44, -- Balancing 2026-11-11 (D-087)
		Acceleration = 0.55, -- Balancing 2026-11-11 (D-087)
		PaintColor = Color3.fromRGB(46, 96, 160),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_hauler",
		DisplayName = "Tipper Road Train",
		Dealer = "truck",
		Tier = 5,
		Available = false, -- im Autohaus erst nach Fahrtest freigeben (PLANS/ROAD_TRAINS.md); per DevTool GiveVehicle testbar
		Style = "Hauler",
		RequiredLevel = 65, -- Balancing 2026-11-11 (D-087)
		Price = 20000000, -- Balancing 2026-11-11 (D-087)
		Capacity = 145000, -- Balancing 2026-11-11 (D-087)
		MaxSpeed = 33, -- Balancing 2026-11-11 (D-087)
		Acceleration = 0.45, -- Balancing 2026-11-11 (D-087)
		PaintColor = Color3.fromRGB(236, 182, 40),
		PersistenceClass = "Permanent",
	},
	{
		Id = "vehicle_roadtrain",
		DisplayName = "Grain Road Train",
		Dealer = "truck",
		Tier = 6,
		Style = "Hauler",
		RequiredLevel = 80, -- Balancing 2026-11-11 (D-087)
		Price = 190000000, -- Balancing 2026-11-11 (D-087)
		Capacity = 180000, -- Balancing 2026-11-11 (D-087)
		MaxSpeed = 33, -- Balancing 2026-11-11 (D-087)
		Acceleration = 0.4, -- Balancing 2026-11-11 (D-087)
		PaintColor = Color3.fromRGB(230, 230, 230),
		PersistenceClass = "Permanent",
		Available = false, -- im Autohaus erst nach Fahrtest freigeben (PLANS/ROAD_TRAINS.md); per DevTool GiveVehicle testbar
	},
}

local byId: { [string]: VehicleDefinition } = {}
for _, def in list do
	-- Spätspiel-Aufschlag ab Level LatePriceStartLevel (D-046)
	def.Price = ContentCurve.latePrice(def.Price, def.RequiredLevel)
	assert(byId[def.Id] == nil, `Doppelte Vehicle-ID {def.Id}`)
	byId[def.Id] = table.freeze(def)
end

local Vehicles = {
	List = table.freeze(list),
	ById = table.freeze(byId),
	-- Stellplätze in der Garage (D-016)
	BayCount = 2,
	-- Starterauto (D-090): jeder Spieler besitzt es kostenlos (auch nach Prestige wieder)
	StarterId = "vehicle_pickup",
}

function Vehicles.Get(id: string): VehicleDefinition?
	return byId[id]
end

return table.freeze(Vehicles)
