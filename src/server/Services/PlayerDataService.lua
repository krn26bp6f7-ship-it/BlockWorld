--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local playerStore = DataStoreService:GetDataStore("BlockWorldPlayerData_v1")

type Inventory = {[string]: boolean}
type Profile = { Coins: number, Level: number, Inventory: Inventory }

local profiles: {[Player]: Profile} = {}
local saving: {[Player]: boolean} = {}
local SAVE_INTERVAL_SECONDS = 60
local MAX_ATTEMPTS = 3

local function validInteger(value: any): boolean
	return typeof(value) == "number" and value == value and value >= 0 and value % 1 == 0
end

local function loadInventory(rawInventory: any): Inventory
	local inventory: Inventory = {}
	if typeof(rawInventory) ~= "table" then
		return inventory
	end

	for itemId, owned in rawInventory do
		if typeof(itemId) == "string" and owned == true and Config.Shop.Items[itemId] ~= nil then
			inventory[itemId] = true
		end
	end

	return inventory
end

local function createStats(player: Player, profile: Profile)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"

	local coins = Instance.new("IntValue")
	coins.Name = Config.UI.CoinsLabel
	coins.Value = profile.Coins
	coins.Parent = leaderstats

	local level = Instance.new("IntValue")
	level.Name = Config.UI.LevelLabel
	level.Value = profile.Level
	level.Parent = leaderstats

	leaderstats.Parent = player
end

local function loadProfile(player: Player): boolean
	local key = "Player_" .. player.UserId

	for attempt = 1, MAX_ATTEMPTS do
		local success, data = pcall(function()
			return playerStore:GetAsync(key)
		end)

		if success then
			local profile: Profile = {
				Coins = Config.StartingCoins,
				Level = Config.StartingLevel,
				Inventory = {},
			}

			if typeof(data) == "table" then
				if validInteger(data.Coins) then profile.Coins = data.Coins end
				if validInteger(data.Level) and data.Level >= 1 then profile.Level = data.Level end
				profile.Inventory = loadInventory(data.Inventory)
			end

			if player.Parent ~= Players then return true end
			profiles[player] = profile
			createStats(player, profile)
			return true
		end

		warn(("[PlayerDataService] Load attempt %d failed for %s: %s"):format(attempt, player.Name, tostring(data)))
		if attempt < MAX_ATTEMPTS then task.wait(attempt * 2) end
	end

	return false
end

local function saveProfile(player: Player): boolean
	local profile = profiles[player]
	if not profile then return true end
	while saving[player] do task.wait() end
	saving[player] = true

	local inventorySnapshot: Inventory = {}
	for itemId, owned in profile.Inventory do
		if owned then inventorySnapshot[itemId] = true end
	end

	local key = "Player_" .. player.UserId
	local data = {
		Coins = profile.Coins,
		Level = profile.Level,
		Inventory = inventorySnapshot,
	}
	local saved = false

	for attempt = 1, MAX_ATTEMPTS do
		local success, result = pcall(function()
			playerStore:UpdateAsync(key, function()
				return data
			end)
		end)

		if success then
			saved = true
			break
		end

		warn(("[PlayerDataService] Save attempt %d failed for %s: %s"):format(attempt, player.Name, tostring(result)))
		if attempt < MAX_ATTEMPTS then task.wait(attempt * 2) end
	end

	saving[player] = nil
	return saved
end

local function onPlayerAdded(player: Player)
	if not loadProfile(player) and player.Parent == Players then
		player:Kick("Deine Spielerdaten konnten nicht geladen werden. Bitte versuche es später erneut.")
	end
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(onPlayerAdded, player)
end)

Players.PlayerRemoving:Connect(function(player)
	task.spawn(function()
		saveProfile(player)
		profiles[player] = nil
	end)
end)

for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

task.spawn(function()
	while true do
		task.wait(SAVE_INTERVAL_SECONDS)
		for player in profiles do
			task.spawn(saveProfile, player)
		end
	end
end)

game:BindToClose(function()
	local pending = {}
	for player in profiles do
		pending[player] = true
		task.spawn(function()
			saveProfile(player)
			pending[player] = nil
		end)
	end
	while next(pending) do task.wait() end
end)

local PlayerDataService = {}

function PlayerDataService.Get(player: Player): Profile?
	return profiles[player]
end

function PlayerDataService.AddCoins(player: Player, amount: number): boolean
	if not validInteger(amount) or amount == 0 then return false end
	local profile = profiles[player]
	if not profile then return false end

	profile.Coins += amount
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild(Config.UI.CoinsLabel)
	if coins and coins:IsA("IntValue") then coins.Value = profile.Coins end
	return true
end

function PlayerDataService.SpendCoins(player: Player, amount: number): boolean
	if not validInteger(amount) or amount == 0 then return false end
	local profile = profiles[player]
	if not profile or profile.Coins < amount then return false end

	profile.Coins -= amount
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild(Config.UI.CoinsLabel)
	if coins and coins:IsA("IntValue") then coins.Value = profile.Coins end
	return true
end

return PlayerDataService
