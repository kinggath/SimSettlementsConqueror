Scriptname SimSettlementsConqueror:ObjectReferences:WallBusterCharge extends ObjectReference

Explosion Property ChargeExplosion Auto Const Mandatory
SimSettlementsConqueror:Quests:WallBusting Property WallBustingQuest Auto Const Mandatory
WorkshopParentScript Property WorkshopParent Auto Const Mandatory
Keyword Property WorkshopItemKeyword Auto Const Mandatory
Keyword Property PowerConnectionKeyword Auto Const Mandatory
Keyword Property IgnoreTSExport Auto Const Mandatory
Keyword Property WorkshopStackedItemKeyword Auto Const Mandatory
ActorValue Property SnapTransmitsPower Auto Const Mandatory
Keyword Property Event_FindWallBusterTargets Auto Const Mandatory

Bool Property bTimedCharge = true Auto Const
Float Property fDestructionRadius = 300.0 Auto Const
Float Property fDamageObjectsAmount = 1000.0 Auto Const


; TODO: 
; Add setting in holotape to allow player to turn off auto-setting of timer, as well as choose the default timer

int iTimerID_FindTargets = 100
int iTimerID_ExplodeTimer = 101
int iMaxMaterialExplosions = 5 Const ; Prevent excess

Bool Property bTargetSearchInProgress = false Auto Hidden
Bool Property bTargetsFound = false Auto Hidden
Bool Property bPlacedByPlayer = true Auto Hidden ; Allow other scripts to flag this as false to prevent the notifcation and block interaction
ObjectReference[] kTargets

Event OnLoad()
	if(bTimedCharge)
		if(WallBustingQuest.fWallBusterTimer > 0)		
			StartDetonateTimer(WallBustingQuest.fWallBusterTimer)
		endif
	else
		StartTimer(0.1, iTimerID_FindTargets)
	endif
	
	if( ! bPlacedByPlayer)
		BlockActivation(true, true)
	endif
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_FindTargets)
		FindTargets()
	elseif(aiTimerID == iTimerID_ExplodeTimer)
		Detonate()
	endif
EndEvent


Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		int iTimerChoice = WallBustingQuest.TimerMenu.Show()
		
		Float fTimer = 0.0
		if(iTimerChoice == 1)
			fTimer = 5.0
		elseif(iTimerChoice == 2)
			fTimer = 10.0
		elseif(iTimerChoice == 3)
			fTimer = 15.0
		elseif(iTimerChoice == 4)
			fTimer = 20.0
		elseif(iTimerChoice == 5)
			fTimer = 30.0
		elseif(iTimerChoice == 6)
			fTimer = 45.0
		elseif(iTimerChoice == 7)
			fTimer = 60.0
		elseif(iTimerChoice == 8)
			fTimer = 90.0
		endif
		
		if(fTimer > 0)
			StartDetonateTimer(fTimer)
		endif
	endif
EndEvent


Function StartDetonateTimer(Float afSeconds)
	if(bPlacedByPlayer)
		WallBustingQuest.TimerNotification.Show(afSeconds)
	endif
	
	StartTimer(afSeconds, iTimerID_ExplodeTimer)
	
	StartTimer(0.1, iTimerID_FindTargets)	
EndFunction


Function FindTargets()
	bTargetSearchInProgress = true
	
	; Find all workshop objects within radius
	WallBustingQuest.WallBustingRadius.SetValue(fDestructionRadius)
	Event_FindWallBusterTargets.SendStoryEvent(GetCurrentLocation(), Self, aiValue1 = fDestructionRadius as Int)
EndFunction


Function TargetsFound(ObjectReference[] akEligibleTargets)
	; Called by WallBusterTargetFinder
	kTargets = akEligibleTargets
	bTargetSearchInProgress = false
EndFunction


Bool Function IsSafeTarget(ObjectReference akPotentialTarget)
	; This functionality has been moved to the target finder quest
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


