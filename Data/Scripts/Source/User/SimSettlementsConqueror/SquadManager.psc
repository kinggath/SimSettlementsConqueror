; ---------------------------------------------
; SimSettlementsConqueror:SquadManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:SquadManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions
import SimSettlementsConqueror:DataStructures


CustomEvent SquadMemberAdded
CustomEvent SquadMemberRemoved
CustomEvent SquadMemberRankUp
CustomEvent SquadMemberDied

; -------------------------------------------
; Consts
; -------------------------------------------

int iBaseMaxSquadSize = 3 Const
int iAbsoluteMaxSquadSize = 15 Const
String sConquerorLog = "Conqueror" Const
String sSquadXPLog = "ConquerorXPLog" Const

int iObjective_TrackKilledPersonalSquad = 5 Const
int iObjective_TrackPersonalSquad = 10 Const

float fTimerLength_CombatEndCheck = 15.0 Const
int iTimerID_CombatEndCheck = 100 Const

int iCommand_MoveToTarget = 1 Const
int iCommand_HoldPosition = 2 Const
int iCommand_SetFollowDistance = 3 Const
int iCommand_SetAggression = 4 Const
int iCommand_AttackTarget = 5 Const
int iCommand_SetFollowAfterCommand = 6 Const


	; For queuing commands
int iCommandState_Cleared = 0 Const
int iCommandState_Queued = 1 Const
int iCommandState_Complete = 2 Const

	; For tracking
int iTrackingType_Living = 1 Const
int iTrackingType_Dead = 2 Const

; Indexes of the NPCClasses array - Copied from Soldier Manager
int Property iNPCType_Settler = 0 autoReadOnly
int Property iNPCType_Civilian = 1 autoReadOnly
int Property iNPCType_Children = 2 autoReadOnly
int Property iNPCType_Robot = 3 autoReadOnly
int Property iNPCType_Warrior = 4 autoReadOnly
int Property iNPCType_Worker = 5 autoReadOnly
int Property iNPCType_Guard = 6 autoReadOnly
int Property iNPCType_Captive = 7 autoReadOnly
int Property iNPCType_Patrol = 8 autoReadOnly
int Property iNPCType_Supplier = 9 autoReadOnly
int Property iNPCType_Leader = 10 autoReadOnly
int Property iNPCType_PersonalGuard = 11 autoReadOnly

; Level/XP Data - Originally copied from Soldier Manager, but can be tweaked
Float fLevelDifferenceExperienceMultiplier_Min = 0.25 Const
Float fLevelDifferenceExperienceMultiplier_Max = 2.5 Const
Float fBaseGainExperienceRange = 5000.0 Const ; Range from an NPC to get credit
Float fBaseXP = 15.0 Const ; Multiplied by NPC level to determine XP value
Int Property iMaxSoldierLevel = 4 autoReadOnly
Int Property iRankLevelEquivalent = 10 autoReadOnly ; Each of our ranks is worth this many levels
Int iEquivalentLevelKillsPerRank = 20 Const ; Number of effective kills a raider must have to get a rank based on shared experience with other NPCs nearby - Doubled req from SoldierManager


; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	SimSettlementsConqueror:FactionManager Property FactionManager Auto Const Mandatory
	WorkshopFramework:AssaultManager Property AssaultManager Auto Const Mandatory
	FollowersScript Property FollowersQuest Auto Const Mandatory
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
EndGroup

Group ActorValues
	ActorValue Property SoldierXP Auto Const Mandatory
	ActorValue Property SoldierLevel Auto Const Mandatory
	ActorValue Property PlayerSquadXPMultiplier Auto Const Mandatory
	ActorValue Property LastKnownOutpostID Auto Const Mandatory
	
	ActorValue Property Command01StatusAV Auto Const Mandatory
	ActorValue Property Command02StatusAV Auto Const Mandatory
	ActorValue Property Command03StatusAV Auto Const Mandatory
	ActorValue Property Command04StatusAV Auto Const Mandatory
	ActorValue Property Command05StatusAV Auto Const Mandatory
EndGroup

Group Aliases
	RefCollectionAlias[] Property Squads Auto Const Mandatory
	ReferenceAlias[] Property SquadNameHolders Auto Const Mandatory
	ReferenceAlias Property NoSquadNameHolder Auto Const Mandatory
	ReferenceAlias Property PersonalGuardsNameHolder Auto Const Mandatory
	
	RefCollectionAlias Property NonConquerorFollowers Auto Const Mandatory
	RefCollectionAlias Property KilledActiveSquadMembers Auto Const Mandatory
	RefCollectionAlias Property RecentlyKilledByPersonalSquad Auto Const Mandatory
	
	ReferenceAlias Property ActiveSquadName Auto Const Mandatory
	ReferenceAlias Property TextReplacement_Blank Auto Const Mandatory
	ReferenceAlias Property TextReplacement_AndCompanions Auto Const Mandatory
	ReferenceAlias Property TextReplacementTarget_AndCompanionsOrBlank Auto Const Mandatory
	
	ReferenceAlias Property CommandDummyActor Auto Const Mandatory
	
	ReferenceAlias[] Property TargetAlias_CommandsForNonConquerorFollowers Auto Const Mandatory
	{ All 5 command targets }
	ReferenceAlias[] Property TargetAlias_Command01 Auto Const Mandatory
	{ Command target 01 for all groups, except NonConqFolllowers group }
	ReferenceAlias[] Property TargetAlias_Command02 Auto Const Mandatory
	{ Command target 02 for all groups, except NonConqFolllowers group }
	ReferenceAlias[] Property TargetAlias_Command03 Auto Const Mandatory
	{ Command target 03 for all groups, except NonConqFolllowers group }
	ReferenceAlias[] Property TargetAlias_Command04 Auto Const Mandatory
	{ Command target 04 for all groups, except NonConqFolllowers group }
	ReferenceAlias[] Property TargetAlias_Command05 Auto Const Mandatory
	{ Command target 05 for all groups, except NonConqFolllowers group }
EndGroup


Group Assets
	Idle Property SaluteIdle Auto Const Mandatory
	Formlist Property OutpostWorkshopKeywordFormlist Auto Const Mandatory
	Perk Property SquadManagerPerk Auto Const Mandatory
	Form Property Caps001 Auto Const Mandatory
	Perk Property Inspirational01 Auto Const Mandatory
	Perk Property Inspirational02 Auto Const Mandatory
	Perk Property Inspirational03 Auto Const Mandatory
	Perk Property PersonalGuardInspirationalTieIn Auto Const Mandatory
	{ This perk is conditioned so we can leave it on NPCs after they leave the squad }
	Sound Property ConquerorUnlockSound Auto Const Mandatory
	Form Property CommandTargetForm Auto Const Mandatory
	LocationRefType Property ArmoryL3 Auto Const Mandatory
	LocationRefType Property ArmoryL2 Auto Const Mandatory
	LocationRefType Property ArmoryL1 Auto Const Mandatory
	Formlist Property NonEquippableGrenadesList Auto Const Mandatory
	Keyword Property VoiceCommand_Attack Auto Const Mandatory
	Keyword Property VoiceCommand_Follow Auto Const Mandatory
	Keyword Property VoiceCommand_Hold Auto Const Mandatory
	Keyword Property VoiceCommand_Move Auto Const Mandatory
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
EndGroup


Group Globals
	GlobalVariable Property Settings_ShareXPWithPersonalSquad Auto Const Mandatory
	GlobalVariable Property Settings_PersonalSquadConsumesAmmo Auto Const Mandatory
	GlobalVariable Property Settings_PersonalSquadAutoLootsAmmo Auto Const Mandatory
	GlobalVariable Property Settings_PersonalSquadAutoLootsChems Auto Const Mandatory
	GlobalVariable Property Settings_PersonalSquadAutoLootsGrenades Auto Const Mandatory
	GlobalVariable Property Settings_PersonalSquadAutoLootsCaps Auto Const Mandatory
	GlobalVariable Property Settings_PersonalSquadIsMortal Auto Const Mandatory
	GlobalVariable Property Settings_ApplySquadCommandsToCompanions Auto Const Mandatory
	GlobalVariable Property Settings_VoiceSquadCommands Auto Const Mandatory
	
	GlobalVariable Property Settings_TrackPersonalSquad Auto Const Mandatory
	GlobalVariable Property Settings_TrackKilledPersonalSquad Auto Const Mandatory
	
	GlobalVariable Property Settings_NotifyWhenPersonalSquadMemberKilled Auto Const Mandatory
	
	GlobalVariable[] Property gSquadOrders_Aggression Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_FollowDistance Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_Movement Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_Command01 Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_Command02 Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_Command03 Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_Command04 Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_Command05 Auto Const Mandatory
	GlobalVariable[] Property gSquadOrders_FollowAfterCommand Auto Const Mandatory
	
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Aggression Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_FollowDistance Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Movement Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Command01 Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Command02 Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Command03 Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Command04 Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_Command05 Auto Const Mandatory
	GlobalVariable Property gSquadOrders_NonConquerorFollowers_FollowAfterCommand Auto Const Mandatory	
