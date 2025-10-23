; ---------------------------------------------
; SimSettlementsConqueror:FactionManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:FactionManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions
import SimSettlementsConqueror:DataStructures


; -------------------------------------------
; Consts
; -------------------------------------------

String sConquerorLog = "Conqueror" Const


; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlementsConqueror:ResourceManager Property ResourceManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
EndGroup


Group Aliases
	ReferenceAlias Property SafeSpawnPointAlias Auto Const Mandatory
EndGroup


Group Assets
	Form Property FactionDataHolderForm Auto Const Mandatory
	{ Miscobject with SimSettlementsConqueror:FactionData form applied for spawning with each new Outpost }
EndGroup


Group Factions
	Faction Property MinRadiantDialogueDisappointed Auto Const Mandatory
	Faction Property MinRadiantDialogueHopeful Auto Const Mandatory
	Faction Property MinRadiantDialogueWorried Auto Const Mandatory
	Faction Property MinRadiantDialogueFailure Auto Const Mandatory
	Faction Property MinRadiantDialogueThankful Auto Const Mandatory
EndGroup


Group Keywords
	Keyword Property PreventTSExport Auto Const Mandatory
	Keyword Property ConquerorMechanicsOutpostKeyword Auto Const Mandatory
	{ Special keyword Conqueror uses to identify a settlement as using its raid mechanics, and not Nukaworld's. Used for things like showing the menu for transferring enslaved NPCs. }
	Keyword Property ConquerorMechanicsVassalKeyword Auto Const Mandatory
	{ Special keyword Conqueror uses to identify a settlement as using its raid mechanics, and not Nukaworld's. }
EndGroup

; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

SimSettlementsConqueror:FactionData[] Property FactionDataStores Auto Hidden
Bool Property bInitialSetupComplete = false Auto Hidden

; -------------------------------------------
; Vars
; -------------------------------------------

; -------------------------------------------
; Events
; -------------------------------------------

; -------------------------------------------
; Event Handlers
; -------------------------------------------

Function HandleQuestInit()
	while(PlayerRef == None)
		; Something prevented properties from loading immediately, pause briefly
		Utility.Wait(0.2)
	endWhile
	
	Parent.HandleQuestInit()
	
	FactionDataStores = new SimSettlementsConqueror:FactionData[0]
	
	; Loop through and build our initial faction data stores from OutpostManager
	BuildInitialDataStores()
	bInitialSetupComplete = true
EndFunction

Function HandleGameLoaded()
	Parent.HandleGameLoaded()
EndFunction

; -------------------------------------------
; Functions
; -------------------------------------------

Function DumpFactionDataStore(SimSettlements:FactionControlData aFactionControl)
	SimSettlementsConqueror:FactionData thisFactionDataStore = GetFactionDataStore(aFactionControl)
	
	ModTraceCustom(sConquerorLog, "============= Starting Faction Data Dump [" + aFactionControl + "] =============")
	
	ModTraceCustom(sConquerorLog, "kFactionNameHolderRef: " + thisFactionDataStore.kFactionNameHolderRef)
	ModTraceCustom(sConquerorLog, "bFactionNameHolderIsTemporary: " + thisFactionDataStore.bFactionNameHolderIsTemporary) 
	ModTraceCustom(sConquerorLog, "iRecruitmentResources: " + thisFactionDataStore.iRecruitmentResources)
	ModTraceCustom(sConquerorLog, "bAttackOnMainBaseInProgress: " + thisFactionDataStore.bAttackOnMainBaseInProgress)
	ModTraceCustom(sConquerorLog, "MainOutpost: " + thisFactionDataStore.MainOutpost)
	ModTraceCustom(sConquerorLog, "Outposts: " + thisFactionDataStore.Outposts)
	ModTraceCustom(sConquerorLog, "Vassals: " + thisFactionDataStore.Vassals)
	ModTraceCustom(sConquerorLog, "QueuedUnits: " + thisFactionDataStore.QueuedUnits)
	ModTraceCustom(sConquerorLog, "SpecialUnitCounts: " + thisFactionDataStore.SpecialUnitCounts)
	ModTraceCustom(sConquerorLog, "VirtualUnits: " + thisFactionDataStore.VirtualUnits)
	ModTraceCustom(sConquerorLog, "iRankedSoldierCounts: " + thisFactionDataStore.iRankedSoldierCounts)
	
	ModTraceCustom(sConquerorLog, "iWarriorCount: " + thisFactionDataStore.iWarriorCount)
	ModTraceCustom(sConquerorLog, "iGuardCount: " + thisFactionDataStore.iGuardCount)
	ModTraceCustom(sConquerorLog, "iWorkerCount: " + thisFactionDataStore.iWorkerCount)
	ModTraceCustom(sConquerorLog, "iPatrolCount: " + thisFactionDataStore.iPatrolCount)
	ModTraceCustom(sConquerorLog, "iSupplierCount: " + thisFactionDataStore.iSupplierCount)
	ModTraceCustom(sConquerorLog, "iCaptiveCount: " + thisFactionDataStore.iCaptiveCount)
	ModTraceCustom(sConquerorLog, "iCivilianCount: " + thisFactionDataStore.iCivilianCount)
	ModTraceCustom(sConquerorLog, "iLeaderCount: " + thisFactionDataStore.iLeaderCount)
	ModTraceCustom(sConquerorLog, "iBedsUsed: " + thisFactionDataStore.iBedsUsed)
	ModTraceCustom(sConquerorLog, "iBedsTotal: " + thisFactionDataStore.iBedsTotal)
	ModTraceCustom(sConquerorLog, "iNeeds_Equipment: " + thisFactionDataStore.iNeeds_Equipment)
	ModTraceCustom(sConquerorLog, "iNeeds_Rations: " + thisFactionDataStore.iNeeds_Rations)
	ModTraceCustom(sConquerorLog, "iNeeds_Wages: " + thisFactionDataStore.iNeeds_Wages)
	ModTraceCustom(sConquerorLog, "iProduction_Equipment: " + thisFactionDataStore.iProduction_Equipment)
	ModTraceCustom(sConquerorLog, "iProduction_Rations: " + thisFactionDataStore.iProduction_Rations)
	ModTraceCustom(sConquerorLog, "iProduction_Wages: " + thisFactionDataStore.iProduction_Wages)
	
	ModTraceCustom(sConquerorLog, "============= End Faction Data Dump [" + aFactionControl + "] =============")
EndFunction

SimSettlements:FactionControlData Function GetFactionControlData(WorkshopScript akWorkshopRef)
	int i = 0
	while(i < FactionDataStores.Length)
		if(FactionDataStores[i].Outposts.Find(akWorkshopRef) >= 0 || FactionDataStores[i].Vassals.Find(akWorkshopRef) >= 0)
			return FactionDataStores[i].FactionControlDataForm
		endif
		
		i += 1
	endWhile
	
	; Check for data on the AutoBuildParent data store
	AutoBuilder:DynamicDataStore SettlementDataStore = AutoBuildParent.GetDataStore(akWorkshopRef.GetWorkshopID())
	
	if(SettlementDataStore && SettlementDataStore.ControllingFactionOverrides)
		return SettlementDataStore.ControllingFactionOverrides
	endif
	
	return None
EndFunction

Faction Function GetControllingFaction(WorkshopScript akWorkshopRef)
	SimSettlements:FactionControlData thisDataForm = GetFactionControlData(akWorkshopRef)
	
	return thisDataForm.FactionForm
EndFunction

WorkshopScript Function FindOutpostWithSpace(SimSettlements:FactionControlData aControlData, WorkshopScript akUseThisOutpostIfNotFull = None, Bool abPreferMainOutpost = true)
	; TODO - Need to figure out our military rules so we know what the max is going to be. Is it simply going to be tied to beds? Are we going to factor in Charisma? Follow normal settlement rules? Tie in any new stats?	
	SimSettlementsConqueror:FactionData thisFactionData = GetFactionDataStore(aControlData)
	
	WorkshopScript kOutpostWithSpace = None
		
	if(akUseThisOutpostIfNotFull && OutpostManager.OutpostHasSpace(akUseThisOutpostIfNotFull))
		kOutpostWithSpace = akUseThisOutpostIfNotFull
	endif
	
	if(kOutpostWithSpace == None)
		int i = 0
		
		while(i < thisFactionData.Outposts.Length && ! kOutpostWithSpace)
			if(OutpostManager.OutpostHasSpace(thisFactionData.Outposts[i]))
				kOutpostWithSpace = thisFactionData.Outposts[i]
			endif		
			
			i += 1
		endWhile
	endif
	
	if(abPreferMainOutpost || ! akUseThisOutpostIfNotFull || ! kOutpostWithSpace)
		if(OutpostManager.OutpostHasSpace(thisFactionData.MainOutpost))
			return thisFactionData.MainOutpost
		else
			return None
		endif
	endif
	
	return kOutpostWithSpace
EndFunction


Function BuildInitialDataStores()
	SimSettlementsConqueror:OutpostData[] OutpostDataStores = OutpostManager.OutpostDataStores
	
	WorkshopScript CurrentStoredMainOutpost = OutpostManager.MainOutpost
	SimSettlements:FactionControlData CurrentStoreMainOutpostFactionControl
	if(CurrentStoredMainOutpost != None)
		CurrentStoreMainOutpostFactionControl = OutpostManager.GetFactionControlData(CurrentStoredMainOutpost)
	endif
	
	int i = 0
	while(i < OutpostDataStores.Length)
		SimSettlements:FactionControlData thisFactionControlForm = OutpostDataStores[i].ControllingFactionOverrides
		
		if(thisFactionControlForm != None)
			SimSettlementsConqueror:FactionData thisFactionDataStore = GetFactionDataStore(thisFactionControlForm)
			
			if(thisFactionDataStore)
				; Main Outpost
				if(CurrentStoreMainOutpostFactionControl == thisFactionControlForm)
					thisFactionDataStore.MainOutpost = CurrentStoredMainOutpost
					thisFactionDataStore.kFactionNameHolderRef = OutpostDataStores[i].kFactionNameHolderRef
					thisFactionDataStore.bFactionNameHolderIsTemporary = OutpostDataStores[i].bFactionNameHolderIsTemporary
				endif
				
				; Recruitment Resources
				thisFactionDataStore.iRecruitmentResources += OutpostDataStores[i].iRecruitmentResources
				
				; Migrate Special and Virtual unit data over to the faction data stores
				int iUnitIndex = 0
				while(iUnitIndex < OutpostDataStores[i].SpecialUnitCounts.Length)
					SpecialUnit newUnit = new SpecialUnit
					newUnit.UnitData = OutpostDataStores[i].SpecialUnitCounts[iUnitIndex].UnitData
					newUnit.iCount = OutpostDataStores[i].SpecialUnitCounts[iUnitIndex].iCount
					
					thisFactionDataStore.SpecialUnitCounts.Add(newUnit)
					
					iUnitIndex += 1
				endWhile
				
				iUnitIndex = 0
				while(iUnitIndex < OutpostDataStores[i].VirtualUnits.Length)
					SpecialUnit newUnit = new SpecialUnit
					newUnit.UnitData = OutpostDataStores[i].VirtualUnits[iUnitIndex].UnitData
					newUnit.iCount = OutpostDataStores[i].VirtualUnits[iUnitIndex].iCount
					
					thisFactionDataStore.VirtualUnits.Add(newUnit)
					
					iUnitIndex += 1
				endWhile
							
				
				; 4.1.0 - Zero out the data in the OutpostDataStores from previous iterations of the codebase so we don't recount it in some future iteration
				OutpostDataStores[i].iRecruitmentResources = 0
				OutpostDataStores[i].iWarriorCount = 0
				OutpostDataStores[i].iRankedWarriorCounts = new Int[0]
				
				WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(OutpostDataStores[i].iWorkshopID)
				
				if(thisWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword) && thisFactionDataStore.Outposts.Find(thisWorkshop) < 0)
					thisFactionDataStore.Outposts.Add(thisWorkshop)
				elseif(thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword) && thisFactionDataStore.Vassals.Find(thisWorkshop) < 0)
					thisFactionDataStore.Vassals.Add(thisWorkshop)
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	; Now that FactionDataStores are built, calculate NPCs in each and ensure they have a default class configured
	i = 0
	while(i < OutpostDataStores.Length)
		SimSettlements:FactionControlData thisFactionControlForm = OutpostDataStores[i].ControllingFactionOverrides
		if(thisFactionControlForm != None)
			WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(OutpostDataStores[i].iWorkshopID)
			; Re-add all NPCs to this outpost/vassal to ensure they have appropriate stats recorded
			Actor[] WorkshopNPCs = SoldierManager.GetWorkshopActors(thisWorkshop)
			int j = 0
			while(j < WorkshopNPCs.Length)
				SoldierManager.AddActorToOutpost(WorkshopNPCs[j], thisWorkshop)
				
				j += 1
			endWhile
			
			; Gather all soldier and resource counts
			ResourceManager.RecalculateFactionData(thisFactionControlForm)
		endif
		
		i += 1
	endWhile
