;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_MMC15_BottleneckBl_0300BC63 Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_04_End
Function Fragment_Phase_04_End()
;BEGIN AUTOCAST TYPE SimSettlementsConqueror:QUESTS:MMC15_BottleneckBlues
SimSettlementsConqueror:QUESTS:MMC15_BottleneckBlues kmyQuest = GetOwningQuest() as SimSettlementsConqueror:QUESTS:MMC15_BottleneckBlues
;END AUTOCAST
;BEGIN CODE
kmyQuest.SetStage(5)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
