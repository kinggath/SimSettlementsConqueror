;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_Dialogue_Raiders_03012821 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:RecruitableRaidersManager
SimSettlementsConqueror:RecruitableRaidersManager kmyQuest = GetOwningQuest() as SimSettlementsConqueror:RecruitableRaidersManager
;END AUTOCAST
;BEGIN CODE
kmyQuest.MakeRecruitable(akSpeaker)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

Keyword Property RecruitableKeyword Auto Const Mandatory
