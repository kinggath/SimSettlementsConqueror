Scriptname SimSettlementsConqueror:Aliases:KickingCliff extends ReferenceAlias


Keyword Property YellAtCliffTopicKeyword Auto Const Mandatory

Event OnAliasInit()
	RegisterForDistanceLessThanEvent(GetRef(), Game.GetPlayer(), 1500.0)
EndEvent

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	Actor thisActor = GetActorReference()
	if(akObj1 == thisActor || akObj2 == thisActor)
		thisActor.SayCustom(YellAtCliffTopicKeyword)
		
		StartTimer(6.0)
	endif
EndEvent


Event OnTimer(Int aiTimerID)
	Actor thisActor = GetActorReference()
	
	if( ! thisActor.IsDead() && ! thisActor.IsDisabled())
		if(thisActor.Is3dLoaded())
			thisActor.SayCustom(YellAtCliffTopicKeyword)
			StartTimer(6.0)
		endif
	endif
EndEvent


Event OnLoad()
	Actor thisActor = GetActorReference()
	
	if( ! thisActor.IsDead() && ! thisActor.IsDisabled())
		StartTimer(6.0)
	endif
EndEvent
