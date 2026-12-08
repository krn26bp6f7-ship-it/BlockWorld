--!strict

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local oldMap = Workspace:FindFirstChild("BlockWorldMap")
if oldMap then oldMap:Destroy() end

local map = Instance.new("Folder")
map.Name = "BlockWorldMap"
map.Parent = Workspace

local function makePart(name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Anchored = true
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = map
	return part
end

makePart("GrassIsland", Config.Town.MapSize, Vector3.new(0, 0, 0), Config.Town.MapColor, Enum.Material.Grass)
makePart("SpawnPlatform", Vector3.new(24, 1, 24), Vector3.new(0, 1, 0), Color3.fromRGB(225, 218, 190), Enum.Material.Sand)
makePart("NorthPath", Vector3.new(12, 0.3, 70), Vector3.new(0, 1, -48), Color3.fromRGB(196, 184, 150), Enum.Material.Concrete)
makePart("SouthPath", Vector3.new(12, 0.3, 70), Vector3.new(0, 1, 48), Color3.fromRGB(196, 184, 150), Enum.Material.Concrete)
makePart("EastPath", Vector3.new(70, 0.3, 12), Vector3.new(48, 1, 0), Color3.fromRGB(196, 184, 150), Enum.Material.Concrete)
makePart("WestPath", Vector3.new(70, 0.3, 12), Vector3.new(-48, 1, 0), Color3.fromRGB(196, 184, 150), Enum.Material.Concrete)
makePart("TownPlaza", Vector3.new(32, 0.5, 32), Vector3.new(0, 1.2, 0), Color3.fromRGB(225, 218, 190), Enum.Material.Sand)

makePart("WelcomeHall", Vector3.new(22, 14, 16), Vector3.new(0, 8, -82), Color3.fromRGB(250, 190, 75), Enum.Material.WoodPlanks)
makePart("WelcomeRoof", Vector3.new(26, 2, 20), Vector3.new(0, 16, -82), Color3.fromRGB(160, 65, 55), Enum.Material.Slate)
makePart("Shop", Vector3.new(18, 12, 16), Vector3.new(76, 7, 0), Color3.fromRGB(100, 170, 230), Enum.Material.WoodPlanks)
makePart("ShopRoof", Vector3.new(22, 2, 20), Vector3.new(76, 14, 0), Color3.fromRGB(60, 90, 150), Enum.Material.Slate)
makePart(Config.Parkour.StartPartName, Vector3.new(14, 1, 14), Vector3.new(-76, 2, 0), Color3.fromRGB(80, 220, 145), Enum.Material.Neon)
makePart(Config.Parkour.FinishPartName, Vector3.new(14, 1, 14), Vector3.new(-98, 18, 0), Color3.fromRGB(255, 215, 70), Enum.Material.Neon)

for index = 0, 11 do
	local angle = (math.pi * 2 * index) / 12
	local x = math.cos(angle) * 94
	local z = math.sin(angle) * 94
	makePart("TreeTrunk", Vector3.new(3, 9, 3), Vector3.new(x, 5, z), Color3.fromRGB(115, 75, 45), Enum.Material.Wood)
	local leaves = makePart("TreeCanopy", Vector3.new(11, 11, 11), Vector3.new(x, 12, z), Color3.fromRGB(50, 145, 75), Enum.Material.Grass)
	leaves.Shape = Enum.PartType.Ball
end

local marker = makePart("SpawnMarker", Vector4.new(4, 0.4, 4, 0).X and Vector3.new(4, 0.4, 4), Vector3.new(0, 2, 0), Color3.fromRGB(90, 200, 255), Enum.Material.Neon)
marker.CanCollide = false
