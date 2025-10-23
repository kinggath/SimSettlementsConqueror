;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_RaiderGang_03006E6C Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:RaidGangManager
SimSettlementsConqueror:RaidGangManager kmyQuest = GetOwningQuest() as SimSettlementsConqueror:RaidGangManager
;END AUTOCAST
;BEGIN CODE
kmyQuest.bRequestedEnslavement = false
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
