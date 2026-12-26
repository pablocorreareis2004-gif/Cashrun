--!strict
-- Cash Run: Police Chase
-- Central tuning for Sprint 1. Gameplay values live here, not scattered in systems.

local Config = {
	GameName = "Cash Run: Police Chase",
	Version = "0.2.1 Sprint 1 (QA 18/12)",

	BaseWalkSpeed = 16,
	SprintWalkSpeed = 23,
	PoliceWalkSpeed = 17.5,

	MaxLoot = 1200,
	LootSlowdownPer100 = 0.55,
	MinimumLootSpeed = 10.5,

	ArrestDistance = 8,
	ArrestSeconds = 1.5,
	JailSeconds = 8,
	ExtractionSeconds = 4,

	PoliceBotCount = 3,
	LootRespawnSeconds = 20,
}

return Config
