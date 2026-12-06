--!strict
-- Alle Spieler-Texte an einer Stelle (Spielsprache Englisch, spätere Lokalisierung möglich).
-- Codes kommen vom Server (Result.Codes / Notify-Codes) und werden hier übersetzt.

local Strings = {}

local MESSAGES: { [string]: string } = {
	-- Allgemein
	INVALID_ARGUMENT = "Something went wrong. Please try again.",
	-- stumm (D-146): greift nur bei Hack-Tempo oder kurzen Spielsperren
	RATE_LIMITED = "",
	DATA_NOT_LOADED = "Your data is still loading.",
	INTERNAL_ERROR = "Something went wrong. Please try again.",
	NOT_OWNER = "This is not your company.",
	NOT_AVAILABLE = "Not available yet.",
	ALREADY_DONE = "Already done.",
	NOT_ENOUGH_MONEY = "Not enough money. You need {Price}.",
	LEVEL_TOO_LOW = "Requires Mining Level {Level}.",
	PREDECESSOR_REQUIRED = "Buy the previous tier first.",
	OUT_OF_STOCK = "Sold out. New stock soon.",
	SPAWN_BLOCKED = "Another vehicle is blocking the spot in front of the shop.",

	-- Firma
	NAME_INVALID = "Company name must be 3–24 characters.",
	NAME_FILTERED = "This name is not allowed. Please choose another one.",
	FILTER_FAILED = "Name could not be checked right now. Please try again.",
	COMPANY_FOUNDED = "{Name} is open for business!",

	-- Tycoon
	BUILD_PURCHASED = "{Name} built!",
	TEST_MODE = "Studio test mode (UseMockData): progress is NOT saved!",
	PLOT_CLAIMED = "Plot {Plot} is yours! Your garage is ready.",
	CLAIM_HINT = "Hop into your starter truck and claim a free plot at the road!",
	ALREADY_HAS_PLOT = "You already own a plot.",
	PLOT_TAKEN = "This plot is already taken.",
	MINE_PURCHASED = "{Name} unlocked! Take the elevator down.",

	-- Mining
	BACKPACK_FULL = "Backpack full! Sell your ore at the surface.",
	TOO_FAR = "Move closer to the ore.",
	NOT_IN_MINE = "You can only mine inside a mine.",
	COOLDOWN = "",
	NO_PICKAXE = "Equip your pickaxe first.",
	MINED = "+{Amount} {Ore}",

	-- Verkauf
	NOTHING_TO_SELL = "Nothing to sell.",

	-- Shop
	ITEM_PURCHASED = "{Name} purchased and equipped!",
	ROBUX_ITEM_GRANTED = "{Name} is yours – have fun!",
	CASH_PURCHASED = "+${Amount} – thank you!",
	QUEST_DONE = "Task complete! +${Reward}",
	SPEND_REWARD = "Reward unlocked: {Name}!",
	DRILL_PURCHASED = "{Name} purchased! Place it in a mine.",
	VEHICLE_PURCHASED = "{Name} purchased! Get it at the glowing ring in your garage.",
	TRUCK_PURCHASED = "{Name} purchased! It is waiting on the road in front of the truck shop.",
	VEHICLE_SPAWNED = "{Name} is waiting in front of the shop. Your other vehicle was parked.",
	GARAGE_REQUIRED = "Build the Garage first.",
	BAYS_FULL = "Both garage bays are taken. Park one of your vehicles first.",
	VEHICLE_FULL = "Your vehicle is full!",
	VEHICLE_RESET = "Vehicle returned to its garage bay.",
	NOTHING_TO_LOAD = "Nothing in storage to load.",
	SMELTER_FULL = "The smelter hopper is full.",
	SMELTER_FED = "{Amount} ore fed into the smelter.",
	SMELTER_COLLECTED = "{Amount} bars moved to storage.",
	VEHICLE_LOADED = "Your vehicle is fully loaded!",
	TRADE_SENT = "Trade request sent.",
	TRADE_DECLINED = "{Name} declined your trade request.",
	TRADE_BUSY = "One of you is already trading.",
	IN_VEHICLE = "Get out of your vehicle first.",
	PRESTIGE_DONE = "PRESTIGE {Count}! Your company starts again – stronger than before.",
	TRADE_DISABLED = "This player doesn't accept trade requests.",
	TRADE_DONE = "Trade completed!",
	TRADE_CANCELLED = "Trade cancelled.",
	LEAVE_VEHICLE = "Get out of your vehicle first.",
	NO_PLOT = "You have no base yet.",
	TRADE_NO_ROOM = "That doesn't fit in the other backpack!",
	TRADE_SETTING = "Trade requests are now {State}.",
	DRILL_PLACED = "{Name} placed and drilling!",
	CONVEYOR_PURCHASED = "{Name} purchased! Install it at a conveyor spot in your hall.",
	CONVEYOR_PLACED = "{Name} installed!",
	DRILL_REMOVED = "{Name} moved back to your inventory.",
	DRILL_UPGRADED = "{Name} upgraded to level {Level}!",
	LUCK_PURCHASED = "Mining Luck level {Level} purchased!",
	OFFLINE_UPGRADE_PURCHASED = "Offline upgrade purchased!",
	NOT_OWNED = "You don't own this item yet.",

	-- Worker
	SLOT_TAKEN = "This slot is already taken.",
	STORAGE_REQUIRED = "Build the Storage first.",
	WORKER_HIRED = "{Name} hired!",
	WORKERS_UNPAID = "Not enough money for wages – some workers paused.",
	WORKERS_PAID = "All workers are paid and working again.",

	-- Lager
	STORAGE_FULL = "Storage is full!",
	STORAGE_MOVED = "{Amount} ore moved.",

	-- Upgrades
	UPGRADE_PURCHASED = "{Name} upgraded to {Capacity}!",
}

