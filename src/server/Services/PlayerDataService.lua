--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local profiles: {[Player]: { Coins: number, Level: number }} = {}

local function createStats(player: Player)
	if profiles[player] then
		return
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"

	local coins = Instance.new("IntValue")
	coins.Name = Config.UI.CoinsLabel
	coins.Value = Config.StartingCoins
	coins.Parent = leaderstats

	local level = Instance.new("IntValue")
	level.Name = Config.UI.LevelLabel
	level.Value = Config.StartingLevel
	level.Parent = leaderstats

	profiles[player] = { Coins = coins.Value, Level = level.Value }
	coins.Changed:Connect(function(value)
		local profile = profiles[player]
		if profile then profile.Coins = value end
	end)
	level.Changed:Connect(function(value)
		local profile = profiles[player]
		if profile then profile.Level = value end
	end)

	leaderstats.Parent = player
end

Players.PlayerAdded:Connect(createStats)
Players.PlayerRemoving:Connect(function(player)
	profiles[player] = nil
end)

for _, player in Players:GetPlayers() do
	createStats(player)
end

local PlayerDataService = {}

function PlayerDataService.Get(player: Player)
	return profiles[player]
end

function PlayerDataService.AddCoins(player: Player, amount: number): boolean
	if amount <= 0 or amount % 1 ~= 0 then
		return false
	end

	local profile = profiles[player]
	if not profile then
		return false
	end

	profile.Coins += amount
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild(Config.UI.CoinsLabel)
	if coins and coins:IsA("IntValue") then
		coins.Value = profile.Coins
	end
	return true
end

function PlayerDataService.SpendCoins(player: Player, amount: number): boolean
	if amount <= 0 or amount % 1 ~= 0 then
		return false
	end

	local profile = profiles[player]
	if not profile or profile.Coins < amount then
		return false
	end

	profile.Coins -= amount
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild(Config.UI.CoinsLabel)
	if coins and coins:IsA("IntValue") then
		coins.Value = profile.Coins
	end
	return true
end

return PlayerDataService
