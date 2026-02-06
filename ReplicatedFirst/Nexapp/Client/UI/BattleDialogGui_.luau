--!strict

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseGui_ = require(ReplicatedFirst.Nexsys.Client.BaseGui_)
local Types = require(ReplicatedFirst.Nexapp.Common.Types)
local PlayerData = require(ReplicatedFirst.Nexapp.Common.System.PlayerData)
local SystemDataModule_ = require(ReplicatedFirst.Nexsys.Client.SystemDataModule_)
local PlaceIds = require(ReplicatedStorage.Script.PlaceIds)
local TeleportPlaceFunction = ReplicatedStorage.RemoteEvent.TeleportPlaceFunction :: RemoteFunction

--- @class ShopGui_ : BaseGui_
local BattleDialogGui_ = {}
BattleDialogGui_.__index = BattleDialogGui_
setmetatable(BattleDialogGui_, BaseGui_)
BattleDialogGui_.instance = nil

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- GetInstance
--- @return ShopGui_
function BattleDialogGui_.GetInstance()
	return BattleDialogGui_.instance
end

--========================
-- private method
--========================

local function Init(self, gui : ScreenGui)
	self:WaitForLoaded(gui)
	self:WaitForSaveDataLoaded()
	self:SetZoomShowHide(true)
	self:SetFlyInShowHide(false)
	
	self.LoadingText = self:FindDescendant("LoadingTextLabel") :: TextLabel
	self.playButton = self:FindDescendant("PlayButton") :: TextButton
	
	self:SetupButtonByName("PlayButton", function()
		print("selected")
		local success = TeleportPlaceFunction:InvokeServer(PlaceIds.PlaceName.MagicBattle)
		if success then
			self.LoadingText.Visible = true
			self.playButton.Visible = false

			local originalText = self.LoadingText.Text
			local dotCount = 0

			task.spawn(function()
				while self.LoadingText.Visible do
					dotCount = dotCount + 1
					if dotCount >= 5 then
						dotCount = 0
					end
					self.LoadingText.Text = originalText .. string.rep(".", dotCount)
					task.wait(1)
				end
				self.LoadingText.Text = originalText
			end)
		end
	end)
	--[[
	self:SetupButtonByName("ImageButton", function()
		print("selected")
	end)
	]]
	
end

--========================
-- public method
--========================

function BattleDialogGui_:OnShow()
	self.LoadingText.Visible = false
	self.playButton.Visible = true
end

function BattleDialogGui_.new(...)
	local self = setmetatable(BaseGui_.new(...), BattleDialogGui_)
	Init(self, ...)
	BattleDialogGui_.instance = self
	return self
end


return BattleDialogGui_
