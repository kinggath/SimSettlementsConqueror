;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_BlastFromThePast_0300C2C4 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MeetOpheliaQuest
SimSettlementsConqueror:Quests:MeetOpheliaQuest kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MeetOpheliaQuest
;END AUTOCAST
;BEGIN CODE
if( ! kmyQuest.GetStageDone(50))
kmyQuest.SetStage(50)
else
kmyQuest.HandleStageChanges(50, 0)
endif
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
