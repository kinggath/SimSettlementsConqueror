Scriptname SimSettlementsConqueror:MagicEffects:SquadCommandModeEffect extends activemagiceffect Const

Potion Property SquadCommandPotion Auto Const Mandatory
SimSettlementsConqueror:SquadManager Property SquadManager Auto Const Mandatory

Event OnEffectStart(Actor akTarget, Actor akCaster)
	akTarget.AddItem(SquadCommandPotion, 1, True)
	
	SquadManager.EnterActiveSquadCommandMode()
EndEvent