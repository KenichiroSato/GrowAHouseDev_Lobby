--!strict

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local BaseGui_ = require(ReplicatedFirst.Nexsys.Client.BaseGui_)
local Types = require(ReplicatedFirst.Nexapp.Common.Types)
local PlayerData = require(ReplicatedFirst.Nexapp.Common.System.PlayerData)
local SystemDataModule_ = require(ReplicatedFirst.Nexsys.Client.SystemDataModule_)
local BattleDialogGui_ = require(ReplicatedFirst.Nexapp.Client.UI.BattleDialogGui_)
local ProgressFlagData = require(ReplicatedFirst.Nexapp.Data.ProgressFlagData)

--- @class ShopGui_ : BaseGui_
local BattleIconGui_ = {}
BattleIconGui_.__index = BattleIconGui_
setmetatable(BattleIconGui_, BaseGui_)
BattleIconGui_.instance = nil

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- GetInstance
--- @return ShopGui_
function BattleIconGui_.GetInstance()
	return BattleIconGui_.instance
end

--========================
-- private method
--========================

local function Init(self, gui : ScreenGui)
	self:WaitForLoaded(gui)
	self:WaitForSaveDataLoaded()
	SystemDataModule_.WaitUntilLoadingScreenEnded()
	self:SetUpdate(true)

	self:SetupButtonByName("ImageButton", function()
		print("selected")
		BattleDialogGui_.GetInstance():Show()
	end)
	
end

--========================
-- public method
--========================

function BattleIconGui_.new(...)
	local self = setmetatable(BaseGui_.new(...), BattleIconGui_)
	Init(self, ...)
	BattleIconGui_.instance = self
	return self
end

function BattleIconGui_:onUpdate(dt: number)
	local shouldShow = PlayerData:IsProgressFlag(ProgressFlagData.Flag_FirstItemPlaceComplete)
	self:SetEnabled(shouldShow)
end

return BattleIconGui_