-- Text zu einem Code; {Platzhalter} werden aus args ersetzt.
function Strings.message(code: string, args: { [string]: any }?): string
	local text = MESSAGES[code] or MESSAGES.INTERNAL_ERROR
	if args then
		text = text:gsub("{(%w+)}", function(key: string)
			local value = args[key]
			if key == "Price" and typeof(value) == "number" then
				return "$" .. tostring(value)
			end
			return if value ~= nil then tostring(value) else ""
		end)
	end
	return text
end

Strings.Elevator = table.freeze({
	Title = "SELECT MINE",
	Surface = "SURFACE",
	SurfaceSub = "Back to your company",
	Go = "GO",
	Here = "YOU ARE HERE",
	Locked = "LOCKED",
	RequiresLevel = "Requires Mining Level %d",
	ComingSoon = "Coming soon",
	Buy = "BUY %s",
	BuyPrevious = "Buy the previous mine first",
	Close = "X",
})

Strings.Sell = table.freeze({
	Title = "SELL ORE",
	VehicleTitle = "SELL CARGO",
	VehicleEmpty = "Your vehicle is empty. Park it under the loading tower in your garage.",
	Empty = "Your backpack is empty. Mine some ore first.",
	NotSellable = "not sellable yet",
	Total = "TOTAL",
	SellAll = "SELL ALL",
	Pending = "SELLING…",
	Sold = "SOLD",
	Close = "X",
	PrestigeBonus = " (+%d%% Prestige)",
})

Strings.Shop = table.freeze({
	EquipmentTitle = "EQUIPMENT",
	MachineTitle = "MACHINES",
	VehicleTitle = "VEHICLES",
	VehicleSpeed = "Top Speed",
	Vehicles = "VEHICLES",
	TruckTitle = "TRUCKS",
	Trucks = "TRUCKS",
	Drills = "DRILLS",
	Conveyors = "CONVEYORS",
	Throughput = "Throughput",
	Production = "Production",
	PerMinute = "%s ore / min",
	Output = "Output buffer",
	Inventory = "Inventory",
	InventoryValue = "Owned %d · Placed %d · Available %d",
	-- Drill-Shop-Vorrat (D-116)
	Stock = "Available",
	StockValue = "%d / %d (new in %s)",
	DrillInventoryValue = "%d (placed %d)",
	SoldOut = "SOLD OUT",
	Spawn = "SPAWN",
	Owned2 = "Owned",
	Pickaxes = "PICKAXES",
	Backpacks = "BACKPACKS",
	Power = "Mining Power",
	Speed = "Mining Speed",
	Luck = "Luck Bonus",
	Capacity = "Capacity",
	Buy = "BUY %s",
	Equip = "EQUIP",
	Equipped = "EQUIPPED",
	Owned = "OWNED",
	ComingSoon = "COMING SOON",
	Locked = "LOCKED",
	RequiresLevel = "Requires Mining Level %d",
	-- Vorgänger einmal kaufen (D-088)
	RequiresPrevious = "Buy %s first",
	Close = "X",
})

