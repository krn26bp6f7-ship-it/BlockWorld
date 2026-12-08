--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local placeBlockRemote = remotes:WaitForChild("PlaceBlock") :: RemoteEvent
local removeBlockRemote = remotes:WaitForChild("RemoveBlock") :: RemoteEvent

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BlockWorldHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Stats"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 12)
panel.Size = UDim2.new(0, 260, 0, 52)
panel.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
panel.BackgroundTransparency = 0.08
panel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local label = Instance.new("TextLabel")
label.Name = "StatsLabel"
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextScaled = true
label.Font = Enum.Font.GothamBold
label.Parent = panel

local buildPanel = Instance.new("Frame")
buildPanel.Name = "BuildControls"
buildPanel.AnchorPoint = Vector2.new(1, 1)
buildPanel.Position = UDim2.new(1, -16, 1, -16)
buildPanel.Size = UDim2.new(0, 210, 0, 58)
buildPanel.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
buildPanel.BackgroundTransparency = 0.08
buildPanel.Parent = screenGui

local buildCorner = Instance.new("UICorner")
buildCorner.CornerRadius = UDim.new(0, 10)
buildCorner.Parent = buildPanel

local buildButton = Instance.new("TextButton")
buildButton.Name = "BuildButton"
buildButton.Position = UDim2.new(0, 8, 0, 8)
buildButton.Size = UDim2.new(0, 194, 0, 42)
buildButton.Text = "Baustein platzieren"
buildButton.TextScaled = true
buildButton.Font = Enum.Font.GothamBold
buildButton.TextColor3 = Color3.new(1, 1, 1)
buildButton.BackgroundColor3 = Color3.fromRGB(60, 145, 90)
buildButton.AutoButtonColor = true
buildButton.Parent = buildPanel

local buildButtonCorner = Instance.new("UICorner")
buildButtonCorner.CornerRadius = UDim.new(0, 8)
buildButtonCorner.Parent = buildButton

local function update()
	local stats = player:FindFirstChild("leaderstats")
	local coins = stats and stats:FindFirstChild("Coins")
	local level = stats and stats:FindFirstChild("Level")

	label.Text = string.format("Coins: %d    Level: %d", coins and coins.Value or 0, level and level.Value or 1)
end

local function bindStats(stats: Instance)
	for _, value in stats:GetChildren() do
		if value:IsA("IntValue") then
			value.Changed:Connect(update)
		end
	end
	update()
end

player.ChildAdded:Connect(function(child)
	if child.Name == "leaderstats" then
		bindStats(child)
	end
end)

local currentStats = player:FindFirstChild("leaderstats")
if currentStats then
	bindStats(currentStats)
else
	update()
end

buildButton.Activated:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

	local position = Vector3.new(
		math.floor(root.Position.X / 4 + 0.5) * 4,
		math.floor((root.Position.Y - 2) / 4 + 0.5) * 4,
		math.floor(root.Position.Z / 4 + 0.5) * 4
	)

	placeBlockRemote:FireServer(position, Color3.fromRGB(90, 170, 255))
end)
