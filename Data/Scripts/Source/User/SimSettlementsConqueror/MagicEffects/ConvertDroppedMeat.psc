Scriptname SimSettlementsConqueror:MagicEffects:ConvertDroppedMeat extends activemagiceffect

import WorkshopFramework:Library:DataStructures

Formlist Property MeatList Auto Const Mandatory
UniversalForm[] Property DLCMeat Auto Const Mandatory
Keyword Property MeatLureEventKeyword Auto Const Mandatory
GlobalVariable Property Settings_MeatLureConversion Auto Const Mandatory

Event OnEffectStart(Actor akTarget, Actor akCaster)
	AddInventoryEventFilter(MeatList)
	
	RegisterForRemoteEvent(akTarget, "OnItemRemoved")
	RegisterForRemoteEvent(akTarget, "OnPlayerLoadGame")
EndEvent


Event Actor.OnPlayerLoadGame(Actor akActorRef)
	CheckForDLC()
	AddInventoryEventFilter(MeatList)
EndEvent


Event ObjectReference.OnItemRemoved(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
	if(akDestContainer == None)
		if(Settings_MeatLureConversion.GetValue() == 1.0)
			Utility.Wait(0.1)
			Debug.Trace("Firing meat lure event. Location: " + akSender.GetCurrentLocation() + ", Object: " + akItemReference)
			MeatLureEventKeyword.SendStoryEvent(akLoc = akSender.GetCurrentLocation(), akRef1 = akItemReference)
		endif
	endif
EndEvent


Function CheckForDLC()
	int i = 0
	while(i < DLCMeat.Length)
		if(Game.IsPluginInstalled(DLCMeat[i].sPluginName))
			Form thisForm = Game.GetFormFromFile(DLCMeat[i].iFormID, DLCMeat[i].sPluginName)
			
			MeatList.AddForm(thisForm)
		endif
		
		i += 1
	endWhile
EndFunction