Endgroup

Group Keywords
	Keyword Property WorkshopParentAssignConfirmTopicType Auto Const Mandatory
	Keyword Property WorkshopKeyword Auto Const Mandatory
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Keyword Property SpecialUnitKeyword Auto Const Mandatory
	Keyword Property TeammateDontUseAmmoKeyword Auto Const Mandatory
	Keyword Property ObjectTypeAmmo Auto Const Mandatory
	Keyword Property ObjectTypeChem Auto Const Mandatory
	Keyword Property ObjectTypeStimpak Auto Const Mandatory
	Keyword Property ObjectTypeGrenade Auto Const Mandatory
EndGroup

Group Messages
	Message Property Menu_AddToSquad Auto Const Mandatory
	Message Property Warning_YourSquadIsFull Auto Const Mandatory
	Message Property Warning_YourSquadIsFullUntilAfterAssault Auto Const Mandatory
	Message Property Notification_PersonalGuardDied Auto Const Mandatory
	Message Property UnlockMessage_EveryXLevelsSlot Auto Const Mandatory
	Message Property UnlockMessage_InspirationalSlot Auto Const Mandatory
	Message Property Menu_SquadCommand Auto Const Mandatory
	Message Property PersonalGuardsUsingArmory Auto Const Mandatory
	Message Property CannotTeleportDuringCombat Auto Const Mandatory
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

SimSettlements:FactionControlData[] Property SquadFactionControlData Auto Hidden

int Property iActiveSquadIndex = -1 Auto Hidden Conditional
; Below used to condition squad menu object
int Property iActiveSquad_Aggression = 2 Auto Hidden Conditional
int Property iActiveSquad_FollowDistance = 1 Auto Hidden Conditional
int Property iActiveSquad_FollowAfterCommands = 0 Auto Hidden Conditional
int Property iActiveSquad_Movement = 1 Auto Hidden Conditional

; -------------------------------------------
; Vars
; -------------------------------------------

Bool bPlayerHasUsedPersonalGuards = false
Bool bSquadActivationInProgress = false
Bool bNotifiedAboutInspirationRank01 = false
Bool bNotifiedAboutInspirationRank02 = false
Bool bNotifiedAboutInspirationRank03 = false
Bool[] bNotifiedAboutLevelSlotGain
; -------------------------------------------
; Events
; -------------------------------------------

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_CombatEndCheck)
		if(PlayerRef.IsInCombat())
			StartTimer(fTimerLength_CombatEndCheck, iTimerID_CombatEndCheck)
		else
			DistributeLoot()
		endif
	endif
EndEvent

Event OnLostLOS(ObjectReference akViewer, ObjectReference akTarget)
	UnregisterForLOS(akViewer, akTarget)
	
	int iSquadIndex = GetSquadIndexFromActor(akTarget as Actor)
	if(iSquadIndex >= 0)
		ActiveAssault CurrentAssault = GetActiveAssault(SquadFactionControlData[iSquadIndex])
		
		if(CurrentAssault != None)
			akTarget.MoveTo(CurrentAssault.RaidingParty.GetAt(0))
		endif
	endif
EndEvent

Event OnMenuOpenCloseEvent(string asMenuName, Bool abOpening)
	if(asMenuName == "LevelUpMenu" && ! abOpening)
		CheckForNewSlots(abPostLevelUp = false)
	endif
EndEvent

Event WorkshopFramework:MainQuest.PlayerEnteredSettlement(WorkshopFramework:MainQuest akSenderRef, Var[] akArgs)
	;/
	kArgs[0] = currentWorkshop
	kArgs[1] = lastWorkshop
	kArgs[2] = bLastSettlementUnloaded ; If lastWorkshop == currentWorkshop && bLastSettlementUnloaded - it means the player traveled far enough to unload the last settlement, but never visited a new one in between
	/;
	WorkshopScript enteredSettlement = akArgs[0] as WorkshopScript
	
	if(enteredSettlement != akArgs[1] as WorkshopScript)
		EquipActiveSquadFromArmory(enteredSettlement)
	endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	int i = 0
	while(i < Squads.Length)
		if(Squads[i].Find(akSender) >= 0)
			if(i == iActiveSquadIndex)
				KilledActiveSquadMembers.AddRef(akSender)
				
				if(Settings_NotifyWhenPersonalSquadMemberKilled.GetValueInt() == 1)
					Notification_PersonalGuardDied.Show()
				endif
			endif
			
			; Apply temporary morale penalty to home Outpost
			Int iHomeOutpost = akSender.GetValue(LastKnownOutpostID) as Int
			SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iHomeOutpost)
			if(thisDataStore != None)
				thisDataStore.iTotalCasualties += 1
			endif
			
			; Clear actor from squad
			RemoveActorFromSquad(akSender, i)
		endif
		
		i += 1
	endWhile
EndEvent


Event Actor.OnKill(Actor akSender, Actor akVictim)
	if(akSender == PlayerRef || Squads[iActiveSquadIndex].Find(akSender) >= 0 || Game.GetPlayerFollowers().Find(akSender) >= 0)
		; Give XP to squad
		GiveExperience(akVictim, iActiveSquadIndex)
		
		RecentlyKilledByPersonalSquad.AddRef(akVictim)
		
		StartTimer(fTimerLength_CombatEndCheck, iTimerID_CombatEndCheck)
	endif
EndEvent


Event Actor.OnCommandModeGiveCommand(Actor akSender, int aeCommandType, ObjectReference akTarget)
	if(akTarget != None && aeCommandType >= 3)
		;Debug.Trace("Command Mode Target: " + akTarget)
				
		ObjectReference kCommand01TargetRef = TargetAlias_Command01[iActiveSquadIndex].GetRef()
		Bool bIsActor = (akTarget is Actor) as Bool
		if(bIsActor && ! (akTarget as Actor).IsDead() && (akTarget as Actor).IsHostileToActor(PlayerRef))
			if(kCommand01TargetRef != None && kCommand01TargetRef.GetBaseObject() == CommandTargetForm)
				kCommand01TargetRef.Disable()
			endif
			
			TargetAlias_Command01[iActiveSquadIndex].ForceRefTo(akTarget)
			TargetAlias_CommandsForNonConquerorFollowers[0].ForceRefTo(akTarget)
			
			if(Settings_VoiceSquadCommands.GetValueInt() == 1)
				PlayerRef.SayCustom(GetVoiceCommandKeyword(iCommand_AttackTarget, SquadFactionControlData[iActiveSquadIndex]))
			endif
		
			IssueSquadCommand(iActiveSquadIndex, iCommand_AttackTarget)
		else
			if(kCommand01TargetRef == None || kCommand01TargetRef as Actor)
				kCommand01TargetRef = akTarget.PlaceAtMe(CommandTargetForm)
			else
				kCommand01TargetRef.MoveTo(akTarget)
			endif
			
			TargetAlias_Command01[iActiveSquadIndex].ForceRefTo(kCommand01TargetRef)
			TargetAlias_CommandsForNonConquerorFollowers[0].ForceRefTo(kCommand01TargetRef)
			
			if(Settings_VoiceSquadCommands.GetValueInt() == 1)
				PlayerRef.SayCustom(GetVoiceCommandKeyword(iCommand_MoveToTarget, SquadFactionControlData[iActiveSquadIndex]))
			endif
		
			IssueSquadCommand(iActiveSquadIndex, iCommand_MoveToTarget)
		endif
	endif
EndEvent


Event FollowersScript.CompanionChange(FollowersScript akSender, Var[] akArgs)
	Actor EventActor = akArgs[0] as Actor
	Bool bIsNowCompanion = akArgs[1] as bool
	
	if(bIsNowCompanion)
		RegisterForRemoteEvent(EventActor, "OnKill")
		NonConquerorFollowers.AddRef(EventActor) ; TODO - We need somewhere to monitor for atypical companions and other followers
	else
		NonConquerorFollowers.RemoveRef(EventActor)
	endif
EndEvent

; -------------------------------------------
; Event Handlers
; -------------------------------------------

Function HandleQuestInit()
	QuestEventFallbackCode()
	
	SquadFactionControlData = new SimSettlements:FactionControlData[0]
	
	PlayerRef.AddPerk(SquadManagerPerk)
	
	; Prevent player from being instantly spammed with new slot messages if they loaded this into an existing character
	if(PlayerRef.HasPerk(Inspirational01))
		bNotifiedAboutInspirationRank01 = true
	endif
	
	if(PlayerRef.HasPerk(Inspirational02))
		bNotifiedAboutInspirationRank02 = true
	endif
	
	if(PlayerRef.HasPerk(Inspirational03))
		bNotifiedAboutInspirationRank03 = true
	endif
	
	Parent.HandleQuestInit()
