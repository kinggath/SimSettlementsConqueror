;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:TopicInfos:TIF_kgConq_DialogueEvent_Jam_03017287 Extends TopicInfo Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(ObjectReference akSpeakerRef)
Actor akSpeaker = akSpeakerRef as Actor
;BEGIN CODE
akSpeaker.RemoveItem(PipeGun, -1)
BlueshirtAlias.GetRef().RemoveItem(PipeGun, -1, akSpeaker)
akSpeaker.EquipItem(PipeGun)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

Weapon Property PipeGun Auto Const
ReferenceAlias Property BlueshirtAlias Auto Const
