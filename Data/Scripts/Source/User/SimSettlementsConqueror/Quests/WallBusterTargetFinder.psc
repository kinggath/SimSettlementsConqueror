Scriptname SimSettlementsConqueror:Quests:WallBusterTargetFinder extends Quest

RefCollectionAlias Property FoundTargets Auto Const Mandatory
ReferenceAlias Property WallBuster Auto Const Mandatory

Event OnReset()
	SimSettlementsConqueror:ObjectReferences:WallBusterCharge ChargeRef = WallBuster.GetRef() as SimSettlementsConqueror:ObjectReferences:WallBusterCharge
	
	if(ChargeRef)
		ObjectReference[] kEligibleTargets = new ObjectReference[0]
		int i = 0
			
		while(i < FoundTargets.GetCount())
			ObjectReference thisTarget = FoundTargets.GetAt(i)
			if(IsSafeTarget(thisTarget))
				kEligibleTargets.Add(thisTarget)
			endif
			
			i += 1
		endWhile
		
		ChargeRef.TargetsFound(kEligibleTargets)
	endif	
	
	Stop()
EndEvent


Bool Function IsSafeTarget(ObjectReference akPotentialTarget)
	if(akPotentialTarget as Actor)
		if((akPotentialTarget as Actor) as WorkshopObjectActorScript) ; turret
			return true
		else 
			return false
		endif
	elseif(akPotentialTarget as WorkshopScript || akPotentialTarget.IsQuestItem() || akPotentialTarget.GetTeleportCell())
		return false
	endif
	
	return true
EndFunction