EndFunction


Function HandleInstallModChanges()
	PersonalSquadSettingsChanged() ; Make sure existing personal guards are configured based on current available options
EndFunction


Function HandleGameLoaded()
	Debug.OpenUserLog(sSquadXPLog)
	
	QuestEventFallbackCode()
EndFunction


Function QuestEventFallbackCode()
	RegisterForCustomEvent(WSFWMain, "PlayerEnteredSettlement")
	RegisterForRemoteEvent(PlayerRef, "OnKill")
	RegisterForCustomEvent(FollowersQuest, "CompanionChange")
	
	if(Squads != None && iActiveSquadIndex >= 0)
		int i = 0
		while(i < Squads[iActiveSquadIndex].GetCount())
			Actor thisActor = Squads[iActiveSquadIndex].GetAt(i) as Actor
			RegisterForRemoteEvent(thisActor, "OnKill")
			
			i += 1
		endWhile
	endif
	
	; Add non-equippable grenades from mods
	if(Game.IsPluginInstalled("SuperMutantRedux.esp"))
		Form[] Boulders = new Form[0]
		Boulders.Add(Game.GetFormFromFile(0x00034C2F, "SuperMutantRedux.esp"))
		Boulders.Add(Game.GetFormFromFile(0x00034C30, "SuperMutantRedux.esp"))
		Boulders.Add(Game.GetFormFromFile(0x00034C31, "SuperMutantRedux.esp"))
		Boulders.Add(Game.GetFormFromFile(0x00034C32, "SuperMutantRedux.esp"))
		Boulders.Add(Game.GetFormFromFile(0x000234BE, "SuperMutantRedux.esp"))
		
		int i = 0
		while(i < Boulders.Length)
			if(Boulders[i] != None)
				NonEquippableGrenadesList.AddForm(Boulders[i])
			endif
			
			i += 1
		endWhile
	endif
EndFunction


; -------------------------------------------
; Functions
; -------------------------------------------

Function PersonalSquadSettingsChanged()
	Bool bConsumeAmmo = (Settings_PersonalSquadConsumesAmmo.GetValueInt() == 1) as Bool
	Bool bMortal = (Settings_PersonalSquadIsMortal.GetValueInt() == 1) as Bool
		
	int i = 0
	while(i < Squads[iActiveSquadIndex].GetCount())
		Actor thisActor = Squads[iActiveSquadIndex].GetAt(i) as Actor
		if(bConsumeAmmo)
			thisActor.RemoveKeyword(TeammateDontUseAmmoKeyword)
		else
			thisActor.AddKeyword(TeammateDontUseAmmoKeyword)
		endif
		
		if(bMortal)
			thisActor.SetProtected(false)
		else
			thisActor.SetProtected(true)
		endif
		
		i += 1
	endWhile
EndFunction

Int Function GetMaxSquadSize()
	Int iMaxSize = iBaseMaxSquadSize
	
	if(PlayerRef.HasPerk(Inspirational01))
		iMaxSize += 1
	endif
	
	if(PlayerRef.HasPerk(Inspirational02))
		iMaxSize += 1
	endif
	
	if(PlayerRef.HasPerk(Inspirational03))
		iMaxSize += 1
	endif
	
	iMaxSize += Math.Floor(PlayerRef.GetLevel() as Float/10.0)
	
	if(iMaxSize > iAbsoluteMaxSquadSize)
		iMaxSize = iAbsoluteMaxSquadSize
	endif
	
	return iMaxSize
EndFunction

Function UpdateSquadFaction(Int aiSquadIndex, SimSettlements:FactionControlData aFactionControlData)
	if( ! Squads || Squads.Length < aiSquadIndex)
		return
	endif
	
	if(SquadFactionControlData == None || SquadFactionControlData.Length == 0)
		SquadFactionControlData = new SimSettlements:FactionControlData[0]
	endif
	
	if(SquadFactionControlData.Length <= aiSquadIndex)
		int i = SquadFactionControlData.Length
		while(i <= aiSquadIndex)
			SquadFactionControlData.Add(None)
			
			i += 1
		endWhile
	endif
	
	SquadFactionControlData[aiSquadIndex] = aFactionControlData
EndFunction


Function ToggleTracking(Int aiTrackingType, Bool abFromMCM = false)
	if(aiTrackingType == iTrackingType_Living)
		Int iCurrentValue = Settings_TrackPersonalSquad.GetValueInt()
		
		if(abFromMCM)
			; Global is already changed
		else
			; Change global
			if(iCurrentValue == 1)
				Settings_TrackPersonalSquad.SetValueInt(0)
				iCurrentValue = 0
			else
				Settings_TrackPersonalSquad.SetValueInt(1)
				iCurrentValue = 1
			endif
		endif
		
		if(iCurrentValue == 0)
			SetObjectiveDisplayed(iObjective_TrackPersonalSquad, false)
		else
			SetObjectiveDisplayed(iObjective_TrackPersonalSquad, true)
		endif
	elseif(aiTrackingType == iTrackingType_Dead)
		Int iCurrentValue = Settings_TrackKilledPersonalSquad.GetValueInt()
		
		if(abFromMCM)
			; Global is already changed
		else
			; Change global
			if(iCurrentValue == 1)
				Settings_TrackKilledPersonalSquad.SetValueInt(0)
				iCurrentValue = 0
			else
				Settings_TrackKilledPersonalSquad.SetValueInt(1)
				iCurrentValue = 1
			endif
		endif
		
		if(iCurrentValue == 0)
			SetObjectiveDisplayed(iObjective_TrackKilledPersonalSquad, false)
		else
			SetObjectiveDisplayed(iObjective_TrackKilledPersonalSquad, true)
		endif
	endif
EndFunction

Function ToggleTrackingFromMCM(Int aiTrackingType)
	ToggleTracking(aiTrackingType, abFromMCM = true)
EndFunction


Function ActivateSquad(Int aiSquadIndex)
	if(bSquadActivationInProgress || aiSquadIndex == iActiveSquadIndex)
		return
	endif
	
	bSquadActivationInProgress = true
	int iPreviousSquadIndex = iActiveSquadIndex
	iActiveSquadIndex = aiSquadIndex
	
	if(aiSquadIndex != iPreviousSquadIndex && iPreviousSquadIndex >= 0)
		; Dismiss previous squad
		if( ! DismissSquad(iPreviousSquadIndex))
		endif
		
		; Active squad changing, so clear killed tracker
		KilledActiveSquadMembers.RemoveAll()
	endif
	
	int i = 0
	while(i < Squads[aiSquadIndex].GetCount())
		; Re-adding to squad so they are removed from workshop and set as player teammate
		Actor thisActor = Squads[aiSquadIndex].GetAt(i) as Actor
		AddActorToSquad(thisActor, aiSquadIndex, abNPCAcknowledge = false)
		RegisterForRemoteEvent(thisActor, "OnKill")
		
		i += 1
	endWhile
	
	if(Settings_TrackPersonalSquad.GetValueInt() == 1)
		SetObjectiveDisplayed(iObjective_TrackPersonalSquad)
	else
		SetObjectiveDisplayed(iObjective_TrackPersonalSquad, false)
	endif
	
	if(Settings_TrackKilledPersonalSquad.GetValueInt() == 1)
		SetObjectiveDisplayed(iObjective_TrackKilledPersonalSquad)
	else
		SetObjectiveDisplayed(iObjective_TrackKilledPersonalSquad, false)
	endif
	
	bSquadActivationInProgress = false
EndFunction


