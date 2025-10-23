;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_MeetOphelia_0300BAD9 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MeetOpheliaQuest
SimSettlementsConqueror:Quests:MeetOpheliaQuest kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MeetOpheliaQuest
;END AUTOCAST
;BEGIN CODE
kmyQuest.StartOpheliaIntro()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
