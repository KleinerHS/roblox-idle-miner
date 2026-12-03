--!strict
-- Angebot des Robux-Stands (D-129, Felix 2026-11-30). Bisher nur Daten für das Menü: noch keine
-- Preise, Produkt-IDs und Funktionen. Das Menü zeigt überall „COMING SOON“ und kann nichts
-- auslösen. Neue Angebote einfach hier anhängen.

-- Color = Tafel der Kategorie, CardColor = Karten darauf, Icon = Symbol des Sprungknopfs
export type RobuxCategory = { Id: string, Title: string, Subtitle: string, Color: Color3, CardColor: Color3, Icon: string }
export type RobuxProduct = {
	Id: string,
	Category: string,
	DisplayName: string,
	Description: string,
	-- Symbol (RobuxIcon) und Grundfarbe des Symbols
	Icon: string,
	Color: Color3,
	-- Preis in Robux (Anzeige; maßgeblich ist der Preis am Gamepass) und Gamepass-ID aus dem
	-- Creator Dashboard. 0 = noch nicht angelegt: Karte zeigt „SOON“, Kauf ist gesperrt.
	PriceRobux: number?,
	GamePassId: number?,
	-- rotes Schildchen an der Kartenecke
	Badge: string?,
	-- nur Autos: Fahrzeug-ID aus Definitions/Vehicles
	VehicleId: string?,
	-- Gegenstand, den der Pass gibt (D-142): Spitzhacke, Rucksack oder Drill
	PickaxeId: string?,
	BackpackId: string?,
	DrillId: string?,
	-- nur Geldpakete: Betrag in Spielgeld und Developer-Product-ID (D-143)
	CashAmount: number?,
	DeveloperProductId: number?,
}

local categories: { RobuxCategory } = {
	{ Id = "helpers", Title = "HELPERS", Subtitle = "Play the easy way!", Color = Color3.fromRGB(36, 128, 240), CardColor = Color3.fromRGB(58, 190, 255), Icon = "Teleporter" },
	{ Id = "cars", Title = "CARS", Subtitle = "Only here!", Color = Color3.fromRGB(240, 84, 48), CardColor = Color3.fromRGB(255, 166, 50), Icon = "Car" },
	{ Id = "gear", Title = "GEAR", Subtitle = "Super strong!", Color = Color3.fromRGB(122, 62, 220), CardColor = Color3.fromRGB(236, 96, 210), Icon = "Pickaxe" },
	{ Id = "money", Title = "MONEY", Subtitle = "Get rich fast!", Color = Color3.fromRGB(28, 148, 72), CardColor = Color3.fromRGB(112, 214, 70), Icon = "Money2" },
}

local GOLD = Color3.fromRGB(250, 200, 70)

