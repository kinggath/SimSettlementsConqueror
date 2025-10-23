Scriptname SimSettlementsConqueror:Packages:KillLinkedTarget extends Package

Bool Property bExplodeHead = true Auto Const
Keyword Property LinkKeyword Auto Const
Float Property fForceKillTimer = 0.0 Auto Const

Actor kTarget

Event OnStart(Actor akActor)
	kTarget = akActor.GetLinkedRef(LinkKeyword) as Actor
	if(kTarget)
		RegisterForHitEvent(kTarget, akActor)	
		
		if(fForceKillTimer > 0)
			StartTimer(fForceKillTimer)
		endif
	endif
EndEvent

Event OnTimer(Int aiTimerID)
	HandleKill()
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if(kTarget)
		HandleKill()
	endif
EndEvent 


Function HandleKill()
	kTarget.SetProtected(false)
		
	if(bExplodeHead)
		kTarget.Dismember("Head1", true, true)
	endif
	
	kTarget.KillEssential()
	
	if(bExplodeHead)
		kTarget.Dismember("Head1", true, true)
		kTarget.Dismember("Head2", true, true)
		kTarget.Dismember("Brain", true, true)
	endif
EndFunction
