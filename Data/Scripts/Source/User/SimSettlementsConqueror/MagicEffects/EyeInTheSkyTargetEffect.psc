Scriptname SimSettlementsConqueror:MagicEffects:EyeInTheSkyTargetEffect extends activemagiceffect

SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory

Event OnEffectStart(Actor akTarget, Actor akCaster)
	if( ! RaidGangManager.TryToTriggerEyeInTheSky(akTarget))
		Utility.Wait(14.0)
		
		Dispel()
	endif	
EndEvent