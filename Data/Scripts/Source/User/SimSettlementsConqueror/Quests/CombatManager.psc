; ---------------------------------------------
; SimSettlementsConqueror:Quests:CombatManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:Quests:CombatManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions


; -------------------------------------------
; Consts
; -------------------------------------------

Float fBaseTimeBetweenBounties = 24.0 Const ; Time in game hours before another bounty becomes available
Float fTimerLength_BountyCheck = 3.0 Const ; Check every 3 hours

Int Property iTimerID_BountyCheck = 100 autoReadOnly

; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
EndGroup

Group Aliases
	RefCollectionAlias Property AIPackage_FollowPlayerUntilCombat Auto Const Mandatory
	
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------


; -------------------------------------------
; Events
; -------------------------------------------

Event SimSettlementsConqueror:OutpostManager.RaidQueued(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iRaidIndex = akArgs[0] as Int
EndEvent


Event SimSettlementsConqueror:OutpostManager.RaidStarted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iRaidIndex = akArgs[0] as Int
EndEvent


Event SimSettlementsConqueror:OutpostManager.RaidCompleted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = thisWorkshop
	akArgs[1] = bPlayerSideWon
	akArgs[2] = Faction ; Attacker
	akArgs[3] = Faction ; Defender
	akArgs[4] = ActiveRaids[iRaidIndex].AttackingFactionData
	akArgs[5] = ActiveRaids[iRaidIndex].DefendingFactionData
	akArgs[6] = ActiveRaids[iRaidIndex].kTargetWorkshopRef
	akArgs[7] = ActiveRaids[iRaidIndex].iCaptureType
	akArgs[8] = ActiveRaids[iRaidIndex].iStartingNPCs
	akArgs[9] = iReserveID
	akArgs[10] = iRaidIndex
	/;
	
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultPlanned(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = iReserveID
	akArgs[1] = iActiveAssaultIndex
	/;
	
	int iReserveID = akArgs[0] as Int
	int iAssaultIndex = akArgs[1] as Int
	
	
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultStarted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iAssaultIndex = akArgs[0] as Int
	
	AIPackage_FollowPlayerUntilCombat.AddRefCollection(OutpostManager.ActiveAssaults[iAssaultIndex].RaidingParty)
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultAbandoned(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = ActiveAssaults[aiRaidIndex].iReserveID
	akArgs[1] = ActiveAssaults[aiRaidIndex].kOriginWorkshopRef
	akArgs[2] = ActiveAssaults[aiRaidIndex].kTargetWorkshopRef
	akArgs[3] = ActiveAssaults[aiRaidIndex].AttackingFactionData
	akArgs[4] = ActiveAssaults[aiRaidIndex].DefendingFactionDataData
	akArgs[5] = aiRaidIndex
	/;
	
	int iReserveID = akArgs[0] as Int
	int iAssaultIndex = akArgs[5] as Int
	SimSettlements:FactionControlData FactionControl = akArgs[3] as SimSettlements:FactionControlData
	
	ClearPartyFromAliases(OutpostManager.ActiveAssaults[iAssaultIndex].RaidingParty)
	ClearDeadFromAliases()
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultCompleted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = thisWorkshop
	akArgs[1] = bPlayerSideWon
	akArgs[2] = iAssaulttype
	akArgs[3] = AttackingFaction
	akArgs[4] = DefendingFaction
	akArgs[5] = ActiveAssaults[iAssaultIndex].AttackingFactionData
	akArgs[6] = ActiveAssaults[iAssaultIndex].DefendingFactionDataData
	akArgs[7] = ActiveAssaults[iAssaultIndex].kOriginWorkshopRef
	akArgs[8] = ActiveAssaults[iAssaultIndex].iCaptureType
	akArgs[9] = ActiveAssaults[iAssaultIndex].iStartingNPCs
	akArgs[10] = iReserveID
	akArgs[11] = iAssaultIndex
	/;
	
	int iReserveID = akArgs[10] as Int
	int iAssaultIndex = akArgs[11] as Int
	WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
	
	ClearPartyFromAliases(OutpostManager.ActiveAssaults[iAssaultIndex].RaidingParty)
	ClearDeadFromAliases()
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultPlanRanksSelected(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = iAssaultIndex
	/;
EndEvent

; -------------------------------------------
; Maintenance Functions
; -------------------------------------------

Function HandleQuestInit()
	Parent.HandleQuestInit()
	
	RegisterForEvents()
EndFunction

Function HandleGameLoaded()
	Parent.HandleGameLoaded()
	
	RegisterForEvents()
EndFunction

Function HandleInstallModChanges()
	; Handle changes
EndFunction


; -------------------------------------------
; Functions
; -------------------------------------------

Function RegisterForEvents()
	RegisterForCustomEvent(OutpostManager, "RaidQueued")
	RegisterForCustomEvent(OutpostManager, "RaidStarted")
	RegisterForCustomEvent(OutpostManager, "RaidCompleted")
	RegisterForCustomEvent(OutpostManager, "AssaultPlanned")
	RegisterForCustomEvent(OutpostManager, "AssaultStarted")
	RegisterForCustomEvent(OutpostManager, "AssaultAbandoned")
	RegisterForCustomEvent(OutpostManager, "AssaultCompleted")
	RegisterForCustomEvent(OutpostManager, "AssaultPlanRanksSelected")
EndFunction

Function ClearPartyFromAliases(RefCollectionAlias aParty)
	if( ! aParty)
		return
	endif
	
	; Remove all NPCs from this raiding party from our aliases
	int i = 0
	while(i < aParty.GetCount())
		Actor thisActor = aParty.GetAt(i) as Actor
		
		AIPackage_FollowPlayerUntilCombat.RemoveRef(thisActor)
		
		i += 1
	endWhile
EndFunction


Function ClearDeadFromAliases()
	int i = AIPackage_FollowPlayerUntilCombat.GetCount()
	while(i > 0)
		Actor thisActor = AIPackage_FollowPlayerUntilCombat.GetAt(i) as Actor
		if(thisActor.IsDead())
			AIPackage_FollowPlayerUntilCombat.RemoveRef(thisActor)
		endif
		
		i -= 1
	endWhile
EndFunction