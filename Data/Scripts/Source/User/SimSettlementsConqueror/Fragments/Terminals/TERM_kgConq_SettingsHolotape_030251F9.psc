;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Terminals:TERM_kgConq_SettingsHolotape_030251F9 Extends Terminal Hidden Const

;BEGIN FRAGMENT Fragment_Terminal_01
Function Fragment_Terminal_01(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PreventHostileTakeover.SetValueInt(1)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_02
Function Fragment_Terminal_02(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PreventHostileTakeover.SetValueInt(0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_03
Function Fragment_Terminal_03(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PreventAttacksOnOutposts.SetValueInt(0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_04
Function Fragment_Terminal_04(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PreventAttacksOnOutposts.SetValueInt(1)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_05
Function Fragment_Terminal_05(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PreventAttacksOnVassals.SetValueInt(0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_06
Function Fragment_Terminal_06(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PreventAttacksOnVassals.SetValueInt(1)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

GlobalVariable Property kgConq_Settings_PreventHostileTakeover Auto Const Mandatory

GlobalVariable Property kgConq_Settings_PreventAttacksOnOutposts Auto Const Mandatory

GlobalVariable Property kgConq_Settings_PreventAttacksOnVassals Auto Const Mandatory
