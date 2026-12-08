--!strict

local Config = {}

Config.Version = "0.1.0"
Config.GameName = "BLOCKWORLD"
Config.StartingCoins = 100
Config.StartingLevel = 1

Config.Town = {
	SpawnPosition = Vector3.new(0, 7, 0),
	MapSize = Vector3.new(220, 1, 220),
	MapColor = Color3.fromRGB(105, 180, 90),
}

Config.Parkour = {
	Reward = 25,
	CooldownSeconds = 20,
	StartPartName = "ParkourStart",
	FinishPartName = "ParkourFinish",
}

Config.Plots = {
	Size = Vector2.new(32, 32),
	Height = 32,
	MaxDistance = 64,
	MaxOwnedParts = 500,
	PartCost = 5,
}

Config.UI = {
	CoinsLabel = "Coins",
	LevelLabel = "Level",
}

return Config
