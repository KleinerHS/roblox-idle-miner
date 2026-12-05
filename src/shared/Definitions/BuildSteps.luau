--!strict
-- Tycoon-Baukette (docs/04 §39). Reihenfolge ist verbindlich:
-- Büro → Elevator/frühe Infrastruktur → Lager → Garage → Schmelzer (docs/00 §9).
-- Immer nur der nächste Schritt hat einen aktiven Kaufbutton.
-- Weitere Schritte (Wände/Dach nach D-002, Lager, Garage …) werden mit ihren Phasen ergänzt.

export type BuildStepDefinition = {
	Id: string,
	DisplayName: string,
	Price: number,
	RequiredLevel: number,
	-- Vorheriger Schritt, nil = erster Schritt
	Requires: string?,
	-- Button erscheint erst nach der Firmeneinrichtung (docs/04 §6)
	RequiresCompanySetup: boolean?,
	-- Wird ohne Kauf gebaut, sobald der Spieler ein Grundstück hat (D-090: Garage kommt mit dem Claim)
	AutoBuild: boolean?,
}

local list: { BuildStepDefinition } = {
	{
		Id = "build_office",
		DisplayName = "Office",
		Price = 0, -- Balancing 2026-11-11 (D-087)
		RequiredLevel = 1, -- Balancing 2026-11-11 (D-087)
		Requires = nil,
	},
	{
		Id = "build_elevator",
		DisplayName = "Elevator",
		Price = 80, -- Balancing 2026-11-11 (D-087)
		RequiredLevel = 1, -- Balancing 2026-11-11 (D-087)
		Requires = "build_office",
		RequiresCompanySetup = true,
	},
	-- Lager direkt nach dem Elevator, damit Miner früh kommen (D-147, Felix 2026-12-05);
	-- vorher nach dem Dach für $250 ab Level 3
	{
		Id = "build_storage",
		DisplayName = "Storage",
		Price = 150, -- Felix 2026-12-05 (D-147)
		RequiredLevel = 1, -- Felix 2026-12-05 (D-147)
		Requires = "build_elevator",
		RequiresCompanySetup = true,
	},
	-- Außenwände und Dach als eigene Schritte (D-002). Preise/Level von Felix festgelegt (D-020).
	{
		Id = "build_walls",
		DisplayName = "Walls",
		Price = 100, -- Balancing 2026-11-11 (D-087)
		RequiredLevel = 2, -- Balancing 2026-11-11 (D-087)
		Requires = "build_storage",
		RequiresCompanySetup = true,
	},
	{
		Id = "build_roof",
		DisplayName = "Roof",
		Price = 180, -- Balancing 2026-11-11 (D-087)
		RequiredLevel = 3, -- Balancing 2026-11-11 (D-087)
		Requires = "build_walls",
		RequiresCompanySetup = true,
	},
	-- Garage nach dem Dach, vor dem Schmelzer (docs/07 §3, docs/00 §9). Werte Q-021 (bestätigt).
	{
		Id = "build_garage",
		DisplayName = "Garage",
		Price = 900, -- Balancing 2026-11-11 (D-087)
		RequiredLevel = 6, -- Balancing 2026-11-11 (D-087)
		Requires = "build_roof",
		RequiresCompanySetup = true,
	},
	-- Schmelzer nach der Garage (docs/06 §28, docs/00 §9). bestätigt (D-028).
	{
		Id = "build_smelter",
		DisplayName = "Smelter",
		Price = 35000, -- Felix 2026-11-28 (D-118), vorher 2800
		RequiredLevel = 10, -- Balancing 2026-11-11 (D-087)
		Requires = "build_garage",
		RequiresCompanySetup = true,
	},
}

local byId: { [string]: BuildStepDefinition } = {}
for index, def in list do
	assert(byId[def.Id] == nil, `Doppelte BuildStep-ID {def.Id}`)
	if index == 1 then
		assert(def.Requires == nil, "Erster BuildStep darf keine Voraussetzung haben")
	else
		assert(def.Requires == list[index - 1].Id, `BuildStep {def.Id} muss auf den vorherigen Schritt folgen`)
	end
	byId[def.Id] = table.freeze(def)
end

local BuildSteps = {
	List = table.freeze(list),
	ById = table.freeze(byId),
}

function BuildSteps.Get(id: string): BuildStepDefinition?
	return byId[id]
end

-- Liefert den nächsten noch nicht gekauften Schritt (oder nil, wenn alles gebaut ist).
function BuildSteps.GetNext(purchased: { [string]: boolean }): BuildStepDefinition?
	for _, def in list do
		if not purchased[def.Id] and not def.AutoBuild then
			return def
		end
	end
	return nil
end

return table.freeze(BuildSteps)
