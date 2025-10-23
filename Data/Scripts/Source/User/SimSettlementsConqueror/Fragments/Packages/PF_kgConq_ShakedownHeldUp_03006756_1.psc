;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Packages:PF_kgConq_ShakedownHeldUp_03006756_1 Extends Package Hidden Const

;BEGIN FRAGMENT Fragment_Begin
Function Fragment_Begin(Actor akActor)
;BEGIN CODE
ObjectReference kFurnitureRef = akActor.PlaceAtMe(HostageFurniture)
if(kFurnitureRef)
akActor.SetLinkedRef(kFurnitureRef, HostageLinkKeyword)
akActor.Activate(kFurnitureRef)
endif
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_End
Function Fragment_End(Actor akActor)
;BEGIN CODE
ObjectReference kFurnitureRef = akActor.GetLinkedRef(HostageLinkKeyword)
if(kFurnitureRef)
kFurnitureRef.Disable(false)
akActor.SetLinkedRef(None, HostageLinkKeyword)
endif
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

Furniture Property HostageFurniture Auto Const Mandatory

Keyword Property HostageLinkKeyword Auto Const Mandatory
