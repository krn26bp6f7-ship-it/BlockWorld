--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

print(string.format("[%s] Server Bootstrap v%s", Config.GameName, Config.Version))

local ServerFolder = script.Parent
local PlayerDataService = require(ServerFolder:WaitForChild("Services"):WaitForChild("PlayerDataService"))

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		local humanoidRootPart = character:WaitForChild("HumanoidRootPart") :: BasePart
		humanoidRootPart.CFrame = CFrame.new(Config.Town.SpawnPosition)
	end)

	PlayerDataService.Get(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
