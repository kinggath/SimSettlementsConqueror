Scriptname SimSettlementsConqueror:Aliases:ForceVoiceType extends ReferenceAlias

VoiceType Property ForceVT Auto Const Mandatory

Event OnAliasInit()
	StartTimer(3.0)
EndEvent

Event OnTimer(Int aiTimerID)
	GetActorReference().SetOverrideVoiceType(ForceVT)
EndEvent