Function DismissSquad(Int aiSquadIndex, Bool abDisbandSquad = false, Bool abChooseNewHome = false)
	; Prompt player with list of settlements under this faction's control
	Location ChosenLocation

	if(abChooseNewHome)
		ChosenLocation = AskPlayerToChooseFactionOutpost(SquadFactionControlData[aiSquadIndex])
	endif
		
	if(ChosenLocation != None)
		WorkshopScript requestedOutpost = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(requestedOutpost)
			int i = 0
			while(i < Squads[aiSquadIndex].GetCount())
				if(abDisbandSquad)
					RemoveActorFromSquad(Squads[aiSquadIndex].GetAt(i) as Actor, aiSquadIndex, requestedOutpost)
				else
					SendSquadActorHome(Squads[aiSquadIndex].GetAt(i) as Actor, aiSquadIndex, requestedOutpost)
				endif
				
				i += 1
			endWhile
		endif
	else
		; Send each back to original homes
		int i = 0
		while(i < Squads[aiSquadIndex].GetCount())
			Actor thisActor = Squads[aiSquadIndex].GetAt(i) as Actor
			Int iHomeOutpost = thisActor.GetValue(LastKnownOutpostID) as Int
			WorkshopScript requestedOutpost = WorkshopParent.GetWorkshop(iHomeOutpost)
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SquadFactionControlData[aiSquadIndex])
			
			if(thisFactionDataStore.Outposts.Find(requestedOutpost) < 0)
				requestedOutpost = thisFactionDataStore.MainOutpost
			endif
			
			if(requestedOutpost)
				if(abDisbandSquad)
					RemoveActorFromSquad(thisActor, aiSquadIndex, requestedOutpost)
				else
					SendSquadActorHome(Squads[aiSquadIndex].GetAt(i) as Actor, aiSquadIndex, requestedOutpost)
				endif
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Bool Function IsSoldier(Actor akActorRef, SimSettlements:FactionControlData aCheckFactionControlData = None)
	int iClassIndex = SoldierManager.GetClassIndexFromActor(akActorRef)
	
	if(iClassIndex != iNPCType_Guard && iClassIndex != iNPCType_Patrol && iClassIndex != iNPCType_Warrior && iClassIndex != iNPCType_Worker)
		return false
	endif
	
	if(aCheckFactionControlData != None)
		WorkshopScript kOutpostRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		SimSettlements:FactionControlData SoldierFactionControlData = OutpostManager.GetFactionControlData(kOutpostRef)
		
		if(SoldierFactionControlData != aCheckFactionControlData)
			return false
		endif
	endif
	
	return true
EndFunction


Bool Function ShowAddToSquadMenu(Actor akActorRef)
	int iConfirm = Menu_AddToSquad.Show()
	
	if(iConfirm == 0)
		return false ; Canceled
	else
		return TryToAddActorToSquad(akActorRef, iConfirm - 1)
	endif	
EndFunction


Function ShowSquadManagementMenu() ; TODO - Use Vault Boy on War Planner's Desk
EndFunction


Bool Function TryToAddActorToSquad(Actor akActorRef, Int aiSquadIndex = 0)
	if(akActorRef.IsDead())
		return false
	endif
	
	int iCurrentSquadSize = Squads[aiSquadIndex].GetCount()
	
	if(iCurrentSquadSize < GetMaxSquadSize())
		SimSettlements:FactionControlData RequestedSquadControlData = None
		if(SquadFactionControlData.Length > aiSquadIndex)
			RequestedSquadControlData = SquadFactionControlData[aiSquadIndex]
		endif
		
		if(IsSoldier(akActorRef, RequestedSquadControlData))
			; Check if active assault in progress for this faction
			ActiveAssault CurrentAssault = GetActiveAssault(RequestedSquadControlData)
			
			if(CurrentAssault != None && ! CurrentAssault.bRaidCompleted && ! CurrentAssault.bRaidCanceled && CurrentAssault.iStartingAttackers >= OutpostManager.iMaxAttackersForAssault)
				Warning_YourSquadIsFullUntilAfterAssault.Show()
				
				return false
			else
				bool bAdded = AddActorToSquad(akActorRef, aiSquadIndex)
				
				if(CurrentAssault != None)
					CurrentAssault.iStartingAttackers += 1
				endif
				
				return bAdded
			endif
		endif
	else
		Warning_YourSquadIsFull.Show()
	endif
	
	return false
EndFunction


Bool Function AddActorToSquad(Actor akActorRef, Int aiSquadIndex, Bool abNPCAcknowledge = true)
	if(aiSquadIndex >= Squads.Length)
		return false
	endif
	
	if(akActorRef.IsDead())
		return false
	endif
	
	bPlayerHasUsedPersonalGuards = true
	RegisterForMenuOpenCloseEvent("LevelUpMenu")
	
	if(Squads[aiSquadIndex].GetCount() == 0 || SquadFactionControlData == None || SquadFactionControlData.Length <= aiSquadIndex)
		UpdateSquadFaction(aiSquadIndex, SoldierManager.GetFactionControlDataFromActor(akActorRef))
	endif
	
	if(iActiveSquadIndex < 0 || Squads[iActiveSquadIndex].GetCount() == 0)
		ActivateSquad(aiSquadIndex)
	endif
	
	RegisterForRemoteEvent(akActorRef, "OnDeath")
	
	; If squad is active, clear class and remove from outpost
	if(aiSquadIndex == iActiveSquadIndex)
		WorkshopScript akOutpostRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		
		if(akOutpostRef)
			akActorRef.SetValue(LastKnownOutpostID, akOutpostRef.GetWorkshopID())
			SoldierManager.ChangeNPCClass(akActorRef, iNPCType_PersonalGuard, akOutpostRef)
		endif
		
		; Make actor vulnerable
		if(Settings_PersonalSquadIsMortal.GetValueInt() == 1)
			akActorRef.SetProtected(false)
		endif
	endif
	
	; Add to squad
	akActorRef.AddPerk(PersonalGuardInspirationalTieIn)
	Squads[aiSquadIndex].AddRef(akActorRef)
	akActorRef.SetPlayerTeammate(abTeammate = true, abCanDoFavor = true, abGivePlayerXP = true)
	akActorRef.IgnoreFriendlyHits(true)
	
	if(Settings_PersonalSquadConsumesAmmo.GetValueInt() == 0)
		akActorRef.AddKeyword(TeammateDontUseAmmoKeyword)
	else
		akActorRef.RemoveKeyword(TeammateDontUseAmmoKeyword)
	endif	
	
	if(abNPCAcknowledge)
		; Have NPC give a visual/spoken acknowledgment
		Idle ConfirmIdle = SquadFactionControlData[aiSquadIndex].OverrideSalute
		
		if(ConfirmIdle == None)
			Race thisRace = akActorRef.GetRace()
			if(thisRace == HumanRace || thisRace == GhoulRace)
				ConfirmIdle = SaluteIdle
			endif
		endif
		
		if(ConfirmIdle != None && ! akActorRef.IsInPowerArmor())
			akActorRef.PlayIdle(ConfirmIdle)
		endif
		
		akActorRef.SayCustom(WorkshopParentAssignConfirmTopicType)
	endif
	
	akActorRef.EvaluatePackage()
	
	; Make sure player's XP multiplier is always up to date
	UpdatePlayerXPMultiplier()
	
	return true
EndFunction


Function RemoveActorFromSquad(Actor akActorRef, Int aiSquadIndex, WorkshopScript akSendToOutpost = None)
	if( ! akActorRef.IsDead())
		WorkshopScript previousOutpost = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		SendSquadActorHome(akActorRef, aiSquadIndex, previousOutpost)
	endif
	
	UnregisterForRemoteEvent(akActorRef, "OnDeath")
	Squads[aiSquadIndex].RemoveRef(akActorRef)
	akActorRef.IgnoreFriendlyHits(false)
	
	; Make sure player's XP multiplier is always up to date
	UpdatePlayerXPMultiplier()
	
	; Check if we need to clear this squad faction data
	if(Squads[aiSquadIndex].GetCount() == 0)
		UpdateSquadFaction(aiSquadIndex, None)
	endif
EndFunction


Function SendSquadActorHome(Actor akActorRef, Int aiSquadIndex, WorkshopScript akSendToOutpost = None)
	if(akSendToOutpost == None)
		; None chosen, make player choose
			; Prompt player with list of settlements under this faction's control
		Location ChosenLocation = AskPlayerToChooseFactionOutpost(SquadFactionControlData[aiSquadIndex])
			
		if(ChosenLocation)
			akSendToOutpost = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		endif
	endif
		
	WorkshopScript previousOutpost = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if(akSendToOutpost && ( ! previousOutpost || previousOutpost != akSendToOutpost))
		SoldierManager.AddActorToOutpost(akActorRef, akSendToOutpost)
	endif
	
	; Check if an Assault was in progress, in which case it's assumed they are part of it
	ActiveAssault CurrentAssault = GetActiveAssault(SquadFactionControlData[aiSquadIndex])
	
	if(CurrentAssault != None && ! CurrentAssault.bRaidCompleted && ! CurrentAssault.bRaidCanceled)
		WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(CurrentAssault.iReserveID) as WorkshopFramework:AssaultSettlement
		
		if(asAssault)
			; Add to last faction - this would normally occur for personal guards when raid started, but they are now no longer a personal guard
			asAssault.AttackerFactionAlias.AddRef(akActorRef)
			
			; Add them to raiding party so they are teleported home after
			CurrentAssault.RaidingParty.AddRef(akActorRef)
			
			; Teleport to the action once out of sight from player
			RegisterForDetectionLOSLost(PlayerRef, akActorRef)
		endif
	endif
	
	UnregisterForRemoteEvent(akActorRef, "OnKill")
	akActorRef.SetProtected(true)
	akActorRef.RemoveKeyword(TeammateDontUseAmmoKeyword)
	akActorRef.SetPlayerTeammate(abTeammate = false, abCanDoFavor = false, abGivePlayerXP = false)
	akActorRef.EvaluatePackage()
	
	SoldierManager.ChangeNPCClass(akActorRef, iNPCType_Warrior, akSendToOutpost)
	
	; Make sure player's XP multiplier is always up to date
	UpdatePlayerXPMultiplier()
