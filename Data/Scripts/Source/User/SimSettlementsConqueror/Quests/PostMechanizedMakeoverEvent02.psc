Scriptname SimSettlementsConqueror:Quests:PostMechanizedMakeoverEvent02 extends Quest

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

ReferenceAlias Property WorkshopCenter Auto Const Mandatory
ReferenceAlias Property Ophelia Auto Const Mandatory
ReferenceAlias Property OpheliaCart Auto Const Mandatory
ReferenceAlias Property OpheliaTerminalMarker Auto Const Mandatory
ReferenceAlias Property OpheliaTerminalLookMarker Auto Const Mandatory
ReferenceAlias Property MsNanny Auto Const Mandatory
ReferenceAlias Property MsNannySaw Auto Const Mandatory
ReferenceAlias Property MoveMsNannyTo Auto Const Mandatory
ReferenceAlias Property RedShirt Auto Const Mandatory
ReferenceAlias Property RedShirtMarker Auto Const Mandatory
ReferenceAlias Property BlueShirtMarker Auto Const Mandatory
Scene Property EventScene Auto Const Mandatory
Explosion Property BloodBugExplosion Auto Const Mandatory

int iBootUpAction = 32 Const
int iShutdownAction = 56 Const

Event OnQuestInit()
	Actor kMsNanny = MsNanny.GetActorReference()
	Actor kMsNannySaw = MsNannySaw.GetActorReference()
	kMsNanny.MoveTo(MoveMsNannyTo.GetRef())
	
	; Prior to this point, MsNanny had different attachments, so we need to swap her
	kMsNannySaw.SetUnconscious(true)
	kMsNannySaw.MoveTo(WorkshopCenter.GetRef())
	
	ObjectReference kOpheliaCart = OpheliaCart.GetRef()
	kOpheliaCart.SetScale(0.88)
	ObjectReference kOpheliaTerminalMarker = OpheliaTerminalMarker.GetRef()
	ObjectReference kOpheliaTerminalLookMarker = OpheliaTerminalLookMarker.GetRef()
	ObjectReference kRedShirtMarker = RedShirtMarker.GetRef()
	ObjectReference kBlueShirtMarker = BlueShirtMarker.GetRef()
		
	; Try and find a large area we can work from
	Float[] fNewPosition = kMsNannySaw.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
	if(fNewPosition.Length == 3)
		kMsNannySaw.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
	endif
		
	Float[] fRotationOffset = new Float[3]
	Float[] fOffset = new Float[3]
	
	fOffset[0] = -37.3484
	fOffset[1] = 91.3251
	fRotationOffset[2] = 49.8472
	
	MoveObjectRelativeToObject(kOpheliaCart, kMsNannySaw, fOffset, fRotationOffset)
	kOpheliaCart.Enable(false)
	
	fOffset[0] = -36.7268
	fOffset[1] = 92.0142
	fRotationOffset[2] = 49.8472
	MoveObjectRelativeToObject(kOpheliaTerminalMarker, kMsNannySaw, fOffset, fRotationOffset)
	kOpheliaTerminalMarker.Enable(false)
	
	fOffset[0] = -40.6436
	fOffset[1] = 92.7513
	fRotationOffset[2] = 0.0
	MoveObjectRelativeToObject(kOpheliaTerminalLookMarker, kMsNannySaw, fOffset, fRotationOffset)
	
	
	fOffset[0] = 181.6801
	fOffset[1] = 162.0813
	fRotationOffset[2] = -111.9097
	
	MoveObjectRelativeToObject(kRedShirtMarker, kMsNannySaw, fOffset, fRotationOffset)
	
	fOffset[0] = 113.7440
	fOffset[1] = 219.7437
	fRotationOffset[2] = -147.4330
	
	MoveObjectRelativeToObject(kBlueShirtMarker, kMsNannySaw, fOffset, fRotationOffset)
	
	EventScene.Start()	
	RegisterForRemoteEvent(EventScene, "OnAction")
EndEvent


Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if(akTarget == RedShirt.GetRef())
		; Fallback in case animation event fails
		SetStage(5)
		Utility.Wait(3.0)
		RedShirt.GetActorReference().KillEssential()
	endif
EndEvent

Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(auiActionID == iBootUpAction)
		Actor kMsNannySaw = MsNannySaw.GetActorReference()
		kMsNannySaw.SetUnconscious(false)
		
		Utility.Wait(3.0)
		
		RegisterForHitEvent(RedShirt.GetActorReference(), kMsNannySaw)
		RegisterForAnimationEvent(kMsNannySaw, "HitFrame")
	elseif(auiActionID == iShutdownAction)
		MsNannySaw.GetActorReference().SetUnconscious(true)
	endif	
EndEvent

Event OnAnimationEvent(ObjectReference akSource, string asEventName)
	if(asEventName == "HitFrame")		
		SetStage(5) ; Trigger scream
		RedShirt.GetActorReference().PlaceAtNode("Chest", BloodBugExplosion)
		Utility.Wait(0.01)
		RedShirt.GetActorReference().KillEssential()
		RedShirt.GetActorReference().Dismember("Chest", true, true)
	endif
EndEvent

Event OnQuestShutdown()	
	UnregisterForAllEvents()	
EndEvent