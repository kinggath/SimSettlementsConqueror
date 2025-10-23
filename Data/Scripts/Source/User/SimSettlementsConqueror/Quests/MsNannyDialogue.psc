Scriptname SimSettlementsConqueror:Quests:MsNannyDialogue extends Quest Conditional

ActorValue Property LeftAttackCondition auto const
ActorValue Property LeftMobilityCondition auto const
ActorValue Property PerceptionCondition auto const
ActorValue Property RightAttackCondition auto const
ActorValue Property RightMobilityCondition auto const
ActorValue Property EnduranceCondition Auto const

ActorValue Property Rads Auto const
ActorValue Property Health Auto const
SPELL Property CureAddictions Auto Const

Hardcore:HC_ManagerScript Property HC_Manager const auto mandatory
{autofill, for new survival mode}

Function HealInjuries(Actor myPatient)
	myPatient.RestoreValue(Health, 9999)
	myPatient.RestoreValue(LeftAttackCondition, 9999)
	myPatient.RestoreValue(LeftMobilityCondition, 9999)
	myPatient.RestoreValue(PerceptionCondition, 9999)
	myPatient.RestoreValue(RightAttackCondition, 9999)
	myPatient.RestoreValue(RightMobilityCondition, 99999)
	myPatient.RestoreValue(EnduranceCondition, 9999)

	;for new survival - curing diseases
	if myPatient == Game.GetPlayer()
		HC_Manager.ClearDisease()
	endif
EndFunction

Function HealRadiation(Actor myPatient)
	int RadsToHeal = (mypatient.GetValue(Rads) as int)
	mypatient.RestoreValue(Rads, RadsToHeal)
EndFunction

Function HealAddiction(Actor myPatient)
	CureAddictions.Cast(myPatient, myPatient)
EndFunction

Function StartMedical(Actor myDoctor, Int myProcedure)
	InputEnableLayer myLayer = InputEnableLayer.Create()
	Actor myPlayer = Game.GetPlayer()
	
	myLayer.DisablePlayerControls()
	Utility.Wait(2.0)
	Game.FadeOutGame(True, True, 0.0, 3.0, True)
	Utility.Wait(4.0)
	Game.FadeOutGame(False, True, 0.0, 3.0)
	Utility.Wait(1.0)
	
	;Run cure functions
	If myProcedure == 0
		HealInjuries(myPlayer)
	ElseIf myProcedure == 1
		HealRadiation(myPlayer)
	ElseIf myProcedure == 2
		HealAddiction(myPlayer)
	EndIf
	
	;InputEnableLayer clears when the function ends, but let's clear it just in case
	myLayer=None
EndFunction