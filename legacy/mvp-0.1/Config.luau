-- Cash Run: Police Chase
-- Shared tuning. Change values here instead of hunting through gameplay code.

local Config = {
	GameName = "Cash Run: Police Chase",
	Version = "0.1.0 MVP",

	IntermissionSeconds = 12,
	RoundSeconds = 360,
	ResultsSeconds = 10,
	MinimumPlayersToStart = 1, -- Solo mode spawns police bots.
	MaxPlayersRecommended = 16,

	PoliceRatio = 0.28, -- Roughly 1 police officer for every 3 robbers.
	SoloPoliceBots = 3,
	MultiplayerPoliceBots = 0,

	BaseWalkSpeed = 16,
	SprintWalkSpeed = 22,
	PoliceWalkSpeed = 17,
	PoliceSprintWalkSpeed = 23,
	BotWalkSpeed = 15.5,

	MaxLoot = 1200,
	LootSlowdownPer100 = 0.55,
	MinimumLootSpeed = 10,

	ArrestDistance = 8,
	ArrestSeconds = 1.6,
	JailSeconds = 10,
	ExtractionSeconds = 5,

	EscapeReputation = 10,
	ArrestReputation = 8,
	ArrestBountyRate = 0.18,

	DataStoreName = "CashRunPoliceChase_v1",

	-- Fill these after creating the passes/products in Creator Hub.
	-- Zero means disabled; the MVP never prompts a fake purchase.
	GamePasses = {
		VIP = 0,
		DoubleReputation = 0,
		ExtraBackpack = 0,
	},
	DeveloperProducts = {
		Revive = 0,
		CashPackSmall = 0,
	},
}

return Config