EndFunction


Function CreateFactionNameHolder(SimSettlements:FactionControlData aFactionControl)
	SimSettlementsConqueror:FactionData thisFactionDataStore = GetFactionDataStore(aFactionControl)
	
	if(thisFactionDataStore.kFactionNameHolderRef == None || thisFactionDataStore.kFactionNameHolderRef == OutpostManager.NAPlaceholderName.GetRef()) ; Since messages can only belong to one quest for Alias text replacement, we're centralizing all of the naming on OutpostManager (as it was the first quest we created)
		ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
		
		if(kSpawnAt)
			thisFactionDataStore.bFactionNameHolderIsTemporary = true
			thisFactionDataStore.kFactionNameHolderRef = kSpawnAt.PlaceAtMe(aFactionControl, abDeleteWhenAble = false)
		endif
	endif
EndFunction


Int Function GetFactionIndex(SimSettlements:FactionControlData aControlData)
	; We'll tag some things with the faction index within our data stores so we can tie them back to it later
	int i = 0
	while(i < FactionDataStores.Length)
		if(FactionDataStores[i].FactionControlDataForm == aControlData)
			return i
		endif
		
		i += 1
	endWhile
	
	return -1
EndFunction

SimSettlementsConqueror:FactionData Function GetFactionDataStore(SimSettlements:FactionControlData aControlData)
	if( ! FactionDataStores || FactionDataStores.Length == 0)
		FactionDataStores = new SimSettlementsConqueror:FactionData[0]
	endif
	
	; Check if one already exists
	int i = 0
	while(i < FactionDataStores.Length)
		if(FactionDataStores[i].FactionControlDataForm == aControlData)
			return FactionDataStores[i]
		endif
		
		i += 1
	endWhile
	
	; Didn't find one for this faction, so create it
	int iNewIndex = ConfigureFactionDataStore(aControlData)
	
	if(iNewIndex >= 0)
		return FactionDataStores[iNewIndex]
	else
		return None
	endif
