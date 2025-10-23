;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC03_RaucousReco_0300C919 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
GetOwningQuest().SetStage(60)
Game.StartDialogueCameraOrCenterOnTarget(akSpeaker)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
