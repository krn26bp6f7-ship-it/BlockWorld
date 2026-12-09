--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local placeBlockRemote = remotes:WaitForChild("PlaceBlock") :: RemoteEvent
local removeBlockRemote = remotes:WaitForChild("RemoveBlock") :: RemoteEvent
local buyShopItemRemote = remotes:WaitForChild("BuyShopItem") :: RemoteFunction
local getShopDataRemote = remotes:WaitForChild("GetShopData") :: RemoteFunction

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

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

local shopOpen = false

local shopButton = Instance.new("TextButton")
shopButton.Name = "ShopButton"
shopButton.AnchorPoint = Vector2.new(0, 1)
shopButton.Position = UDim2.new(0, 16, 1, -16)
shopButton.Size = UDim2.new(0, 120, 0, 46)
shopButton.Text = "SHOP"
shopButton.TextScaled = true
shopButton.Font = Enum.Font.GothamBold
shopButton.TextColor3 = Color3.new(1, 1, 1)
shopButton.BackgroundColor3 = Color3.fromRGB(55, 95, 175)
shopButton.Parent = screenGui

local shopButtonCorner = Instance.new("UICorner")
shopButtonCorner.CornerRadius = UDim.new(0, 8)
shopButtonCorner.Parent = shopButton

local shopPanel = Instance.new("Frame")
shopPanel.Name = "ShopPanel"
shopPanel.AnchorPoint = Vector2.new(0.5, 0.5)
shopPanel.Position = UDim2.fromScale(0.5, 0.5)
shopPanel.Size = UDim2.new(0, 520, 0, 420)
shopPanel.BackgroundColor3 = Color3.fromRGB(28, 32, 48)
shopPanel.Visible = false
shopPanel.Parent = screenGui

local shopPanelCorner = Instance.new("UICorner")
shopPanelCorner.CornerRadius = UDim.new(0, 12)
shopPanelCorner.Parent = shopPanel

local shopTitle = Instance.new("TextLabel")
shopTitle.Position = UDim2.new(0, 16, 0, 12)
shopTitle.Size = UDim2.new(1, -32, 0, 44)
shopTitle.BackgroundTransparency = 1
shopTitle.Text = "BLOCKWORLD SHOP"
shopTitle.TextColor3 = Color3.new(1, 1, 1)
shopTitle.TextScaled = true
shopTitle.Font = Enum.Font.GothamBold
shopTitle.Parent = shopPanel

local closeButton = Instance.new("TextButton")
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Position = UDim2.new(1, -12, 0, 12)
closeButton.Size = UDim2.new(0, 42, 0, 42)
closeButton.Text = "X"
closeButton.TextScaled = true
closeButton.Font = Enum.Font.GothamBold
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.BackgroundColor3 = Color3.fromRGB(180, 65, 65)
closeButton.Parent = shopPanel

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeButton

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.new(0, 16, 0, 68)
list.Size = UDim2.new(1, -32, 1, -84)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 8
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = shopPanel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 10)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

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
	if child.Name == "leaderstats" then bindStats(child) end
end)

local currentStats = player:FindFirstChild("leaderstats")
if currentStats then bindStats(currentStats) else update() end

local function refreshShop()
	for _, child in list:GetChildren() do
		if child:IsA("Frame") then child:Destroy() end
	end

	local shopData = getShopDataRemote:InvokeServer()
	if typeof(shopData) ~= "table" then return end

	local inventory = shopData.Inventory or {}
	local index = 0

	for itemId, item in Config.Shop.Items do
		index += 1
		local row = Instance.new("Frame")
		row.Name = itemId
		row.Size = UDim2.new(1, -4, 0, 86)
		row.BackgroundColor3 = Color3.fromRGB(42, 48, 68)
		row.LayoutOrder = index
		row.Parent = list

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		rowCorner.Parent = row

		local swatch = Instance.new("Frame")
		swatch.Position = UDim2.new(0, 10, 0, 10)
		swatch.Size = UDim2.new(0, 66, 0, 66)
		swatch.BackgroundColor3 = item.Color
		swatch.Parent = row

		local swatchCorner = Instance.new("UICorner")
		swatchCorner.CornerRadius = UDim.new(0, 8)
		swatchCorner.Parent = swatch

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Position = UDim2.new(0, 86, 0, 8)
		nameLabel.Size = UDim2.new(1, -190, 0, 32)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = item.Name
		nameLabel.TextColor3 = Color3.new(1, 1, 1)
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.TextScaled = true
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.Parent = row

		local descLabel = Instance.new("TextLabel")
		descLabel.Position = UDim2.new(0, 86, 0, 42)
		descLabel.Size = UDim2.new(1, -190, 0, 30)
		descLabel.BackgroundTransparency = 1
		descLabel.Text = item.Description .. "  |  " .. item.Price .. " Coins"
		descLabel.TextColor3 = Color3.fromRGB(210, 210, 220)
		descLabel.TextXAlignment = Enum.TextXAlignment.Left
		descLabel.TextScaled = true
		descLabel.Font = Enum.Font.Gotham
		descLabel.Parent = row

		local buyButton = Instance.new("TextButton")
		buyButton.AnchorPoint = Vector2.new(1, 0.5)
		buyButton.Position = UDim2.new(1, -10, 0.5, 0)
		buyButton.Size = UDim2.new(0, 90, 0, 44)
		buyButton.Text = inventory[itemId] and "GEKAUFT" or "KAUFEN"
		buyButton.TextScaled = true
		buyButton.Font = Enum.Font.GothamBold
		buyButton.TextColor3 = Color3.new(1, 1, 1)
		buyButton.BackgroundColor3 = inventory[itemId] and Color3.fromRGB(85, 125, 90) or item.Color
		buyButton.Active = not inventory[itemId]
		buyButton.Parent = row

		local buyCorner = Instance.new("UICorner")
		buyCorner.CornerRadius = UDim.new(0, 8)
		buyCorner.Parent = buyButton

		buyButton.Activated:Connect(function()
			local success, message = buyShopItemRemote:InvokeServer(itemId)
			buyButton.Text = success and "GEKAUFT" or tostring(message)
			if success then
				buyButton.BackgroundColor3 = Color3.fromRGB(85, 125, 90)
				buyButton.Active = false
				refreshShop()
			end
		end)
	end

	list.CanvasSize = UDim2.new(0, 0, 0, index * 96)
end

local function setShopVisible(visible: boolean)
	shopOpen = visible
	shopPanel.Visible = visible
	if visible then refreshShop() end
end

shopButton.Activated:Connect(function()
	setShopVisible(not shopOpen)
end)

closeButton.Activated:Connect(function()
	setShopVisible(false)
end)

buildButton.Activated:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then return end

	local position = Vector3.new(
		math.floor(root.Position.X / 4 + 0.5) * 4,
		math.floor((root.Position.Y - 2) / 4 + 0.5) * 4,
		math.floor(root.Position.Z / 4 + 0.5) * 4
	)

	placeBlockRemote:FireServer(position, Color3.fromRGB(90, 170, 255))
end)
