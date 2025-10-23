;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_OpheliaQuest_Back_0300B714 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:BackroadButchery
SimSettlementsConqueror:Quests:BackroadButchery kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:BackroadButchery
;END AUTOCAST
;BEGIN CODE
Game.StartDialogueCameraOrCenterOnTarget(kmyQuest.Ophelia.GetRef())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