Strings.Storage = table.freeze({
	Title = "COMPANY STORAGE",
	Empty = "Storage is empty.",
	Take = "TAKE",
	Deposit = "DEPOSIT BACKPACK (%s)",
})

Strings.Laptop = table.freeze({
	Apps = { "DASHBOARD", "EMPLOYEES", "STORAGE", "ELEVATOR", "PRODUCTION", "LUCK", "COMPANY", "PRESTIGE" },
	-- Mining Luck (D-045, im Laptop seit 2026-10-18)
	LuckTitle = "MINING LUCK",
	LuckLine = "Level %d / %d",
	LuckChanceLine = "Rare drop chance: %s",
	LuckHint = "Only for your own mining – not for workers or drills.",
	LuckNext = "Next: %s",
	LuckButton = "BUY %s",
	LuckMax = "Fully upgraded.",
	ComingSoon = "This app is coming soon.",
	Employees = "EMPLOYEES",
	NeedStorage = "Build the Storage first to hire workers.",
	NoMines = "No mines unlocked.",
	MiningSlot = "Mining Slot %d",
	TransportSlot = "Transport Slot %d",
	Empty = "Empty",
	Hire = "HIRE %s",
	Fire = "FIRE",
	Wage = "%s / min",
	Buffer = "Ore waiting at slots: %s",
	Elevator = "Elevator: %s / %s",
	Status = { Working = "Working", Waiting = "Waiting", Unpaid = "Unpaid" },
	Close = "X",

	-- Dashboard
	Dashboard = "DASHBOARD",
	MiningLevel = "Mining Level",
	Cash = "Cash",
	StorageCard = "Storage",
	EmployeesCard = "Employees",
	ProductionCard = "Production",
	ActiveCount = "%d Active",
	WaitingCount = "%d Waiting",
	UnpaidCount = "%d Unpaid",
	NoEmployees = "No employees yet",
	NotBuilt = "Not built yet",
	ElevatorLoad = "Elevator %s / %s",
	PerMinute = "%s ore / min",

	-- Storage-App
	StorageTitle = "STORAGE",
	StorageEmpty = "Storage is empty.",
	StorageNotBuilt = "Build the Storage in your hall first.",
	-- Elevator-App
	ElevatorTitle = "ELEVATOR",
	ElevatorNotBuilt = "Build the Elevator first.",
	Capacity = "Capacity",
	PerTrip = "%s ore per trip",
	TripEvery = "One trip every %d s · up to %s ore / min",
	CurrentLoad = "Waiting in elevator: %s",
	ElevatorStatus = { Idle = "Idle", Transporting = "Transporting", StorageFull = "Storage Full" },
	-- Upgrade-Karte
	Upgrade = "UPGRADE",
	UpgradeLevel = "Upgrade %d / %d",
	Current = "Current",
	Next = "Next",
	Cost = "Cost",
	RequiresLevel = "Requires Mining Level %d",
	UpgradeButton = "UPGRADE %s",
	MaxLevel = "MAX LEVEL",
	MaxLevelSub = "Fully upgraded.",
	-- Lager-Kisten (D-037)
	CratesTitle = "PALLET CRATES",
	CratesLine = "%d used · %d owned · max %d",
	CrateSizeLine = "Each crate adds %s space, shared by all materials.",
	CratesMax = "All rack places are filled.",
	BuyCrate = "BUY CRATE %s",

	-- Drills (Phase 5b)
	DrillStatus = { Running = "Running", OutputFull = "Output Full", Idle = "Idle" },
	DrillRate = "%s ore / min",
	RemoveDrill = "REMOVE",
	UpgradeDrill = "LV %d → %d  %s",
	UpgradeDrillMax = "MAX LEVEL",
	DrillLevel = "%s · Lv %d",
	ProductionTitle = "PRODUCTION",
	SmelterCard = "Smelter",
	CompanyTitle = "COMPANY",
	CompanyColor = "Company color",
	-- Offline-Upgrades in der Company-App (D-088)
	CompanyOfflineHint = "Your company earns money while you are offline. Upgrade how much and how long.",
	OfflineEfficiency = "Offline earnings",
	OfflineEfficiencySub = "Share of your company's output paid while offline.",
	OfflineDuration = "Offline time",
	OfflineDurationSub = "How long your company keeps earning while you are away.",
	CompanyChangeHint = "Changing name, logo or color will be possible later (Robux).",
	Settings = "SETTINGS",
	TradeRequests = "Trade requests",
	On = "ON",
	Off = "OFF",
	NoMachines = "No machines yet. Buy drills at the Machine Shop in town.",
	InventoryTitle = "INVENTORY",
	InventoryLine = "%s × %d available",
	InventoryHint = "Place it at a mining slot inside a mine.",

	-- Prestige (Phase 11)
	PrestigeTitle = "PRESTIGE",
	PrestigeCount = "Prestige %d",
	PrestigeNoBonus = "No prestige bonus yet.",
	PrestigeBonusLine = "+%d%% money from sales · +%d%% mining speed",
	PrestigeRequirement = "Requires Mining Level %d  (you: %d)",
	PrestigeGain = "YOU GAIN (PERMANENT)",
	PrestigeResets = "RESETS",
	PrestigeKeeps = "YOU KEEP",
	PrestigeResetList = {
		"Cash, Mining Level and XP",
		"All buildings – your hut, hall, storage, garage, smelter",
		"Mine unlocks, storage and elevator upgrades",
		"Workers, drills and conveyors",
		"All ore and bars (storage, backpack, machines, vehicle cargo)",
		"Vehicles, Mining Luck and offline upgrades",
	},
	PrestigeKeepList = {
		"Prestige count and all prestige bonuses",
		"Company name, logo and color",
		"Pickaxes and backpacks",
		"Robux purchases",
	},
	PrestigeStart = "PRESTIGE…",
	PrestigeLocked = "Reach Mining Level %d to prestige",
	PrestigeConfirmTitle = "PRESTIGE?",
	PrestigeConfirmText = "Your company progression will restart. This cannot be undone.",
	PrestigeCancel = "CANCEL",
	PrestigeConfirm = "PRESTIGE",
	PrestigeConfirmIn = "PRESTIGE (%d)",
})

