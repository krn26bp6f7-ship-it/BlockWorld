--!strict

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local cooldowns: {[Player]: number} = {}

local function waitForMapPart(name: string): BasePart?
	local map = Workspace:WaitForChild("BlockWorldMap", 20)
	if not map then
		return nil
	end
	return map:FindFirstChild(name) :: BasePart?
end

local function onCharacterAdded(player: Player, character: Model)
	task.delay(1, function()
		local map = Workspace:FindFirstChild("BlockWorldMap")
		if not map then
			return
		end

		local startPart = map:FindFirstChild(Config.Parkour.StartPartName) :: BasePart?
		local finishPart = map:FindFirstChild(Config.Parkour.FinishPartName) :: BasePart?
		if not startPart or not finishPart then
			return
		end

		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not humanoidRootPart then
			return
		end

		finishPart.Touched:Connect(function(hit)
			if hit ~= humanoidRootPart then
				return
			end

			local now = os.clock()
			if (cooldowns[player] or 0) > now then
				return
			end

			cooldowns[player] = now + Config.Parkour.CooldownSeconds
			PlayerDataService.AddCoins(player, Config.Parkour.Reward)
		end)
	end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)

	if player.Character then
		onCharacterAdded(player, player.Character)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	cooldowns[player] = nil
end)

for _, player in Players:GetPlayers() do
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		onCharacterAdded(player, player.Character)
	end
end
