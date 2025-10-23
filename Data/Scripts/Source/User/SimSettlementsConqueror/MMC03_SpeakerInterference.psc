Scriptname SimSettlementsConqueror:MMC03_SpeakerInterference extends ObjectReference

Quest Property MMC03 Auto Const Mandatory
Sound Property SpeakerInterference Auto Const Mandatory
Keyword Property WorkshopAlarmKeyword Auto Const Mandatory

int Property iInstanceID Auto Hidden

Event OnLoad()
	RegisterForRemoteEvent(MMC03, "OnStageSet")
EndEvent

Event Quest.OnStageSet(Quest akSender, Int auiStageID, int auiItemID)
	if(auiStageID == 90)
		iInstanceID = SpeakerInterference.Play(Self)
		AddKeyword(WorkshopAlarmKeyword)
	elseif(auiStageID == 100)
		Sound.StopInstance(iInstanceID)
		RemoveKeyword(WorkshopAlarmKeyword)
	endif
EndEvent