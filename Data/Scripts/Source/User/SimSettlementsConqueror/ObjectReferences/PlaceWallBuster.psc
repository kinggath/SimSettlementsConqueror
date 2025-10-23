Scriptname SimSettlementsConqueror:ObjectReferences:PlaceWallBuster extends ObjectReference

SimSettlementsConqueror:Quests:WallBusting Property WallBustingQuest Auto Const Mandatory
Form Property WallBusterObject Auto Const Mandatory

Event OnActivate(ObjectReference akActionRef)
	if( ! WallBustingQuest.GetStageDone(WallBustingQuest.iStage_ChargeDetonated) && akActionRef == WallBustingQuest.Ophelia.GetRef())
		Utility.Wait(1.2)
		
		ObjectReference kTempRef = PlaceAtMe(WallBusterObject, abInitiallyDisabled = true)
		(kTempRef as SimSettlementsConqueror:ObjectReferences:WallBusterCharge).bPlacedByPlayer = false
		kTempRef.Enable(true)
		
		akActionRef.Activate(Self)
		
		WallBustingQuest.DemonstrationCharge.ForceRefTo(kTempRef)
		
		Utility.Wait(2.0)
		WallBustingQuest.SetStage(WallBustingQuest.iStage_ChargePlaced)
	endif
EndEvent