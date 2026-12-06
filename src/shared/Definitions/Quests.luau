--!strict
-- Aufgabenbalken (D-147, Felix 2026-12-05): feste Reihenfolge für den Einstieg, danach führt
-- der QuestService automatisch zur jeweils nächsten Mine. Immer genau eine Aufgabe ist aktiv:
-- die erste, die noch nicht erfüllt ist. Belohnungen stehen in BalanceConfig.Quests.Rewards.
--
-- Kind:
--   Claim      Grundstück holen
--   Build      Bauschritt `Step` gebaut
--   Company    Firma eingerichtet
--   EnterMine  einmal mit dem Aufzug in eine Mine gefahren (bleibt erledigt)
--   Mine       `Count` Erz im Rucksack (bleibt erledigt)
--   Sell       einmal verkauft (bleibt erledigt)
--   Hire       mindestens `Count` Mining-Worker
--   Pickaxe    Spitzhacke `Item` besessen
--   Backpack   Rucksack `Item` besessen
--   UnlockMine Mine `Item` zugänglich
--   Drill      mindestens ein Drill

export type QuestKind = "Claim" | "Build" | "Company" | "EnterMine" | "Mine" | "Sell" | "Hire" | "Pickaxe" | "Backpack" | "UnlockMine" | "Drill"

export type QuestDefinition = {
	Id: string,
	Kind: QuestKind,
	Step: string?,
	Item: string?,
	Count: number?,
}

local list: { QuestDefinition } = {
	{ Id = "q_claim", Kind = "Claim" },
	{ Id = "q_office", Kind = "Build", Step = "build_office" },
	{ Id = "q_company", Kind = "Company" },
	{ Id = "q_elevator", Kind = "Build", Step = "build_elevator" },
	{ Id = "q_enter_mine", Kind = "EnterMine" },
	{ Id = "q_mine_ore", Kind = "Mine", Count = 20 },
	{ Id = "q_sell", Kind = "Sell" },
	{ Id = "q_storage", Kind = "Build", Step = "build_storage" },
	{ Id = "q_hire_1", Kind = "Hire", Count = 1 },
	{ Id = "q_pickaxe_copper", Kind = "Pickaxe", Item = "pickaxe_copper" },
	{ Id = "q_hire_2", Kind = "Hire", Count = 2 },
	{ Id = "q_backpack_satchel", Kind = "Backpack", Item = "backpack_leather_satchel" },
	{ Id = "q_walls", Kind = "Build", Step = "build_walls" },
	{ Id = "q_hire_4", Kind = "Hire", Count = 4 },
	{ Id = "q_roof", Kind = "Build", Step = "build_roof" },
	{ Id = "q_mine_003", Kind = "UnlockMine", Item = "mine_003" },
	{ Id = "q_pickaxe_iron", Kind = "Pickaxe", Item = "pickaxe_iron" },
	{ Id = "q_hire_6", Kind = "Hire", Count = 6 },
	{ Id = "q_garage", Kind = "Build", Step = "build_garage" },
	{ Id = "q_drill", Kind = "Drill" },
	-- Felix 2026-12-06 (D-150): Schmelzer erst etwas später
	{ Id = "q_mine_004", Kind = "UnlockMine", Item = "mine_004" },
	{ Id = "q_backpack_prospector", Kind = "Backpack", Item = "backpack_copper_prospector" },
	{ Id = "q_pickaxe_gold", Kind = "Pickaxe", Item = "pickaxe_gold" },
	{ Id = "q_hire_8", Kind = "Hire", Count = 8 },
	{ Id = "q_backpack_bronze", Kind = "Backpack", Item = "backpack_bronze_drill" },
	{ Id = "q_smelter", Kind = "Build", Step = "build_smelter" },
}

local byId: { [string]: QuestDefinition } = {}
for _, q in list do
	assert(byId[q.Id] == nil, `Doppelte Quest-ID {q.Id}`)
	byId[q.Id] = table.freeze(q)
end

return table.freeze({
	List = table.freeze(list),
	ById = table.freeze(byId),
})
