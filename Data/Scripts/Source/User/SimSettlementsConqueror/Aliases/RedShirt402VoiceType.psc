Scriptname SimSettlementsConqueror:Aliases:RedShirt402VoiceType extends ReferenceAlias

VoiceType Property RedShirtVT Auto Const Mandatory

Event OnAliasInit()
	GetActorReference().SetOverrideVoiceType(RedShirtVT)
EndEvent