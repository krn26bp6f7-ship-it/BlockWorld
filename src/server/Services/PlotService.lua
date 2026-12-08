--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local RemoteFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not RemoteFolder then
	RemoteFolder = Instance.new("Folder")
	RemoteFolder.Name = "Remotes"
	RemoteFolder.Parent = ReplicatedStorage
end

local PlaceBlockRemote = RemoteFolder:FindFirstChild("PlaceBlock")
if not PlaceBlockRemote then
	PlaceBlockRemote = Instance.new("RemoteEvent")
	PlaceBlockRemote.Name = "PlaceBlock"
	PlaceBlockRemote.Parent = RemoteFolder
end

local RemoveBlockRemote = RemoteFolder:FindFirstChild("RemoveBlock")
if not RemoveBlockRemote then
	RemoveBlockRemote = Instance.new("RemoteEvent")
	RemoveBlockRemote.Name = "RemoveBlock"
	RemoveBlockRemote.Parent = RemoteFolder
end

local Workspace = game:GetService("Workspace")

local plots: {[Player]: Folder} = {}

local function getCharacterPart(player: Player): BasePart?
	local character = player.Character
	if not character then return nil end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function createPlot(player: Player)
	local plot = Instance.new("Folder")
	plot.Name = ("Plot_%d"):format(player.UserId)
	plot:SetAttribute("OwnerUserId", player.UserId)
	plot.Parent = Workspace
	plots[player] = plot

	local ground = Instance.new("Part")
	ground.Name = "PlotGround"
	ground.Anchored = true
	ground.Size = Vector3.new(Config.Plots.Size.X, 1, Config.Plots.Size.Y)
	ground.Position = Vector3.new(player.UserId % 5 * 38, 1, math.floor(player.UserId % 25 / 5) * 38)
	ground.Color = Color3.fromRGB(150, 195, 120)
	ground.Material = Enum.Material.Grass
	ground.Parent = plot
end

PlaceBlockRemote.OnServerEvent:Connect(function(player: Player, position: Vector3, color: Color3)
	if typeof(position) ~= "Vector3" or typeof(color) ~= "Color3" then return end

	local root = getCharacterPart(player)
	if not root or (root.Position - position).Magnitude > Config.Plots.MaxDistance then return end

	local profile = PlayerDataService.Get(player)
	if not profile or profile.Coins < Config.Plots.PartCost then return end

	local plot = plots[player]
	if not plot then return end

	local base = plot:FindFirstChild("PlotGround") :: BasePart?
	if not base then return end

	local dx = math.abs(position.X - base.Position.X)
	local dz = math.abs(position.Z - base.Position.Z)
	if dx > Config.Plots.Size.X / 2 or dz > Config.Plots.Size.Y / 2 then return end
	if position.Y < base.Position.Y + 1 or position.Y > base.Position.Y + Config.Plots.Height then return end

	if #plot:GetChildren() > Config.Plots.MaxOwnedParts then return end

	local part = Instance.new("Part")
	part.Name = "PlayerBlock"
	part.Anchored = true
	part.Size = Vector3.new(4, 4, 4)
	part.CFrame = CFrame.new(position)
	part.Color = color
	part.Parent = plot

	if not PlayerDataService.SpendCoins(player, Config.Plots.PartCost) then
		part:Destroy()
	end
end)

RemoveBlockRemote.OnServerEvent:Connect(function(player: Player, block: Instance)
	if not block or not block:IsA("BasePart") then return end

	local plot = plots[player]
	if not plot or block.Parent ~= plot then return end

	local root = getCharacterPart(player)
	if not root or (root.Position - block.Position).Magnitude > Config.Plots.MaxDistance then return end

	block:Destroy()
	PlayerDataService.AddCoins(player, math.floor(Config.Plots.PartCost / 2))
end)

Players.PlayerAdded:Connect(createPlot)
Players.PlayerRemoving:Connect(function(player)
	local plot = plots[player]
	if plot then plot:Destroy() end
	plots[player] = nil
end)

for _, player in Players:GetPlayers() do
	createPlot(player)
end

return {}
