Scriptname SimSettlementsConqueror:Packages:KillRedShirt extends Package

ReferenceAlias Property RedShirtAlias Auto Const Mandatory
Bool Property bExplodeHead = true Auto Const

Event OnStart(Actor akActor)
	RegisterForHitEvent(RedShirtAlias, akActor)	
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	Actor thisActor = RedShirtAlias.GetActorReference()
	
	thisActor.SetProtected(false)
	
	if(bExplodeHead)
		thisActor.Dismember("Head1", true, true)
	endif
	
	thisActor.KillEssential() ; We have them flagged as essential so they aren't killed during an attack before this finishes
	
	if(bExplodeHead)
		thisActor.Dismember("Head1", true, true)
		thisActor.Dismember("Head2", true, true)
		thisActor.Dismember("Brain", true, true)
	endif
EndEvent 