EndFunction


Location Function AskPlayerToChooseFactionOutpost(SimSettlements:FactionControlData aFactionControlData)
	SoldierManager.ConfigureSettlementSelectFilter(abIncludeOutposts = true, abIncludeVassals = false, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = aFactionControlData) 
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostWorkshopKeywordFormlist)
	
	SoldierManager.ClearSettlementSelectFilter()
	
	return ChosenLocation
EndFunction


Int Function GetSquadIndexFromActor(Actor akActorRef)
	int i = 0
	while(i < Squads.Length)
		if(Squads[i].Find(akActorRef) >= 0)
			return i
		endif
		
		i += 1
	endWhile
	
	return -1 ; No squad
EndFunction


ActiveAssault Function GetActiveAssault(SimSettlements:FactionControlData aControlData)
	if(aControlData == None)
		return None
	endif
	
	int iAssaultIndex = OutpostManager.ActiveAssaults.FindStruct("AttackingFactionData", aControlData)
	
	if(iAssaultIndex >= 0)
		return OutpostManager.ActiveAssaults[iAssaultIndex]
	endif
	
	return None
EndFunction


int iLastSquadMemberReceivedLoot = 0

Function DistributeLoot()
	if(Squads == None || Squads.Length == 0 || iActiveSquadIndex < 0)
		return
	endif
	
	int iSquadSize = Squads[iActiveSquadIndex].GetCount()
	if(iSquadSize > 0)
		Ammo[] SquadAmmoTypes = new Ammo[Squads[iActiveSquadIndex].GetCount()]
		
		int i = 0
		while(i < iSquadSize)
			Actor thisActor = Squads[iActiveSquadIndex].GetAt(i) as Actor
			
			if(Settings_PersonalSquadAutoLootsAmmo.GetValue() == 1)
				SquadAmmoTypes.Add(thisActor.GetEquippedWeapon().GetAmmo())
			endif
			
			i += 1
		endWhile
		
		i = 0
		while(i < RecentlyKilledByPersonalSquad.GetCount())
			ObjectReference thisBody = RecentlyKilledByPersonalSquad.GetAt(i)
			
			if(Settings_PersonalSquadAutoLootsAmmo.GetValue() == 1)
				if(thisBody.GetItemCount(ObjectTypeAmmo) > 0)
					int jStart = iLastSquadMemberReceivedLoot + 1
					if(jStart >= Squads[iActiveSquadIndex].GetCount())
						jStart = 0
					endif
					
					int j = jStart
					Bool bLooped = false
					while(j < SquadAmmoTypes.Length && ( ! bLooped || j < jStart))
						if(SquadAmmoTypes[j] != None)
							if(thisBody.GetItemCount(SquadAmmoTypes[j]) > 0)
								thisBody.RemoveItem(SquadAmmoTypes[j], -1, akOtherContainer = Squads[iActiveSquadIndex].GetAt(j))
								
								iLastSquadMemberReceivedLoot = j
							endif
						endif
						
						j += 1
						
						if(jStart > 0 && j >= SquadAmmoTypes.Length) ; loop back around
							j = 0
							bLooped = true
						endif
					endWhile
					
					; Any remaining ammo, just give to same guy since it's useless to them we won't count this against them
					if(thisBody.GetItemCount(ObjectTypeAmmo) > 0)
						thisBody.RemoveItem(ObjectTypeAmmo, -1, akOtherContainer = Squads[iActiveSquadIndex].GetAt(iLastSquadMemberReceivedLoot))
					endif
				endif
			endif
			
			if(Settings_PersonalSquadAutoLootsChems.GetValue() == 1)
				if(thisBody.GetItemCount(ObjectTypeChem) > 0 || thisBody.GetItemCount(ObjectTypeStimpak) > 0)
					int iGiveToIndex = iLastSquadMemberReceivedLoot + 1
					if(iGiveToIndex >= Squads[iActiveSquadIndex].GetCount())
						iGiveToIndex = 0
					endif
					
					Actor thisActor = Squads[iActiveSquadIndex].GetAt(iGiveToIndex) as Actor
					;ModTraceCustom(sConquerorLog, "Looting chems from " + thisBody + " and giving to " + thisActor + ".")
					thisBody.RemoveItem(ObjectTypeChem, -1, akOtherContainer = thisActor)
					thisBody.RemoveItem(ObjectTypeStimpak, -1, akOtherContainer = thisActor)
					iLastSquadMemberReceivedLoot = iGiveToIndex
				endif
			endif
			
			if(Settings_PersonalSquadAutoLootsGrenades.GetValue() == 1)
				thisBody.RemoveItem(NonEquippableGrenadesList, -1)
				
				if(thisBody.GetItemCount(ObjectTypeGrenade) > 0)
					int iGiveToIndex = iLastSquadMemberReceivedLoot + 1
					if(iGiveToIndex >= Squads[iActiveSquadIndex].GetCount())
						iGiveToIndex = 0
					endif
					
					Actor thisActor = Squads[iActiveSquadIndex].GetAt(iGiveToIndex) as Actor
					;ModTraceCustom(sConquerorLog, "Looting grenades from " + thisBody + " and giving to " + thisActor + ".")
					
					thisBody.RemoveItem(ObjectTypeGrenade, -1, akOtherContainer = thisActor)
					iLastSquadMemberReceivedLoot = iGiveToIndex
				endif
			endif
			
			if(Settings_PersonalSquadAutoLootsCaps.GetValue() == 1)
				if(thisBody.GetItemCount(Caps001) > 0)
					int iGiveToIndex = iLastSquadMemberReceivedLoot + 1
					if(iGiveToIndex >= Squads[iActiveSquadIndex].GetCount())
						iGiveToIndex = 0
					endif
					
					Actor thisActor = Squads[iActiveSquadIndex].GetAt(iGiveToIndex) as Actor
					;ModTraceCustom(sConquerorLog, "Looting caps from " + thisBody + " and giving to " + thisActor + ".")
					
					thisBody.RemoveItem(Caps001, -1, akOtherContainer = thisActor)
					iLastSquadMemberReceivedLoot = iGiveToIndex				
				endif
			endif
			
			i += 1
		endWhile		
	endif
	
	RecentlyKilledByPersonalSquad.RemoveAll()
EndFunction


Function CheckForNewSlots(Bool abPostLevelUp = true)
	if( ! bPlayerHasUsedPersonalGuards)
		return
	endif
	
	int iTotalSlots = GetMaxSquadSize()
	
	
	if( ! bNotifiedAboutInspirationRank03 && PlayerRef.HasPerk(Inspirational03))
		bNotifiedAboutInspirationRank03 = true
		bNotifiedAboutInspirationRank02 = true
		bNotifiedAboutInspirationRank01 = true
		ConquerorUnlockSound.Play(PlayerRef)
		UnlockMessage_InspirationalSlot.Show(iTotalSlots as Float)
	elseif( ! bNotifiedAboutInspirationRank02 && PlayerRef.HasPerk(Inspirational02))
		bNotifiedAboutInspirationRank02 = true
		bNotifiedAboutInspirationRank01 = true
		ConquerorUnlockSound.Play(PlayerRef)
		UnlockMessage_InspirationalSlot.Show(iTotalSlots as Float)
	elseif( ! bNotifiedAboutInspirationRank01 && PlayerRef.HasPerk(Inspirational01))
		bNotifiedAboutInspirationRank01 = true
		ConquerorUnlockSound.Play(PlayerRef)
		UnlockMessage_InspirationalSlot.Show(iTotalSlots as Float)	
	endif
	
	if(abPostLevelUp)
		Float fPlayerLevel = PlayerRef.GetLevel() as Float
		Float fDividedBy10 = fPlayerLevel/10.0
		Float iLevelSlot = Math.Floor(fPlayerLevel/10.0)
		if(iLevelSlot == fDividedBy10)
			; Player's level is evenly divisible by 10
			if(bNotifiedAboutLevelSlotGain == None || bNotifiedAboutLevelSlotGain.Length == 0)
				bNotifiedAboutLevelSlotGain = new Bool[0]
			endif
			
			if(bNotifiedAboutLevelSlotGain.Length < iLevelSlot)
				while(bNotifiedAboutLevelSlotGain.Length < iLevelSlot)
					bNotifiedAboutLevelSlotGain.Add(true)
				endWhile
				
				ConquerorUnlockSound.Play(PlayerRef)
				UnlockMessage_EveryXLevelsSlot.Show(iTotalSlots as Float)
			endif
		endif
	endif
