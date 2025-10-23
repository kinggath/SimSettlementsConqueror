Scriptname SimSettlementsConqueror:MagicEffects:TimeDilation extends activemagiceffect

float property fDelay = 0.83 auto const
{time to wait before switching to constant Imod}
ImageSpaceModifier property IntroFX auto const
{IsMod applied at the start of the spell effect}
ImageSpaceModifier property LoopFX auto const
{main isMod for spell}
ImageSpaceModifier property OutroFX auto const
{IsMod applied at the end of the spell effect}
Float Property fImodStrength = 1.0 auto const
{IsMod Strength from 0.0 to 1.0}

bool bIsFinishing = false

;======================================================================================;
;	 EVENTS     /
;=============/


Event OnEffectStart(Actor Target, Actor Caster)
	IntroFX.remove()
	LoopFX.remove()
	OutroFX.remove()
		
	IntroFX.apply(fImodStrength)
	Utility.Wait(fDelay)
	if(bIsFinishing == false)
		IntroFX.PopTo(LoopFX,fImodStrength)
	endif
EndEvent

Event OnEffectFinish(Actor Target, Actor Caster)
	bIsFinishing = True
	IntroFX.remove()
	LoopFX.PopTo(OutroFX, fImodStrength)
endEvent