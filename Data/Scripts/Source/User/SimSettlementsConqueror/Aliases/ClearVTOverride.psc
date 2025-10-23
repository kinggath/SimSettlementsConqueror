Scriptname SimSettlementsConqueror:Aliases:ClearVTOverride extends ReferenceAlias

Event OnAliasInit()
	Utility.Wait(2.0)
	GetActorRef().SetOverrideVoiceType(None)
EndEvent