EndFunction


; ============================
; Squad Command Options
; ============================

Function EnterActiveSquadCommandMode(Bool abSimple = true)
	EnterSquadCommandMode(iActiveSquadIndex, abSimple)
EndFunction

Function Hotkey_EnterActiveSquadCommandModeSimple()
	EnterSquadCommandMode(iActiveSquadIndex, abSimple = true)
EndFunction

Function Hotkey_RallyActiveSquadToPlayer()
	RallyToPlayer(iActiveSquadIndex)
EndFunction

Function Hotkey_ActiveSquadHoldPosition()
	if(Settings_VoiceSquadCommands.GetValueInt() == 1)
		PlayerRef.SayCustom(GetVoiceCommandKeyword(iCommand_HoldPosition, SquadFactionControlData[iActiveSquadIndex]))
	endif
	IssueSquadCommand(iActiveSquadIndex, iCommand_HoldPosition)
EndFunction

Function Hotkey_ShowSquadCommandMenu()
	ShowSquadCommandMenu()
EndFunction

Function RallyToPlayer(Int aiSquadIndex)
	; Setup target for them to run to | TODO: If Queue system available, we might want to target something other than TargetAlias_Command01
	ObjectReference kCommand01TargetRef = TargetAlias_Command01[aiSquadIndex].GetRef()
	
	if(kCommand01TargetRef == None)
		kCommand01TargetRef = PlayerRef.PlaceAtMe(CommandTargetForm) ; TODO - Possible solution, make this a special scripted item, and set a property on it with the CommandMe array and let it run the scripts to monitor for all NPCs to get close and then mark the command as finished
	else
		kCommand01TargetRef.MoveTo(PlayerRef)
	endif
	
	TargetAlias_Command01[aiSquadIndex].ForceRefTo(kCommand01TargetRef)
	TargetAlias_CommandsForNonConquerorFollowers[0].ForceRefTo(kCommand01TargetRef)
	IssueSquadCommand(aiSquadIndex, iCommand_SetFollowAfterCommand, 1)
	if(Settings_VoiceSquadCommands.GetValueInt() == 1)
		PlayerRef.SayCustom(GetVoiceCommandKeyword(iCommand_SetFollowAfterCommand, SquadFactionControlData[iActiveSquadIndex]))
	endif
	IssueSquadCommand(aiSquadIndex, iCommand_MoveToTarget)
EndFunction


Function ShowSquadCommandMenu()
	; TODO - When we add support for multiple squads, configure a series of aliases so we can add the active one here
	ActiveSquadName.ForceRefTo(PersonalGuardsNameHolder.GetRef())
	
	if(Settings_ApplySquadCommandsToCompanions.GetValueInt() == 1)
		TextReplacementTarget_AndCompanionsOrBlank.ForceRefTo(TextReplacement_AndCompanions.GetRef())
	else
		TextReplacementTarget_AndCompanionsOrBlank.ForceRefTo(TextReplacement_Blank.GetRef())
	endif
	
	int iConfirm = Menu_SquadCommand.Show()
	Bool bReshowMenu = false
	
	if(iConfirm == 0)
		; Rally To Me - Turn follow back on and issue a move command to player position
		RallyToPlayer(iActiveSquadIndex)
	elseif(iConfirm == 1)
		if(Settings_VoiceSquadCommands.GetValueInt() == 1)
			PlayerRef.SayCustom(GetVoiceCommandKeyword(iCommand_HoldPosition, SquadFactionControlData[iActiveSquadIndex]))
		endif
	
		IssueSquadCommand(iActiveSquadIndex, iCommand_HoldPosition)
	elseif(iConfirm == 2)
		; Issue a rally and then teleport
		RallyToPlayer(iActiveSquadIndex)
		; Teleport to player if not in combat
		TeleportSquadToPlayer(iActiveSquadIndex)
	elseif(iConfirm == 3)
		; Follow after commands = false, set to true
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetFollowAfterCommand, 1)
		bReshowMenu = true
	elseif(iConfirm == 4)
		; Follow after commands = true, set to false
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetFollowAfterCommand, 0)
		bReshowMenu = true
	elseif(iConfirm == 5)
		; Follow Distance is Near, Set to Medium
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetFollowDistance, 1)
		bReshowMenu = true
	elseif(iConfirm == 6)
		; Follow Distance is Medium, Set to Far
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetFollowDistance, 2)
		bReshowMenu = true
	elseif(iConfirm == 7)
		; Follow Distance is Far, Set to Near
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetFollowDistance, 0)
		bReshowMenu = true
	elseif(iConfirm == 8)
		; Aggression is Unaggressive and Ignore Combat, Set to Unagressive
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetAggression, 1)
		bReshowMenu = true
	elseif(iConfirm == 9)
		; Aggression is Unaggressive, Set to Agressive
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetAggression, 2)
		bReshowMenu = true
	elseif(iConfirm == 10)
		; Aggression is Aggressive, Set to Unagressive and Ignore Combat
		IssueSquadCommand(iActiveSquadIndex, iCommand_SetAggression, 0)
		bReshowMenu = true
	else
		; Cancel
	endif
	
	if(bReshowMenu)
		Var[] kArgs = new Var[0]
		CallFunctionNoWait("ShowSquadCommandMenu", kArgs)
	endif
EndFunction


Function EnterSquadCommandMode(Int aiSquadIndex, Bool abSimple = true)
	; Simple will use the vanilla Fallout 4 Command system - in the future we'll add an advanced mode which will put the player into an XCOM like perspective
	Actor thisActor = CommandDummyActor.GetActorRef()
	
	; NOTE: Leaving old code in, but after finding SetDoingFavor we don't actually need 
	;Float fPlayerAngle = PlayerRef.GetAngleZ()
	;Float fDistanceInFront = 200.0
	;Float fX = Math.Sin(fPlayerAngle) * fDistanceInFront
	;Float fY = Math.Cos(fPlayerAngle) * fDistanceInFront
	
	RegisterForRemoteEvent(thisActor, "OnCommandModeGiveCommand")
		;thisActor.MoveTo(PlayerRef, fX, fY)
	thisActor.SetCanDoCommand(true)
		;thisActor.MoveTo(PlayerRef, fX, fY) ; After our command dummy is first moved close to the player from another cell, he seems to ignore SetCommandState unless we move him a second time here
		;Utility.Wait(0.1)
	thisActor.SetDoingFavor(true, false)
	thisActor.SetCommandState(true)
		;Utility.Wait(0.1)
		;thisActor.MoveTo(PlayerRef, -1 * fX, - 1 * fY, 500.0) ; Hide the NPC behind and above the player
EndFunction


Function UpdateNonConquerorFollowerCommands()
	; To be called when that option is changed
	Bool bCommandsDisabled = (Settings_ApplySquadCommandsToCompanions.GetValueInt() == 0) as Bool
	
	if(bCommandsDisabled)
		; Restore all to default
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_SetAggression, aiCommandValue = 2)
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_SetFollowDistance, aiCommandValue = 1)
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_MoveToTarget)
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_SetFollowAfterCommand, aiCommandValue = 0)
	else
		; Match current squad
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_SetAggression, aiCommandValue = gSquadOrders_Aggression[iActiveSquadIndex].GetValueInt())
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_SetFollowDistance, aiCommandValue = gSquadOrders_FollowDistance[iActiveSquadIndex].GetValueInt())
		IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_SetFollowAfterCommand, aiCommandValue = gSquadOrders_FollowAfterCommand[iActiveSquadIndex].GetValueInt())
		
		if(gSquadOrders_Movement[iActiveSquadIndex].GetValueInt() == 1)
			IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_MoveToTarget)
		else
			IssueSquadCommand(aiSquadIndex = -1, aiCommandID = iCommand_HoldPosition)
		endif
	endif
EndFunction


