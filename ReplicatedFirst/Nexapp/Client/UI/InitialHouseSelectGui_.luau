--!strict

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseGui_ = require(ReplicatedFirst.Nexsys.Client.BaseGui_)
local Types = require(ReplicatedFirst.Nexapp.Common.Types)
local PlayerData = require(ReplicatedFirst.Nexapp.Common.System.PlayerData)
local SystemDataModule_ = require(ReplicatedFirst.Nexsys.Client.SystemDataModule_)
local ProgressFlagData = require(ReplicatedFirst.Nexapp.Data.ProgressFlagData)
local LogModule = require(ReplicatedFirst.Nexsys.Common.LogModule)

local selectEvent = ReplicatedStorage:WaitForChild("RemoteEvent"):WaitForChild("HousePlaceFromSampleEvent")

--- @class ShopGui_ : BaseGui_
local InitialHouseSelectGui_ = {}
InitialHouseSelectGui_.__index = InitialHouseSelectGui_
setmetatable(InitialHouseSelectGui_, BaseGui_)
InitialHouseSelectGui_.instance = nil

local hasSelected = false
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- GetInstance
--- @return ShopGui_
function InitialHouseSelectGui_.GetInstance()
	return InitialHouseSelectGui_.instance
end

--========================
-- private method
--========================

local function OnSelected(self, name: string)
	if name and name ~= "" then
		selectEvent:FireServer(name)
	end
	hasSelected = true
	
	local logParam = name
	if logParam == "" then
		logParam = "Self"
	end
	LogModule:LogCustomEventWithParams("InitialHouseSelect", logParam)
	self:Hide()	
end

local function Init(self, gui : ScreenGui)
	self:WaitForLoaded(gui)
	self:WaitForSaveDataLoaded()
	self:SetZoomShowHide(true)
	self:SetFlyInShowHide(false)
	self:SetUpdate(true)
		
	self:SetupButtonByName("BlueButton", function()
		OnSelected(self, "Blue")
	end)
	self:SetupButtonByName("RedButton", function()
		OnSelected(self, "Red")
	end)
	self:SetupButtonByName("PinkButton", function()
		OnSelected(self, "Pink")
	end)
	self:SetupButtonByName("SelfButton", function()
		OnSelected(self, "")
	end)
end

--========================
-- public method
--========================

function InitialHouseSelectGui_:OnShow()
end

function InitialHouseSelectGui_.new(...)
	local self = setmetatable(BaseGui_.new(...), InitialHouseSelectGui_)
	Init(self, ...)
	InitialHouseSelectGui_.instance = self
	return self
end

function InitialHouseSelectGui_:onUpdate(dt: number)
	local isFirstTalkEnd = PlayerData:IsProgressFlag(ProgressFlagData.Flag_FirstTalkEnd) 
	local isFirstBuildEnd = PlayerData:IsProgressFlag(ProgressFlagData.Flag_FirstBuildComplete)
	local shouldShow = isFirstTalkEnd and not isFirstBuildEnd and not hasSelected
	self:SetEnabled(shouldShow)
end


return InitialHouseSelectGui_
