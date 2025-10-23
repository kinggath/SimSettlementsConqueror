Scriptname SimSettlementsConqueror:Actors:DropQuestItemOnDeath extends Actor Const

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions

QuestStageSet[] Property QuestRequirements Auto Const
{ Quest requirements for the item to drop }

Form Property QuestItem Auto Const
ReferenceAlias Property SpecificQuestItem Auto Const

Event OnDeath(Actor akKiller)
	Bool bDropItem = true
	
	if(QuestRequirements && QuestRequirements.Length > 0)
		int i = 0
		while(i < QuestRequirements.Length && bDropItem)
			if( ! CheckQuestStageSet(QuestRequirements[i]))
				bDropItem = false
			endif
			
			i += 1
		endWhile
	endif
	
	if(bDropItem)
		if(SpecificQuestItem)
			AddItem(SpecificQuestItem.GetRef())
		else
			AddItem(QuestItem)
		endif
	endif
EndEvent