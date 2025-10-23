ScriptName SimSettlementsConqueror:ObjectReferences:ProjectileLoop extends ObjectReference

Projectile Property ProjectileForm Auto Const
{ Flame thrower projectile }
Sound Property ProjectileSFX Auto Const
{ Flame thrower looping sound }
Float Property ProjectileSFXLength Auto Const
{ How long the sound should play - you'll need to test this in game to get an idea for how long to set this }
Float Property fProjectilFrequencyMin = 10.0 Auto Const
{ Flames will be spewed every X seconds chosen randomly between fProjectilFrequencyMin and fProjectilFrequencyMax }
Float Property fProjectilFrequencyMax = 20.0 Auto Const
{ Flames will be spewed every X seconds chosen randomly between fProjectilFrequencyMin and fProjectilFrequencyMax }


Event OnLoad()
	StartTimer(Utility.RandomFloat(0.0, 3.0), 0)
EndEvent


Event OnUnload()
	CancelTimer(0)
EndEvent


Event OnTimer(Int aiTimerID)
	if(isDisabled())
		return
	endif
	
	PlaceAtMe(ProjectileForm)
	Int iSFX = ProjectileSFX.Play(Self)
	Utility.Wait(ProjectileSFXLength)
	Sound.StopInstance(iSFX)       
	
	if( ! isDisabled())
		StartTimer(Utility.RandomFloat(fProjectilFrequencyMin, fProjectilFrequencyMax), 0)
	endif
EndEvent

Function Disable(Bool abFade = false)
	CancelTimer(0)

	Parent.Disable(abFade)
EndFunction