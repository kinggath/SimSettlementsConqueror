;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_RaiderGang_Ophelia_0300A64E Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_02_Begin
Function Fragment_Phase_02_Begin()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:RaidGangManager
SimSettlementsConqueror:RaidGangManager kmyQuest = GetOwningQuest() as SimSettlementsConqueror:RaidGangManager
;END AUTOCAST
;BEGIN CODE
Actor kJammer = kmyQuest.JammerAlias.GetActorReference()
Actor kOphelia = kmyQuest.OpheliaAlias.GetActorReference()

kJammer.SetLookAt(kOphelia)
kOphelia.SetLookAt(kJammer)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Phase_08_End
Function Fragment_Phase_08_End()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:RaidGangManager
SimSettlementsConqueror:RaidGangManager kmyQuest = GetOwningQuest() as SimSettlementsConqueror:RaidGangManager
;END AUTOCAST
;BEGIN CODE
kmyQuest.JammerAlias.GetActorReference().ClearLookAt()
kmyQuest.OpheliaAlias.GetActorReference().ClearLookAt()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
