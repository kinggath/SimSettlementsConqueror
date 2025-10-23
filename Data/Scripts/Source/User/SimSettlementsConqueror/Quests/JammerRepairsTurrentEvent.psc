Scriptname SimSettlementsConqueror:Quests:JammerRepairsTurrentEvent extends Quest

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

ReferenceAlias Property Turret Auto Const Mandatory
ReferenceAlias Property JammerMarker Auto Const Mandatory
ReferenceAlias Property OpheliaMarker Auto Const Mandatory
ReferenceAlias Property RedShirtMarker Auto Const Mandatory
ReferenceAlias Property Jammer Auto Const Mandatory
ReferenceAlias[] Property RedShirts Auto Const Mandatory
Keyword Property AO_LinkedRef Auto Const Mandatory
Scene Property TurretScene Auto Const Mandatory
Form Property TurretSmoke Auto Const Mandatory

Int iPrepareTurretFireAction = 41 Const
ObjectReference kTurretSmokeRef

Event OnQuestInit()
	Actor kTurretRef = Turret.GetActorReference()
	ObjectReference kJammerMarker = JammerMarker.GetRef()
	ObjectReference kOpheliaMarker = OpheliaMarker.GetRef()
	ObjectReference kRedShirtMarker = RedShirtMarker.GetRef()
	
	kTurretRef.SetUnconscious(true)
	; Try and find a large area we can work from
	Float[] fNewPosition = kTurretRef.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
	if(fNewPosition.Length == 3)
		kTurretRef.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
	endif
	
	kTurretSmokeRef = kTurretRef.PlaceAtMe(TurretSmoke, abInitiallyDisabled = true)
	kTurretSmokeRef.MoveTo(kTurretRef, 0.0, 0.0, kTurretRef.GetHeight() * 0.75)
	kTurretSmokeRef.Enable()
	
	Float[] fEmptyRotationOffset = new Float[3]
	Float[] fJammerOffset = new Float[3]
	fJammerOffset[0] = 7.8596
	fJammerOffset[1] = -78.8639
	fJammerOffset[2] = 0.0
			
	MoveObjectRelativeToObject(kJammerMarker, kTurretRef, fJammerOffset, fEmptyRotationOffset)
	
	Float[] fOpheliaOffset = new Float[3]
	fOpheliaOffset[0] = 108.4842
	fOpheliaOffset[1] = -38.1342
	fOpheliaOffset[2] = 0.0
	
	MoveObjectRelativeToObject(kOpheliaMarker, kTurretRef, fOpheliaOffset, fEmptyRotationOffset)
		
	Float[] fRedShirtsOffset = new Float[3]
	fRedShirtsOffset[0] = 19.5879
	fRedShirtsOffset[1] = 328.3880
	fRedShirtsOffset[2] = 0.0
	
	MoveObjectRelativeToObject(kRedShirtMarker, kTurretRef, fRedShirtsOffset, fEmptyRotationOffset)
	
	Jammer.GetActorReference().MoveTo(kJammerMarker)
	
	TurretScene.Start()	
	RegisterForRemoteEvent(TurretScene, "OnAction")
EndEvent


Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(auiActionID == iPrepareTurretFireAction)
		Actor kTurretRef = Turret.GetActorReference()
		kTurretRef.SetLinkedRef(RedShirts[0].GetActorReference(), AO_LinkedRef)
		
		int i = 0
		while(i < RedShirts.Length)
			Actor thisActor = RedShirts[i].GetActorReference()
			
			RegisterForHitEvent(thisActor, kTurretRef)

			i += 1
		endWhile
		
		Turret.GetActorReference().SetUnconscious(false)
		Turret.GetActorReference().EvaluatePackage()
		
		kTurretSmokeRef.Disable()
	endif
EndEvent


Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if(akTarget == RedShirts[0].GetRef() || akTarget == RedShirts[1].GetRef() || akTarget == RedShirts[2].GetRef())
		(akTarget as Actor).KillEssential()
		
		int i = 0
		bool bLivingFound = false
		while(i < RedShirts.Length && ! bLivingFound)
			Actor thisActor = RedShirts[i].GetActorReference()
			if( ! thisActor.IsDead() && thisActor != akTarget)
				bLivingFound = true
				Turret.GetRef().SetLinkedRef(thisActor, AO_LinkedRef)
				Turret.GetActorReference().EvaluatePackage()
			endif
			
			i += 1
		endWhile
		
		if( ! bLivingFound)
			; All dead
			Turret.GetRef().SetLinkedRef(None, AO_LinkedRef)
		endif
	endif
EndEvent


Event OnQuestShutdown()	
	kTurretSmokeRef.Delete()
	kTurretSmokeRef = None
	UnregisterForAllEvents()
EndEvent