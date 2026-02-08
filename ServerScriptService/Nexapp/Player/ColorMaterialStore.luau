local ColorMaterialStore = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Event = ReplicatedStorage.RemoteEvent.ColorMaterialChangeEvent
local MaterialConverter = require(ReplicatedStorage.Script.MaterialConverter)

local ServerScriptService = game:GetService("ServerScriptService")
local PlayerManager = require(ServerScriptService.Nexapp.Player.PlayerManager)

function ColorMaterialStore.SetColor(player: Player, modelName: string, color: Color3)
	local playerData = PlayerManager.GetPlayerData(player)
	if playerData then
		playerData:SetLastPartColor(modelName, color)
	end
end

function ColorMaterialStore.SetMaterial(player: Player, modelName: string, material: Enum.Material)
	local playerData = PlayerManager.GetPlayerData(player)
	if playerData then
		local matString = MaterialConverter.FromEnumToString(material)
		playerData:SetLastPartMaterial(modelName, matString)
	end
end

function ColorMaterialStore.Start() 
	Event.OnServerEvent:Connect(function(player: Player, modelName: string, value: any)
		if typeof(value) == "Color3" then
			ColorMaterialStore.SetColor(player, modelName, value)
		elseif typeof(value) == "EnumItem" then
			ColorMaterialStore.SetMaterial(player, modelName, value :: Enum.Material)
		end
	end)
end

return ColorMaterialStore