Strings.DrillSlot = table.freeze({
	Title = "%s · MINING SLOT %d",
	WorkerHere = "A Mining Worker works here.",
	WorkerHint = "Fire the worker on the laptop to place a drill here.",
	EmptySlot = "This slot is free.",
	NoDrills = "No drills in your inventory. Buy one at the Machine Shop in town.",
	Available = "Available: %d",
	PerMinute = "%s ore / min",
	Place = "PLACE",
	Remove = "REMOVE",
	Status = { Running = "Running", OutputFull = "Output Full – needs transport", Idle = "Idle" },
	Close = "X",
})

Strings.Garage = table.freeze({
	Title = "GARAGE",
	Bays = "Bays in use: %d / %d",
	NoVehicles = "You don't own a vehicle yet. Buy one at the Vehicle shop in town.",
	Capacity = "Capacity %s",
	Cargo = "Cargo %s / %s",
	InBay = "In bay %d",
	Stored = "Parked away",
	Drive = "DRIVE",
	Store = "PARK AWAY",
	Reset = "RESET",
	Close = "X",
})

Strings.Smelter = table.freeze({
	Title = "SMELTER",
	Input = "Input %s ore · %d / %d crates",
	Output = "Output %s bars · %d / %d crates",
	Status = { Running = "Running", WaitingForInput = "Waiting for input", OutputFull = "Output full – collect bars", Idle = "Idle" },
	Recipe = "Smelting: %s → %s",
	Feed = "FEED",
	FeedAll = "FEED ALL",
	Collect = "COLLECT BARS",
	NoOre = "No smeltable ore in storage. Metals like Copper, Tin and Iron can be smelted.",
	Priority = "Priority",
	Auto = "AUTO (most valuable)",
	Prefer = "PREFER",
	Preferred = "PREFERRED",
	StorageAmount = "In storage: %s",
	Close = "X",
})

Strings.Driving = table.freeze({
	Speed = "%d studs/s",
	Cargo = "CARGO %s / %s",
	Reset = "RESET VEHICLE",
	Exit = "Press Space to get out",
})

Strings.ConveyorSlot = table.freeze({
	Title = "CONVEYOR · %s",
	Empty = "No conveyor installed here yet.",
	NoConveyors = "No conveyors in your inventory. Buy one at the Machine Shop in town.",
	Available = "Available: %d",
	PerMinute = "%s / min",
	Install = "INSTALL",
	Remove = "REMOVE",
	Running = "Running",
	Idle = "Idle – nothing to move",
	Close = "X",
})

