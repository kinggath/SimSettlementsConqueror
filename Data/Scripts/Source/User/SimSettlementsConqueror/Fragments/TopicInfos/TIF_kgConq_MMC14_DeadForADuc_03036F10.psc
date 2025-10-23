;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC14_DeadForADuc_03036F10 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MMC14_DeadForADucat
SimSettlementsConqueror:Quests:MMC14_DeadForADucat kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MMC14_DeadForADucat
;END AUTOCAST
;BEGIN CODE
Game.StartDialogueCameraOrCenterOnTarget(kmyQuest.TerminalAlias.GetRef())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
