Scriptname SimSettlementsConqueror:ObjectReferences:DestructibleGenerator extends ObjectReference Const

Sound Property SabotageSound Auto Const Mandatory
Idle Property SabotageIdle Auto Const Mandatory

Event OnLoad()
	if(GetCurrentDestructionStage() < 1)
		PlayAnimation("Reset")
		PlayAnimation("Powered")
		
		ObjectReference[] PoweredRefs = GetLinkedRefChildren(None)
		
		int i = 0
		while(i < PoweredRefs.Length)
			if(PoweredRefs[i] as SpotlightScript)
				PoweredRefs[i].PlayAnimation("TurnOff")
				(PoweredRefs[i] as SpotlightScript).mySpotlightLight.Disable()
				(PoweredRefs[i] as SpotlightScript).Shutdown()
			else
				PoweredRefs[i].PlayAnimation("Reset")
				PoweredRefs[i].PlayAnimation("Powered")
				PoweredRefs[i].OnPowerOn(Self)
				PoweredRefs[i].OnActivate(Self)
			endif
			
			i += 1
		endWhile
	endif
EndEvent

Event OnDestructionStageChanged(int aiOldStage, int aiCurrentStage)
	if(aiCurrentStage >= 1)
		ObjectReference[] PoweredRefs = GetLinkedRefChildren(None)
		
		int i = 0
		while(i < PoweredRefs.Length)
			if(PoweredRefs[i] as SpotlightScript)
				(PoweredRefs[i] as SpotlightScript).Shutdown()
			else
				PoweredRefs[i].PlayAnimation("Reset")
			endif
			
			i += 1
		endWhile
	endif
EndEvent


Function Sabotage()
	if(SabotageIdle)
		Game.GetPlayer().PlayIdle(SabotageIdle)
	endif
	
	if(SabotageSound)
		SabotageSound.Play(Self)
	endif
	
	Utility.Wait(0.5)
	
	DamageObject(9999.0)
EndFunction