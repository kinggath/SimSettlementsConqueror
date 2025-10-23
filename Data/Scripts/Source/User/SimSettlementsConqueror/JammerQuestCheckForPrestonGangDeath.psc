Scriptname SimSettlementsConqueror:JammerQuestCheckForPrestonGangDeath extends ReferenceAlias

SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory

int iHitsFromPlayer = 0
float fLastHitByPlayer = 0.0

Event OnLoad()
	RegisterForHitEvent(GetActorReference(), Game.GetPlayer())
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if(RaidGangManager.GetStageDone(RaidGangManager.iStage_PlayerHasJammersRequest) && ! RaidGangManager.GetStageDone(RaidGangManager.iStage_PlayerReturnsToJammer))
		Float fCurrentTime = Utility.GetCurrentGameTime()
		if(fLastHitByPlayer < fCurrentTime - 30.0)
			iHitsFromPlayer = 0
		endif
		
		iHitsFromPlayer += 1
		fLastHitByPlayer = fCurrentTime
		
		RegisterForHitEvent(GetActorReference(), Game.GetPlayer())
	endif
EndEvent

Event OnEnterBleedout()
	if(RaidGangManager.GetStageDone(RaidGangManager.iStage_PlayerHasJammersRequest) && ! RaidGangManager.GetStageDone(RaidGangManager.iStage_PlayerReturnsToJammer) && iHitsFromPlayer >= 2)
		GetActorReference().SetNoBleedoutRecovery(true)
		RaidGangManager.SetStage(RaidGangManager.iStage_UnlockExecutioner)
		RaidGangManager.CheckIfPrestonGangIsKilled()
	endif
EndEvent

Event OnDeath(Actor akKiller)
	RaidGangManager.CheckIfPrestonGangIsKilled()
EndEvent