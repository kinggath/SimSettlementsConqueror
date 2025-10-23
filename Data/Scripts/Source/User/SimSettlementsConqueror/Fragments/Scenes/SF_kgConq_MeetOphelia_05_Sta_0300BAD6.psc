;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_MeetOphelia_05_Sta_0300BAD6 Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_01_Begin
Function Fragment_Phase_01_Begin()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MeetOpheliaQuest
SimSettlementsConqueror:Quests:MeetOpheliaQuest kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MeetOpheliaQuest
;END AUTOCAST
;BEGIN CODE
kmyQuest.Jammer.GetRef().MoveTo(kmyQuest.JammerIntroSceneStandAt.GetRef())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
