;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_DialogueEvent_Mau_03006E69 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
akSpeaker.SetUnconscious(true)
akSpeaker.ForceAddRagdollToWorld()
MsNannyAlias.GetRef().PushActorAway(akSpeaker, 1.0)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

ReferenceAlias Property MsNannyAlias Auto Const Mandatory

SPELL Property ForceParalyze Auto Const Mandatory
