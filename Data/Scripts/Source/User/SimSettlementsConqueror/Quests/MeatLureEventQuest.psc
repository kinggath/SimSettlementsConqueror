Scriptname SimSettlementsConqueror:Quests:MeatLureEventQuest extends Quest Const

ReferenceAlias Property MeatAlias Auto Const Mandatory
ReferenceAlias Property LuredAnimalAlias Auto Const Mandatory

Float Property fTimerLength = 180.0 Auto Const


Event OnReset()
	; Auto shutdown after a short time
	Utility.Wait(0.1)
	
	if(LuredAnimalAlias.GetRef() == None)
		Stop()
	else
		Actor kLuredRef = LuredAnimalAlias.GetActorReference()
		kLuredRef.StopCombat()
		kLuredRef.EvaluatePackage()
		
		StartTimer(fTimerLength)
	endif
EndEvent

Event OnTimer(Int aiTimerID)
	if(LuredAnimalAlias.GetRef() != None && MeatAlias.GetRef() != None)
		MeatAlias.GetRef().Disable()
		
		Stop()
	endif
EndEvent