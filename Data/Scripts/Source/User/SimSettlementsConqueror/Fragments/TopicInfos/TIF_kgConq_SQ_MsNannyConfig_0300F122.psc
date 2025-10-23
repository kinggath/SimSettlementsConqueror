;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_SQ_MsNannyConfig_0300F122 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MsNannyRecruitment
SimSettlementsConqueror:Quests:MsNannyRecruitment kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MsNannyRecruitment
;END AUTOCAST
;BEGIN CODE
kmyQuest.SetStage(15)
kmyQuest.MsNanny.GetActorReference().SetUnconscious(true)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
