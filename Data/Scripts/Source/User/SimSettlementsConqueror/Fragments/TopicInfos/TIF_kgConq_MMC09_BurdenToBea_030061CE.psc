;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC09_BurdenToBea_030061CE Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:burdentobear
SimSettlementsConqueror:Quests:burdentobear kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:burdentobear
;END AUTOCAST
;BEGIN CODE
kmyQuest.SetStage(kmyQuest.iStage_OpheliaFinalConversationFinished)
Game.StopDialogueCamera()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
