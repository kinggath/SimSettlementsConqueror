;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_RaiderGang_03006774 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
BetterLivingWithCooking.SetStage(30)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment
Quest Property BetterLivingWithCooking Auto Const Mandatory