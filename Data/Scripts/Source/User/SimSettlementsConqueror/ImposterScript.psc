Scriptname SimSettlementsConqueror:ImposterScript extends Actor Const
{ Changes the name of an NPC when it enters combat. }

Faction Property PlayableFaction Auto Const
Faction Property CurrentCompanionFaction Auto Const Mandatory

ReferenceAlias Property ApplyNewNameAlias Auto Const Mandatory
{ Highly recommend using the script WorkshopFramework:Aliases:RemoveOnDeath on the alias so that these NPCs do not end up persisted forever after the name change is applied }

Event OnCombatStateChanged(Actor akTarget, int aeCombatState)
	if( ! IsDead())
		if(IsHostileToActor(Game.GetPlayer()) || akTarget == Game.GetPlayer() as Actor || (PlayableFaction != None && akTarget.IsInFaction(PlayableFaction)) || akTarget.IsInFaction(CurrentCompanionFaction)) ; PlayableFaction = player soldier
			ChangeName()
		endif
	endif
EndEvent


Event OnUnload()
	ApplyNewNameAlias.RemoveFromRef(Self)
EndEvent


Function ChangeName()
	ApplyNewNameAlias.ApplyToRef(Self)
EndFunction