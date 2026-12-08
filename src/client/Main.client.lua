--!strict

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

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
