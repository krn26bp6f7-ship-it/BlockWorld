--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local PlayerDataService = require(script.Parent:WaitForChild("PlayerDataService"))

local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not Remotes then
	Remotes = Instance.new("Folder")
	Remotes.Name = "Remotes"
	Remotes.Parent = ReplicatedStorage
end

local BuyItemRemote = Remotes:FindFirstChild("BuyShopItem")
if not BuyItemRemote then
	BuyItemRemote = Instance.new("RemoteFunction")
	BuyItemRemote.Name = "BuyShopItem"
	BuyItemRemote.Parent = Remotes
end

local GetShopRemote = Remotes:FindFirstChild("GetShopData")
if not GetShopRemote then
	GetShopRemote = Instance.new("RemoteFunction")
	GetShopRemote.Name = "GetShopData"
	GetShopRemote.Parent = Remotes
end

GetShopRemote.OnServerInvoke = function(player: Player)
	local profile = PlayerDataService.Get(player)
	if not profile then
		return nil
	end

	local inventory: {[string]: boolean} = {}
	for itemId in (profile.Inventory or {}) do
		inventory[itemId] = true
	end

	return {
		Coins = profile.Coins,
		Inventory = inventory,
	}
end

BuyItemRemote.OnServerInvoke = function(player: Player, itemId: any)
	if typeof(itemId) ~= "string" then
		return false, "Ungültiger Artikel"
	end

	local profile = PlayerDataService.Get(player)
	if not profile then
		return false, "Spielerdaten nicht geladen"
	end

	local item = Config.Shop.Items[itemId]
	if not item then
		return false, "Artikel nicht gefunden"
	end

	profile.Inventory = profile.Inventory or {}
	if profile.Inventory[itemId] then
		return false, "Bereits gekauft"
	end

	if not PlayerDataService.SpendCoins(player, item.Price) then
		return false, "Nicht genügend Münzen"
	end

	profile.Inventory[itemId] = true
	return true, "Gekauft"
end

return {}
