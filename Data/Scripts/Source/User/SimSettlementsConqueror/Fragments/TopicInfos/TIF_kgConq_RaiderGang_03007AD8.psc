;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_RaiderGang_03007AD8 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:RaidGangManager
SimSettlementsConqueror:RaidGangManager kmyQuest = GetOwningQuest() as SimSettlementsConqueror:RaidGangManager
;END AUTOCAST
;BEGIN CODE
kmyQuest.StartCollectQuest(WallBusterCollectQuest)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

Quest Property WallBusterCollectQuest Auto Const