Actor[] Function GetSquadActors(Int aiSquadIndex, Bool abClearPreviousCommands = false)
	Actor[] CommandMe = new Actor[0]
	Bool bAllFollowers = (Settings_ApplySquadCommandsToCompanions.GetValueInt() == 1 && aiSquadIndex >= 0) as Bool
	
	if(aiSquadIndex >= 0)
		int i = 0
		while(i < Squads[aiSquadIndex].GetCount())
			Actor thisActor = Squads[aiSquadIndex].GetAt(i) as Actor
			if(abClearPreviousCommands)
				thisActor.SetValue(Command01StatusAV, 0.0)
			endif
			
			CommandMe.Add(thisActor)
			
			i += 1
		endWhile
	endif
	
	if(bAllFollowers)
		int i = 0
		while(i < NonConquerorFollowers.GetCount())
			Actor thisActor = NonConquerorFollowers.GetAt(i) as Actor
			if(abClearPreviousCommands)
				thisActor.SetValue(Command01StatusAV, 0.0)
			endif
			
			CommandMe.Add(thisActor)
			
			i += 1
		endWhile
		
		; Try and grab any atypical followers
		Actor[] PlayerFollowers = Game.GetPlayerFollowers()
		
		i = 0
		while(i < PlayerFollowers.Length)
			if(CommandMe.Find(PlayerFollowers[i]) < 0)
				CommandMe.Add(PlayerFollowers[i])
				
				if(abClearPreviousCommands)
					PlayerFollowers[i].SetValue(Command01StatusAV, 0.0)
				endif
			endif
			
			i += 1
		endWhile
	elseif(aiSquadIndex == -1)
		int i = 0
		while(i < NonConquerorFollowers.GetCount())
			Actor thisActor = NonConquerorFollowers.GetAt(i) as Actor
			if(abClearPreviousCommands)
				thisActor.SetValue(Command01StatusAV, 0.0)
			endif
			
			CommandMe.Add(thisActor)
			
			i += 1
		endWhile
	endif
	
	return CommandMe
EndFunction

Function IssueSquadCommand(Int aiSquadIndex, Int aiCommandID, Int aiCommandValue = 0)
	Actor[] CommandMe = GetSquadActors(aiSquadIndex, abClearPreviousCommands = true)
	Bool bCommandFollowers = ((Settings_ApplySquadCommandsToCompanions.GetValueInt() == 1 && aiSquadIndex >= 0) || aiSquadIndex == -1) as Bool
	
	if(aiCommandID == iCommand_MoveToTarget)
		iActiveSquad_Movement = 1
		; TODO - Add support for queuing commands. Once we do that, we'll need to accept a "abQueue" argument to decide if we should queue by looking for the next available command for the group that isn't queued instead of our just reusing 01 each time below. And if the abQueue is false, we should clear out previous commands as the player wants it NOW.
			
		if(gSquadOrders_FollowAfterCommand[aiSquadIndex].GetValueInt() == 1)
			int i = 0
			while(i < CommandMe.Length)
				CommandMe[i].FollowerFollow()
				
				i += 1
			endWhile
		endif
		
		gSquadOrders_Movement[aiSquadIndex].SetValueInt(1)
		gSquadOrders_Command01[aiSquadIndex].SetValueInt(iCommandState_Queued)
		
		if(bCommandFollowers)
			gSquadOrders_NonConquerorFollowers_Movement.SetValueInt(1)
			gSquadOrders_NonConquerorFollowers_Command01.SetValueInt(iCommandState_Queued)			
		endif
	elseif(aiCommandID == iCommand_AttackTarget)
		iActiveSquad_Movement = 1
		Bool bFollowAfterCommand = (gSquadOrders_FollowAfterCommand[aiSquadIndex].GetValueInt() == 1) as Bool
		int i = 0
		while(i < CommandMe.Length)
			if(bFollowAfterCommand)
				CommandMe[i].FollowerFollow()
			endif
			
			CommandMe[i].StartCombat(TargetAlias_Command01[aiSquadIndex].GetActorRef())
			
			i += 1
		endWhile		
		
		gSquadOrders_Movement[aiSquadIndex].SetValueInt(1)
		gSquadOrders_Command01[aiSquadIndex].SetValueInt(iCommandState_Queued)
		
		if(bCommandFollowers)
			gSquadOrders_NonConquerorFollowers_Movement.SetValueInt(1)
			gSquadOrders_NonConquerorFollowers_Command01.SetValueInt(iCommandState_Queued)			
		endif
	elseif(aiCommandID == iCommand_HoldPosition)
		iActiveSquad_Movement = 0
		TargetAlias_Command01[aiSquadIndex].Clear()		; TEMPORARY UNTIL WE ADD QUEUE system
		
		gSquadOrders_Movement[aiSquadIndex].SetValueInt(0)
		gSquadOrders_Command01[aiSquadIndex].SetValueInt(iCommandState_Cleared)
		
		if(bCommandFollowers)
			gSquadOrders_NonConquerorFollowers_Movement.SetValueInt(0)
			gSquadOrders_NonConquerorFollowers_Command01.SetValueInt(iCommandState_Cleared)	
		endif
		
		int i = 0
		while(i < CommandMe.Length)
			CommandMe[i].FollowerWait()
			
			i += 1
		endWhile
	elseif(aiCommandID == iCommand_SetFollowDistance)
		iActiveSquad_FollowDistance = aiCommandValue
		gSquadOrders_FollowDistance[aiSquadIndex].SetValueInt(aiCommandValue)
		
		if(bCommandFollowers)
			gSquadOrders_NonConquerorFollowers_FollowDistance.SetValueInt(aiCommandValue)
		endif
		
		int i = 0
		while(i < CommandMe.Length)
			Actor thisActor = CommandMe[i]
			
			if(aiCommandValue == 0)
				thisActor.FollowerSetDistanceNear()
			elseif(aiCommandValue == 1)
				thisActor.FollowerSetDistanceMedium()
			elseif(aiCommandValue == 2)
				thisActor.FollowerSetDistanceFar()
			endif
			
			i += 1
		endWhile
	elseif(aiCommandID == iCommand_SetAggression)
		iActiveSquad_Aggression = aiCommandValue
		gSquadOrders_Aggression[aiSquadIndex].SetValueInt(aiCommandValue)
		
		if(bCommandFollowers)
			gSquadOrders_NonConquerorFollowers_Aggression.SetValueInt(aiCommandValue)
		endif
		
		int i = 0
		while(i < CommandMe.Length)
			Actor thisActor = CommandMe[i]
			
			if(aiCommandValue == 0)
				thisActor.SetValue(Game.GetAggressionAV(), 0)
			elseif(aiCommandValue == 1)
				thisActor.SetValue(Game.GetAggressionAV(), 0)
			elseif(aiCommandValue == 2)
				thisActor.SetValue(Game.GetAggressionAV(), 1)
			endif
			
			i += 1
		endWhile
	elseif(aiCommandID == iCommand_SetFollowAfterCommand)
		iActiveSquad_FollowAfterCommands = aiCommandValue
		gSquadOrders_FollowAfterCommand[aiSquadIndex].SetValueInt(aiCommandValue)
		
		if(bCommandFollowers)
			gSquadOrders_NonConquerorFollowers_FollowAfterCommand.SetValueInt(aiCommandValue)
		endif
		
		int i = 0
		while(i < CommandMe.Length)
			Actor thisActor = CommandMe[i]
			
			if(aiCommandValue == 1)
				thisActor.FollowerFollow()
			else
				thisActor.FollowerWait()
			endif
			
			i += 1
		endWhile
	endif
	
	int i = 0
	while(i < CommandMe.Length)
		Actor thisActor = CommandMe[i]
		
		thisActor.EvaluatePackage(true)
		
		i += 1
	endWhile
EndFunction


Function TeleportSquadToPlayer(Int aiSquadIndex)
	bool bNoneInCombat = false
	if( ! PlayerRef.IsInCombat())
		bNoneInCombat = true
		Actor[] SquadActors = GetSquadActors(aiSquadIndex, abClearPreviousCommands = true)
		
		int i = 0
		
		while(i < SquadActors.Length && bNoneInCombat)
			if(SquadActors[i].IsInCombat())
				bNoneInCombat = false
			endif
			
			i += 1
		endWhile
		
		if(bNoneInCombat)
			Float fPlayerAngle = PlayerRef.GetAngleZ()
			Float fDistanceInFront = -200.0 ; Negative = behind
			Float fX = Math.Sin(fPlayerAngle) * fDistanceInFront
			Float fY = Math.Cos(fPlayerAngle) * fDistanceInFront
				
			i = 0
			while(i < SquadActors.Length)
				SquadActors[i].MoveTo(PlayerRef, fX, fY)
				SquadActors[i].MoveToNearestNavmeshLocation()
				
				
				i += 1
			endWhile
		endif
	endif
	
	if( ! bNoneInCombat)
		CannotTeleportDuringCombat.Show()
	endif
EndFunction

