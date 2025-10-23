;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_MMC03_RaucousRecon_0300D0FC Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_01_Begin
Function Fragment_Phase_01_Begin()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:RaucousReconnoitering
SimSettlementsConqueror:Quests:RaucousReconnoitering kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:RaucousReconnoitering
;END AUTOCAST
;BEGIN CODE
kmyQuest.Aiden.GetActorReference().SnapIntoInteraction(kmyQuest.AidenHostage.GetRef())
kmyQuest.Jammer.GetActorReference().EquipItem(kmyQuest.RaidGangManager.JammersPistol, true)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