EndFunction


SimSettlementsConqueror:FactionData Function GetFactionDataStoreFromWorkshop(WorkshopScript akWorkshopRef)
	return GetFactionDataStore(GetFactionControlData(akWorkshopRef))
EndFunction


Int Function ConfigureFactionDataStore(SimSettlements:FactionControlData aControlData)
	if(aControlData == None)
		return -1
	endif
	
	; Get Edit Lock 
	int iLockKey = GetLock()
	if(iLockKey <= GENERICLOCK_KEY_NONE)
        ModTraceCustom(sConquerorLog, "[FactionManager] ConfigureFactionDataStore Unable to get lock!", 2)
		
		return -1
	endif
	
	;
	; Lock acquired - do work
	;	
	ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
	int iIndex = -1
	
	ObjectReference storageRef = kSpawnAt.PlaceAtMe(FactionDataHolderForm, 1, true, false, false)
	storageRef.AddKeyword(PreventTSExport)
	
	SimSettlementsConqueror:FactionData storage = storageRef as SimSettlementsConqueror:FactionData
	if(storage)
		InitializeFactionDataStore(storage)
		storage.FactionControlDataForm = aControlData
				
		FactionDataStores.Add(storage)
		iIndex = FactionDataStores.Length - 1
	else
		if(storageRef)
			ModTraceCustom(sConquerorLog, "[FactionManager] Could not cast placed object as SimSettlementsConqueror:FactionData for faction " + aControlData)
		else
			ModTraceCustom(sConquerorLog, "[FactionManager] Failed to create data store ref for faction " + aControlData)
		endif
	endif
	
	; Make sure we can display the name
	CreateFactionNameHolder(aControlData)
	
	; Release Edit Lock
	if(ReleaseLock(iLockKey) < GENERICLOCK_KEY_NONE )
         ModTraceCustom(sConquerorLog, "[FactionManager] Failed to release lock " + iLockKey + "!", 2)
    endif
	
	return iIndex
EndFunction


Function InitializeFactionDataStore(SimSettlementsConqueror:FactionData akDataStore)
	akDataStore.Outposts = new WorkshopScript[0]
	akDataStore.Vassals = new WorkshopScript[0]
	akDataStore.SpecialUnitCounts = new SpecialUnit[0]
	akDataStore.VirtualUnits = new SpecialUnit[0]
	akDataStore.iRankedSoldierCounts = new Int[0]
	akDataStore.fFactionEstablishedTimestamp = Utility.GetCurrentGameTime()
EndFunction


Function MakeNPCsThankful(RefCollectionAlias theNPCs)
	; remove from all radiant factions, then add to new faction
	if(theNPCs)
		theNPCs.RemoveFromFaction(MinRadiantDialogueDisappointed)
		theNPCs.RemoveFromFaction(MinRadiantDialogueHopeful)
		theNPCs.RemoveFromFaction(MinRadiantDialogueWorried)
		theNPCs.RemoveFromFaction(MinRadiantDialogueFailure)
		
		theNPCs.AddToFaction(MinRadiantDialogueThankful)
	endif
EndFunction