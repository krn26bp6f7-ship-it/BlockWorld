--!strict

local Config = {}

Config.Version = "0.2.0"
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

Config.Shop = {
	Items = {
		blue_building = {
			Name = "Blaue Baumaterialien",
			Description = "Freischaltbares blaues Bauteil",
			Price = 50,
			Color = Color3.fromRGB(70, 140, 240),
		},
		red_building = {
			Name = "Rote Baumaterialien",
			Description = "Freischaltbares rotes Bauteil",
			Price = 75,
			Color = Color3.fromRGB(235, 90, 90),
		},
		gold_building = {
			Name = "Goldene Baumaterialien",
			Description = "Exklusives goldfarbenes Bauteil",
			Price = 150,
			Color = Color3.fromRGB(245, 195, 70),
		},
	},
}

return Config
