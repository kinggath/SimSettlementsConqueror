Scriptname SimSettlementsConqueror:Quests:PostMechanizedMakeoverEvent01 extends Quest

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

ReferenceAlias Property WorkshopCenter Auto Const Mandatory
ReferenceAlias Property Ophelia Auto Const Mandatory
ReferenceAlias Property OpheliaClipboardMarker Auto Const Mandatory
ReferenceAlias Property MsNanny Auto Const Mandatory
ReferenceAlias Property MsNannyUpgrade Auto Const Mandatory
ReferenceAlias Property RedShirt Auto Const Mandatory
ReferenceAlias Property RedShirtMarker Auto Const Mandatory
ReferenceAlias Property BlueShirtMarker Auto Const Mandatory
ReferenceAlias Property OpheliaLowMarker Auto Const Mandatory
ReferenceAlias Property MoveMsNannyTo Auto Const Mandatory
Scene Property EventScene Auto Const Mandatory
ReferenceAlias Property OpheliaMidMarker Auto Const Mandatory
SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory

int iBootUpAction = 32 Const
int iShutdownAction = 31 Const
int iAction_OpheliaSwitch01 = 52 Const
int iAction_OpheliaSwitch02 = 53 Const
int iAction_OpheliaSwitch03 = 54 Const

Event OnQuestInit()
	RegisterForRemoteEvent(Ophelia.GetActorReference(), "OnGetUp")
	RegisterForRemoteEvent(Ophelia.GetActorReference(), "OnSit")
	
	Actor kMsNannySwap = MsNanny.GetActorReference()
	Actor kMsNanny = MsNannyUpgrade.GetActorReference()
	
	; Prior to this point, MsNanny had different attachments, so we need to swap her
	kMsNanny.SetUnconscious(true)
	kMsNanny.MoveTo(WorkshopCenter.GetRef())
	kMsNanny.SetUnconscious(true) ; Make sure she is still unconscious
	kMsNannySwap.MoveTo(MoveMsNannyTo.GetRef()) ; Normally we'd just disable her, but we have her attached to an enable parent with some other items we don't want to also disable right now at Evans Way Culd De Sac
	OutpostManager.RemoveActorFromOutpost(kMsNannySwap)
	
	ObjectReference kOpheliaClipboardMarker = OpheliaClipboardMarker.GetRef()
	ObjectReference kOpheliaMidMarker = OpheliaMidMarker.GetRef()
	ObjectReference kOpheliaLowMarker = OpheliaLowMarker.GetRef()
	ObjectReference kRedShirtMarker = RedShirtMarker.GetRef()
	ObjectReference kBlueShirtMarker = BlueShirtMarker.GetRef()
		
	; Try and find a large area we can work from
	Float[] fNewPosition = kMsNanny.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
	if(fNewPosition.Length == 3)
		kMsNanny.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
	endif
		
	Float[] fRotationOffset = new Float[3]
	Float[] fOffset = new Float[3]
	
	fOffset[0] = -74.7561
	fOffset[1] = 9.6723
	fRotationOffset[2] = 104.8513
	
	; Stack these two to make it less likely Ophelia spins around
	MoveObjectRelativeToObject(kOpheliaClipboardMarker, kMsNanny, fOffset, fRotationOffset)
	MoveObjectRelativeToObject(kOpheliaMidMarker, kMsNanny, fOffset, fRotationOffset)
	
	fOffset[0] = -82.7489
	fOffset[1] = 8.2678
	fRotationOffset[2] = 104.8513
	
	MoveObjectRelativeToObject(kOpheliaLowMarker, kMsNanny, fOffset, fRotationOffset)
	
	fOffset[0] = 105.8969
	fOffset[1] = -40.2408
	fRotationOffset[2] = -68.3647
	
	MoveObjectRelativeToObject(kRedShirtMarker, kMsNanny, fOffset, fRotationOffset)
	
	fOffset[0] = 53.6136
	fOffset[1] = -106.9461
	fRotationOffset[2] = -38.5709
	
	MoveObjectRelativeToObject(kBlueShirtMarker, kMsNanny, fOffset, fRotationOffset)
	
	EventScene.Start()	
	RegisterForRemoteEvent(EventScene, "OnAction")
	RegisterForHitEvent(kMsNanny, RedShirt.GetActorReference())
EndEvent


Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if(akTarget == RedShirt.GetRef())
		(akTarget as Actor).KillEssential()
	endif
EndEvent


Bool bIsUsingScrewdriver = false
Event Actor.OnSit(Actor akSender, ObjectReference akFurniture)
	if(akFurniture == OpheliaLowMarker.GetRef() || akFurniture == OpheliaMidMarker.GetRef())
		bIsUsingScrewdriver = true
	endif
EndEvent

Event Actor.OnGetUp(Actor akSender, ObjectReference akFurniture)
	if(akFurniture == OpheliaLowMarker.GetRef() || akFurniture == OpheliaMidMarker.GetRef())
		bIsUsingScrewdriver = false
	endif
EndEvent

Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(auiActionID == iBootUpAction)
		MsNannyUpgrade.GetActorReference().SetUnconscious(false)
	elseif(auiActionID == iShutdownAction)
		MsNannyUpgrade.GetActorReference().SetUnconscious(true)
	endif	
	
	if(auiActionID == iBootUpAction) 
		if(bIsUsingScrewdriver) ; Stand up
			OpheliaLowMarker.GetRef().Activate(Ophelia.GetActorReference())
		endif
	elseif(auiActionID == iAction_OpheliaSwitch01 || auiActionID == iAction_OpheliaSwitch02 || auiActionID == iAction_OpheliaSwitch03)
		if(bIsUsingScrewdriver) ; Stand up
			OpheliaMidMarker.GetRef().Activate(Ophelia.GetActorReference())
		endif
	endif
EndEvent


Event OnQuestShutdown()	
	UnregisterForAllEvents()
EndEvent