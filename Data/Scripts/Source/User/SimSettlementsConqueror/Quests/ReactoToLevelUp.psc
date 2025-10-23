Scriptname SimSettlementsConqueror:Quests:ReactoToLevelUp extends Quest

SimSettlementsConqueror:SquadManager Property SquadManager Auto Const Mandatory

Event OnStoryIncreaseLevel(int aiNewLevel)
	SquadManager.CheckForNewSlots()
	
	Stop()
EndEvent