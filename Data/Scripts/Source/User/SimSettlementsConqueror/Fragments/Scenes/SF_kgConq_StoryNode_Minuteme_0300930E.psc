;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_StoryNode_Minuteme_0300930E Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_02_Begin
Function Fragment_Phase_02_Begin()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare
SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare kmyQuest = GetOwningQuest() as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare
;END AUTOCAST
;BEGIN CODE
kmyQuest.Shooter.GetActorReference().StopCombat()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
