Scriptname SimSettlementsConqueror:Aliases:WillieKillBoss extends ReferenceAlias

Faction Property RaiderFaction Auto Const
Quest Property WillieIntroQuest Auto Const

Event OnLoad()
	RegisterForDistanceLessThanEvent(GetRef(), Game.GetPlayer(), 2000.0)
EndEvent


Event OnTimer(Int aiTimerID)
	SearchForBoss()
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	Actor thisActor = GetActorReference()
	if(akObj1 == thisActor || akObj2 == thisActor)
		SearchForBoss()
		UnregisterForDistanceEvents(akObj1, akObj2)
	endif
EndEvent


Function SearchForBoss()
	if(WillieIntroQuest.IsRunning() || WillieIntroQuest.IsCompleted())
		return
	endif
	
	Actor thisActor = GetActorReference()
	
	Actor kEnemyRef = Game.FindRandomActorFromRef(thisActor, 2000.0) as Actor
	if(kEnemyRef)
		if(kEnemyRef == thisActor) ; try again
			kEnemyRef = Game.FindRandomActorFromRef(thisActor, 2000.0) as Actor
		endif
		
		if(kEnemyRef.IsInFaction(RaiderFaction))
			Float fZ = kEnemyRef.Z
			Float fWillieZ = thisActor.Z
			
			if(fWillieZ - 10 < fZ && fWillieZ + 10 > fZ)
				kEnemyRef.Kill(thisActor)
				return
			endif
		endif
	endif	

	StartTimer(3.0)
EndFunction