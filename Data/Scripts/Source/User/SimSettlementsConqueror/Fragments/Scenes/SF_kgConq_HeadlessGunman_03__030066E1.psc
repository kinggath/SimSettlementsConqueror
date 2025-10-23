;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_HeadlessGunman_03__030066E1 Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_01_Begin
Function Fragment_Phase_01_Begin()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:HeadlessGunman
SimSettlementsConqueror:Quests:HeadlessGunman kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:HeadlessGunman
;END AUTOCAST
;BEGIN CODE
kmyQuest.CheckForMaterials()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Phase_08_Begin
Function Fragment_Phase_08_Begin()
;BEGIN CODE
Game.StopDialogueCamera()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
