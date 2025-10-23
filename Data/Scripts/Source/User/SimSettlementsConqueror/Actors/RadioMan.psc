Scriptname SimSettlementsConqueror:Actors:RadioMan extends Actor Const

Keyword Property EventKeyword_MinutemenReinforcementsFlare Auto Const Mandatory
Faction Property PlayableFaction Auto Const Mandatory
Faction Property CurrentCompanionFaction Auto Const Mandatory
Weapon Property FlareGun Auto Const Mandatory
Ammo Property FlareAmmo Auto Const Mandatory

Event OnCombatStateChanged(Actor akTarget, int aeCombatState)
	if( ! IsDead() && ! IsInInterior() && GetItemCount(FlareAmmo) > 0 && GetItemCount(FlareGun) > 0)
		if(akTarget == Game.GetPlayer() as Actor || (PlayableFaction != None && akTarget.IsInFaction(PlayableFaction)) || akTarget.IsInFaction(CurrentCompanionFaction)) ; PlayableFaction = player soldier
			if(EventKeyword_MinutemenReinforcementsFlare.SendStoryEventAndWait(GetCurrentLocation(), Self))
				;Debug.MessageBox("Triggered flare event")
			else	
				;Debug.MessageBox("Failed to start flare event")
			endif
		endif
	endif
EndEvent