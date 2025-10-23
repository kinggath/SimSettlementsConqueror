Scriptname SimSettlementsConqueror:PermanentAVBuff extends activemagiceffect

ActorValue Property AdjustAV Auto Const Mandatory
Float Property fAdjustBy Auto Const Mandatory

Event OnEffectStart(Actor akTarget, Actor akCaster)
	Float fCurrentValue = akTarget.GetBaseValue(AdjustAV)
	
	akTarget.SetValue(AdjustAV, fCurrentValue + fAdjustBy)
EndEvent