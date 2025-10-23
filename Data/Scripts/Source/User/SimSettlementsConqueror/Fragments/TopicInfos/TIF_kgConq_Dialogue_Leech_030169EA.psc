;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_Dialogue_Leech_030169EA Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:LeechMaster
SimSettlementsConqueror:Quests:LeechMaster kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:LeechMaster
;END AUTOCAST
;BEGIN CODE
kmyQuest.StartRadiant()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
