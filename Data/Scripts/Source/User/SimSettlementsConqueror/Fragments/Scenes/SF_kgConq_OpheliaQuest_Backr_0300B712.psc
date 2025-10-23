;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_OpheliaQuest_Backr_0300B712 Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_05_Begin
Function Fragment_Phase_05_Begin()
;BEGIN CODE
Debug.MessageBox("reached phase 5")
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Phase_06_Begin
Function Fragment_Phase_06_Begin()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:BackroadButchery
SimSettlementsConqueror:Quests:BackroadButchery kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:BackroadButchery
;END AUTOCAST
;BEGIN CODE
Debug.MessageBox("Restoring camera to point at Ophelia")
Game.StartDialogueCameraOrCenterOnTarget(kmyQuest.Ophelia.GetRef())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
