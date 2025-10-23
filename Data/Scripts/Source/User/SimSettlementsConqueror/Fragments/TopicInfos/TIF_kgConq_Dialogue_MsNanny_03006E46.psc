;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_Dialogue_MsNanny_03006E46 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MsNannyDialogue
SimSettlementsConqueror:Quests:MsNannyDialogue kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MsNannyDialogue
;END AUTOCAST
;BEGIN CODE
kmyQuest.StartMedical(akSpeaker, 0)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
