local ReplicatedFirst = game:GetService("ReplicatedFirst")
local EventInstType = require(ReplicatedFirst.Nexsys.Common.Data.EventInstType)
local TalkData = require(ReplicatedFirst.Exdata.TalkData)

local CAMERA1_DURATION = 8.0
local CAMERA2_DURATION = 7.0
local CAMERA_FADE_DURATION = 0.5

return {
	Event_FirstPetTalk = {
		-- { EventInstType.PlaySEByName, "WorkerGreeting" },
		{ EventInstType.TalkSequence, "FirstPetTalk" },
		{ EventInstType.SendSignal, "OnFirstPetTalkEnd" },
	},
	Event_FirstTalk = {
		{ EventInstType.DisableProximityPrompt },
		{ EventInstType.HideScreenGUI},
		{ EventInstType.TalkSequence, "FirstTalkWelcome" },
		--[[
		{ EventInstType.RequestStreamAround, Vector3.new(40,0,156)},
		{ EventInstType.FadeOut, CAMERA_FADE_DURATION},
		{ EventInstType.LockPlayer },
		{ EventInstType.CameraMoveTo, "TalkStartCameraPos", 0 },
		{ EventInstType.Wait, CAMERA_FADE_DURATION },
		{ EventInstType.FadeIn, CAMERA_FADE_DURATION},
		{ EventInstType.CameraMoveTo, "TalkEndCameraPos", CAMERA1_DURATION },
		{ EventInstType.TalkSequence, "FirstTalkYouCanBuild" },
		{ EventInstType.RequestStreamAround, Vector3.new(-161.513, 16.26, -158.194)},
		{ EventInstType.Wait, 1 },
		{ EventInstType.FadeOut, CAMERA_FADE_DURATION},
		{ EventInstType.CameraMoveTo, "TalkStartCameraPos2", 0 },
		{ EventInstType.Wait, CAMERA_FADE_DURATION },
		{ EventInstType.FadeIn, CAMERA_FADE_DURATION},
		{ EventInstType.CameraMoveTo, "TalkEndCameraPos2", CAMERA2_DURATION },
		{ EventInstType.TalkSequence, "FirstTalkDecolateHome" },
		{ EventInstType.Wait, 1 },
		{ EventInstType.FadeOut, CAMERA_FADE_DURATION},
		{ EventInstType.ResetCamera },
		{ EventInstType.Wait, CAMERA_FADE_DURATION },
		{ EventInstType.FadeIn, CAMERA_FADE_DURATION},
		{ EventInstType.UnlockPlayer },
		{ EventInstType.TalkSequence, "FirstBuild" },
		]]
		{ EventInstType.ShowScreenGUI},
		{ EventInstType.EnableProximityPrompt },
		{ EventInstType.SendCSRemoteEvent, "OnFirstTalkEnd" },
	},
	
	Event_FirstPurchase = {
		{ EventInstType.HideScreenGUI},
		{ EventInstType.TalkSequence, "FirstPurchese" },
		{ EventInstType.ShowScreenGUI},
	},
	
	Event_LetsGoHome = {
		{ EventInstType.HideScreenGUI},
		{ EventInstType.TalkSequence, "LetsGoHome" },
		{ EventInstType.ShowScreenGUI},
	}

}