;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_Dialogue_Leech_01__0300614D Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_01_Begin
Function Fragment_Phase_01_Begin()
;BEGIN CODE
LeechIntroSceneAlias.ForceRefTo(LeechAlias.GetRef())
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

ReferenceAlias Property LeechAlias Auto Const Mandatory
ReferenceAlias Property LeechIntroSceneAlias Auto Const Mandatory