-- Bei Roblox angelegt (D-141, 2026-12-02, Spiel 10769351377):
--   Gamepässe: seit D-142 alle eingetragen und seit 2026-12-03 im Verkauf
--   Developer Products (Geldpakete): seit D-143 eingetragen, Abwicklung im RobuxService, seit 2026-12-03 im Verkauf
local list: { RobuxProduct } = {
	{ Id = "robux_auto_sell", Category = "helpers", DisplayName = "Auto Sell", Description = "Sells your ore for you!", Icon = "AutoSell", Color = Color3.fromRGB(64, 190, 110), Badge = "TOP!", PriceRobux = 150, GamePassId = 2107577331 },
	{ Id = "robux_auto_clicker", Category = "helpers", DisplayName = "Auto Clicker", Description = "Mines for you!", Icon = "AutoClicker", Color = Color3.fromRGB(255, 120, 80), PriceRobux = 50, GamePassId = 2105465759 },
	{ Id = "robux_teleporter", Category = "helpers", DisplayName = "Teleporter", Description = "Travel in a blink!", Icon = "Teleporter", Color = Color3.fromRGB(70, 170, 255), PriceRobux = 100, GamePassId = 2107679336 },
	-- Drei Spezialautos: das erste ist das Hypercar (nur noch für Robux, D-132), die anderen legt
	-- Felix noch fest. Icon „Vehicle:<Id>“ zeigt das echte Fahrzeugmodell.
	{ Id = "robux_car_1", Category = "cars", DisplayName = "Hypercar", Description = "The fastest of them all!", Icon = "Vehicle:vehicle_hypercar", Color = Color3.fromRGB(232, 232, 228), VehicleId = "vehicle_hypercar", PriceRobux = 180, GamePassId = 2105957730 },
	{ Id = "robux_car_2", Category = "cars", DisplayName = "Special Car 2", Description = "One of a kind!", Icon = "Car", Color = Color3.fromRGB(60, 120, 240) },
	{ Id = "robux_car_3", Category = "cars", DisplayName = "Special Car 3", Description = "One of a kind!", Icon = "Car", Color = Color3.fromRGB(250, 196, 48) },
	{ Id = "robux_pickaxe_huckleberry", Category = "gear", DisplayName = "Huckleberry's Pickaxe", Description = "A floating geode in a crown of thorns!", Icon = "HuckelberrysPickaxe", Color = Color3.fromRGB(153, 83, 219), Badge = "LEGENDARY", PriceRobux = 140, GamePassId = 2104421784, PickaxeId = "robux_pickaxe_huckleberry" },
	{ Id = "robux_pickaxe_drill", Category = "gear", DisplayName = "Drill Pickaxe", Description = "A steel auger on an ash handle.", Icon = "DrillPickaxe", Color = Color3.fromRGB(210, 144, 62), PriceRobux = 500, GamePassId = 2108561154, PickaxeId = "robux_pickaxe_drill" },
	{ Id = "robux_backpack_black_hole", Category = "gear", DisplayName = "Black Hole Backpack", Description = "Carry a swirling black hole!", Icon = "BlackHoleBackpack", Color = Color3.fromRGB(150, 80, 255), PriceRobux = 500, GamePassId = 2107487322, BackpackId = "robux_backpack_black_hole" },
	{ Id = "robux_drill_photon", Category = "gear", DisplayName = "Futonen Drill", Description = "Twin spirals focus a blazing mining beam!", Icon = "FutonenDrill", Color = Color3.fromRGB(40, 210, 255), PriceRobux = 600, GamePassId = 2108861049, DrillId = "robux_drill_photon" },
	-- Geld (D-140, Felix 2026-12-01)
	{ Id = "robux_money_10k", Category = "money", DisplayName = "Small Cash", Description = "A small bag!", Icon = "Money1", Color = GOLD, CashAmount = 10_000, PriceRobux = 50, DeveloperProductId = 3738694273 },
	{ Id = "robux_money_100k", Category = "money", DisplayName = "Nice Cash", Description = "A nice pile!", Icon = "Money2", Color = GOLD, CashAmount = 100_000, PriceRobux = 100, DeveloperProductId = 3738694350 },
	{ Id = "robux_money_1m", Category = "money", DisplayName = "Big Cash", Description = "A big pile!", Icon = "Money3", Color = GOLD, CashAmount = 1_000_000, PriceRobux = 450, DeveloperProductId = 3738694365 },
	{ Id = "robux_money_10m", Category = "money", DisplayName = "Giant Cash", Description = "A mountain of money!", Icon = "Money4", Color = GOLD, CashAmount = 10_000_000, PriceRobux = 600, DeveloperProductId = 3738694375 },
	{ Id = "robux_money_100m", Category = "money", DisplayName = "Mega Cash", Description = "More than you can carry!", Icon = "Money5", Color = GOLD, CashAmount = 100_000_000, Badge = "MEGA!", PriceRobux = 890, DeveloperProductId = 3738694392 },
}

-- Balken oben im Menü (D-136): feste Belohnungen nach insgesamt im Stand ausgegebenen Robux,
-- aufsteigend. Regeln (Roblox): kein Zufall, Belohnung vorher sichtbar, nicht „free“ nennen, kein
-- Countdown, Stand läuft nie ab. Zählen darf nur der Server anhand echter Käufe (folgt mit den Käufen).
-- KeepOnPrestige: bleibt beim Prestige erhalten (Felix 2026-12-01); muss beim Einbau der Vergabe
-- in DataSchema/PrestigeService umgesetzt werden, normale Drills werden dort gelöscht.
-- Robux = insgesamt ausgegeben; die Belohnung ist Spielgeld (CashAmount) oder ein Drill (DrillId).
export type SpendReward = { Robux: number, DisplayName: string, CashAmount: number?, DrillId: string?, KeepOnPrestige: boolean? }
local spendRewards: { SpendReward } = {
	{ Robux = 20, DisplayName = "$80,000", CashAmount = 80_000 },
	{ Robux = 120, DisplayName = "Drill MK14", DrillId = "drill_mk14", KeepOnPrestige = true },
	{ Robux = 280, DisplayName = "$500,000", CashAmount = 500_000 },
}

local byId: { [string]: RobuxProduct } = {}
for _, p in list do
	assert(byId[p.Id] == nil, `Doppelte Robux-Produkt-ID {p.Id}`)
	byId[p.Id] = p
end

return table.freeze({
	Categories = table.freeze(categories),
	List = table.freeze(list),
	ById = table.freeze(byId),
	SpendRewards = table.freeze(spendRewards),
})