-- Handel, kinderfreundlich (D-122): kurze Wörter, große Knöpfe
Strings.Trade = table.freeze({
	Title = "TRADE WITH %s",
	Request = "%s wants to trade with you!",
	Accept = "YES!",
	Decline = "NO",
	YouGive = "YOU GIVE",
	YouGet = "YOU GET",
	YourBackpack = "YOUR BACKPACK – tap to add",
	NothingMine = "Tap an item below to add it!",
	NothingTheirs = "Nothing yet…",
	NoStock = "Your backpack is empty. Go mining first!",
	Have = "have %s",
	Add1 = "+1",
	Add10 = "+10",
	AddAll = "ALL",
	ReadyBadge = "READY",
	Ready = "I'M READY",
	NotReady = "CHANGE",
	Trade = "TRADE!",
	TradeIn = "TRADE IN %d",
	Waiting = "WAITING…",
	Room = "Fits in their backpack: %s more",
	RoomFull = "Their backpack is full!",
	Editing = "Pick items from your backpack, then press I'M READY.",
	WaitingLock = "Waiting for %s to get ready…",
	TheyLocked = "%s is ready! Press I'M READY too.",
	BothLocked = "Both ready! Check everything, then press TRADE!",
	WaitingConfirm = "Waiting for %s…",
	TheyConfirmed = "%s pressed TRADE – your turn!",
})

-- Aufgabenbalken (D-147). Platzhalter: {Name}, {Price}, {Level}, {Goal}
Strings.Quest = table.freeze({
	Task = "TASK %d",
	NextGoal = "NEXT GOAL",
	Reward = "+$%s",
	Claim = "Claim a free plot – follow the dots",
	BuildFree = "Build your {Name} – it's free!",
	Build = "Build the {Name}",
	Company = "Give your company a name",
	EnterMine = "Take the elevator down into your mine",
	Mine = "Mine {Goal} ore with your pickaxe",
	Sell = "Sell your ore in the big green circle",
	Hire = "Hire Miners at the laptop in your office",
	Pickaxe = "Buy the {Name} at the Equipment Shop",
	Backpack = "Buy the {Name} at the Equipment Shop",
	UnlockMine = "Unlock {Name} at the elevator",
	Drill = "Buy a {Name} at the Machine Shop",
	Farm = "Farm ${Price} for the {Name}",
	Level = "Reach Mining Level {Level} for the {Name}",
	Done = "All tasks done – keep growing your empire!",
	ProgressMoney = "$%s / $%s",
	ProgressLevel = "Level %d / %d",
	ProgressCount = "%s / %s",
})

-- Teleporter (D-139)
Strings.PlotMarker = table.freeze({
	Title = "YOUR PLOT",
	Sell = "SELL",
})

Strings.Teleporter = table.freeze({
	Title = "WHERE TO?",
})

-- Menü des Robux-Stands (D-129)
Strings.RobuxShop = table.freeze({
	Title = "ROBUX SHOP",
	Price = "%d Robux",
	PriceSoon = "%d Robux · SOON",
	Owned = "OWNED",
	On = "ON",
	Off = "OFF",
	-- Belohnungsbalken (D-136): ehrlich formuliert, kein „free“, kein Druck
	SpendGoal = "Spend %s Robux in this shop to unlock: %s",
	SpendMark = "%s Robux: %s",
	SpendDone = "All rewards unlocked!",
	SpendProgress = "%s / %s Robux",
	ComingSoon = "COMING SOON",
})

Strings.Hud = table.freeze({
	MiningLevel = "MINING LEVEL %d",
	XP = "%s / %s XP",
	LevelUp = "LEVEL UP!",
	RareDrop = "RARE DROP!",
	LuckyDrop = "LUCKY DROP!",
	SpecialFind = "SPECIAL FIND!",
	LevelUpSub = "Mining Level %d",
	MineUnlocked = "NEW MINE UNLOCKED",
	MineAvailable = "NEW MINE FOR SALE",
})

Strings.Offline = table.freeze({
	Title = "WHILE YOU WERE AWAY – %s",
	Subtitle = "Your company kept earning money while you were offline.",
	Earned = "Offline earnings",
	Rate = "%d%% of your company's output (%s / min)",
	Capped = "Offline earnings are limited to %d hours. Upgrade in the laptop app OFFLINE.",
	Continue = "CONTINUE",
})

Strings.CompanySetup = table.freeze({
	Title = "Found your company",
	Subtitle = "Choose a name, a logo and your company color.",
	NameLabel = "COMPANY NAME",
	NamePlaceholder = "e.g. Deep Rock Mining",
	LogoLabel = "LOGO",
	ColorLabel = "COLOR",
	Confirm = "FOUND COMPANY",
	Pending = "CHECKING…",
})

return table.freeze(Strings)
