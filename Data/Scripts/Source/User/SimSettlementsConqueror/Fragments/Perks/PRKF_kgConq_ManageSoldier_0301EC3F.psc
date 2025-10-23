;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Perks:PRKF_kgConq_ManageSoldier_0301EC3F Extends Perk Hidden Const

;BEGIN FRAGMENT Fragment_Entry_00
Function Fragment_Entry_00(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.ShowSoldierMenu(akTargetRef as Actor, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_01
Function Fragment_Entry_01(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.ShowSoldierMenu(akTargetRef as Actor, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_02
Function Fragment_Entry_02(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.ShowSoldierMenu(akTargetRef as Actor, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_03
Function Fragment_Entry_03(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.ShowSoldierMenu(akTargetRef as Actor, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_04
Function Fragment_Entry_04(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.ShowSoldierMenu(akTargetRef as Actor, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_05
Function Fragment_Entry_05(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.ShowSoldierMenu(akTargetRef as Actor, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_06
Function Fragment_Entry_06(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SoldierManager.AssignPrisonerToSettlement(akTargetRef as Actor)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_07
Function Fragment_Entry_07(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
if((akTargetRef as Actor).IsInFaction(HasBeenCompanionFaction))
SoldierManager.TriggerMoveMenu(akTargetRef as Actor)
else
SoldierManager.TriggerMoveMenu(akTargetRef as Actor, abAllowOutposts = false)
endif
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory

Faction Property HasBeenCompanionFaction Auto Const Mandatory
