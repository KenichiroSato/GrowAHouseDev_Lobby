local PlaceIds = {}

local placeName = game.Name
local isDev = string.find(placeName, "Dev_")

PlaceIds.PlaceName = {
	Lobby = "Lobby",
	MagicBattle = "MagicBattle"	
}

local devIds = {
	[PlaceIds.PlaceName.Lobby] = 91245256158189,
	[PlaceIds.PlaceName.MagicBattle] = 72561878208250,
}

local prodIds = {
	[PlaceIds.PlaceName.Lobby] = 80741285997351,
	[PlaceIds.PlaceName.MagicBattle] = 109276892958011,
}

local function IsDev(): boolean
	local currentPlaceId = game.PlaceId
	for _, value in devIds do
		if currentPlaceId == value then
			return true
		end
	end
	return false
end

function PlaceIds.GetPlaceIdFor(name: string): number
	local returnVal = IsDev() and devIds[name] or prodIds[name]
	print(" PlaceId for ".. name .. "  =", returnVal)
	return returnVal
end

return PlaceIds
