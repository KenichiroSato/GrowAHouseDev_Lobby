-- !strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ServerScriptService = game:GetService("ServerScriptService")
local TeleportFunction = ReplicatedStorage.RemoteEvent.TeleportFunction :: RemoteFunction
local TeleportPlaceFunction = ReplicatedStorage.RemoteEvent.TeleportPlaceFunction :: RemoteFunction
local TeleportService = game:GetService("TeleportService")
local PlaceIds = require(ReplicatedStorage.Script.PlaceIds)
local LogModule = require(ReplicatedFirst.Nexsys.Common.LogModule)
local LogDefine = require(ServerScriptService.Nexapp.System.LogDefine)

local PlayerTeleporter = {}

local function TeleportToShop(player, shopName: string): boolean
	local positionName = shopName .. "ShopSpawnPosition"
	local position = workspace:FindFirstChild(positionName, true) :: BasePart?
	local character = player.Character
	if not character or not position then
		return false
	end

	character:PivotTo(position.CFrame)
	return true
end

local function TeleportToOtherPlace(player, placeName: string): boolean
	local placeId = PlaceIds.GetPlaceIdFor(placeName)
	if placeId then
		TeleportService:TeleportAsync(placeId, {player})
		LogModule:LogOnboardingFunnelStepEvent(player, LogDefine.OnboardingFunnel.FirstMagicBattle)
		return true
	else
		return false
	end
end

function PlayerTeleporter.Start()
	TeleportFunction.OnServerInvoke = TeleportToShop
	TeleportPlaceFunction.OnServerInvoke = TeleportToOtherPlace
end

return PlayerTeleporter
