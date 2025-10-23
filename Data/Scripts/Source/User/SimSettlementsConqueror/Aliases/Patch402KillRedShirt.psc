Scriptname SimSettlementsConqueror:Aliases:Patch402KillRedShirt extends Package

ReferenceAlias Property RedShirtAlias Auto Const Mandatory
Quest Property Patch402KillRedShirtQuest Auto Const Mandatory

Event OnStart(Actor akActor)
	RegisterForHitEvent(RedShirtAlias, akActor)	
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	Actor thisActor = RedShirtAlias.GetActorReference()
	
	thisActor.SetProtected(false)
	thisActor.Dismember("Head1", true, true)
	thisActor.KillEssential() ; We have them flagged as essential so they aren't killed during an attack before this finishes
	thisActor.Dismember("Head1", true, true)
	thisActor.Dismember("Head2", true, true)
	thisActor.Dismember("Brain", true, true)
EndEvent 
