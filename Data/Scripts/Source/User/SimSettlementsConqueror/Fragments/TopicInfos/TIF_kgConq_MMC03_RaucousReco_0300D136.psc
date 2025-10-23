;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC03_RaucousReco_0300D136 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:RaucousReconnoitering
SimSettlementsConqueror:Quests:RaucousReconnoitering kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:RaucousReconnoitering
;END AUTOCAST
;BEGIN CODE
Game.StartDialogueCameraOrCenterOnTarget(kmyQuest.Jammer.GetActorReference())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
