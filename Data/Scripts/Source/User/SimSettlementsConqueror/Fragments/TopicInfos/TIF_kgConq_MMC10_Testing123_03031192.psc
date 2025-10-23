;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC10_Testing123_03031192 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MMC10_Testing123
SimSettlementsConqueror:Quests:MMC10_Testing123 kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MMC10_Testing123
;END AUTOCAST
;BEGIN CODE
if( ! kmyQuest.Ophelia.GetRef().Is3dLoaded() && Game.GetPlayerRadioFrequency() == 109.6 && Game.IsPlayerRadioOn())
kmyQuest.SetStage(30)
endif
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
