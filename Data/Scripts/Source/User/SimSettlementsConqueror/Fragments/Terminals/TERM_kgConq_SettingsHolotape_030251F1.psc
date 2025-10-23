;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Terminals:TERM_kgConq_SettingsHolotape_030251F1 Extends Terminal Hidden Const

;BEGIN FRAGMENT Fragment_Terminal_02
Function Fragment_Terminal_02(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadUsesAmmo.SetValue(0.0)
SquadManager.PersonalSquadSettingsChanged()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_03
Function Fragment_Terminal_03(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadUsesAmmo.SetValue(1.0)
SquadManager.PersonalSquadSettingsChanged()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_04
Function Fragment_Terminal_04(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadIsMortal.SetValue(0.0)
SquadManager.PersonalSquadSettingsChanged()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_05
Function Fragment_Terminal_05(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_PersonalSquadIsMortal.SetValue(1.0)
SquadManager.PersonalSquadSettingsChanged()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_06
Function Fragment_Terminal_06(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_ShareXPWithPersonalSquad.SetValue(0.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_07
Function Fragment_Terminal_07(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_ShareXPWithPersonalSquad.SetValue(1.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_08
Function Fragment_Terminal_08(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_NotifyWhenActiveSquadMemberKilled.SetValue(0.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_09
Function Fragment_Terminal_09(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_NotifyWhenActiveSquadMemberKilled.SetValue(1.0)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_10
Function Fragment_Terminal_10(ObjectReference akTerminalRef)
;BEGIN CODE
SquadManager.ToggleTracking(2, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_11
Function Fragment_Terminal_11(ObjectReference akTerminalRef)
;BEGIN CODE
SquadManager.ToggleTracking(2, false)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_12
Function Fragment_Terminal_12(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_NonConquerorFollowersAcknowledgeSquadCommands.SetValue(0.0)
SquadManager.UpdateNonConquerorFollowerCommands()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Terminal_13
Function Fragment_Terminal_13(ObjectReference akTerminalRef)
;BEGIN CODE
kgConq_Settings_NonConquerorFollowersAcknowledgeSquadCommands.SetValue(1.0)
SquadManager.UpdateNonConquerorFollowerCommands()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

GlobalVariable Property kgConq_Settings_PersonalSquadUsesAmmo Auto Const Mandatory

GlobalVariable Property kgConq_Settings_PersonalSquadIsMortal Auto Const Mandatory

GlobalVariable Property kgConq_Settings_ShareXPWithPersonalSquad Auto Const Mandatory

GlobalVariable Property kgConq_Settings_NotifyWhenActiveSquadMemberKilled Auto Const Mandatory

GlobalVariable Property kgConq_Settings_TrackKilledActiveSquadMembers Auto Const Mandatory

GlobalVariable Property kgConq_Settings_TrackSquad_0_PersonalGuards Auto Const Mandatory

SimSettlementsConqueror:SquadManager Property SquadManager Auto Const Mandatory

GlobalVariable Property kgConq_Settings_NonConquerorFollowersAcknowledgeSquadCommands Auto Const Mandatory
