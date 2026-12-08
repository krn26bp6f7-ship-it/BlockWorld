--!strict

local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local existingMap = Workspace:FindFirstChild("BlockWorldMap")
if existingMap then
	existingMap:Destroy()
end

local map = Instance.new("Folder")
map.Name = "BlockWorldMap"
map.Parent = Workspace

local town = Instance.new("Part")
town.Name = "TownSquare"
town.Anchored = true
ntown.Size = Config.Town.MapSize
town.Position = Vector3.new(0, 0, 0)
town.Color = Config.Town.MapColor
town.Material = Enum.Material.Grass
town.Parent = map

local townMarker = Instance.new("Part")
townMarker.Name = "TownSpawnMarker"
townMarker.Anchored = true
townMarker.CanCollide = false
townMarker.Transparency = 0.35
townMarker.Size = Vector3.new(8, 0.5, 8)
townMarker.Position = Config.Town.SpawnPosition - Vector3.new(0, 6.75, 0)
townMarker.Color = Color3.fromRGB(255, 220, 80)
townMarker.Material = Enum.Material.Neon
townMarker.Parent = map

local startPart = Instance.new("Part")
startPart.Name = Config.Parkour.StartPartName
startPart.Anchored = true
startPart.Size = Vector3.new(10, 1, 10)
startPart.Position = Vector3.new(70, 3, 0)
startPart.Color = Color3.fromRGB(80, 170, 255)
startPart.Material = Enum.Material.SmoothPlastic
startPart.Parent = map

local platforms = {
	Vector3.new(82, 6, 0),
	Vector3.new(94, 9, 8),
	Vector3.new(106, 12, 0),
	Vector3.new(118, 15, -8),
}

for index, position in platforms do
	local platform = Instance.new("Part")
	platform.Name = ("ParkourPlatform%d"):format(index)
	platform.Anchored = true
	platform.Size = Vector3.new(8, 1, 8)
	platform.Position = position
	platform.Color = Color3.fromRGB(120, 105, 220)
	platform.Material = Enum.Material.SmoothPlastic
	platform.Parent = map
end

local finishPart = Instance.new("Part")
finishPart.Name = Config.Parkour.FinishPartName
finishPart.Anchored = true
finishPart.Size = Vector3.new(10, 1, 10)
finishPart.Position = Vector3.new(130, 18, -8)
finishPart.Color = Color3.fromRGB(255, 180, 60)
finishPart.Material = Enum.Material.Neon
finishPart.Parent = map

return {}
