;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Quests:QF_kgConq_FinalAttack_03008935 Extends Quest Hidden Const

;BEGIN FRAGMENT Fragment_Stage_0000_Item_00
Function Fragment_Stage_0000_Item_00()
;BEGIN CODE
SetObjectiveDisplayed(10, true, true)

Utility.wait(3.0)
Debug.MessageBox("You win! Just kidding testers. The final battle will be in the next build - save here and I'll tell you how to trigger the fight for the next test.")
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
