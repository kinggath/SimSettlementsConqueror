Scriptname SimSettlementsConqueror:Aliases:IgnoreFriendlyHits extends ReferenceAlias

Event OnLoad()
	Actor thisActor = GetActorReference()
	if(thisActor)
		Debug.MessageBox("Setting IgnoreFriendlyHits")
		thisActor.IgnoreFriendlyHits(true)
	endif
EndEvent