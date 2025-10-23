;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_RaiderGang_Jammer__030192F2 Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_02_End
Function Fragment_Phase_02_End()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:RaidGangManager
SimSettlementsConqueror:RaidGangManager kmyQuest = GetOwningQuest() as SimSettlementsConqueror:RaidGangManager
;END AUTOCAST
;BEGIN CODE
if( ! kmyQuest.bRaidingPartyConfigured)
; Fall back, just send a bunch
kmyQuest.SetupRaidingParty(10)
endif
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