Keyword Function GetVoiceCommandKeyword(Int aiCommandID, SimSettlements:FactionControlData aFactionControlData)
	if(aiCommandID == iCommand_AttackTarget)
		if(aFactionControlData.OverrideVoiceCommand_Attack != None)
			return aFactionControlData.OverrideVoiceCommand_Attack
		else
			return VoiceCommand_Attack
		endif
	elseif(aiCommandID == iCommand_HoldPosition)
		if(aFactionControlData.OverrideVoiceCommand_Hold != None)
			return aFactionControlData.OverrideVoiceCommand_Hold
		else
			return VoiceCommand_Hold
		endif
	elseif(aiCommandID == iCommand_MoveToTarget)
		if(aFactionControlData.OverrideVoiceCommand_Move != None)
			return aFactionControlData.OverrideVoiceCommand_Move
		else
			return VoiceCommand_Move
		endif
	elseif(aiCommandID == iCommand_SetFollowAfterCommand)
		if(aFactionControlData.OverrideVoiceCommand_Follow != None)
			return aFactionControlData.OverrideVoiceCommand_Follow
		else
			return VoiceCommand_Follow
		endif
	endif
	
	return None
EndFunction

; ============================
; XP Functions - Intentionally differing from SoldierManager in case we want to alter the way this system works
; ============================
int iPlayerLevel

Float Function GetExperienceBase()
	return fBaseXP
EndFunction


Float Function GetLevelXPRequired(Actor akSoldier)
	Float fSoldierRank = akSoldier.GetValue(SoldierLevel)
	Int iGameLevel = akSoldier.GetLevel()
	
	; Using a linear function that is the equivalent of killing iEquivalentLevelKillsPerRank soldiers of equal level alone, may switch to more typical exponential function in the future.
	Float fXPRequired = 0.0
	int i = fSoldierRank as Int
	while(i >= 0)
		fXPRequired += GetXPRequiredToRankUp(i, iGameLevel)
	
		i -= 1
	endWhile
	
	return fXPRequired
EndFunction


Float Function GetXPRequiredToRankUp(Int aiCurrentRank, Int aiNPCGameLevel)
	;return GetExperienceBase() * ((aiCurrentRank*iRankLevelEquivalent) + aiNPCGameLevel) * iEquivalentLevelKillsPerRank
	
	; Trying Bethesda's level formula of 75x + 125
	Int iCalculatedLevel = (aiCurrentRank*iRankLevelEquivalent) + aiNPCGameLevel
	return Math.Max(200.0, ((iCalculatedLevel * 75) + 125) as Float)
EndFunction


Float Function GetExperienceModifier(Actor akSoldier, Actor akEnemy)
	; Enemy levels are based on the vanilla game's levels, whereas Soldier Levels are our internal system
	; Ours are going to be based roughly on 10 vanilla levels each, with the Xp modified based on difficulty of the opponent relative to that. So if our soldier is level 2, and the enemy is level 10, that would be the equivalent of a level 20 versus a level 10, so they would only gain half experience. We'll place an upper and lower limit on this to avoid excess or inconsequential gains.
	
	Float fSoldierLevel = akSoldier.GetLevel() as Float + (akSoldier.GetValue(SoldierLevel)*10) ; Our levels are buffs that are worth approximately 10 levels of vanilla character buffs
	Float fEnemyLevel = akEnemy.GetLevel() as Float + (akEnemy.GetValue(SoldierLevel)*10) ; In case we apply our soldier buffs to enemy troops in the future
		; Scaling enemy level by difference to player, and averaging soldier level to player's level. This will reduce XP when fighting low level enemies, as well as high level enemies if the player is trying to bring the soldiers to areas with much higher level enemies
	Float fAdjustedEnemyLevel = ((fEnemyLevel/(iPlayerLevel as Float)) * fEnemyLevel)
	Float fAdjustedSoldierLevel = (fSoldierLevel + (iPlayerLevel as Float))/2.0
	
	Float fMultiplier = fAdjustedEnemyLevel / fAdjustedSoldierLevel
		
	if(fMultiplier < fLevelDifferenceExperienceMultiplier_Min)
		fMultiplier = fLevelDifferenceExperienceMultiplier_Min
	elseif(fMultiplier > fLevelDifferenceExperienceMultiplier_Max)
		fMultiplier = fLevelDifferenceExperienceMultiplier_Max
	endif
	
	ModTraceCustom(sSquadXPLog, "===> Calculating modifier for solider " + akSoldier)
	ModTraceCustom(sSquadXPLog, "======> Level: " + fSoldierLevel + ", Enemy Level: " + fEnemyLevel)
	ModTraceCustom(sSquadXPLog, "======> Adjusted Level: " + fAdjustedSoldierLevel + ", Adjusted Enemy Level: " + fAdjustedEnemyLevel)
		
	return fMultiplier
endFunction


Function GiveExperience(Actor akKilledRef, Int aiSquadIndex)
	iPlayerLevel = PlayerRef.GetLevel()
	
	if(Squads[aiSquadIndex].GetCount() > 0)
		; Split XP by number of followers - so if player has a ton of NPCs from other systems, such as companions or the FCOM mod, their squad will get less XP
		
		; Let's not factor in follower count at all. 
		;	Imagine an MMO where if you played with your friends it was slower to level - that would be awful.
		;		Treat this the same way and just calculate multipliers for each individual instead 
		;int iTotalFollowers = Game.GetPlayerFollowers().Length
		
		Float fSameLevelXP = GetExperienceBase()
		
		ModTraceCustom(sSquadXPLog, "Distributing XP, Calculating Modifiers for a potential gain of: " + fSameLevelXP)
		int i = 0
		while(i < Squads[aiSquadIndex].GetCount())
			Actor thisActor = Squads[aiSquadIndex].GetAt(i) as Actor
			if( ! thisActor.HasKeyword(SpecialUnitKeyword) && thisActor.GetDistance(akKilledRef) < fBaseGainExperienceRange)
				Float fMultiplier = GetExperienceModifier(thisActor, akKilledRef)
				Float fRequiredXP = GetLevelXPRequired(thisActor)
				ModTraceCustom(sSquadXPLog, "======> Final Multiplier: " + fMultiplier + ", Results in Giving: " + Math.Max(1.0, (fSameLevelXP * fMultiplier)))
				
				thisActor.ModValue(SoldierXP, Math.Max(1.0, (fSameLevelXP * fMultiplier)))
				Float fCurrentXP = thisActor.GetValue(SoldierXP)
				
				ModTraceCustom(sSquadXPLog, "======> XP After Increase: " + fCurrentXP + ", Required XP to Next Rank: " + fRequiredXP)
				if(fCurrentXP >= fRequiredXP)
					SoldierManager.LevelUpSoldier(thisActor, SquadFactionControlData[aiSquadIndex])
				endif
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function UpdatePlayerXPMultiplier()
	Float fSquadSize = Squads[iActiveSquadIndex].GetCount() as Float
	Float fMultiplier =  -1.0 * (fSquadSize/(fSquadSize + 1.0))
	
	PlayerRef.SetValue(PlayerSquadXPMultiplier, fMultiplier)
EndFunction


Function EquipActiveSquadFromArmory(WorkshopScript akWorkshopRef)
	; Check that settlement matches squad faction
	SimSettlements:FactionControlData SettlementControlledBy = OutpostManager.GetFactionControlData(akWorkshopRef)
	
	if(SettlementControlledBy != None && SettlementControlledBy == SquadFactionControlData[iActiveSquadIndex])
		int iSquadCount = Squads[iActiveSquadIndex].GetCount()
		if(iSquadCount > 0)
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SquadFactionControlData[iActiveSquadIndex])
	
			if(thisFactionDataStore && (SoldierManager.Settings_SoldierNeedsRequirement.GetValueInt() == 0 || thisFactionDataStore.iProduction_Equipment >= thisFactionDataStore.iNeeds_Equipment))
				; Check for Armory
				Location WorkshopLocation = akWorkshopRef.myLocation
				Bool bHasL3Armory = WorkshopLocation.HasRefType(ArmoryL3)
				Bool bHasL2Armory = WorkshopLocation.HasRefType(ArmoryL2)
				Bool bHasL1Armory = WorkshopLocation.HasRefType(ArmoryL1)
				
				if(bHasL3Armory || bHasL2Armory || bHasL1Armory)
					Bool bArmoryUsed = false
					int i = 0
					while(i < iSquadCount)
						Actor thisActor = Squads[iActiveSquadIndex].GetAt(i) as Actor
						
						if( ! thisActor.HasKeyword(SpecialUnitKeyword))
							bArmoryUsed = true
							
							if(bHasL3Armory)
								; TODO - Prevent this from being spammed and loading them with grenades, etc
								SoldierManager.EquipSoldier(thisActor, akWorkshopRef, aiArmoryRating = 3)
							elseif(bHasL2Armory)
								SoldierManager.EquipSoldier(thisActor, akWorkshopRef, aiArmoryRating = 2)
							elseif(bHasL1Armory)
								SoldierManager.EquipSoldier(thisActor, akWorkshopRef, aiArmoryRating = 1)
							endif
						endif
						
						i += 1
					endWhile
					
					if(bArmoryUsed)
						PersonalGuardsUsingArmory.Show()
					endif
				endif
			endif
		endif
	endif
EndFunction