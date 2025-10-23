;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Terminals:TERM_kgConq_SettingsHolotape_030251FA Extends Terminal Hidden Const

;BEGIN FRAGMENT Fragment_Terminal_01
Function Fragment_Terminal_01(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsAmmo.SetValue(0.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_02
Function Fragment_Terminal_02(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsAmmo.SetValue(1.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_03
Function Fragment_Terminal_03(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsCaps.SetValue(0.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_05
Function Fragment_Terminal_05(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsChems.SetValue(0.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_06
Function Fragment_Terminal_06(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsChems.SetValue(1.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_07
Function Fragment_Terminal_07(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsGrenades.SetValue(0.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_08
Function Fragment_Terminal_08(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadAutoLootsGrenades.SetValue(1.0)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

GlobalVariable Property kgConq_Settings_PersonalSquadAutoLootsAmmo Auto Const Mandatory

GlobalVariable Property kgConq_Settings_PersonalSquadAutoLootsCaps Auto Const Mandatory

GlobalVariable Property kgConq_Settings_PersonalSquadAutoLootsChems Auto Const Mandatory

GlobalVariable Property kgConq_Settings_PersonalSquadAutoLootsGrenades Auto Const Mandatory
