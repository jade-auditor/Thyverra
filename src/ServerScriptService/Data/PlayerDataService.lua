local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ServerScriptService = game:GetService("ServerScriptService")

local DataTemplate = require(
	ServerScriptService.Data.DataTemplate
)

local PlayerDataStore = DataStoreService:GetDataStore("PlayerData_v1")

local PlayerDataService = {}

local sessionData = {}

local function deepCopy(original)
	local copy = {}

	for key, value in pairs(original) do
		if type(value) == "table" then
			copy[key] = deepCopy(value)
		else
			copy[key] = value
		end
	end

	return copy
end

local function loadPlayerData(player)
	local key = "Player_" .. player.UserId

	local success, data = pcall(function()
		return PlayerDataStore:GetAsync(key)
	end)

	if not success then
		warn("Failed to load data for " .. player.Name)

		player:Kick(
			"Your data could not be loaded. Please rejoin."
		)

		return
	end

	if data == nil then
		data = deepCopy(DataTemplate)
		print("Created new data for " .. player.Name)
	else
		print("Loaded existing data for " .. player.Name)
	end

	sessionData[player] = data
end

local function savePlayerData(player)
	local data = sessionData[player]

	if not data then
		return
	end

	local key = "Player_" .. player.UserId

	local success, err = pcall(function()
		PlayerDataStore:UpdateAsync(key, function()
			return data
		end)
	end)

	if success then
		print("Saved data for " .. player.Name)
	else
		warn(
			"Failed to save data for "
				.. player.Name
				.. ": "
				.. tostring(err)
		)
	end
end

function PlayerDataService.Get(player)
	return sessionData[player]
end

Players.PlayerAdded:Connect(function(player)
	loadPlayerData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
	sessionData[player] = nil
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		savePlayerData(player)
	end
end)

return PlayerDataService