Function Detonate()
	while(bTargetSearchInProgress)
		Utility.Wait(0.2)
	endWhile
	
	WallBustingQuest.bDestroyedByWallBuster = true
	
	int i = 0
	; First loop through and get all of the explosion types and determine whether we're going to disable these objects
	Explosion[] MaterialExplosions = new Explosion[0]
	Bool[] bShouldDelete = new Bool[0]
	while(i < kTargets.Length)
		Explosion thisExplosion = WallBustingQuest.GetMaterialExplosion(kTargets[i])
		
		MaterialExplosions.Add(thisExplosion)
		if( ! (kTargets[i] as Actor) && kTargets[i].GetCurrentDestructionStage() <= 0 && ! (kTargets[i] as SimSettlements:SimPlot))
			bShouldDelete.Add(true)
		else
			bShouldDelete.Add(false)
		endif
		
		i += 1
	endWhile
	
	
	PlaceAtMe(ChargeExplosion)
	Self.Disable(false) ; Hide self for now
	
	i = 0
	int iPlacedExplosions = 0
	while(i < kTargets.Length && iPlacedExplosions < iMaxMaterialExplosions)
		if(MaterialExplosions[i] != None)
			kTargets[i].PlaceAtMe(MaterialExplosions[i])
			iPlacedExplosions += 1
		endif
				
		i += 1
	endWhile	
	
	; Always place max explosions to ensure we get a great visual
	while(iPlacedExplosions < iMaxMaterialExplosions)
		Self.PlaceAtMe(WallBustingQuest.DefaultFireballExplosion)
		
		iPlacedExplosions += 1
	endWhile
	
	i = 0	
	while(i < kTargets.Length)
		if( ! (kTargets[i] as SimSettlements:SimPlot))
			kTargets[i].DamageObject(fDamageObjectsAmount)
		endif
		
		if((kTargets[i] as Actor) as WorkshopObjectActorScript)
			(kTargets[i] as Actor).Kill()
		endif
				
		if(bShouldDelete[i] || kTargets[i] as SimSettlements:SimPlot)
			kTargets[i].Disable(false)
						
			if(kTargets[i] as SimSettlements:SimPlot)
				kTargets[i].Enable(false)
			endif
			
			
			ObjectReference[] kStacked = GetLinkedRefChildren(WorkshopStackedItemKeyword)
			
			if(kStacked.Length > 0)
				int j = 0
				while(j < kStacked.Length)
					kStacked[j].Disable(false)
					
					j += 1
				endWhile
			endif
		endif
				
		i += 1
	endWhile
	
	i = 0
	while(i < kTargets.Length)
		if(bShouldDelete[i])
			SafeDelete(kTargets[i])
		elseif(kTargets[i] as SimSettlements:SimPlot)
			(kTargets[i] as SimSettlements:SimPlot).ResetPlot(true, false)			
		endif
		
		i += 1
	endWhile
	
	WallBustingQuest.bDestroyedByWallBuster = false
	
	Cleanup()
EndFunction


Function SafeDelete(ObjectReference akTarget)
	akTarget.MoveTo(akTarget, 0.0, 0.0, -10000.0)
	akTarget.Enable(false)
	
	WorkshopScript kWorkshopRef = GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	Var[] kArgs = new Var[2]
	kArgs[0] = akTarget
	kArgs[1] = kWorkshopRef
	
	WorkshopParent.SendCustomEvent("WorkshopObjectDestroyed", kArgs)
	
	WorkshopObjectScript asWorkshopObject = akTarget as WorkshopObjectScript
	if(asWorkshopObject)
		WorkshopParent.RemoveObjectFromWorkshop(asWorkshopObject, kWorkshopRef)
	endif
	
	akTarget.SetLinkedRef(None, WorkshopItemKeyword)
	akTarget.Disable(false)
	
	if( ! akTarget.HasKeyword(PowerConnectionKeyword) && akTarget.GetValue(SnapTransmitsPower) == 0)
		akTarget.Delete()
	endif
EndFunction


Function Cleanup()
	CancelTimer(iTimerID_ExplodeTimer)
	kTargets = None
	Self.Disable(false)
	Self.Delete()
EndFunction