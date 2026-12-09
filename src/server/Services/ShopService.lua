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

local function getOrCreateRemoteFunction(name: string): RemoteFunction
	local remote = Remotes:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteFunction")
		remote.Name = name
		remote.Parent = Remotes
	end
	return remote :: RemoteFunction
end

local BuyItemRemote = getOrCreateRemoteFunction("BuyShopItem")
local GetShopRemote = getOrCreateRemoteFunction("GetShopData")
local EquipItemRemote = getOrCreateRemoteFunction("EquipShopItem")

GetShopRemote.OnServerInvoke = function(player: Player)
	local profile = PlayerDataService.Get(player)
	if not profile then return nil end

	local inventory: {[string]: boolean} = {}
	for itemId in profile.Inventory do
		inventory[itemId] = true
	end

	return {
		Coins = profile.Coins,
		Inventory = inventory,
		EquippedItem = profile.EquippedItem,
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

	if profile.Inventory[itemId] then
		return false, "Bereits gekauft"
	end

	if not PlayerDataService.SpendCoins(player, item.Price) then
		return false, "Nicht genügend Münzen"
	end

	profile.Inventory[itemId] = true
	return true, "Gekauft"
end

EquipItemRemote.OnServerInvoke = function(player: Player, itemId: any)
	if typeof(itemId) ~= "string" then
		return false, "Ungültiger Artikel"
	end

	local profile = PlayerDataService.Get(player)
	if not profile then
		return false, "Spielerdaten nicht geladen"
	end

	if not profile.Inventory[itemId] then
		return false, "Artikel nicht im Inventar"
	end

	profile.EquippedItem = itemId
	return true, "Ausgerüstet"
end

return {}
