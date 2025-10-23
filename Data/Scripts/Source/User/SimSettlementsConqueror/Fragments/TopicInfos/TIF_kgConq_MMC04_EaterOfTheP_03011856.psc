;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MMC04_EaterOfTheP_03011856 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:EaterOfThePack
SimSettlementsConqueror:Quests:EaterOfThePack kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:EaterOfThePack
;END AUTOCAST
;BEGIN CODE
Game.StartDialogueCameraOrCenterOnTarget(akSpeaker)
kmyQuest.Ophelia.GetRef().MoveTo(kmyQuest.OpheliaMaulSceneMarker_Ophelia.GetRef())
kmyQuest.Maul.GetRef().MoveTo(kmyQuest.OpheliaMaulSceneMarker_Maul.GetRef())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
