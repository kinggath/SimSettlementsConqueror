;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC09_BurdenToBea_030061A0 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
Game.StartDialogueCameraOrCenterOnTarget(akSpeaker)
GetOwningQuest().SetStage(110)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
