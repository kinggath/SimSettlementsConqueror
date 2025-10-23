Scriptname SimSettlementsConqueror:Aliases:OverrideVoiceType extends ReferenceAlias

VoiceType Property OverrideVoiceType Auto Const Mandatory

Event OnAliasInit()
	Actor thisActor = GetActorReference()
	
	if(thisActor)
		Utility.Wait(0.1) ; Give our actor override VT script a moment to run so that this overrides even that
		thisActor.SetOverrideVoiceType(OverrideVoiceType)
	endif
EndEvent