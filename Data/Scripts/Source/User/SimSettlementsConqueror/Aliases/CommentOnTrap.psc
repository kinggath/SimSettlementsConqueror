Scriptname SimSettlementsConqueror:Aliases:CommentOnTrap extends ReferenceAlias

Keyword Property TopicToSpeak Auto Const Mandatory
ReferenceAlias Property SpeakerAlias Auto Const Mandatory

Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		Actor thisSpeaker = SpeakerAlias.GetActorReference()
		
		if(thisSpeaker.Is3dLoaded())
			thisSpeaker.SayCustom(TopicToSpeak)
		endif
	endif
EndEvent