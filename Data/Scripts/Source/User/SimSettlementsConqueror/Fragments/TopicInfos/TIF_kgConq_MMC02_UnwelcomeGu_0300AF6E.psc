;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC02_UnwelcomeGu_0300AF6E Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:UnwelcomeGuests
SimSettlementsConqueror:Quests:UnwelcomeGuests kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:UnwelcomeGuests
;END AUTOCAST
;BEGIN CODE
kmyQuest.SetStage(20)
Game.StartDialogueCameraOrCenterOnTarget(akSpeaker)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
