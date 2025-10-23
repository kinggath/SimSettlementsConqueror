Scriptname SimSettlementsConqueror:MagicEffects:MrHandyShockHand extends activemagiceffect

VisualEffect Property PRobotShockHandVE Auto Const
{attached art showing shock from hand}
Explosion Property PElectricalExplosionSmall Auto Const
{small explosion to play on power attacks}
String Property myPlaceAtNode Auto Const
{node to place the shock explosion at}
ActorValue property myLimbAV Auto Const
{AV associated with the hand}
Sound Property NPCRobotHandShockLPM Auto Const
{Shock hand loop sound}


int sound01
;Holds  sound loacally so we can stop it

Event OnEffectStart(Actor akTarget, Actor akCaster)
	;reg for events to trigger explosion
    RegisterForAnimationEvent(akCaster, "HitFrame")
    ;start hand fx art
	PRobotShockHandVE.Play(akCaster)
    Sound01 = NPCRobotHandShockLPM.Play(akCaster)
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
    UnregisterForAnimationEvent(akCaster, "HitFrame")
    ;DLC01 fix for lingering hand fx in BAB
	PRobotShockHandVE.Stop(akCaster)
    Sound.StopInstance(sound01)
    ;;end dcl01 fix
EndEvent

Event OnConsciousnessStateChanged( bool abUnconscious )
	actor selfRef = self.GetTargetActor()
	
	if abUnconscious == 1
		utility.wait(0.3)
		PRobotShockHandVE.Stop(selfRef)
	elseIf abUnconscious == 0
		utility.wait(0.3)
		PRobotShockHandVE.Play(selfRef)
	endIf
EndEvent

;On limb cripple or death stop the hand fx
Event OnCripple(ActorValue akActorValue, bool abCrippled)
	actor selfRef = self.GetTargetActor()
    if akActorValue == myLimbAV
		PRobotShockHandVE.Stop(selfRef)
    	Sound.StopInstance(sound01)  
    endIf
EndEvent

Event OnDying(Actor akKiller)
	actor selfRef = self.GetTargetActor()
	PRobotShockHandVE.Stop(selfRef)
    Sound.StopInstance(sound01)  
EndEvent


Event OnAnimationEvent(ObjectReference akSource, string asEventName)
	actor selfRef = self.GetTargetActor()
   if asEventName == "HitFrame"
		selfRef.PlaceAtNode(myPlaceAtNode, PElectricalExplosionSmall)
	endif
EndEvent