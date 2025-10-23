;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Scenes:SF_kgConq_DialogueEvent_Maul_03006E4F Extends Scene Hidden Const

;BEGIN FRAGMENT Fragment_Phase_16_End
Function Fragment_Phase_16_End()
;BEGIN CODE
MaulAlias.GetActorReference().SetUnconscious(false)
MaulAlias.GetActorReference().ForceRemoveRagdollFromWorld()
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

ReferenceAlias Property MaulAlias Auto Const Mandatory

SPELL Property ForceParalyze Auto Const Mandatory
