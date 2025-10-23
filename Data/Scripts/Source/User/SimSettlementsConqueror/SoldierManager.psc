; ---------------------------------------------
; SimSettlementsConqueror:SoldierManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:SoldierManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions
import SimSettlementsConqueror:DataStructures


CustomEvent PatrolAdded
CustomEvent PatrolRemoved
CustomEvent PlayerChangedNPCRole
CustomEvent SoldierRankUp
CustomEvent SoldierSpawned

; -------------------------------------------
; Consts
; -------------------------------------------

int iTimerID_Autoassignment = 101 Const
int Property iTimerID_Recruitment = 102 autoReadOnly
int iTimerID_SoldierMeeting = 103
int iTimerID_SoldierMeetingFade = 104
int iTimerID_FixSpecialUnits = 105
	
float fTimerLength_Autoassignment = 25.0 Const
float fTimerLength_Recruitment = 24.0 Const
float fTimerLength_SoldierMeetingFade = 1.5 Const
float fTimerLength_SoldierMeeting = 90.0 Const
float fTimerLength_FixSpecialUnits = 24.0 Const
	; Below are not consts but are used to ensure our gametime timers are correctly restarted if something cancels or causes them to fail to loop
Float fLastTimerStart_AutoAssignment = 0.0
Float fLastTimerStart_Recruitment = 0.0

String sConquerorLog = "Conqueror" Const

; Indexes of the NPCClasses array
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
int Property iNPCType_Synth = 12 autoReadOnly

; Level/XP Data
Float fLevelDifferenceExperienceMultiplier_Min = 0.25 Const
Float fLevelDifferenceExperienceMultiplier_Max = 2.5 Const
Float fBaseGainExperienceRange = 3000.0 Const ; Range from an NPC to get credit
Float fBaseCityLevelXPMultipler = 0.20 Const ; XP bump per level of city plan
Float fBaseTurretXPMultipler = 0.01 Const ; XP bump per enemy turret 
Float fBaseXP = 10.0 Const ; Multiplied by NPC level to determine XP value
Int Property iMaxSoldierLevel = 4 autoReadOnly
Int Property iMaxTrainedLevel_Base = 2 autoReadOnly
Int Function GetMaxTrainedLevel(Int aiWorkshopID)
	return iMaxTrainedLevel_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iMaxRankFromTrainingModifier
EndFunction
Float Property fBaseTrainingXPRateHourly = 0.00138 autoReadOnly ; Percent towards next level each hour .00138 = 30 days to rank up if the plot is L1 (will be multiplied by plot level so L3 plot takes 10 days)
Int Property iRankLevelEquivalent = 10 autoReadOnly ; Each of our ranks is worth this many levels
Int iEquivalentLevelKillsPerRank = 10 Const ; Number of effective kills a raider must have to get a rank based on shared experience with other NPCs nearby

; Recruitment data
int Property iRecruitmentCostBase = 100 autoReadOnly
Int Property iBaseMaxRecruitmentPerDay = 5 Auto Hidden Conditional ; In the future, introduce mechanics to alter this - perhaps use infamy and local control. Currently we are limiting this by faction, but might need to switch to limiting by outpost.


; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlementsConqueror:ResourceManager Property ResourceManager Auto Const Mandatory
	WorkshopFramework:AssaultManager Property AssaultManager Auto Const Mandatory
	SimSettlementsConqueror:WorkshopNPCGrabber[] Property WorkshopNPCGrabbers Auto Const Mandatory
	SimSettlements:RecruitmentManager Property RecruitmentManager Auto Const Mandatory
	WorkshopFramework:NPCManager Property NPCManager Auto Const Mandatory
	SimSettlementsConqueror:FactionManager Property FactionManager Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
	SimSettlementsConqueror:Quests:CombatManager Property CombatManager Auto Const Mandatory
	SimSettlements:CityPlanManager Property CityPlanManager Auto Const Mandatory
	SimSettlementsConqueror:SquadManager Property SquadManager Auto Const Mandatory
EndGroup

Group ActorValues
	ActorValue Property PopulationAV Auto Const Mandatory
	ActorValue Property SoldierXP Auto Const Mandatory
	ActorValue Property SoldierLevel Auto Const Mandatory
	ActorValue Property WorkshopResourceObject Auto Const Mandatory
	ActorValue Property SafetyAV Auto Const Mandatory
	ActorValue Property FactionIndexAV Auto Const Mandatory
	ActorValue Property LastTrainedAV Auto Const Mandatory
EndGroup

Group Aliases
	LocationAlias Property BlankNameLocation Auto Const Mandatory
	LocationAlias Property SoldierHomeLocation Auto Const Mandatory
	LocationAlias Property SoldierGuardLocation Auto Const Mandatory
	ReferenceAlias Property SoldierClassName Auto Const Mandatory
	ReferenceAlias Property SoldierRankName Auto Const Mandatory
	ReferenceAlias Property SoldierSquadName Auto Const Mandatory
	ReferenceAlias Property SafeSpawnPoint Auto Const Mandatory
	RefCollectionAlias Property PatrollingSoldiers Auto Const Mandatory
	RefCollectionAlias Property UnassignedResidentsInVassals Auto Const Mandatory
	RefCollectionAlias Property UnassignedResidentsInOutposts Auto Const Mandatory
	RefCollectionAlias Property UnassignedObjectsInVassals Auto Const Mandatory
	RefCollectionAlias Property UnassignedObjectsInOutposts Auto Const Mandatory
	
	RefCollectionAlias Property BodiesAwaitingScavengingL1 Auto Const Mandatory
	RefCollectionAlias Property BodiesAwaitingScavengingL2 Auto Const Mandatory
	RefCollectionAlias Property BodiesAwaitingScavengingL3 Auto Const Mandatory
	
	RefCollectionAlias Property Attackers_Rank5 Auto Const Mandatory ; 4.0.5
	{ Point to OutpostManager's alias of the same property name }
	
	RefCollectionAlias Property VirtualAttackers Auto Const Mandatory ; 4.0.7
	{ These attackers need to be cleaned up on unload after an attack is complete }
	
	ReferenceAlias Property WarriorPackage Auto Const Mandatory
	
	ReferenceAlias Property AssaultLeader Auto Const Mandatory
	ReferenceAlias Property ReinforcentFaction Auto Const Mandatory
	ReferenceAlias Property ConscriptName Auto Const Mandatory
	
	ReferenceAlias Property MeetingPoint Auto Const Mandatory
	RefCollectionAlias Property MeetingSoldiers Auto Const Mandatory
	
	RefCollectionAlias Property PermanentLeadership Auto Const Mandatory
EndGroup


Group Assets
	Perk Property SoldierManagementPerk Auto Const Mandatory
	Faction Property AssaultAttackingFaction Auto Const Mandatory
	Faction Property PlayableFaction Auto Const Mandatory
	Faction Property WorkshopDialogueFaction Auto Const Mandatory
	Faction Property WorkshopNPCFaction Auto Const Mandatory
	Faction Property PlayerAllyFaction Auto Const Mandatory
	Faction Property RobotFaction Auto Const Mandatory
	Faction Property DomesticAnimalFaction Auto Const Mandatory
	NPCClass[] Property NPCClasses Auto Const Mandatory
	GlobalTracking[] Property SoldierTracking Auto Const Mandatory ; 4.1.7
	Perk[] Property DefaultSoldierLevelPerks Auto Const Mandatory
	{ 4.0.5 - Default perks so that FactionPack authors don't have to worry about rebalancing }
	Spell Property FullHealSpell Auto Const Mandatory 
	Explosion Property LevelUpExplosion Auto Const Mandatory
	Sound Property LevelUpSound Auto Const Mandatory
	
	Form Property Stimpak Auto Const Mandatory
	Sound Property UseStimpakSound Auto Const Mandatory
	Idle Property Idle_1stPStimPakOnTarget Auto Const Mandatory
	Idle Property Idle_3rdPStimPakOnTarget Auto Const Mandatory
	Idle Property Idle_BleedoutStop Auto Const Mandatory
	Perk Property ApplyStimpaksPerk Auto Const Mandatory
	
	Idle Property SaluteIdle Auto Const Mandatory
	
	LeveledItem Property BattlefieldScavengersBonusItem Auto Const Mandatory
	
	Faction Property CaptiveFaction Auto Const Mandatory
	{ Vanilla CaptiveFaction }
	Faction Property PlayerFaction Auto Const Mandatory
	Form Property XMarkerHeading Auto Const Mandatory
	Sound[] Property SoldierMeetingSounds Auto Const Mandatory
	
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
EndGroup


Group Formlists
	Formlist Property ExcludeSettlementList Auto Const Mandatory
	Formlist Property WorkshopSettlementMenuExcludeList Auto Const Mandatory
	{ Same as on WorkshopParent }
	Formlist Property OutpostWorkshopKeywordFormlist Auto Const Mandatory
	{ List with our special keyword }
	Formlist Property VassalWorkshopKeywordFormlist Auto Const Mandatory
	{ List with our special keyword }
	Formlist Property OutpostOrVassalWorkshopKeywordFormlist Auto Const Mandatory
	{ List with our special keywords }
EndGroup


Group Globals
	GlobalVariable Property gMenu_ForceHideSoldierOptions Auto Const Mandatory
	GlobalVariable Property gMenu_WSPlusTracking Auto Const Mandatory
	GlobalVariable Property gMenu_ArmoryEquipValue Auto Const Mandatory
	GlobalVariable Property gMenu_CanBeInSquad Auto Const Mandatory
	GlobalVariable Property gMenu_IsInSquad Auto Const Mandatory
	GlobalVariable Property gMenu_IsInActiveSquad Auto Const Mandatory
	GlobalVariable Property gMenu_IsPatrolling Auto Const Mandatory
	GlobalVariable Property gMenu_ShowClassOption_Guard Auto Const Mandatory
	GlobalVariable Property gMenu_ShowClassOption_Patrol Auto Const Mandatory
	GlobalVariable Property gMenu_ShowClassOption_Warrior Auto Const Mandatory
	GlobalVariable Property gMenu_ShowClassOption_Worker Auto Const Mandatory
	GlobalVariable Property gMenu_CanOwnPowerArmor Auto Const Mandatory
	GlobalVariable Property gMenu_OwnsPowerArmor Auto Const Mandatory
	
	GlobalVariable Property gTransferMenu_Max Auto Const Mandatory
	
	GlobalVariable Property FirstSoldierLeveledUp Auto Const Mandatory
	GlobalVariable Property Settings_LevelUpEffects Auto Const Mandatory
	GlobalVariable Property Settings_ArmoryEquipment Auto Const Mandatory
	GlobalVariable Property Settings_ArmoryWeapons Auto Const Mandatory
	GlobalVariable Property Settings_ArmoryOutfits Auto Const Mandatory
	GlobalVariable Property Settings_DisallowNonFactionGuardsInVassals Auto Const Mandatory
	GlobalVariable Property Settings_LimitFactionToGuardsInVassals Auto Const Mandatory
	GlobalVariable Property Settings_SoldierNeedsRequirement Auto Const Mandatory
	GlobalVariable Property Settings_AutoChangeClassOnAssignment Auto Const Mandatory
	GlobalVariable Property Setting_FollowTownMeeting Auto Const Mandatory
	{ SimSettlements setting for town meeting gavel }
EndGroup


Group Keywords
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Keyword Property SpecialUnitKeyword Auto Const Mandatory
	Keyword Property LinkPatrolStart Auto Const Mandatory
	Keyword Property LinkPatrolEnd Auto Const Mandatory
	Keyword Property WorkshopLinkCaravanEnd Auto Const Mandatory
	Keyword Property DoNotEquipKeyword Auto Const Mandatory
	Keyword Property RecruitedTeammateKeyword Auto Const Mandatory
	Keyword Property WorkshopKeyword Auto Const Mandatory
	Keyword Property WorkshopLinkCenter Auto Const Mandatory
	Keyword Property WorkshopLinkHome Auto Const Mandatory
	Keyword Property WorkshopLinkSandbox Auto Const Mandatory	 
	Keyword Property ConquerorMechanicsOutpostKeyword Auto Const Mandatory
	{ Special keyword Conqueror uses to identify a settlement as using its raid mechanics, and not Nukaworld's. Used for things like showing the menu for transferring enslaved NPCs. }
	Keyword Property ConquerorMechanicsVassalKeyword Auto Const Mandatory
	{ Special keyword Conqueror uses to identify a settlement as using its raid mechanics, and not Nukaworld's. }
	Keyword Property ExcludeSettlementKeyword Auto Const Mandatory
	Keyword Property PlayerKnowsSettlement Auto Const Mandatory
	Keyword Property EventKeyword_GrabWorkshopNPCs Auto Const Mandatory
	Keyword Property ClassConfigured Auto Const Mandatory
	Keyword Property AllowThisEssentialToBeWarriorClass Auto Const Mandatory
	Keyword Property CaptiveKeyword Auto Const Mandatory
	Keyword Property LeadershipKeyword Auto Const Mandatory
	Keyword Property ActorTypeTurret Auto Const Mandatory
	Keyword Property VirtualUnitKeyword Auto Const Mandatory
	Keyword Property WorkshopAssignHome Auto Const Mandatory	
	Keyword Property WorkshopAssignHomePermanentActor Auto Const Mandatory		
	Keyword Property WorkshopLinkSpawn Auto Const Mandatory
	Keyword Property PlayerCanStimpakSoldierKeyword Auto Const Mandatory
	Keyword Property ProtectedStatusAddedKeyword Auto Const Mandatory
	Keyword[] Property ArmoryEquippedKeywords Auto Const Mandatory
	Keyword Property EncTypeLegendary Auto Const Mandatory
	Keyword Property MartialTypeKeyword Auto Const Mandatory
	Keyword Property ResidentialTypeKeyword Auto Const Mandatory
	Keyword Property RecreationalTypeKeyword Auto Const Mandatory 
	Keyword Property CommercialTypeKeyword Auto Const Mandatory
	Keyword Property IndustrialTypeKeyword Auto Const Mandatory
	Keyword Property AgriculturalTypeKeyword Auto Const Mandatory
	Keyword Property WorkshopGuardObject Auto Const Mandatory
	Keyword Property SleepFurnitureKeyword Auto Const Mandatory
	Keyword Property PlotSpawnedKeyword Auto Const Mandatory
	Keyword Property PrisonTypeKeyword Auto Const Mandatory
	Keyword Property CaptiveFurnitureKeyword Auto Const Mandatory
	Keyword Property WeaponTypeKeyword Auto Const Mandatory	

	Keyword Property AutoAssignedKeyword Auto Const Mandatory
	Keyword Property ConscriptedKeyword Auto Const Mandatory
	Keyword Property PlotType_TrainingYard Auto Const Mandatory
	Keyword Property WorkshopParentAssignConfirmTopicType Auto Const Mandatory
	
	Keyword Property WorkshopPlusActivationOverride Auto Const Mandatory
	{ HC_IgnoreAsFood keyword is used to prevent the alternate activation from WorkshopPlus from showing up on an NPC/Object }
	
	Keyword Property LinkPowerArmor Auto Const Mandatory
	Keyword Property NoPowerArmorUse Auto Const Mandatory
EndGroup


Group LocRefTypes
	LocationRefType Property BattlefieldScavengersL1 Auto Const Mandatory
	LocationRefType Property BattlefieldScavengersL2 Auto Const Mandatory
	LocationRefType Property BattlefieldScavengersL3 Auto Const Mandatory
	LocationRefType Property BossRefType Auto Const Mandatory
	LocationRefType Property SettlementLeaderRefType Auto Const Mandatory
	LocationRefType Property RecruitmentCenterL1 Auto Const Mandatory
	LocationRefType Property RecruitmentCenterL2 Auto Const Mandatory
	LocationRefType Property RecruitmentCenterL3 Auto Const Mandatory
	LocationRefType Property PrisonL1 Auto Const Mandatory
	LocationRefType Property PrisonL2 Auto Const Mandatory
	LocationRefType Property PrisonL3 Auto Const Mandatory
	LocationRefType Property CemeteryL1 Auto Const Mandatory
	LocationRefType Property CemeteryL2 Auto Const Mandatory
	LocationRefType Property CemeteryL3 Auto Const Mandatory
	LocationRefType Property TrainingYardL1 Auto Const Mandatory
	LocationRefType Property TrainingYardL2 Auto Const Mandatory
	LocationRefType Property TrainingYardL3 Auto Const Mandatory
	LocationRefType Property ArmoryL3 Auto Const Mandatory
	LocationRefType Property ArmoryL2 Auto Const Mandatory
	LocationRefType Property ArmoryL1 Auto Const Mandatory
EndGroup


Group Messages
	Message Property Menu_Soldier_Manage Auto Const Mandatory
	Message Property Menu_Soldier_Manage_Reassign Auto Const Mandatory
	
	Message Property Menu_SoldierMeeting Auto Const Mandatory
	Message Property Menu_SoldierMeeting_Role Auto Const Mandatory
	Message Property Menu_SoldierMeeting_Rank Auto Const Mandatory
	
	Message Property Warning_CannotPatrolToHomeLocation Auto Const Mandatory
	Message Property ConfirmOverride_Guard Auto Const Mandatory
	Message Property ConfirmOverride_Patrol Auto Const Mandatory
	Message Property ConfirmOverride_PutToWork Auto Const Mandatory
	Message Property ConfirmOverride_MoveCivilian Auto Const Mandatory
	
	Message Property TransferForcesMenu_Count Auto Const Mandatory
	Message Property CouldNotFindSettlementAtLocation Auto Const Mandatory
	
	Message Property Explanation_Class_Captive Auto Const Mandatory
	Message Property Explanation_Class_Guard Auto Const Mandatory
	Message Property Explanation_Class_Patrol Auto Const Mandatory
	Message Property Explanation_Class_Warrior Auto Const Mandatory
	Message Property Explanation_Class_Worker Auto Const Mandatory
	Message Property Explanation_TrackingSoldiers Auto Const Mandatory
	
	Message Property Explanation_HostileTakeover Auto Const Mandatory
	
	Message Property ReinforcementsArrived Auto Const Mandatory
	
	Message Property Explanation_PersonalGuards01 Auto Const Mandatory
	Message Property Explanation_PersonalGuards02 Auto Const Mandatory
	Message Property Explanation_PersonalGuards03 Auto Const Mandatory
	
	Message Property TrackingSearch Auto Const Mandatory
	Message Property TrackingSearchComplete Auto Const Mandatory
	
	Message Property PreparingMoveOptions Auto Const Mandatory
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

; -------------------------------------------
; Vars
; -------------------------------------------

Bool Property bExplanationShown_Captive = false Auto Hidden
Bool bExplanationShown_Guard = false
Bool bExplanationShown_Patrol = false
Bool bExplanationShown_Warrior = false
Bool bExplanationShown_Worker = false
Bool bExplanationShown_HostileTakeover = false
Bool bExplanationShown_TrackingSoldiers = false
Bool bExplanationShown_PersonalGuards = false

Bool Property bIsStimpaking = false Auto Hidden Conditional ; Used to prevent player spamming it
Float Property fXPSettlementStrengthMultiplier = 0.0 Auto Hidden Conditional ; Bonus XP multiplier calculated at the start of an attack based on the number of turrets and level of city plan

Bool bSoldierMeetingInProgress = false ; Prevent spamming
Bool bFixSpecialUnitCountsBlock = false ; Prevent spamming
Int iInstallingModChanges = 0 ; Prevent install from running multiple times for same patch

Bool bAutoAssignmentInProgress = false ; Prevent Spamming


SimSettlementsConqueror:OutpostData[] OutpostDataStores ; Pointers to OutpostManager

; -------------------------------------------
; Events
; -------------------------------------------

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_SoldierMeetingFade)
		Game.FadeOutGame(false, true, 1.5, 1.5)
	elseif(aiTimerID == iTimerID_SoldierMeeting)
		MeetingSoldiers.RemoveAll()
	endif
EndEvent

Event OnTimerGameTime(Int aiTimerID)
	if(aiTimerID == iTimerID_Autoassignment)
		; Restarting timer first - there are apparently scenarios where the code is failing and the timer loop never recovers - still investigating what can cause this
		StartAutoassignmentTimer()
		
		HandleAutoAssignment()
		
		ResourceManager.UpdateHUD()		
	elseif(aiTimerID == iTimerID_Recruitment)
		; Restarting timer first - there are apparently scenarios where the code is failing and the timer loop never recovers - still investigating what can cause this
		StartRecruitmentTimer()
		
		SpendRecruitmentResources()
		CheckForConscription()
		
		ResourceManager.UpdateHUD()
	elseif(aiTimerID == iTimerID_FixSpecialUnits)
		FixSpecialUnitCounts(true)
	endif
EndEvent

Event ObjectReference.OnWorkshopNPCTransfer(ObjectReference akActorRef, Location akNewWorkshopLocation, Keyword akActionKW)
	if(akActorRef == None || akActorRef == PlayerRef)
		return
	endif
	
	WorkshopScript targetWorkshop = WorkshopParent.GetWorkshopFromLocation(akNewWorkshopLocation)
	if(targetWorkshop)
		AddActorToOutpost(akActorRef as Actor, targetWorkshop)
		ResourceManager.UpdateHUD()
	endif
EndEvent


Event SimSettlementsConqueror:SoldierManager.PatrolAdded(SimSettlementsConqueror:SoldierManager akSender, Var[] akArgs)
	;/
	akArgs[0] = akActorRef
	akArgs[1] = kStart
	akArgs[2] = kDestination	
	/;
	
EndEvent


Event SimSettlementsConqueror:SoldierManager.PatrolRemoved(SimSettlementsConqueror:SoldierManager akSender, Var[] akArgs)
	;/
	akArgs[0] = akActorRef
	akArgs[1] = kStart
	akArgs[2] = kDestination	
	/;
	
	UnassignedResidentsInOutposts.AddRef(akArgs[0] as WorkshopNPCScript)
	StartTimerGameTime(0.33, iTimerID_Autoassignment)
EndEvent


Event SimSettlements:RecruitmentManager.WorkshopNPCSpawned(SimSettlements:RecruitmentManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = newWorkshopActor
	akArgs[1] = akWorkshopRef
	/;
	HandleNPCSpawned(akArgs[0] as WorkshopNPCScript, akArgs[1] as WorkshopScript)
EndEvent


Event WorkshopFramework:NPCManager.WorkshopNPCSpawned(WorkshopFramework:NPCManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = newWorkshopActor
	akArgs[1] = akWorkshopRef
	/;
	HandleNPCSpawned(akArgs[0] as WorkshopNPCScript, akArgs[1] as WorkshopScript)
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultStarted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iAssaultIndex = akArgs[0] as Int
	int iReserveID = OutpostManager.ActiveAssaults[iAssaultIndex].iReserveID
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	
	if(asAssault)
		CalculateCityXPMultiplier(OutpostManager.ActiveAssaults[iAssaultIndex].kTargetWorkshopRef)
		RegisterForRemoteEvent(asAssault.PlayerAllies, "OnDeath")
		RegisterForRemoteEvent(asAssault.PlayerEnemies, "OnDeath")
	endif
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
	akArgs[9] = ActiveAssaults[iAssaultIndex].iStartingAttackers
	akArgs[10] = iReserveID
	akArgs[11] = iAssaultIndex
	/;
	
	int iReserveID = akArgs[10] as Int
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	
	if(asAssault)
		UnregisterForRemoteEvent(asAssault.PlayerAllies, "OnDeath")
		UnregisterForRemoteEvent(asAssault.PlayerEnemies, "OnDeath")
				
		if((akArgs[0] as ObjectReference).Is3dLoaded())
			RegisterForRemoteEvent(akArgs[0] as WorkshopScript, "OnUnload")
		else
			ProcessBattlefieldScavenging()
		endif
	endif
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
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	if(asAssault)
		UnregisterForRemoteEvent(asAssault.PlayerAllies, "OnDeath")
		UnregisterForRemoteEvent(asAssault.PlayerEnemies, "OnDeath")
	endif
EndEvent

Event SimSettlementsConqueror:OutpostManager.RaidStarted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iRaidIndex = akArgs[0] as Int
	int iReserveID = OutpostManager.ActiveRaids[iRaidIndex].iReserveID
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	
	if(asAssault)
		; Register for deaths
		RegisterForRemoteEvent(asAssault.PlayerEnemies, "OnDeath")
		RegisterForRemoteEvent(asAssault.PlayerAllies, "OnDeath")
	endif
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
	akArgs[8] = ActiveRaids[iRaidIndex].iStartingDefenders
	akArgs[9] = iReserveID
	akArgs[10] = iRaidIndex
	/;
	
	int iReserveID = akArgs[9] as Int
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	
	if(asAssault)
		UnregisterForRemoteEvent(asAssault.PlayerAllies, "OnDeath")
		UnregisterForRemoteEvent(asAssault.PlayerEnemies, "OnDeath")
		
		if((akArgs[0] as ObjectReference).Is3dLoaded())
			RegisterForRemoteEvent(akArgs[0] as WorkshopScript, "OnUnload")
		else
			ProcessBattlefieldScavenging()
		endif
	endif
	
	if((akArgs[1] as Bool) == true) ; Player side won
		int iRaidIndex = akArgs[10] as Int
		
		GeneratePrisonCaptives(OutpostManager.ActiveRaids[iRaidIndex].kTargetWorkshopRef, OutpostManager.ActiveRaids[iRaidIndex].AttackingFactionData)
	endif
EndEvent


Event RefCollectionAlias.OnDeath(RefCollectionAlias aCollection, ObjectReference akSenderRef, Actor akKiller)
	if((akSenderRef as Actor).IsInFaction(PlayerAllyFaction))
		; If half of aCollection are now dead, and aCollection == RaidingParty, check for reinforcements from leader trait or some other source
		if(OutpostManager.InRaidingParty(akSenderRef as Actor))
			int iDead = 0
			int i = 0
			while(i < aCollection.GetCount())
				Actor thisActor = aCollection.GetAt(i) as Actor
				
				if(thisActor.IsDead())
					iDead += 1
				endif
				
				i += 1
			endWhile
			
			if(iDead >= (aCollection.GetCount() as Float/2.0))
				SpawnAssaultReinforcements()
			endif
		endif
		
		WorkshopScript homeWorkshop = akSenderRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		
		Float fAdjustHappiness = 0.0 ; Use the Cemetery to counter the negative happiness modifier
		if(homeWorkshop && homeWorkshop.myLocation)
			Location thisLocation = homeWorkshop.myLocation
			
			if(thisLocation.HasRefType(BattlefieldScavengersL3))
				AddToBattlefieldScavengerAlias(akSenderRef as Actor, 3)
			elseif(thisLocation.HasRefType(BattlefieldScavengersL2))
				AddToBattlefieldScavengerAlias(akSenderRef as Actor, 2)
			elseif(thisLocation.HasRefType(BattlefieldScavengersL1))
				AddToBattlefieldScavengerAlias(akSenderRef as Actor, 1)
			endif
			
			; Check for Cemetery and apply a counter happiness modifier to what WorkshopParent will apply
			if(thisLocation.HasRefType(CemeteryL3))
				fAdjustHappiness = -1 * Math.Floor(homeWorkshop.actorDeathHappinessModifier * 0.75) ; Remove 75% of the penalty
			elseif(thisLocation.HasRefType(CemeteryL2))
				fAdjustHappiness = -1 * Math.Floor(homeWorkshop.actorDeathHappinessModifier * 0.5) ; Remove 50% of the penalty
			elseif(thisLocation.HasRefType(CemeteryL1))
				fAdjustHappiness = -1 * Math.Floor(homeWorkshop.actorDeathHappinessModifier * 0.25)  ; Remove 25% of the penalty
			endif
		endif
		
		if(akSenderRef.HasKeyword(VirtualUnitKeyword))
			int iWorkshopID = homeWorkshop.GetWorkshopID()
			SimSettlements:FactionUnitData UnitDataForm = GetFactionUnitData(akSenderRef as Actor, GetFactionControlData(homeWorkshop))
			
			AdjustVirtualUnits(UnitDataForm, iWorkshopID, -1)
			AdjustSpecialUnits(UnitDataForm, iWorkshopID, -1)
		elseif(homeWorkshop)
			RemoveActorFromOutpost(akSenderRef as Actor, homeWorkshop)
			
			if(fAdjustHappiness != 0)
				WorkshopParent.ModifyHappinessModifier(homeWorkshop, fAdjustHappiness)
			endif
		endif
	else
		; If this is an assault, check the origin workshop, otherwise check the nearest workshop
		WorkshopScript checkWorkshop = WorkshopFramework:WSFW_API.GetNearestWorkshop(akSenderRef)
		
		int i = 0
		bool bCheckMeFound = false
		ActiveAssault[] ActiveAssaults = OutpostManager.ActiveAssaults
		while(i < ActiveAssaults.Length && ! bCheckMeFound)
			if(ActiveAssaults[i].kTargetWorkshopRef == checkWorkshop)
				bCheckMeFound = true
				checkWorkshop = ActiveAssaults[i].kOriginWorkshopRef
			endif
			
			i += 1
		endwhile
		
		
		if(checkWorkshop && checkWorkshop.myLocation)
			if(checkWorkshop.myLocation.HasRefType(BattlefieldScavengersL3))
				AddToBattlefieldScavengerAlias(akSenderRef as Actor, 3)
			elseif(checkWorkshop.myLocation.HasRefType(BattlefieldScavengersL2))
				AddToBattlefieldScavengerAlias(akSenderRef as Actor, 2)
			elseif(checkWorkshop.myLocation.HasRefType(BattlefieldScavengersL1))
				AddToBattlefieldScavengerAlias(akSenderRef as Actor, 1)
			endif
		endif
		
		GiveExperience(akSenderRef as Actor)
	endif
EndEvent


Event WorkshopParentScript.WorkshopRemoveActor(WorkshopParentScript akSender, Var[] akArgs)
	;/
	akArgs[0] = theActor
	akArgs[1] = workshopRef
	/;
	
	RemoveActorFromOutpost(akArgs[0] as Actor, akArgs[1] as WorkshopScript)
EndEvent


Event WorkshopParentScript.WorkshopActorCaravanAssign(WorkshopParentScript akSenderRef, Var[] akArgs)
	;/
	kargs[0] = assignedActor
	kargs[1] = workshopStart
	/;
	
	if((akArgs[0] as Actor).IsInFaction(PlayableFaction))
		ChangeNPCClass(akArgs[0] as Actor, iNPCType_Worker, akArgs[1] as WorkshopScript)
	endif
EndEvent


Event WorkshopParentScript.WorkshopActorAssignedToWork(WorkshopParentScript akSenderRef, Var[] akArgs)
	;/
	kargs[0] = assignedObject
	kargs[1] = workshopRef
	kargs[2] = actorRef ; Added with our version of scripts
	/;
	
	HandleActorAssignedToObject(akArgs[2] as Actor, akArgs[0] as WorkshopObjectScript)	
EndEvent


Event WorkshopParentScript.WorkshopActorUnassigned(WorkshopParentScript akSenderRef, Var[] akArgs)
	;/
	kargs[0] = assignedObject
	kargs[1] = workshopRef
	kargs[2] = actorRef ; Added with our version of scripts
	/;
	
	WorkshopObjectScript kWorkObject = akArgs[0] as WorkshopObjectScript
	WorkshopScript thisWorkshop = akArgs[1] as WorkshopScript
	Actor kActorRef = akArgs[2] as Actor
	if(thisWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword))
		UnassignedObjectsInOutposts.AddRef(kWorkObject)
		UnassignedResidentsInOutposts.AddRef(kActorRef)
		if( ! kWorkObject.IsBed() && GetWorkshopTrainingYardLevel(thisWorkshop) > 0)
			kActorRef.SetValue(LastTrainedAV, Utility.GetCurrentGameTime())
		endif
	elseif(thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword))
		UnassignedObjectsInOutposts.AddRef(kWorkObject)
		UnassignedResidentsInOutposts.AddRef(kActorRef)
	endif
EndEvent


Event AutoBuilder:AutoBuildParentScript.OnPlotAssigned(AutoBuilder:AutoBuildParentScript akSenderRef, Var[] akArgs)
	; 0 = PlotRef, 1 = ActorRef
	HandleActorAssignedToObject(akArgs[1] as Actor, akArgs[0] as WorkshopObjectScript)
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender as WorkshopScript)
		ProcessBattlefieldScavenging()
		UnregisterForRemoteEvent(akSender, "OnUnload")
	endif
EndEvent


Event OnPlayerSleepStop(bool abInterrupted, ObjectReference akBed)
	WorkshopScript kNearestWorkshop = WorkshopFramework:WSFW_API.GetNearestWorkshop(PlayerRef)
	if(kNearestWorkshop != None && kNearestWorkshop.Is3dLoaded())
		ProcessTrainingByWorkshop(kNearestWorkshop)
	endif
endEvent

Event OnPlayerWaitStop(bool abInterrupted)
	WorkshopScript kNearestWorkshop = WorkshopFramework:WSFW_API.GetNearestWorkshop(PlayerRef)
	if(kNearestWorkshop != None && kNearestWorkshop.Is3dLoaded())
		ProcessTrainingByWorkshop(kNearestWorkshop)
	endif
endEvent


; -------------------------------------------
; Event Handlers
; -------------------------------------------

Function HandleQuestInit()
	Parent.HandleQuestInit()
		
	PlayerRef.AddPerk(ApplyStimpaksPerk)
	PlayerRef.AddPerk(SoldierManagementPerk)
	
	QuestEventFallbackCode()
	
	StartRecruitmentTimer()
	StartAutoassignmentTimer()
	StartTimerGameTime(fTimerLength_FixSpecialUnits, iTimerID_FixSpecialUnits)
	
	ReconfigureAllClassRefTypes()
EndFunction


Function HandleGameLoaded()
	Parent.HandleGameLoaded()
	
	QuestEventFallbackCode()
	
	OutpostDataStores = OutpostManager.OutpostDataStores
	
	; Ensure timers are looping correctly
	Float fCurrentGametime = Utility.GetCurrentGameTime()
	
	; Should assignment timer have restarted by now?
	if(fLastTimerStart_AutoAssignment < fCurrentGametime - (fTimerLength_Autoassignment/24.0))
		StartAutoassignmentTimer()
	endif
	
	; Should recruitment timer have restarted by now?
	if(fLastTimerStart_Recruitment < fCurrentGametime - (fTimerLength_Recruitment/24.0))
		StartRecruitmentTimer()
	endif
EndFunction


Function QuestEventFallbackCode()
	RegisterForCustomEvent(Self, "PatrolAdded")
	RegisterForCustomEvent(Self, "PatrolRemoved")
	RegisterForCustomEvent(WorkshopParent, "WorkshopRemoveActor")
	RegisterForCustomEvent(WorkshopParent, "WorkshopActorAssignedToWork")
	RegisterForCustomEvent(WorkshopParent, "WorkshopActorUnassigned")
	RegisterForCustomEvent(WorkshopParent, "WorkshopActorCaravanAssign")
	RegisterForCustomEvent(RecruitmentManager, "WorkshopNPCSpawned")
	RegisterForCustomEvent(NPCManager, "WorkshopNPCSpawned")
	RegisterForCustomEvent(AutoBuildParent, "OnPlotAssigned")
	
	RegisterForCustomEvent(OutpostManager, "RaidStarted")
	RegisterForCustomEvent(OutpostManager, "RaidCompleted")
	RegisterForCustomEvent(OutpostManager, "AssaultStarted")
	RegisterForCustomEvent(OutpostManager, "AssaultAbandoned")
	RegisterForCustomEvent(OutpostManager, "AssaultCompleted")
	
	RegisterForPlayerSleep()
	RegisterForPlayerWait()
EndFunction


Function HandleInstallModChanges()
	; Handle changes
	if(iInstalledVersion < 33) ; 4.2.7
		; Update NPCs to tag with override to prevent WorkshopPlus from interfering with menu
		WorkshopScript[] Workshops = WorkshopParent.Workshops
		int i = 0
		while(i < OutpostDataStores.Length)
			WorkshopScript thisWorkshop = Workshops[OutpostDataStores[i].iWorkshopID]
			Actor[] kActors = GetWorkshopActors(thisWorkshop)
			
			int j = 0
			while(j < kActors.Length)
				if(kActors[j].IsInFaction(PlayableFaction))
					kActors[j].AddKeyword(WorkshopPlusActivationOverride) 
				endif
				
				j += 1
			endWhile
			
			i += 1
		endWhile
	endif
	
	if(iInstalledVersion < 27) ; 4.1.7
		if(iInstallingModChanges >= 27) ; Prevent from multiple quick save/loads queueing these up
			return
		endif
		
		iInstallingModChanges = 27
		
		; Update NPCs to tag them as leaders and to fix the armory bug
		WorkshopScript[] Workshops = WorkshopParent.Workshops
		int i = 0
		while(i < OutpostDataStores.Length)
			WorkshopScript thisWorkshop = Workshops[OutpostDataStores[i].iWorkshopID]
			Actor[] kActors = GetWorkshopActors(thisWorkshop)
			
			int j = 0
			while(j < kActors.Length)
				if(kActors[j].HasKeyword(LeadershipKeyword) || CityPlanManager.GetSettlementLeader(thisWorkshop) == kActors[j])
					ChangeNPCClass(kActors[j], iNPCType_Leader, thisWorkshop)
				else
					; There was a bug with the armory that would have tagged everyone has having outfits set, even if they had been blocked by the bug
					kActors[j].RemoveKeyword(ArmoryEquippedKeywords[0]) 
				endif
				
				j += 1
			endWhile
			
			i += 1
		endWhile
		
		; Correct soldiers and start timer
		FixSpecialUnitCounts(true)
		StartTimerGameTime(fTimerLength_FixSpecialUnits, iTimerID_FixSpecialUnits)
	endif
	
	if(iInstalledVersion < 21) ; 4.1.1
		int i = 0
		while(i < OutpostManager.OutpostDataStores.Length)
			WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(i)
			
			if(thisWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword))
				FixSettlerClassifications(thisWorkshop)
				FindUnassigned(thisWorkshop)
			elseif(thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword))
				FindUnassigned(thisWorkshop)
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function HandleActorAssignedToObject(Actor akActorRef, WorkshopObjectScript akObjectRef)
	if( ! akActorRef || ! akObjectRef)
		return
	endif
	
	int iClassIndex = GetClassIndexFromActor(akActorRef)
	SimSettlements:SimPlot asPlot = akObjectRef as SimSettlements:SimPlot
	
	Keyword BaseType
	if(asPlot)
		BaseType = OutpostManager.SimParent.GetBaseType(asPlot.PlotTypeKeyword)
		
		if(asPlot.CurrentLevelSubPlan.PlotTypeOverride == PlotType_TrainingYard)
			akActorRef.SetValue(LastTrainedAV, Utility.GetCurrentGameTime())
		endif
	endif
	
	if(iClassIndex == iNPCType_Patrol)
		; Patrols can't work anything else - so if assigned to something else, change them to a Worker class
		if(akObjectRef.IsBed() || akObjectRef.HasKeyword(PlotSpawnedKeyword) || (asPlot && BaseType == ResidentialTypeKeyword))
			return ; Patrols can be assigned to bed without us changing things
		elseif( ! akObjectRef.HasKeyword(PlotSpawnedKeyword))
			; Clear assignment
			WorkshopParent.UnassignActorFromObjectPUBLIC(akActorRef as WorkshopNPCScript, akObjectRef)
			
			return
		endif
	elseif(iClassIndex == iNPCType_Captive)
		if(OutpostManager.SimParent.Setting_CaptiveAssignmentLimits.GetValue() == 1.0)
			; Make sure this assignment is allowed, otherwise unassign them
			if((asPlot && (BaseType == MartialTypeKeyword || BaseType == CommercialTypeKeyword)) || (akObjectRef.GetValue(SafetyAV) > 0 || akObjectRef.VendorType >= 0))
				WorkshopParent.UnassignActorFromObjectPUBLIC(akActorRef as WorkshopNPCScript, akObjectRef)
			endif
		endif
	elseif(akActorRef.IsInFaction(PlayableFaction) && Settings_AutoChangeClassOnAssignment.GetValueInt() == 1)
		if(akActorRef.HasKeyword(AutoAssignedKeyword))	
			; Don't change class of auto assigned NPC, instead just clear the keyword marking them as autoassigned so that any manual assignments the player now does will correctly trigger the role change
			akActorRef.RemoveKeyword(AutoAssignedKeyword)
		else
			; If assigned to guard post or martial plot, change to guard class, if assigned to Recreational plot, change to warrior class, otherwise if not bed/residential - change to worker class
			Int iSetClass = -1
			if(asPlot)
				if(BaseType == RecreationalTypeKeyword)
					iSetClass = iNPCType_Warrior
				elseif(BaseType == MartialTypeKeyword)
					iSetClass = iNPCType_Guard
				elseif(BaseType != ResidentialTypeKeyword)
					iSetClass = iNPCType_Worker
				endif
			elseif( ! akObjectRef.HasKeyword(PlotSpawnedKeyword))
				if(akObjectRef.GetValue(SafetyAV) > 0)
					iSetClass = iNPCType_Guard
				elseif( ! akObjectRef.IsBed())
					ModTraceCustom(sConquerorLog, "[SoldierManager] " + akActorRef + " assigned to object " + akObjectRef + ", converting to worker.")
					iSetClass = iNPCType_Worker
				endif
			endif
			
			if(iSetClass > -1)
				ChangeNPCClass(akActorRef, iSetClass, akObjectRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript)
			endif		
		endif
	endif
EndFunction


Actor Function CreateCaptive(ActorBase aBaseForm, ObjectReference akSpawnAt, Bool abClearFactions = true, Bool abApplyCaptiveAlias = true, Bool abRenameActorCaptive = true, Bool abStripWeapons = true, Bool abStripAllItems = false, Outfit aOverrideOutfit = None)
	Actor kCaptiveRef = akSpawnAt.PlaceAtMe(aBaseForm, abInitiallyDisabled = true, abDeleteWhenAble = false) as Actor
	
	if(kCaptiveRef != None)
		if(abClearFactions) ; Important - this needs to happen before the alias section or it will strip those factions as well
			kCaptiveRef.RemoveFromAllFactions()
		endif
		
		kCaptiveRef.Enable()
		
		if(abApplyCaptiveAlias)
			if(abRenameActorCaptive)
				OutpostManager.CaptiveNameAlias.ApplyToRef(kCaptiveRef)
			else
				OutpostManager.CaptiveNoNameAlias.ApplyToRef(kCaptiveRef)
			endif
		endif
		
		if(abStripAllItems)
			kCaptiveRef.RemoveAllItems()
		endif
		
		if(aOverrideOutfit != None)
			kCaptiveRef.SetOutfit(aOverrideOutfit)
		endif
		
		if(abStripWeapons)
			kCaptiveRef.RemoveItem(WeaponTypeKeyword, -1)
		endif
		
		kCaptiveRef.SetProtected(true) 
							
		if(kCaptiveRef as WorkshopNPCScript)
			(kCaptiveRef as WorkshopNPCScript).SetAllowCaravan(false)
			(kCaptiveRef as WorkshopNPCScript).SetAllowMove(false)
			(kCaptiveRef as WorkshopNPCScript).SetCommandable(false)
		endif
		kCaptiveRef.SetValue(PopulationAV, 1.0)
		kCaptiveRef.MoveTo(akSpawnAt) ; Often the navmesh will prevent them being actually created where we want them
		kCaptiveRef.EvaluatePackage()
	endif
	
	return kCaptiveRef		
EndFunction


Function AssignPrisonerToSettlement(Actor akActorRef)
	if( ! bExplanationShown_Captive)
		OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
		Explanation_Class_Captive.Show()
		bExplanationShown_Captive = true
	endif
	
	; Present menu with all faction owned outposts/vassals
	WorkshopScript kOutpostRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	ConfigureSettlementSelectFilter(akOriginWorkshopRef = kOutpostRef, abIncludeOutposts = true, abIncludeVassals = true, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = LastSoldier_FactionControlData) 
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_PutToWork, aLocToHighlight = kOutpostRef.GetCurrentLocation(), abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = ExcludeSettlementList)

	ClearSettlementSelectFilter()
	
	if(ChosenLocation != None)
		WorkshopScript requestedWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(requestedWorkshop)
			SimSettlements:FactionControlData thisControlData = GetFactionControlData(requestedWorkshop)
			
			if(thisControlData.CaptiveOutfit != None)
				; Apply captive outfit if defined
				akActorRef.SetOutfit(thisControlData.CaptiveOutfit)
			endif
						
			; Clear captive marker ownership
			SimSettlements:SimPlot kPlotRef = akActorRef.GetLinkedRef(PrisonTypeKeyword) as SimSettlements:SimPlot
			akActorRef.SetLinkedRef(None, PrisonTypeKeyword) ; Clear prison link
			ObjectReference[] kSpawnedRefs = kPlotRef.GetSpawnedItems()
			int i = 0
			while(i < kSpawnedRefs.Length)
				if(kSpawnedRefs[i].GetActorRefOwner() == akActorRef)
					kSpawnedRefs[i].SetActorRefOwner(None)
				endif
				
				i += 1
			endWhile
			
			akActorRef.SetValue(PopulationAV, 1.0)	
			(akActorRef as WorkshopNPCScript).bCountsForPopulation = true
			(akActorRef as WorkshopNPCScript).SetAllowMove(true)
			(akActorRef as WorkshopNPCScript).SetCommandable(true)
			
			AddActorToOutpost(akActorRef, requestedWorkshop)
			
			; Fix the home link as we'd have temporarily set it to that plot
			WorkshopParent.AssignHomeMarkerToActor(akActorRef, requestedWorkshop)
		endif
	endif
EndFunction


Function GeneratePrisonCaptives(WorkshopScript akWorkshopRef, SimSettlements:FactionControlData aControlData)
	if( ! akWorkshopRef || ! akWorkshopRef.myLocation)
		return
	endif
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	; Check for Prison ref type
	int iCaptivesToCreate = 0
	if(akWorkshopRef.myLocation.HasRefType(PrisonL3))
		iCaptivesToCreate = 3
	elseif(akWorkshopRef.myLocation.HasRefType(PrisonL2))
		iCaptivesToCreate = 2
	elseif(akWorkshopRef.myLocation.HasRefType(PrisonL1))
		iCaptivesToCreate = 1
	endif
	
	; Add any leader modifiers
	iCaptivesToCreate += OutpostManager.GetOutpostDataStore(iWorkshopID).iPrisonCountMaxModifier
	
	if(iCaptivesToCreate <= 0)
		return
	endif
	
	; Check each prison for space
	int i = 0
	RefCollectionAlias SpecialPlotAlias = OutpostManager.SpecialPlotAlias
	while(i < SpecialPlotAlias.GetCount() && iCaptivesToCreate > 0)
		SimSettlements:SimPlot thisPlot = SpecialPlotAlias.GetAt(i) as SimSettlements:SimPlot
		
		if(thisPlot && thisPlot.workshopID == iWorkshopID && thisPlot.CurrentLevelSubPlan && thisPlot.CurrentLevelSubPlan.PlotTypeOverride == PrisonTypeKeyword)
			ObjectReference[] kHeldCaptives = thisPlot.GetLinkedRefChildren(PrisonTypeKeyword)
			
			if(kHeldCaptives.Length < thisPlot.CurrentLevel)
				int iCreateCount = thisPlot.CurrentLevel - kHeldCaptives.Length
				
				if(iCreateCount > iCaptivesToCreate)
					iCreateCount = iCaptivesToCreate
				endif
								
				iCaptivesToCreate -= iCreateCount ; Make sure our larger counter is decremented after this prison
				
				int iFactionIndex = FactionManager.GetFactionIndex(aControlData)
				
				ObjectReference kSpawnAt = thisPlot
				
				; Check for Captive Markers in Plot StageItems
				int j = 0
				ObjectReference[] kSpawnedRefs = thisPlot.GetSpawnedItems()
				ObjectReference[] CaptiveFurniture = new ObjectReference[0]
				while(j < kSpawnedRefs.Length)
					if( ! kSpawnedRefs[j].IsDisabled() && kSpawnedRefs[j].HasKeyword(CaptiveFurnitureKeyword))
						kSpawnAt = kSpawnedRefs[j]
						
						Actor kCurrentOwner = kSpawnedRefs[j].GetActorRefOwner()
						
						if(kCurrentOwner == PlayerRef || kCurrentOwner == None || kCurrentOwner.IsDead())
							CaptiveFurniture.Add(kSpawnedRefs[j])
						endif
					endif
					
					j += 1
				endWhile
				
				; Link captive to plot with WorkshopLinkHome, once the player assigns them somewhere - that link will get transfered to the settlement
				ActorBase SpawnAsCaptive = aControlData.RecruitForm
				if(SpawnAsCaptive == None)
					if(aControlData.CivilianForm != None)
						SpawnAsCaptive = aControlData.CivilianForm
					endif
				endif
				
				if(SpawnAsCaptive != None)
					int iCaptiveIndex = 0
					
					while(iCaptiveIndex < iCreateCount)
						Actor kCaptiveRef = CreateCaptive(SpawnAsCaptive, kSpawnAt)
						if(kCaptiveRef)
							kCaptiveRef.MoveTo(kSpawnAt)
							kCaptiveRef.SetValue(FactionIndexAV, iFactionIndex as Float)
							kCaptiveRef.SetValue(PopulationAV, 0.0)			
							if(kCaptiveRef as WorkshopNPCScript)
								(kCaptiveRef as WorkshopNPCScript).bCountsForPopulation = false
							endif
							
							AddActorToOutpost(kCaptiveRef, akWorkshopRef)
							
							; Prevent autoassign - we want the player to have to assign this NPC to the outpost/vassal
							UnassignedResidentsInOutposts.RemoveRef(kCaptiveRef)
							UnassignedResidentsInVassals.RemoveRef(kCaptiveRef)
							
							kCaptiveRef.SetLinkedRef(thisPlot, WorkshopLinkHome) ; Configure this link for the sake of AI Packages
							kCaptiveRef.SetLinkedRef(thisPlot, PrisonTypeKeyword)
							
							Bool bBedFound = false
							Bool bJobFound = false
							j = 0
							while(j < CaptiveFurniture.Length)
								Actor kCurrentOwner = CaptiveFurniture[j].GetActorRefOwner()
						
								if(kCurrentOwner == PlayerRef || kCurrentOwner == None || kCurrentOwner.IsDead())
									if(CaptiveFurniture[j].HasKeyword(SleepFurnitureKeyword))
										if( ! bBedFound)
											CaptiveFurniture[j].SetActorRefOwner(kCaptiveRef, true)
											bBedFound = true
										endif
									elseif( ! bJobFound)
										CaptiveFurniture[j].SetActorRefOwner(kCaptiveRef, true)
										bJobFound = true
									endif
								endif
								
								j += 1
							endWhile
							
							kCaptiveRef.SetPersistLoc(akWorkshopRef.myLocation)
						endif
						
						iCaptiveIndex += 1
					endWhile
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	; TODO - Use the number of captives from a particular faction to affect the relationship with that faction in some way, perhaps increasing the frequency of attacks from them - or in phase 3, have that be one of the triggers for a war to break out (ie. X number of captives = their breaking point)
EndFunction


Function StartAutoassignmentTimer()
	fLastTimerStart_AutoAssignment = Utility.GetCurrentGameTime()
	StartTimerGameTime(fTimerLength_Autoassignment, iTimerID_Autoassignment)
EndFunction

Function StartRecruitmentTimer()
	fLastTimerStart_Recruitment = Utility.GetCurrentGameTime()
	StartTimerGameTime(fTimerLength_Recruitment, iTimerID_Recruitment)
EndFunction


Function ReturnPrisoners(WorkshopScript akWorkshopRef)
	Location thisLocation = akWorkshopRef.myLocation
	
	Bool bHasPrison = false
	if(thisLocation != None && (thisLocation.HasRefType(PrisonL1) || thisLocation.HasRefType(PrisonL2) || thisLocation.HasRefType(PrisonL3)))
		bHasPrison = true
	endif
		
	int[] iNPCTypes = new Int[1]
	iNPCTypes[0] = iNPCType_Captive
	
	Actor[] kCaptiveRefs = GetWorkshopActors(akWorkshopRef, iNPCTypes)
	if(kCaptiveRefs.Length > 0)
		ActorValue PlotAV = OutpostManager.PlotAV
		int i = 0
		while(i < kCaptiveRefs.Length)
			if( ! (kCaptiveRefs[i] as WorkshopNPCScript).bCountsForPopulation) ; bCountsForPopulation set to true after the player assigns them as a working captive
				ObjectReference kLinkedRef = kCaptiveRefs[i].GetLinkedRef(PrisonTypeKeyword)
				SimSettlements:SimPlot asPlot = kLinkedRef as SimSettlements:SimPlot
				
				if(asPlot)
					; Check for Captive Markers in Plot StageItems
					int j = 0
					Bool bMoved = false
					ObjectReference[] kSpawnedRefs = asPlot.GetSpawnedItems()
					while(j < kSpawnedRefs.Length && ! bMoved)
						if(kSpawnedRefs[j].GetActorRefOwner() == kCaptiveRefs[i])
							kCaptiveRefs[i].MoveTo(kSpawnedRefs[j])
							bMoved = true
						endif
						
						j += 1
					endWhile
				else
					; Fix their link and move them into position
					ObjectReference[] kPlotRefs = akWorkshopRef.GetWorkshopResourceObjects(PlotAV)
					Bool bMoved = false
					if(kPlotRefs.Length > 0)
						int j = 0
						while(j < kPlotRefs.Length && ! bMoved)
							if((kPlotRefs[j] as SimSettlements:SimPlot).CurrentLevelSubPlan.PlotTypeOverride == PrisonTypeKeyword)
								kCaptiveRefs[i].SetLinkedRef(kPlotRefs[j], PrisonTypeKeyword)
								kCaptiveRefs[i].SetLinkedRef(kPlotRefs[j], WorkshopLinkHome)
								kCaptiveRefs[i].MoveTo(kPlotRefs[j])
								bMoved = true
							endif
							
							j += 1
						endWhile
					endif
				endif
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function ReconfigureAllClassRefTypes()
	; Patch 4.1.0 - We had failed to call ClearFromOldLocations() on NPCs we gave the warrior class in the past, which meant they could simultaneously be flagged as Settlers for some players meaning they would never work in combat
	SimSettlementsConqueror:OutpostData[] DataStores = OutpostManager.OutpostDataStores
	int i = 0
	int iCleared = 0
	while(i < DataStores.Length)
		WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(DataStores[i].iWorkshopID)
		
		Actor[] FoundActors = GetWorkshopActors(thisWorkshop)
		
		int j = 0
		while(j < FoundActors.Length)
			int iClassIndex = GetClassIndexFromActor(FoundActors[j])
			
			if(iClassIndex >= 0)
				ChangeNPCClass(FoundActors[j], iClassIndex, thisWorkshop)
				
				iCleared += 1
			endif
						
			j += 1
		endWhile
		
		i += 1
	endWhile
EndFunction


Function HandleNPCSpawned(WorkshopNPCScript akActorRef, WorkshopScript akWorkshopRef)
	if( ! akActorRef || ! akWorkshopRef)
		return
	endif
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	if(thisDataStore.ControllingFaction != None && thisDataStore.ControllingFactionOverrides != None)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisDataStore.ControllingFactionOverrides)
		
		if(akActorRef.IsInFaction(PlayableFaction))
			ConfigureNewRecruit(akActorRef, akWorkshopRef, thisDataStore.ControllingFactionOverrides)
		elseif(akActorRef.HasLocRefType(BossRefType) || akActorRef.HasLocRefType(SettlementLeaderRefType))
			; Settler - Do Nothing
		elseif(akActorRef as WorkshopNPCScript && akActorRef.bCountsForPopulation)
			; Mark as Civilian
			akActorRef.SetLocRefType(akWorkshopRef.myLocation, NPCClasses[iNPCType_Civilian].ClassRefType)
			akActorRef.ClearFromOldLocations() ; Clear old ref type
		endif
		
		AddActorToOutpost(akActorRef, akWorkshopRef)
		ResourceManager.UpdateHUD()
	endif
EndFunction

; -------------------------------------------
; Functions
; -------------------------------------------

Float fLastSoldier_XP = 0.0
Float fLastSoldier_Level = 0.0
SimSettlements:FactionControlData LastSoldier_FactionControlData
SimSettlements:FactionUnitData LastSoldier_UnitData
Bool bLastSoldier_IsSpecialUnit = false
Bool bLastSoldier_InRaidingParty = false
Int iLastSoldier_Class = 0
Int iLastSoldier_SquadIndex = -1
Bool bLastSoldier_OwnsPowerArmor = false
Bool bLastSoldier_CanOwnPowerArmor = false

Function ShowSoldierMenu(Actor akActorRef, Bool abReshow = false)
	; Configure soldier menu
	ObjectReference kSafeSpawnPoint = SafeSpawnPoint.GetRef()	
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if( ! abReshow)
		; These things aren't being changed from within the menu, so no need to grab them all again
		fLastSoldier_XP = akActorRef.GetValue(SoldierXP)
		fLastSoldier_Level = akActorRef.GetValue(SoldierLevel)
		LastSoldier_FactionControlData = GetFactionControlData(thisWorkshop)
		LastSoldier_UnitData = None
		bLastSoldier_IsSpecialUnit = akActorRef.HasKeyword(SpecialUnitKeyword)
		bLastSoldier_InRaidingParty = akActorRef.IsInFaction(AssaultAttackingFaction)
		iLastSoldier_SquadIndex = SquadManager.GetSquadIndexFromActor(akActorRef)
		bLastSoldier_CanOwnPowerArmor = ! akActorRef.HasKeyword(NoPowerArmorUse)
		bLastSoldier_OwnsPowerArmor = akActorRef.GetLinkedRef(LinkPowerArmor) != None
		
		if(bLastSoldier_IsSpecialUnit)
			LastSoldier_UnitData = GetFactionUnitData(akActorRef, LastSoldier_FactionControlData)
			
			SoldierRankName.ForceRefTo(kSafeSpawnPoint.PlaceAtMe(LastSoldier_UnitData))
		else
			Form RankNameHolder = None
			if(fLastSoldier_Level >= LastSoldier_FactionControlData.RankNameHolders.Length)
				RankNameHolder = LastSoldier_FactionControlData.RankNameHolders[LastSoldier_FactionControlData.RankNameHolders.Length - 1]
			else
				RankNameHolder = LastSoldier_FactionControlData.RankNameHolders[fLastSoldier_Level as Int]
			endif
			
			SoldierRankName.ForceRefTo(kSafeSpawnPoint.PlaceAtMe(RankNameHolder))			
		endif
		
		if(iLastSoldier_SquadIndex >= 0)
			if(iLastSoldier_SquadIndex == SquadManager.iActiveSquadIndex)
				SoldierSquadName.ForceRefTo(SquadManager.PersonalGuardsNameHolder.GetRef())
			else
				SoldierSquadName.ForceRefTo(SquadManager.SquadNameHolders[iLastSoldier_SquadIndex].GetRef())
			endif
		else
			SoldierSquadName.ForceRefTo(SquadManager.NoSquadNameHolder.GetRef())
		endif
	endif
	
	if(bLastSoldier_InRaidingParty)
		gMenu_ForceHideSoldierOptions.SetValue(1.0)
	else
		gMenu_ForceHideSoldierOptions.SetValue(0.0)
	endif
	
	; Check for Workshop Plus and that version supports tracking
	gMenu_WSPlusTracking.SetValueInt(0)
	if(Game.IsPluginInstalled("WorkshopPlus.esp"))
		GlobalVariable modVersion = Game.GetFormFromFile(0x00001ED0, "WorkshopPlus.esp") as GlobalVariable
		
		if(modVersion != None && modVersion.GetValueInt() >= 10)
			gMenu_WSPlusTracking.SetValueInt(1)
		endif
	endif
	
	if(bLastSoldier_IsSpecialUnit)
		gMenu_ArmoryEquipValue.SetValue(-1.0)
	else
		if(akActorRef.HasKeyword(DoNotEquipKeyword))
			gMenu_ArmoryEquipValue.SetValue(0.0)
		else
			gMenu_ArmoryEquipValue.SetValue(1.0)
		endif
	endif
	
	; Power armor
	if(bLastSoldier_OwnsPowerArmor || akActorRef.IsInPowerArmor())
		gMenu_OwnsPowerArmor.SetValueInt(1)
	else
		gMenu_OwnsPowerArmor.SetValueInt(0)
	endif
		
	if(bLastSoldier_CanOwnPowerArmor)
		gMenu_CanOwnPowerArmor.SetValueInt(1)
	else
		gMenu_CanOwnPowerArmor.SetValueInt(0)
	endif
	
	; Check FactionUnitData option to prevent units from being squad members
	if(akActorRef.HasKeyword(VirtualUnitKeyword) || (akActorRef.HasKeyword(SpecialUnitKeyword) && ! GetFactionUnitData(akActorRef, LastSoldier_FactionControlData).bAllowAsPersonalGuard))
		gMenu_CanBeInSquad.SetValue(0.0)
	else
		gMenu_CanBeInSquad.SetValue(1.0)
	endif 
	
	int iSquadIndex = SquadManager.GetSquadIndexFromActor(akActorRef)
	if(iSquadIndex >= 0)
		gMenu_IsInSquad.SetValue(1.0)
		
		if(iSquadIndex == SquadManager.iActiveSquadIndex)
			gMenu_IsInActiveSquad.SetValue(1.0)
		else
			gMenu_IsInActiveSquad.SetValue(0.0)
		endif
	else
		gMenu_IsInSquad.SetValue(0.0)
		gMenu_IsInActiveSquad.SetValue(0.0)
	endif
		
	SoldierHomeLocation.ForceLocationTo(thisWorkshop.myLocation)
	
	
	int i = 0
	Bool bClassFound = false
	while(i < NPCClasses.Length && ! bClassFound)
		if(akActorRef.HasKeyword(NPCClasses[i].ClassKeyword))
			bClassFound = true
			iLastSoldier_Class = i
			
			SoldierClassName.ForceRefTo(NPCClasses[i].ClassName.GetRef())
			
			if(i == iNPCType_Patrol)
				gMenu_IsPatrolling.SetValue(1.0)
				WorkshopScript kPatrolEnd = GetLinkedPatrolWorkshop(akActorRef, abStartingOutpost = false)
				
				WorkshopScript PatrolWorkshop
				if(kPatrolEnd as WorkshopScript)
					PatrolWorkshop = kPatrolEnd as WorkshopScript
				else
					ObjectReference[] kLinkedRefs = kPatrolEnd.GetLinkedRefChildren(WorkshopLinkCenter)
					PatrolWorkshop = kLinkedRefs[0] as WorkshopScript
				endif
				
				if(PatrolWorkshop && PatrolWorkshop.myLocation)
					SoldierGuardLocation.ForceLocationTo(PatrolWorkshop.myLocation)
				else
					SoldierGuardLocation.ForceLocationTo(BlankNameLocation.GetLocation())
				endif
			elseif(i == iNPCType_Supplier)
				gMenu_IsPatrolling.SetValue(1.0)
				WorkshopScript CaravanWorkshop = akActorRef.GetLinkedRef(WorkshopLinkCaravanEnd) as WorkshopScript
				
				if(CaravanWorkshop && CaravanWorkshop.myLocation)
					SoldierGuardLocation.ForceLocationTo(CaravanWorkshop.myLocation)
				else
					SoldierGuardLocation.ForceLocationTo(BlankNameLocation.GetLocation())
				endif
			else
				gMenu_IsPatrolling.SetValue(0.0)
				SoldierGuardLocation.ForceLocationTo(BlankNameLocation.GetLocation())
			endif
		endif
		
		i += 1
	endWhile
	
	if(iLastSoldier_Class == iNPCType_Guard)
		if( ! bExplanationShown_Guard)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Guard.Show()
			bExplanationShown_Guard = true
		endif
	elseif(iLastSoldier_Class == iNPCType_Patrol)
		if( ! bExplanationShown_Patrol)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Patrol.Show()
			bExplanationShown_Patrol = true
		endif
	elseif(iLastSoldier_Class == iNPCType_Worker)
		if( ! bExplanationShown_Worker)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Worker.Show()
			bExplanationShown_Worker = true
		endif
	elseif(iLastSoldier_Class == iNPCType_Warrior)
		if( ! bExplanationShown_Warrior)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Warrior.Show()
			bExplanationShown_Warrior = true
		endif
	endif
	
	
	; Show message
	int iChoice = Menu_Soldier_Manage.Show(Math.Floor((fLastSoldier_XP/GetLevelXPRequired(akActorRef)) * 100))
	
	; Handle selection
	Bool bReshowMenu = false
	; 0 = Cancel
	if(iChoice == 1)
		Form MQForm = Game.GetFormFromFile(0x00001ED5, "WorkshopPlus.esp")
		if(MQForm)
			ScriptObject WSPlusMain = MQForm.CastAs("WorkshopPlus:MainQuest")
			
			if(WSPlusMain)
				Var[] kArgs = new Var[1]
				kArgs[0] = akActorRef
				WSPlusMain.CallFunction("TrackItems", kArgs)
			endif
		endif
	elseif(iChoice == 2)
		; Turn off armory equip
		akActorRef.AddKeyword(DoNotEquipKeyword)
		bReshowMenu = true
	elseif(iChoice == 3)
		; Turn on armory equip
		akActorRef.RemoveKeyword(DoNotEquipKeyword)
		bReshowMenu = true
	elseif(iChoice == 4)
		; Change class
		bReshowMenu = (ShowReassignMenu(akActorRef) == false) as Bool
	elseif(iChoice == 5)
		; Change patrol destination
		bReshowMenu = (SelectNewPatrolRoute(akActorRef, thisWorkshop) == false) as Bool
		
		ResourceManager.UpdateHUD()
	elseif(iChoice == 6)
		; Change home location
		bReshowMenu = (SelectNewHomeOutpost(akActorRef)	== false) as Bool
		ResourceManager.UpdateHUD()
	elseif(iChoice == 7)
		if( ! bExplanationShown_PersonalGuards)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_PersonalGuards01.Show()
			Explanation_PersonalGuards02.Show()
			Explanation_PersonalGuards03.Show()
			bExplanationShown_PersonalGuards = true
		endif
		
		; Add to Squad
		bReshowMenu = (SquadManager.ShowAddToSquadMenu(akActorRef) == false) as Bool
	elseif(iChoice == 8)
		; Add to different Squad
		bReshowMenu = (SquadManager.ShowAddToSquadMenu(akActorRef) == false) as Bool
	elseif(iChoice == 9)
		; Dismiss from squad
		SquadManager.RemoveActorFromSquad(akActorRef, iSquadIndex)
	elseif(iChoice == 10)
		; Power armor assignment mode
		PowerArmorAssignmentMode(akActorRef)
	elseif(iChoice == 11)
		; Unassign power armor
		UnassignPowerArmor(akActorRef)
	endif
	
	if(bReshowMenu)
		ShowSoldierMenu(akActorRef, abReshow = true)
	endif
EndFunction


Bool Function ShowReassignMenu(Actor akActorRef)
	gMenu_ShowClassOption_Guard.SetValue(1.0)
	gMenu_ShowClassOption_Patrol.SetValue(1.0)
	gMenu_ShowClassOption_Worker.SetValue(1.0)
	gMenu_ShowClassOption_Warrior.SetValue(1.0)
	
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if(thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword))
		; Faction NPCs can only be warriors and workers while stationed in Outposts
		gMenu_ShowClassOption_Warrior.SetValue(0.0)
		gMenu_ShowClassOption_Worker.SetValue(0.0)
	endif
	
	if(iLastSoldier_Class == iNPCType_Guard)
		gMenu_ShowClassOption_Guard.SetValue(0.0)
	elseif(iLastSoldier_Class == iNPCType_Patrol)
		gMenu_ShowClassOption_Patrol.SetValue(0.0)
	elseif(iLastSoldier_Class == iNPCType_Worker)
		gMenu_ShowClassOption_Worker.SetValue(0.0)
	elseif(iLastSoldier_Class == iNPCType_Warrior)
		gMenu_ShowClassOption_Warrior.SetValue(0.0)
	else
		return false; NPC Should not get the reassign menu
	endif	
	
	int iChoice = Menu_Soldier_Manage_Reassign.Show()
	int iClassChange = -1
	if(iChoice == 1) ; 0 = Cancel
		; Guard
		if( ! bExplanationShown_Guard)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Guard.Show()
			bExplanationShown_Guard = true
		endif
	
		if(SetupGuardDuty(akActorRef, thisWorkshop))	
			thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
			ResourceManager.UpdateHUD()
			iClassChange = iNPCType_Guard
		endif
	elseif(iChoice == 2)
		; Patrol
		if( ! bExplanationShown_Patrol)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Patrol.Show()
			bExplanationShown_Patrol = true
		endif
	
		if(SelectNewPatrolRoute(akActorRef, thisWorkshop))
			thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
			ResourceManager.UpdateHUD()
			iClassChange = iNPCType_Patrol
		endif
	elseif(iChoice == 3)
		; Warrior
		if( ! bExplanationShown_Warrior)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Warrior.Show()
			bExplanationShown_Warrior = true
		endif
	
		iClassChange = iNPCType_Warrior
	elseif(iChoice == 4)
		; Worker
		if( ! bExplanationShown_Worker)
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			Explanation_Class_Worker.Show()
			bExplanationShown_Worker = true
		endif
		
		iClassChange = iNPCType_Worker
	endif
	
	if(iClassChange >= 0)
		ChangeNPCClass(akActorRef, iClassChange, thisWorkshop)
		
		Var[] kArgs = new Var[4]
		kArgs[0] = akActorRef
		kArgs[1] = thisWorkshop
		kArgs[2] = iClassChange
		kArgs[3] = iLastSoldier_Class
		
		SendCustomEvent("PlayerChangedNPCRole", kArgs)
		
		Idle ConfirmIdle = GetFactionControlData(thisWorkshop).OverrideSalute
	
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
		
		if( ! bExplanationShown_HostileTakeover)
			; Check if last guard or warrior is gone
			int[] iNPCTypes = new Int[2]
			iNPCTypes[0] = iNPCType_Guard
			iNPCTypes[1] = iNPCType_Warrior
			
			Actor[] kSoldiers = GetWorkshopActors(thisWorkshop, iNPCTypes)
			
			if(kSoldiers.Length == 0)
				OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
				Explanation_HostileTakeover.Show()
				bExplanationShown_HostileTakeover = true
			endif
		endif
		
		return true
	endif
	
	return false
EndFunction


Function TriggerMoveMenu(Actor akActorRef, Bool abAllowOutposts = true, Bool abAllowVassals = true, Bool abAllowSettlements = true)
	; Move actors between settlements controlled by the same faction or to uncontrolled settlements
	PreparingMoveOptions.Show()
	
	WorkshopScript kCurrentWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	; Prepare valid options
	ConfigureSettlementSelectFilter(akOriginWorkshopRef = kCurrentWorkshop, abIncludeOutposts = abAllowOutposts, abIncludeVassals = abAllowVassals, abIncludeSettlements = abAllowSettlements, aControllingFaction = GetFactionControlData(kCurrentWorkshop))
	
	; Present menu
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_MoveCivilian, aLocToHighlight = None, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = ExcludeSettlementList)
	
	; Restore options
	ClearSettlementSelectFilter()
	
	; Move actor if option selected
	if(ChosenLocation != None)
		WorkshopScript requestedWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(requestedWorkshop)
			if(akActorRef.GetActorBase().IsUnique())
				WorkshopParent.AddPermanentActorToWorkshopPUBLIC(akActorRef, requestedWorkshop.GetWOrkshopID(), bAutoAssign = false)
			else
				WorkshopParent.AddActorToWorkshopPUBLIC(akActorRef as WorkshopNPCScript, workshopRef = requestedWorkshop)
			endif
		endif
	endif	
EndFunction


Bool Function SetupGuardDuty(Actor akActorRef, WorkshopScript akOutpostRef)
	; Use playerRef. If we use the NPC with the assign keywords, it will limit us by the vanilla rules for number of NPCs at a settlement
	
	; Only display this faction's Outposts and Vassals
	ConfigureSettlementSelectFilter(akOriginWorkshopRef = akOutpostRef, abIncludeOutposts = true, abIncludeVassals = true, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = LastSoldier_FactionControlData) 
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_Guard, aLocToHighlight = akOutpostRef.GetCurrentLocation(), abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = ExcludeSettlementList)

	ClearSettlementSelectFilter()
	
	if(ChosenLocation)
		; Player chose somewhere, move them to this workshop
		WorkshopScript requestedWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(requestedWorkshop)
			if(AddActorToOutpost(akActorRef, requestedWorkshop))
				akActorRef.EvaluatePackage()
				
				UnassignedResidentsInVassals.AddRef(akActorRef)
				StartTimerGameTime(0.33, iTimerID_Autoassignment)
				
				return true
			endif
		endif
	endif
	
	return false
EndFunction


Bool Function SetLinkedPatrolWorkshop(Actor akActorRef, WorkshopScript akWorkshopRef, Bool abStartingOutpost = true)
	if( ! akActorRef || ! akWorkshopRef)
		return false
	endif
	
	Keyword Linkword = LinkPatrolStart
	if( ! abStartingOutpost)
		Linkword = LinkPatrolEnd
	endif
	
	ObjectReference kCenter = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	if(kCenter)
		akActorRef.SetLinkedRef(kCenter, Linkword)
	else
		akActorRef.SetLinkedRef(akWorkshopRef, Linkword)
	endif
EndFunction


WorkshopScript Function GetLinkedPatrolWorkshop(Actor akActorRef, Bool abStartingOutpost = true)
	Keyword Linkword = LinkPatrolStart
	if( ! abStartingOutpost)
		Linkword = LinkPatrolEnd
	endif
	
	ObjectReference kLinkedRef = akActorRef.GetLinkedRef(Linkword)
	WorkshopScript linkedWorkshop = kLinkedRef as WorkshopScript
	if( ! linkedWorkshop)
		ObjectReference[] kTryToFindWorkshop = kLinkedRef.GetRefsLinkedToMe(WorkshopLinkCenter) ; GetRefsLinkedToMe allows for getting "parent linked" items from children
		
		int i = 0
		while(i < kTryToFindWorkshop.Length && ! linkedWorkshop)
			linkedWorkshop = kTryToFindWorkshop[i] as WorkshopScript
			
			i += 1
		endWhile
	endif
	
	return linkedWorkshop
EndFunction


Bool Function SelectNewPatrolRoute(Actor akActorRef, ObjectReference akStartingRef)
	; Use playerRef. If we use the NPC with the assign keywords, it will limit us by the vanilla rules for number of NPCs at a settlement
	
	WorkshopScript asWorkshopOrigin = akStartingRef as WorkshopScript
	Bool bOriginIsVassal = false
	if(asWorkshopOrigin)
		bOriginIsVassal = asWorkshopOrigin.HasKeyword(ConquerorMechanicsVassalKeyword)
		; Only display this faction's other Outposts and Vassals, and only show Vassals if the origin is an outpost
		ConfigureSettlementSelectFilter(akOriginWorkshopRef = asWorkshopOrigin, abIncludeOutposts = true, abIncludeVassals = ( ! bOriginIsVassal), abIncludeSettlements = false, abExcludeOrigin = true, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = LastSoldier_FactionControlData) 
	endif
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_Patrol, aLocToHighlight = GetLinkedPatrolWorkshop(akActorRef, abStartingOutpost = false).GetCurrentLocation(), abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = ExcludeSettlementList)
	
	ClearSettlementSelectFilter()

	if(ChosenLocation)
		; Player chose somewhere, change their patrol link
		WorkshopScript requestedWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(requestedWorkshop)
			if(requestedWorkshop == asWorkshopOrigin)
				Warning_CannotPatrolToHomeLocation.Show()
			else
				if( ! bOriginIsVassal || AddActorToOutpost(akActorRef, requestedWorkshop))
					if(bOriginIsVassal)
						; We just added them to the target outpost as we always want Patrols to start at an Outpost so they require a bed/home - so now we need to reverse the start and end
						akStartingRef = requestedWorkshop ; Hold temporarily
						requestedWorkshop = asWorkshopOrigin	
						asWorkshopOrigin = akStartingRef as WorkshopScript
					endif
					
					return SetupPatrolRoute(akActorRef, asWorkshopOrigin, requestedWorkshop)
				endif
			endif
		endif
	endif
	
	return false
EndFunction


Bool Function SetupPatrolRoute(Actor akActorRef, WorkshopScript akOriginRef, WorkshopScript akDestinationRef)
	SetLinkedPatrolWorkshop(akActorRef, akOriginRef)
	SetLinkedPatrolWorkshop(akActorRef, akDestinationRef, abStartingOutpost = false)
	
	akActorRef.EvaluatePackage()
	
	; Increase control in target workshop
	SimSettlements:FactionUnitData SpecialUnitData = None
	int iLevel = -1
	if(akActorRef.HasKeyword(SpecialUnitKeyword))
		SpecialUnitData = GetFactionUnitData(akActorRef)
	else
		iLevel = akActorRef.GetValue(SoldierLevel) as Int
	endif
	
	Float fControlValue = ResourceManager.GetControlProvided(iNPCType_Patrol, akOriginRef.GetWorkshopID(), iLevel, SpecialUnitData)
	SimSettlementsConqueror:OutpostData EndOutpostDataStore = GetOutpostDataStore(akDestinationRef.GetWorkshopID())
	EndOutpostDataStore.fControlGenerated += fControlValue
	EndOutpostDataStore.iInboundPatrols += 1
	
	; Unassign from other jobs
	WorkshopNPCScript asWorkshopNPC = akActorRef as WorkshopNPCScript
	if(asWorkshopNPC)
		ObjectReference[] OwnedObjects = (asWorkshopNPC.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript).GetWorkshopOwnedObjects(asWorkshopNPC)
		int i = 0
		while(i < OwnedObjects.Length)
			if( ! (OwnedObjects[i] as WorkshopObjectScript).IsBed() && ! OwnedObjects[i].HasKeyword(PlotSpawnedKeyword) && ( ! OwnedObjects[i] as SimSettlements:SimPlot || (OwnedObjects[i] as SimSettlements:SimPlot).PlotTypeKeyword != ResidentialTypeKeyword))
				WorkshopParent.UnassignActorFromObjectPUBLIC(asWorkshopNPC, OwnedObjects[i] as WorkshopObjectScript, bTryToAssignResources = false)
			endif
			
			i += 1
		endWhile
	endif
	
	; Add to caravan alias so other autoassignments don't attempt to run
	WorkshopParent.CaravanActorAliases.AddRef(akActorRef)
	(akActorRef as WorkshopNPCScript).myBrahmin = akActorRef ; Set actor as his own brahmin ref to avoid the game spawning them one
	
	Var[] kArgs = new Var[3]
	kArgs[0] = akActorRef
	kArgs[1] = akOriginRef
	kArgs[2] = akDestinationRef
	
	SendCustomEvent("PatrolAdded", kArgs)
	
	return true
EndFunction


Function EndPatrolRoute(Actor akActorRef)
	WorkshopScript kStartWorkshop = GetLinkedPatrolWorkshop(akActorRef)
	WorkshopScript kEndWorkshop = GetLinkedPatrolWorkshop(akActorRef, abStartingOutpost = false)
				
	akActorRef.SetLinkedRef(None, LinkPatrolStart)
	akActorRef.SetLinkedRef(None, LinkPatrolEnd)
	
	if( ! akActorRef.Is3dLoaded() && kStartWorkshop)
		akActorRef.MoveTo(kStartWorkshop)
	endif
	
	; Reduce control in target workshop
	SimSettlements:FactionUnitData SpecialUnitData = None
	int iLevel = -1
	if(akActorRef.HasKeyword(SpecialUnitKeyword))
		SpecialUnitData = GetFactionUnitData(akActorRef)
	else
		iLevel = akActorRef.GetValue(SoldierLevel) as Int
	endif
	
	Float fControlValue = ResourceManager.GetControlProvided(iNPCType_Patrol, kStartWorkshop.GetWorkshopID(), iLevel, SpecialUnitData)
	SimSettlementsConqueror:OutpostData EndOutpostDataStore = GetOutpostDataStore(kEndWorkshop.GetWorkshopID())
	EndOutpostDataStore.fControlGenerated -= fControlValue
	EndOutpostDataStore.iInboundPatrols -= 1
	
	PatrollingSoldiers.RemoveRef(akActorRef)
	WorkshopParent.CaravanActorAliases.RemoveRef(akActorRef)
	(akActorRef as WorkshopNPCScript).myBrahmin = None
	
	Var[] kArgs = new Var[3]
	kArgs[0] = akActorRef
	kArgs[1] = kStartWorkshop
	kArgs[2] = kEndWorkshop
	
	SendCustomEvent("PatrolRemoved", kArgs)
EndFunction


Function EndPatrolsToSettlement(WorkshopScript akWorkshopRef)
	ObjectReference[] kPatrols
	ObjectReference kCenter = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	if(kCenter != None)
		kPatrols = kCenter.GetLinkedRefChildren(LinkPatrolEnd)
	else
		kPatrols = akWorkshopRef.GetLinkedRefChildren(LinkPatrolEnd)
	endif
	
	int i = 0
	while(i < kPatrols.Length)
		EndPatrolRoute(kPatrols[i] as Actor)
		
		i += 1
	endWhile
EndFunction


Function GroupPatrols(WorkShopScript akWorkshopRef)
	ObjectReference[] kPatrols
	ObjectReference kCenter = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	if(kCenter != None)
		kPatrols = kCenter.GetLinkedRefChildren(LinkPatrolStart)
	else
		kPatrols = akWorkshopRef.GetLinkedRefChildren(LinkPatrolStart)
	endif
	
	ObjectReference[] kDestinations = new ObjectReference[0]
	ObjectReference[] kGrouped = new ObjectReference[0]
	
	int i = 0
	while(i < kPatrols.Length)
		ObjectReference kPatrolRef = kPatrols[i]
		
		if(kGrouped.Find(kPatrolRef) < 0)
			ObjectReference kDestination = kPatrols[i].GetLinkedRef(LinkPatrolEnd)
			
			if(kDestinations.Find(kDestination) < 0)
				kDestinations.Add(kDestination)
				
				int j = 0
				while(j < kPatrols.Length)
					if(kPatrols[j] != kPatrolRef && kGrouped.Find(kPatrols[j]) < 0)
						ObjectReference thisEnd = kPatrols[j].GetLinkedRef(LinkPatrolEnd)
						
						if(kDestination == thisEnd)
							kGrouped.Add(kPatrols[j])
							
							kPatrols[j].MoveTo(kPatrolRef)
						endif
					endif
					
					j += 1
				endWhile
			endif
			
			kGrouped.Add(kPatrolRef)
		endif
		
		i += 1
	endWhile
	
	
	if(kCenter != None)
		kPatrols = kCenter.GetLinkedRefChildren(LinkPatrolEnd)
	else
		kPatrols = akWorkshopRef.GetLinkedRefChildren(LinkPatrolEnd)
	endif
	
	kDestinations = new ObjectReference[0]
	kGrouped = new ObjectReference[0]
	
	i = 0
	while(i < kPatrols.Length)
		ObjectReference kPatrolRef = kPatrols[i]
		
		if(kGrouped.Find(kPatrolRef) < 0)
			ObjectReference kOrigin = kPatrols[i].GetLinkedRef(LinkPatrolStart)
			
			if(kDestinations.Find(kOrigin) < 0)
				kDestinations.Add(kOrigin)
				
				int j = 0
				while(j < kPatrols.Length)
					if(kPatrols[j] != kPatrolRef && kGrouped.Find(kPatrols[j]) < 0)
						ObjectReference thisStart = kPatrols[j].GetLinkedRef(LinkPatrolStart)
						
						if(kOrigin == thisStart)
							kGrouped.Add(kPatrols[j])
							
							kPatrols[j].MoveTo(kPatrolRef)
						endif
					endif
					
					j += 1
				endWhile
			endif
			
			kGrouped.Add(kPatrolRef)
		endif
		
		i += 1
	endWhile
EndFunction


Bool Function SelectNewHomeOutpost(Actor akActorRef)
	; Use playerRef. If we use the NPC with the assign keywords, it will limit us by the vanilla rules for number of NPCs at a settlement
	
	SimSettlements:FactionControlData SoldierFactionControlData = GetFactionControlDataFromActor(akActorRef)
	
	; Limit to outposts controlled by this faction
	ConfigureSettlementSelectFilter(abIncludeOutposts = true, abIncludeVassals = false, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = SoldierFactionControlData) 
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostWorkshopKeywordFormlist)
	
	ClearSettlementSelectFilter()
	
	if(ChosenLocation)
		; Player chose somewhere, send them there
		WorkshopScript previousWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		WorkshopScript requestedWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(requestedWorkshop && ( ! previousWorkshop || previousWorkshop != requestedWorkshop))
			if(AddActorToOutpost(akActorRef, requestedWorkshop))
				akActorRef.EvaluatePackage()
				
				return true
			endif
		endif
	endif
	
	return false
EndFunction

Bool Function DoesActorHaveAllAssignments(Actor akActorRef)
	Bool bHasJob = false
	Bool bHasHome = false
	
	if(PatrollingSoldiers.Find(akActorRef) >= 0 || WorkshopParent.CaravanActorAliases.Find(akActorRef) >= 0)
		bHasJob = true
	endif
	
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if( ! thisWorkshop)
		return false
	endif
	
	ObjectReference[] OwnedObjects = thisWorkshop.GetWorkshopOwnedObjects(akActorRef)

	int i = 0
	while(i < OwnedObjects.Length && (bHasJob == false || bHasHome == false))
		if( ! OwnedObjects[i].IsDisabled())
			SimSettlements:SimPlot asPlot = OwnedObjects[i] as SimSettlements:SimPlot
			
			if(asPlot)
				if(asPlot.PlotTypeKeyword == ResidentialTypeKeyword)
					bHasHome = true
				else
					bHasJob = true
				endif
			elseif( ! OwnedObjects[i].HasKeyword(PlotSpawnedKeyword))
				if(OwnedObjects[i] as WorkshopObjectScript)
					if((OwnedObjects[i] as WorkshopObjectScript).IsBed())
						bHasHome = true
					else
						bHasJob = true
					endif
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	if(thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword) && akActorRef.IsInFaction(PlayableFaction))
		int iClassIndex = GetClassIndexFromActor(akActorRef)
		
		if(iClassIndex == iNPCType_Guard)
			if(bHasJob)
				bHasHome = true ; We don't care if the guard has a house in the Vassal
			endif
		endif
	endif
	
	return (bHasHome == true && bHasJob == true)
EndFunction


Bool Function DoesActorHaveHome(Actor akActorRef)
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if( ! thisWorkshop)
		return false
	endif
	
	ObjectReference[] OwnedObjects = thisWorkshop.GetWorkshopOwnedObjects(akActorRef)

	int i = 0
	while(i < OwnedObjects.Length)
		if( ! OwnedObjects[i].IsDisabled())
			SimSettlements:SimPlot asPlot = OwnedObjects[i] as SimSettlements:SimPlot
			
			if(asPlot)
				if(asPlot.PlotTypeKeyword == ResidentialTypeKeyword)
					return true
				endif
			elseif( ! OwnedObjects[i].HasKeyword(PlotSpawnedKeyword))
				if(OwnedObjects[i] as WorkshopObjectScript)
					if((OwnedObjects[i] as WorkshopObjectScript).IsBed())
						return true
					endif
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	if(thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword) && akActorRef.IsInFaction(PlayableFaction))
		int iClassIndex = GetClassIndexFromActor(akActorRef)
		
		if(iClassIndex == iNPCType_Guard)
			return true
		endif
	endif
	
	return false
EndFunction


Bool Function DoesActorHaveJob(Actor akActorRef)
	if(PatrollingSoldiers.Find(akActorRef) >= 0 || WorkshopParent.CaravanActorAliases.Find(akActorRef) >= 0)
		return true
	endif
	
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	if( ! thisWorkshop)
		return false
	endif
	
	ObjectReference[] OwnedObjects = thisWorkshop.GetWorkshopOwnedObjects(akActorRef)

	int i = 0
	while(i < OwnedObjects.Length)
		if( ! OwnedObjects[i].IsDisabled())
			SimSettlements:SimPlot asPlot = OwnedObjects[i] as SimSettlements:SimPlot
			
			if(asPlot)
				if(asPlot.PlotTypeKeyword != ResidentialTypeKeyword)
					return true
				endif
			elseif( ! OwnedObjects[i].HasKeyword(PlotSpawnedKeyword))
				if(OwnedObjects[i] as WorkshopObjectScript)
					if( ! (OwnedObjects[i] as WorkshopObjectScript).IsBed())
						return true
					endif
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	return false
EndFunction


Function HandleOutpostChanged(Actor akActorRef, WorkshopScript akNewWorkshopRef, WorkshopScript akPreviousWorkshopRef = None)
	; Reset their status in auto assign arrays
	UnassignedResidentsInVassals.RemoveRef(akActorRef)
	UnassignedResidentsInOutposts.RemoveRef(akActorRef)
	
	if( ! DoesActorHaveAllAssignments(akActorRef))
		if(akNewWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword))
			UnassignedResidentsInOutposts.AddRef(akActorRef)
		elseif(akNewWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
			UnassignedResidentsInVassals.AddRef(akActorRef)
		endif			
	endif
	
	int iClass = GetClassIndexFromActor(akActorRef)
	if(iClass >= 0)
		if(iClass == iNPCType_Patrol)
			; Change up patrol links
			WorkshopScript kPatrolStart = GetLinkedPatrolWorkshop(akActorRef)
			WorkshopScript kPatrolEnd = GetLinkedPatrolWorkshop(akActorRef, abStartingOutpost = false)
			
			if(kPatrolEnd == akNewWorkshopRef)
				; NPC moved to the location they were patrolling - so just reverse things - which means we don't have to tweak control score
				SetLinkedPatrolWorkshop(akActorRef, kPatrolEnd)
				SetLinkedPatrolWorkshop(akActorRef, kPatrolStart, abStartingOutpost = false)
				
				; Manually call an update to the Inbound Patrol counter
				ChangeInboundPatrolCount(kPatrolEnd, -1)
				ChangeInboundPatrolCount(kPatrolStart, 1)
			else
				; Otherwise, just change starting position to new workshop - control score will get updated from NPC changing start location
				SetLinkedPatrolWorkshop(akActorRef, akNewWorkshopRef)
			endif
			
			akActorRef.EvaluatePackage()
		else
			if(akPreviousWorkshopRef != None)
				; Add all other items to our queue of unassigned objects
				ObjectReference[] OwnedObjects = akPreviousWorkshopRef.GetWorkshopOwnedObjects(akActorRef)
				
				if(akPreviousWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword))
					UnassignedObjectsInOutposts.AddArray(OwnedObjects)
				elseif(akPreviousWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
					UnassignedObjectsInVassals.AddArray(OwnedObjects)
				endif
			endif			
						
			StartTimerGameTime(0.033, iTimerID_Autoassignment) ; Shortest possible game time timer is 2 minutes - basically want to reset the autoassignment timer to happen as soon as possible
		endif		
	endif
EndFunction


Function ChangeInboundPatrolCount(WorkshopScript akWorkshopRef, Int aiAdjustBy)
	SimSettlementsConqueror:OutpostData thisOutpostDataStore = GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	if(thisOutpostDataStore)
		thisOutpostDataStore.iInboundPatrols += aiAdjustBy
	endif
EndFunction

Int Function GetClassIndexFromActor(Actor akActorRef)
	int i = 0
	while(i < NPCClasses.Length)
		if(akActorRef.HasKeyword(NPCClasses[i].ClassKeyword))
			return i
		endif
		
		i += 1
	endWhile
	
	return -1
EndFunction


Function ChangeNPCClass(Actor akActorRef, Int aiClassIndex, WorkshopScript akOutpostRef = None)
	RegisterForRemoteEvent(akActorRef, "OnWorkshopNPCTransfer")
	
	if( ! akOutpostRef)
		akOutpostRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		
		if( ! akOutpostRef)
			return
		endif
	endif
	
	ClearNPCClasses(akActorRef, akOutpostRef)
	
	if(akActorRef.IsCreated())		
		if(akOutpostRef)
			Location kTargetLocation = akOutpostRef.myLocation
			if(kTargetLocation == None)
				kTargetLocation = akOutpostRef.GetCurrentLocation()
			endif
			
			if((akActorRef as WorkshopNPCScript).bIsSynth)
				akActorRef.SetLocRefType(kTargetLocation, NPCClasses[iNPCType_Synth].ClassRefType)
			else
				akActorRef.SetLocRefType(kTargetLocation, NPCClasses[aiClassIndex].ClassRefType)
			endif
			akActorRef.ClearFromOldLocations() ; Clear old ref type
		endif
	elseif(aiClassIndex == iNPCType_Leader)
		; Non-Created NPCs can't have new location ref types, so we'll add them the leadership to a special array where they can be detected
		; TODO - Expand this to have a Permanent ref collection for all types so that unique and other permanent actors can still be given roles, note that if we do this - we need to ensure the GetWorkshopActors function skips those collections when looping PermanentActorAliases during Civilian check
		PermanentLeadership.AddRef(akActorRef)
	endif
	
	int iLevel = -1
	SimSettlements:FactionUnitData thisUnitData = None
	if(akActorRef.HasKeyword(SpecialUnitKeyword))
		thisUnitData = GetFactionUnitData(akActorRef, GetFactionControlData(akOutpostRef))
	else
		; Only increment if class is warrior and not a special unit
		iLevel = akActorRef.GetValue(SoldierLevel) as Int
	endif
	
	AdjustDataStoreCounts(akOutpostRef, akActorRef, aiClassIndex, 1, thisUnitData, iLevel)
	
	if(aiClassIndex == iNPCType_Patrol)
		PatrollingSoldiers.AddRef(akActorRef)
	endif
	
	akActorRef.AddKeyword(ClassConfigured)
	akActorRef.AddKeyword(NPCClasses[aiClassIndex].ClassKeyword)
	
	ResourceManager.UpdateHUD()
EndFunction


Function ClearNPCClasses(Actor akActorRef, WorkshopScript akOutpostRef = None)
	int iPreviousClassIndex = GetClassIndexFromActor(akActorRef)
	
	int iLevel = -1				
	SimSettlements:FactionUnitData thisUnitData = None
	if(akActorRef.HasKeyword(SpecialUnitKeyword))
		thisUnitData = GetFactionUnitData(akActorRef, GetFactionControlData(akOutpostRef))
	else
		iLevel = akActorRef.GetValue(SoldierLevel) as Int
	endif
	
	AdjustDataStoreCounts(akOutpostRef, akActorRef, iPreviousClassIndex, -1, thisUnitData, iLevel)
	
	if(iPreviousClassIndex >= 0 && akOutpostRef && akActorRef.IsCreated() && ! akActorRef.HasLocRefType(SettlementLeaderRefType) && ! akActorRef.HasLocRefType(BossRefType)) ; Leave the default ref types for settlers so we don't break them
		Location LocationToClearRef = akOutpostRef.myLocation
		if(LocationToClearRef == None)
			LocationToClearRef = akOutpostRef.GetCurrentLocation()
		endif
		
		akActorRef.SetLocRefType(LocationToClearRef, None)
		akActorRef.ClearFromOldLocations() ; Clear old ref type
	endif
	
	if(PatrollingSoldiers.Find(akActorRef) >= 0)
		; End the patrol route
		EndPatrolRoute(akActorRef)
		PatrollingSoldiers.RemoveRef(akActorRef)
	endif
	
	int i = 0
	while(i < NPCClasses.Length)	
		akActorRef.RemoveKeyword(NPCClasses[i].ClassKeyword)
		
		i += 1
	endWhile
	
	akActorRef.RemoveKeyword(ClassConfigured)
EndFunction


Function ClearNPCClassesFromResidents(WorkshopScript akWorkshopRef, LocationRefType aApplyRefType = None)
	if( ! akWorkshopRef)
		return
	endif
	
	Actor[] WorkshopActors = GetWorkshopActors(akWorkshopRef)
	int i = 0
	while(i < WorkshopActors.Length)
		ClearNPCClasses(WorkshopActors[i], akWorkshopRef)
		
		if(aApplyRefType == None)
			if( ! WorkshopActors[i].HasLocRefType(SettlementLeaderRefType) && ! WorkshopActors[i].HasLocRefType(BossRefType))
				aApplyRefType = BossRefType
			endif
		endif
		
		if(aApplyRefType)
			; This way we can ensure the residents can still be grabbed by GetWorkshopActors
			WorkshopActors[i].SetLocRefType(akWorkshopRef.myLocation, aApplyRefType)
			WorkshopActors[i].ClearFromOldLocations() ; Clear old ref type
		endif
		
		i += 1
	endWhile
EndFunction


Function ConfigureDefaultNPCClassForResidents(WorkshopScript akWorkshopRef, SimSettlements:FactionControlData aFactionControl = None)
	if( ! akWorkshopRef)
		return
	endif
	
	if( ! aFactionControl)
		aFactionControl = GetFactionControlData(akWorkshopRef)
		
		if( ! aFactionControl)
			return
		endif
	endif
	
	Actor[] WorkshopActors = GetWorkshopActors(akWorkshopRef)
	int i = 0
	while(i < WorkshopActors.Length)
		ConfigureDefaultNPCClass(WorkshopActors[i] as WorkshopNPCScript, akWorkshopRef, aFactionControl)
	
		i += 1
	endWhile
EndFunction


SimSettlements:FactionUnitData Function GetFactionUnitData(Actor akActorRef, SimSettlements:FactionControlData aFactionControlData = None)
	; TODO - Add support for cross-faction special units (aka Mercenaries). To do this we'll need to be able to look up FactionUnitData directly from the NPC somehow
	if( ! akActorRef)
		return None
	endif
	
	if( ! aFactionControlData)
		int iWorkshopID = -1
		
		if(akActorRef as WorkshopNPCScript)
			iWorkshopID = (akActorRef as WorkshopNPCScript).GetWorkshopID()
		endif
		
		if(iWorkshopID < 0)
			return None
		endif
		
		WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(iWorkshopID)
		
		aFactionControlData = GetFactionControlData(thisWorkshop)
		
		if( ! aFactionControlData)
			return None
		endif
	endif
	
	ActorBase ActorBaseForm = akActorRef.GetActorBase()
	
	
	int i = 0
	while(i < aFactionControlData.SpecialUnits.Length)
		if(akActorRef.HasKeyword(aFactionControlData.SpecialUnits[i].UnitKeyword) || (ActorBaseForm && ActorBaseForm == aFactionControlData.SpecialUnits[i].UnitForm))
			return aFactionControlData.SpecialUnits[i]
		endif
		
		i += 1
	endWhile
	
	return None
EndFunction


Int Function PresentTransferForcesMenu(WorkshopScript akOutpostRef, Int[] aNPCTypes = None, Bool abTransferAll = false)
	Int iTransferCount = -1
	SimSettlements:FactionControlData thisControlData = GetFactionControlData(akOutpostRef)
	Actor[] kActorRefs = GetWorkshopActors(akOutpostRef, aNPCTypes)
	
	if( ! abTransferAll)
		gTransferMenu_Max.SetValue(kActorRefs.Length)
		
		iTransferCount = TransferForcesMenu_Count.Show()
		
		if(iTransferCount == 16)
			iTransferCount = kActorRefs.Length
		endif
	else
		iTransferCount = kActorRefs.Length
	endif
	
	if(iTransferCount == 0)
		return 0
	endif
	
	ConfigureSettlementSelectFilter(akOriginWorkshopRef = akOutpostRef, abIncludeOutposts = true, abIncludeVassals = false, abIncludeSettlements = false, abExcludeOrigin = true, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = thisControlData) ; Only display this faction's other outposts
	
	; Show all of our outposts
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, None, None, akExcludeKeywordList = ExcludeSettlementList, abExcludeZeroPopulation = false, abOnlyOwnedWorkshops = true, abTurnOffHeader = true, abOnlyPotentialVassalSettlements = false, abDisableReservedByQuests = false)
	
	ClearSettlementSelectFilter()
	
	if(ChosenLocation)
		WorkshopScript kTargetSettlement = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if( ! kTargetSettlement)
			CouldNotFindSettlementAtLocation.Show()
		else
			int i = 0
			int iTransferred = 0
			while(i < kActorRefs.Length && i < iTransferCount)
				if(AddActorToOutpost(kActorRefs[i], kTargetSettlement))
					iTransferred += 1
				endif				
				
				i += 1
			endWhile
			
			ResourceManager.UpdateHUD()
			
			return iTransferred
		endif
	endif
	
	return 0
EndFunction


Function ConfigureSettlementSelectFilter(WorkshopScript akOriginWorkshopRef = None, Bool abIncludeOutposts = true, Bool abIncludeVassals = false, Bool abIncludeSettlements = false, Bool abExcludeOrigin = true, Bool abExcludePlayerOwned = false, Bool abPlayerControlledOnly = true, Bool abPlayerKnownOnly = true, SimSettlements:FactionControlData aControllingFaction = None, Bool abExcludeLeaderless = false)
	; Loop through and prepare which settlements to show
	WorkshopScript[] kWorkshops = WorkshopParent.Workshops
	
	int i = 0
	int iAvailable = 0
	while(i < kWorkshops.Length)
		SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(kWorkshops[i].GetWorkshopID())
		
		bool bEligible = true
		bool bIsOutpost = kWorkshops[i].HasKeyword(ConquerorMechanicsOutpostKeyword)
		bool bIsVassal = kWorkshops[i].HasKeyword(ConquerorMechanicsVassalKeyword)
		bool bIsNeither = ( ! bIsOutpost && ! bIsVassal)
		bool bControlledByPlayer = (kWorkshops[i].OwnedByPlayer || (aControllingFaction != None && thisDataStore.ControllingFactionOverrides == aControllingFaction))
		
		if( ! abIncludeOutposts && bIsOutpost)
			bEligible = false
		endif
		
		if(bEligible && ! abIncludeVassals && bIsVassal)
			bEligible = false
		endif
		
		if(bEligible && ! abIncludeSettlements && bIsNeither)
			bEligible = false
		endif
				
		if(bEligible &&kWorkshops[i] == akOriginWorkshopRef && abExcludeOrigin)
			bEligible = false
		endif
		
		if(bEligible)
			if(bControlledByPlayer)
				if(abExcludePlayerOwned)
					bEligible = false
				endif
			elseif(abPlayerControlledOnly && ! bControlledByPlayer)
				; Requested player controlled and this workshop is neither owned or controlled by the selected faction
				bEligible = false
			endif
		endif
		
		if(bEligible && abPlayerKnownOnly && ! bControlledByPlayer && ! kWorkshops[i].HasKeyword(PlayerKnowsSettlement) && kWorkshops[i].myMapMarker != None && ! kWorkshops[i].myMapMarker.IsMapMarkerVisible())
			bEligible = false
		endif
		
		if(bEligible && aControllingFaction != None && (thisDataStore.ControllingFactionOverrides != aControllingFaction && ( ! abIncludeSettlements || ! bIsNeither)))
			bEligible = false
		endif
		
		if(bEligible && abExcludeLeaderless && AutoBuildParent.GetDataStore(i).kLeader == None)
			bEligible = false
		endif	
		
		if( ! bEligible)
			kWorkshops[i].AddKeyword(ExcludeSettlementKeyword)
		else
			kWorkshops[i].RemoveKeyword(ExcludeSettlementKeyword)
		endif
		
		i += 1
	endWhile
EndFunction


Function ClearSettlementSelectFilter()
	WorkshopScript[] kWorkshops = WorkshopParent.Workshops
	
	; Clear our temporary keyword
	int i = 0
	while(i < kWorkshops.Length)
		kWorkshops[i].RemoveKeyword(ExcludeSettlementKeyword)
		
		i += 1
	endWhile
EndFunction


Int Function RelayActorsOfSingleType(WorkshopScript akWorkshopRef, RefCollectionAlias aRelayToAlias, Int aiNPCType = -1)
	; Used for third party mods to use as a relay via CallFunction, since CallFunction won't be able to send arrays as parameters
	Int[] iNPCTypes = new Int[1]
	iNPCTypes[0] = aiNPCType
	
	if(aiNPCType < 0)
		iNPCTypes = None
	endif
	
	if(aiNPCType == iNPCType_Settler)
		iNPCTypes.Add(iNPCType_Synth)
	endif
	
	Actor[] kActorRefs = GetWorkshopActors(akWorkshopRef, iNPCTypes)
	
	if(kActorRefs.Length > 0)
		int i = 0
		while(i < kActorRefs.Length)
			aRelayToAlias.AddRef(kActorRefs[i])
			i += 1
		endWhile
	endif
	
	return kActorRefs.Length
EndFunction


Actor[] Function GetWorkshopActors(WorkshopScript akWorkshopRef, Int[] aiNPCTypes = None)
	if( ! akWorkshopRef)
		return None
	endif
	
	Actor[] kWorkshopActors = new Actor[0]
	Bool bGetAll = false
	if(aiNPCTypes == None)
		aiNPCTypes = new Int[0]
		int i = 0
		while(i < NPCClasses.Length)
			aiNPCTypes.Add(i)
			
			i += 1
		endWhile
		
		bGetAll = true
	elseif(aiNPCTypes.Find(iNPCType_Settler) >= 0)
		aiNPCTypes.Add(iNPCType_Synth)
	endif	
	
			
	Bool bFailedGrabMethod = false
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_GrabWorkshopNPCs.SendStoryEventAndWait(akWorkshopRef.myLocation, aiValue1 = iCallerID))	
		Utility.Wait(0.01) ; Brief pause to allow grabber to catch its own event and set the caller id
		SimSettlementsConqueror:WorkshopNPCGrabber GrabberQuest
		int iAttempts = 0
		while(GrabberQuest == None && iAttempts < 5)
			int iQuestIndex = 0
		
			Utility.Wait(0.1)
			while(iQuestIndex < WorkshopNPCGrabbers.Length && GrabberQuest == None)
				if(WorkshopNPCGrabbers[iQuestIndex].iCallerID == iCallerID)
					GrabberQuest = WorkshopNPCGrabbers[iQuestIndex]
				endif
				
				iQuestIndex += 1
			endWhile
		endwhile
		
		if(GrabberQuest == None)
			ModTraceCustom(sConquerorLog, "[SoldierManager] Failed to find Grabber Quest with matching caller iD: " + iCallerID)
			bFailedGrabMethod = true
		else
			;ModTraceCustom(sConquerorLog, "GetWorkshopActors >>>> Captives: " + GrabberQuest.Captives.GetCount() + ", Civilians: " + GrabberQuest.Civilians.GetCount() + ", Guards: " + GrabberQuest.Guards.GetCount() + ", Settlers: " + GrabberQuest.Settlers.GetCount() + ", Warriors: " + GrabberQuest.Warriors.GetCount() + ", Workers: " + GrabberQuest.Workers.GetCount())
			
			int iTypeIndex = 0
			while(iTypeIndex < aiNPCTypes.Length)
				RefCollectionAlias RequestedCollection
				
				if(aiNPCTypes[iTypeIndex] == iNPCType_Captive)
					RequestedCollection = GrabberQuest.Captives
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Children)
					RequestedCollection = GrabberQuest.Children
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Civilian)
					RequestedCollection = GrabberQuest.Civilians
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Guard)
					RequestedCollection = GrabberQuest.Guards
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Leader)
					RequestedCollection = GrabberQuest.Leaders
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Patrol)
					RequestedCollection = GrabberQuest.Patrols
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Robot)
					RequestedCollection = GrabberQuest.Robots				
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Settler)
					RequestedCollection = GrabberQuest.Settlers
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Supplier)
					RequestedCollection = GrabberQuest.Suppliers
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Warrior)
					RequestedCollection = GrabberQuest.Warriors
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Worker)
					RequestedCollection = GrabberQuest.Workers
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_PersonalGuard)
					RequestedCollection = GrabberQuest.PersonalGuards
				elseif(aiNPCTypes[iTypeIndex] == iNPCType_Synth)
					RequestedCollection = GrabberQuest.Synths
				endif
			
				if( ! RequestedCollection)
					ModTraceCustom(sConquerorLog, "[OutpostManager] Could not find the NPCGrabber RefCollection for iNPCType " + aiNPCTypes[iTypeIndex])
				else
					int i = 0
					
					while(i < RequestedCollection.GetCount())
						Actor thisActor = RequestedCollection.GetAt(i) as Actor
						
						if(thisActor && kWorkshopActors.Find(thisActor) < 0)
							kWorkshopActors.Add(thisActor)
						endif
						
						i += 1
					endWhile
				endif
			
				iTypeIndex += 1
			endWhile
			
			; Finished with quest
			GrabberQuest.Stop()
		endif
	else
		bFailedGrabMethod = true
	endif
	
	if(bFailedGrabMethod)
		if(akWorkshopRef.Is3dLoaded()) ; For loaded settlements, as a backup, we can grab NPCs through Papyrus
			ObjectReference[] ActorRefs = akWorkshopRef.GetWorkshopResourceObjects(PopulationAV)
			
			int i = 0
			while(i < ActorRefs.Length)
				if(ActorRefs[i] as Actor && ! ActorRefs[i].HasKeyword(ActorTypeTurret))
					int j = 0
					while(j < NPCClasses.Length)
						if(kWorkshopActors.Find(ActorRefs[i] as Actor) < 0 && (bGetAll || (aiNPCTypes.Find(j) >= 0 && ActorRefs[i].HasKeyword(NPCClasses[j].ClassKeyword))))
							kWorkshopActors.Add(ActorRefs[i] as Actor)
						endif
						
						j += 1
					endWhile
				endif
				
				i += 1
			endWhile
			
			; Lastly grab guards which have their population disabled
			ActorRefs = akWorkshopRef.FindAllReferencesWithKeyword(NPCClasses[iNPCType_Guard].ClassKeyword, 20000)
			i = 0
			while(i < ActorRefs.Length)
				if(ActorRefs[i] as Actor && kWorkshopActors.Find(ActorRefs[i] as Actor) < 0 && ActorRefs[i].GetLinkedRef(WorkshopItemKeyword) == akWorkshopRef)
					kWorkshopActors.Add(ActorRefs[i] as Actor)
				endif
				
				i += 1
			endWhile
		endif
	endif
	
	if(aiNPCTypes.Find(iNPCType_Leader) >= 0)
		; Grab PermanentLeadership which won't be ref types
		int iCount = PermanentLeadership.GetCount()

		if(iCount > 0)
			int iWorkshopID = akWorkshopRef.GetWorkshopID()
			int i = 0
			while(i < iCount)
				WorkshopNPCScript kSettler = PermanentLeadership.GetAt(i) as WorkshopNPCScript
				int iActorWorkshopID = kSettler.GetWorkshopID()

				if(iActorWorkshopID == iWorkshopID && ! kSettler.IsDead())
					kWorkshopActors.Add(kSettler)
				endif
				
				i += 1
			endWhile
		endif
	endif
	
	if(aiNPCTypes.Find(iNPCType_Civilian) >= 0 || aiNPCTypes.Find(iNPCType_Settler) >= 0)
		; Grab PermanentActorAliases which won't be ref types
		RefCollectionAlias PermanentActorAliases = WorkshopParent.PermanentActorAliases
		
		int iCount = PermanentActorAliases.GetCount()

		if(iCount > 0)
			int iWorkshopID = akWorkshopRef.GetWorkshopID()
			int i = 0
			while(i < iCount)
				WorkshopNPCScript kSettler = PermanentActorAliases.GetAt(i) as WorkshopNPCScript
				if(PermanentLeadership.Find(kSettler) < 0) ; Ignore leadership
					int iActorWorkshopID = kSettler.GetWorkshopID()

					if(iActorWorkshopID == iWorkshopID && ! kSettler.IsDead())
						kWorkshopActors.Add(kSettler)
					endif
				endif
				
				i += 1
			endWhile
		endif
	endif
		
	return kWorkshopActors
EndFunction


Function ConfigureDefaultNPCClass(WorkshopNPCScript akActorRef, WorkshopScript akWorkshopRef = None, SimSettlements:FactionControlData aFactionControl = None)
	if(akActorRef.HasKeyword(ClassConfigured))
		return
	endif
	
	if( ! akWorkshopRef)
		akWorkshopRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		
		if( ! akWorkshopRef)
			return
		endif
	endif
	
	if( ! aFactionControl)
		aFactionControl = GetFactionControlData(akWorkshopRef)
		
		if( ! aFactionControl)
			return
		endif
	endif
	
	int iStartingClassIndex = -1

	if(akActorRef.isChild())
		iStartingClassIndex = iNPCType_Children
	elseif(akActorRef.IsInFaction(RobotFaction) && ! akActorRef.IsInFaction(PlayableFaction))
		iStartingClassIndex = iNPCType_Robot
	elseif(akActorRef.HasKeyword(CaptiveKeyword) || akActorRef.IsInFaction(CaptiveFaction))
		iStartingClassIndex = iNPCType_Captive
	elseif(akActorRef.HasKeyword(LeadershipKeyword) || CityPlanManager.GetSettlementLeader(akWorkshopRef) == akActorRef)
		iStartingClassIndex = iNPCType_Leader
	elseif( ! akActorRef.HasKeyword(ActorTypeTurret) && (akActorRef.bCountsForPopulation || akActorRef.HasKeyword(SpecialUnitKeyword)))					
		if(akActorRef.IsInFaction(PlayableFaction) && (( ! akActorRef.IsEssential() && ! akActorRef.GetLeveledActorBase().IsUnique()) || akActorRef.HasKeyword(AllowThisEssentialToBeWarriorClass)))
			iStartingClassIndex = iNPCType_Warrior
			
			if(akActorRef.IsCreated())				
				if(akActorRef.HasKeyword(SpecialUnitKeyword))
					SimSettlements:FactionUnitData UnitDataForm = GetFactionUnitData(akActorRef, aFactionControl)
					if(UnitDataForm && UnitDataForm.iDefaultClassIndex >= 0 && UnitDataForm.iDefaultClassIndex < NPCClasses.Length)
						iStartingClassIndex = UnitDataForm.iDefaultClassIndex
					endif
				endif
			endif
		elseif(akActorRef.IsInFaction(WorkshopDialogueFaction))
			iStartingClassIndex = iNPCType_Settler
		else
			iStartingClassIndex = iNPCType_Civilian
		endif
	else
		;Debug.Trace("INELIGIBLE FOR CLASS: " + akActorRef)
	endif
	
	if(iStartingClassIndex >= 0)
		ChangeNPCClass(akActorRef, iStartingClassIndex, akWorkshopRef)
	endif
EndFunction


Int Function GetWarriorCountOfOutpostFaction(WorkshopScript akOutpostRef)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akOutpostRef)
	
	if(thisFactionDataStore)
		return thisFactionDataStore.iWarriorCount
	endif
	
	return 0
EndFunction


Location Function AddActorToOutpostPlayerChoice(Actor akActorRef, Bool abRespectCharismaLimit = true, Bool abAutoAddToSettlement = true)
	; TODO - Alter to work with non WorkshopNPCScript npcs now that we have that code in WSFW

	; this only works on actors with the workshop script
	WorkShopNPCScript asWorkshopNPC = akActorRef as WorkShopNPCScript
	;if( ! asWorkshopNPC)
	;	return None
	;endif

	Keyword keywordToUse = WorkshopAssignHome
	if(akActorRef.GetLeveledActorBase().IsUnique())
		keywordToUse = WorkshopAssignHomePermanentActor
	endif

	Location previousLocation = NONE
	WorkshopScript previousWorkshop = NONE
	if(asWorkshopNPC)
		int iPreviousWorkshopID = asWorkshopNPC.GetWorkshopID()
		
		if(iPreviousWorkshopID >= 0)
			previousWorkshop = WorkshopParent.GetWorkshop(iPreviousWorkshopID)
		endIf
	
		if(previousWorkshop)
			previousLocation = previousWorkshop.myLocation
		endif
	endif
	
	Location newLocation
	
	if(abRespectCharismaLimit && abAutoAddToSettlement)
		newLocation = akActorRef.OpenWorkshopSettlementMenuEx(akActionKW=keywordToUse, aLocToHighlight = previousLocation, abOnlyOwnedWorkshops = false, akIncludeKeywordList = OutpostWorkshopKeywordFormlist)
	else
		newLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, aLocToHighlight = previousLocation, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = OutpostWorkshopKeywordFormlist)
		
		if(abAutoAddToSettlement)
			WorkshopScript requestedWorkshop = WorkshopParent.GetWorkshopFromLocation(newLocation)
			
			if(requestedWorkshop && requestedWorkshop != previousWorkshop)
				AddActorToOutpost(akActorRef, requestedWorkshop)
				ResourceManager.UpdateHUD()
			endif
		endif
	endif

	return newLocation	
endFunction


Actor Function TryToRecruitSpecialUnit(SimSettlements:FactionControlData aFactionControlData, SimSettlements:FactionUnitData aUnitDataForm, WorkshopScript akTargetWorkshop = None, Location akPersistLocation = None)
	if( ! aUnitDataForm)
		return None
	endif
	
	WorkshopScript targetWorkshop
		
	if(akTargetWorkshop)
		targetWorkshop = akTargetWorkshop
	endif
	
	if(aFactionControlData != GetFactionControlData(akTargetWorkshop) || aFactionControlData != aUnitDataForm.FactionControlData)
		ModTraceCustom(sConquerorLog, "Unable to spawn special unit " + aUnitDataForm + " in settlement " + akTargetWorkshop + ", the wrong faction controls it.")
		return None
	endif
	
	if(aUnitDataForm.bRequiresBed || ! targetWorkshop)
		targetWorkshop = FactionManager.FindOutpostWithSpace(aFactionControlData, akUseThisOutpostIfNotFull = targetWorkshop, abPreferMainOutpost = true)
	endif
	
	if( ! targetWorkshop || ! CanRecruitSpecialUnit(aUnitDataForm, targetWorkshop))
		return None
	endif
	
	int iWorkshopID = targetWorkshop.GetWorkshopID()
	
	if(aUnitDataForm.bVirtualUnit)	
		AdjustVirtualUnits(aUnitDataForm, iWorkshopID, 1)
		AdjustSpecialUnits(aUnitDataForm, iWorkshopID, 1)
		
		Actor kVirtualActorRef = SpawnVirtualAttacker(aUnitDataForm, SafeSpawnPoint.GetRef(), iWorkshopID)
		; Clear from array so this attacker gets cleaned up - we're only creating and returning this so that calling functions can get appropriate data about the attacker if needed - and to differentiate between a virtual and failed call
		VirtualAttackers.RemoveRef(kVirtualActorRef)
		
		return kVirtualActorRef
	else
		return RecruitSpecialUnit(aUnitDataForm, targetWorkshop, akPersistLocation)
	endif
	
	return None
EndFunction


Actor Function RecruitSpecialUnit(SimSettlements:FactionUnitData aUnitDataForm, WorkshopScript akTargetWorkshop = None, Location akPersistLocation = None)
	WorkshopNPCScript kSpecialUnitRef = GetWorkshopSpawnPoint(akTargetWorkshop).PlaceActorAtMe(aUnitDataForm.UnitForm) as WorkshopNPCScript

	if(kSpecialUnitRef)
		kSpecialUnitRef.AddKeyword(SpecialUnitKeyword)
		
		Var[] kArgs = new Var[2]
		kArgs[0] = kSpecialUnitRef
		kArgs[1] = akTargetWorkshop
		SendCustomEvent("SoldierSpawned", kArgs)
		
		RegisterAsSpecialUnit(kSpecialUnitRef, aUnitDataForm, akTargetWorkshop)
	
		if(akPersistLocation)					
			kSpecialUnitRef.SetPersistLoc(akPersistLocation)
		endif
	
		return kSpecialUnitRef
	endif
	
	return None
EndFunction


SimSettlements:FactionControlData Function GetFactionControlDataFromActor(Actor akActorRef)
	Formlist CheckList = OutpostManager.FactionControlDataPool
	
	if(akActorRef.IsInFaction(PlayableFaction))
		CheckList = OutpostManager.PlayerFactionControlDataPool
	endIf
	
	if(akActorRef.HasKeyword(SpecialUnitKeyword))
		int i = 0
		while(i < CheckList.GetSize())
			SimSettlements:FactionControlData thisData = CheckList.GetAt(i) as SimSettlements:FactionControlData
			
			if(GetFactionUnitData(akActorRef, thisData) != None)
				return thisData
			endif
			
			i += 1
		endWhile
	else	
		ActorBase ActorBaseForm = akActorRef.GetActorBase()
		
		int i = 0
		while(i < CheckList.GetSize())
			SimSettlements:FactionControlData thisData = CheckList.GetAt(i) as SimSettlements:FactionControlData
			
			if(thisData.RecruitForm == ActorBaseForm || thisData.LightAttackerForm == ActorBaseForm || thisData.HeavyAttackerForm == ActorBaseForm)
				return thisData
			endIf
			
			if(thisData.LightGuardForms != None)
				int j = 0
				while(j < thisData.LightGuardForms.Length)
					if(thisData.LightGuardForms[j] == ActorBaseForm)
						return thisData
					endif
					
					j += 1
				endWhile
			endif
			
			if(thisData.HeavyGuardForms != None)
				int j = 0
				while(j < thisData.HeavyGuardForms.Length)
					if(thisData.HeavyGuardForms[j] == ActorBaseForm)
						return thisData
					endif
					
					j += 1
				endWhile
			endif
			
			i += 1
		endWhile
	endif
	
	return None
EndFunction


; Can be used for external NPCs being added as Special Units to the system - for example workshop built or found in the world
Function RegisterAsSpecialUnit(WorkshopNPCScript akUnitRef, SimSettlements:FactionUnitData aUnitDataForm, WorkshopScript akTargetWorkshop)
	if( ! akUnitRef || ! aUnitDataForm || ! akTargetWorkshop)
		return
	endif
	
	akUnitRef.AddKeyword(SpecialUnitKeyword)
	WarriorPackage.ApplyToRef(akUnitRef)

	if(aUnitDataForm.FactionControlData.bAllowPlayerToKillAllies)
		akUnitRef.IgnoreFriendlyHits(true)
		akUnitRef.RemoveFromFaction(WorkshopNPCFaction)
		akUnitRef.AddToFaction(PlayerAllyFaction) ; 4.2.4 - Attempting to make bAllowPlayerToKillAllies more reliable
	endif	
	
	HandleNPCSpawned(akUnitRef, akTargetWorkshop)
EndFunction



Bool Function AddActorToOutpost(Actor akActorRef, WorkshopScript akWorkshopRef)
	if(akActorRef.HasKeyword(VirtualUnitKeyword))
		return false
	endif
	
	; this only works on actors with the workshop script
	WorkShopNPCScript asWorkshopNPC = akActorRef as WorkShopNPCScript
	if(akActorRef == PlayerRef || ! asWorkshopNPC)
		return false
	endif
		
	if( ! akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword) && ! akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
		return false
	endif
		
	if(asWorkshopNPC.IsInFaction(PlayableFaction))
		asWorkshopNPC.AddKeyword(WorkshopPlusActivationOverride)
		
		if(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
			asWorkshopNPC.SetValue(PopulationAV, 0.0)
			asWorkshopNPC.bCountsForPopulation = false
		else
			asWorkshopNPC.SetValue(PopulationAV, 1.0)
			asWorkshopNPC.bCountsForPopulation = true
		endif
	endif
	
	int iPreviousWorkshopID = asWorkshopNPC.GetWorkshopID()
	if(iPreviousWorkshopID != akWorkshopRef.GetWorkshopID())
		; We need to actually add this NPC via WorkshopParent
		if(akActorRef.GetLeveledActorBase().IsUnique())
			WorkshopParent.AddPermanentActorToWorkshopPUBLIC(akActorRef, akWorkshopRef.GetWorkshopID(), bAutoAssign = false)
		else
			WorkshopParent.AddActorToWorkshopPUBLIC(asWorkshopNPC, akWorkshopRef)
			asWorkshopNPC.ClearFromOldLocations()
		endif
		
		if(iPreviousWorkshopID >= 0)
			HandleOutpostChanged(akActorRef, akWorkshopRef, WorkshopParent.GetWorkshop(iPreviousWorkshopID))
		endif
				
		if(GetWorkshopTrainingYardLevel(akWorkshopRef) > 0)
			akActorRef.SetValue(LastTrainedAV, Utility.GetCurrentGameTime())
		endif		
	endif
	
	; Now handle class configuration (needs to come after AddActorToWorkshopPUBLIC calls or they will be switched back to settlers)
	Bool bCountMe = true
	if( ! akActorRef.HasKeyword(ClassConfigured))
		; Ensure the NPC has a class - if they do, ConfigureDefaultNPCClass will just return without changing it
		ConfigureDefaultNPCClass(asWorkshopNPC, akWorkshopRef, GetFactionControlData(akWorkshopRef))
		bCountMe = false ; NPC will be added to Faction/outpost totals by ConfigureDefaultNPCClass
	endif
	
	int i = 0
	Bool bClassFound = false
	while(i < NPCClasses.Length && ! bClassFound)
		if(akActorRef.HasKeyword(NPCClasses[i].ClassKeyword))
			bClassFound = true
			
			if(akActorRef.IsCreated())		
				if(akWorkshopRef)
					akActorRef.SetLocRefType(akWorkshopRef.myLocation, NPCClasses[i].ClassRefType)
					akActorRef.ClearFromOldLocations() ; Clear old ref type
				endif
			endif
			
			int iLevel = -1				
			SimSettlements:FactionUnitData thisUnitData = None
			if(akActorRef.HasKeyword(SpecialUnitKeyword))
				thisUnitData = GetFactionUnitData(akActorRef, GetFactionControlData(akWorkshopRef))
			else
				iLevel = akActorRef.GetValue(SoldierLevel) as Int
			endif
			
			if(bCountMe)
				AdjustDataStoreCounts(akWorkshopRef, akActorRef, i, 1, thisUnitData, iLevel) 
			endif
			
			; NOTE: The negative from any previous settlement will be triggered through RemoveActorFromOutpost via the WorkshopRemoveActor event that will fire from WorkshopParent.AddActorToWorkshop
		endif
		
		i += 1
	endWhile
	
	return true
endFunction


Bool Function RemoveActorFromOutpost(Actor akActorRef, WorkshopScript akWorkshopRef = None)
	; this only works on actors with the workshop script
	WorkShopNPCScript asWorkshopNPC = akActorRef as WorkShopNPCScript
	if(akActorRef == PlayerRef || ! asWorkshopNPC)
		return false
	endif
	
	if( ! akWorkshopRef)
		akWorkshopRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		
		if( ! akWorkshopRef)
			return false
		endif
	endif
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	if(akActorRef.GetLeveledActorBase().IsUnique())
		WorkshopParent.PermanentActorAliases.RemoveRef(akActorRef)
	else
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
		
		int i = 0
		bool bClassFound = false
		
		while(i < NPCClasses.Length && ! bClassFound)
			if(akActorRef.HasKeyword(NPCClasses[i].ClassKeyword))
				bClassFound = true				
				
				int iLevel = -1				
				SimSettlements:FactionUnitData thisUnitData = None
				if(akActorRef.HasKeyword(SpecialUnitKeyword))
					thisUnitData = GetFactionUnitData(akActorRef, thisFactionDataStore.FactionControlDataForm)
				else
					iLevel = akActorRef.GetValue(SoldierLevel) as Int
				endif
				
				AdjustDataStoreCounts(akWorkshopRef, akActorRef, i, -1, thisUnitData, iLevel)
			endif
			
			i += 1
		endWhile
	endif	
	
	; If the actor is still part of this settlement, remove them
	if(asWorkshopNPC.GetWorkshopID() == iWorkshopID)
		WorkshopParent.RemoveActorFromWorkshopPUBLIC(asWorkshopNPC)
	endif
	
	akActorRef.ClearFromOldLocations()
	
	return true
endFunction


Function AdjustVirtualUnits(SimSettlements:FactionUnitData aUnitDataForm, Int aiWorkshopID, Int aiCount)
	if( ! aUnitDataForm || aiWorkshopID < 0)
		return
	endif
	
	; Find this unit in the Outpost data
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(aiWorkshopID)
	
	if(thisDataStore)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisDataStore.ControllingFactionOverrides)
		
		if( ! thisDataStore.VirtualUnits || thisDataStore.VirtualUnits.Length == 0)
			thisDataStore.VirtualUnits = new SpecialUnit[0]
		endif
		
		if( ! thisFactionDataStore.VirtualUnits || thisFactionDataStore.VirtualUnits.Length == 0)
			thisFactionDataStore.VirtualUnits = new SpecialUnit[0]
		endif
		
		; Outpost Level
		int index = thisDataStore.VirtualUnits.FindStruct("UnitData", aUnitDataForm)
		
		if(index < 0)
			if(aiCount > 0)
				SpecialUnit newUnit = new SpecialUnit
				newUnit.UnitData = aUnitDataForm
				newUnit.iCount = aiCount
				
				thisDataStore.VirtualUnits.Add(newUnit)
			endif
		else
			(thisDataStore.VirtualUnits[index] as SpecialUnit).iCount += aiCount
			
			if(thisDataStore.VirtualUnits[index].iCount < 0)
				(thisDataStore.VirtualUnits[index] as SpecialUnit).iCount = 0
			endif
		endif
		
		; Faction Level
		index = thisFactionDataStore.VirtualUnits.FindStruct("UnitData", aUnitDataForm)
		if(index < 0)
			if(aiCount > 0)
				SpecialUnit newUnit = new SpecialUnit
				newUnit.UnitData = aUnitDataForm
				newUnit.iCount = aiCount
				
				thisFactionDataStore.VirtualUnits.Add(newUnit)
			endif
		else
			(thisFactionDataStore.VirtualUnits[index] as SpecialUnit).iCount += aiCount
			
			if((thisFactionDataStore.VirtualUnits[index] as SpecialUnit).iCount < 0)
				(thisFactionDataStore.VirtualUnits[index] as SpecialUnit).iCount = 0
			endif
		endif
		
			; Virtual are always warriors
		AdjustDataStoreCounts(WorkshopParent.GetWorkshop(aiWorkshopID), None, iNPCType_Warrior, aiCount)
	endif
EndFunction


Function AdjustSpecialUnits(SimSettlements:FactionUnitData aUnitDataForm, Int aiWorkshopID, Int aiCount)
	if( ! aUnitDataForm || aiWorkshopID < 0)
		return
	endif
	
	; NOTE: Never adjust class count from within this or our VirtualUnit changes will end up double counting since they adjust the warrior class count within the AdjustVirtualUnits call, but are also added to the SpecialUnits array
	
	; Find this unit in the Outpost data
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(aiWorkshopID)
	
	if(thisDataStore)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisDataStore.ControllingFactionOverrides)
		
		if( ! thisDataStore.SpecialUnitCounts || thisDataStore.SpecialUnitCounts.Length == 0)
			thisDataStore.SpecialUnitCounts = new SpecialUnit[0]
		endif		
		
		if( ! thisFactionDataStore.SpecialUnitCounts || thisFactionDataStore.SpecialUnitCounts.Length == 0)
			thisFactionDataStore.SpecialUnitCounts = new SpecialUnit[0]
		endif
		
		; Store at Outpost level
		int index = thisDataStore.SpecialUnitCounts.FindStruct("UnitData", aUnitDataForm)
		
		if(index < 0)
			if(aiCount > 0)
				SpecialUnit newUnit = new SpecialUnit
				newUnit.UnitData = aUnitDataForm
				newUnit.iCount = aiCount
								 
				thisDataStore.SpecialUnitCounts.Add(newUnit)
			endif
		else
			(thisDataStore.SpecialUnitCounts[index] as SpecialUnit).iCount += aiCount
			
			if((thisDataStore.SpecialUnitCounts[index] as SpecialUnit).iCount < 0)
				(thisDataStore.SpecialUnitCounts[index] as SpecialUnit).iCount = 0
			endif
		endif
		
		; Store at faction level
		index = thisFactionDataStore.SpecialUnitCounts.FindStruct("UnitData", aUnitDataForm)
		
		if(index < 0)
			if(aiCount > 0)
				SpecialUnit newUnit = new SpecialUnit
				newUnit.UnitData = aUnitDataForm
				newUnit.iCount = aiCount
				
				thisFactionDataStore.SpecialUnitCounts.Add(newUnit)
			endif
		else
			(thisFactionDataStore.SpecialUnitCounts[index] as SpecialUnit).iCount += aiCount
			
			if((thisFactionDataStore.SpecialUnitCounts[index] as SpecialUnit).iCount < 0)
				(thisFactionDataStore.SpecialUnitCounts[index] as SpecialUnit).iCount = 0
			endif
		endif
	endif
EndFunction


Function FixSpecialUnitCounts(Bool abForceVirtualToMainOutpost = true)
	if(bFixSpecialUnitCountsBlock)
		return
	endif
	
	bFixSpecialUnitCountsBlock = true
	
	ModTraceCustom(sConquerorLog, "FixSpecialUnitCounts called.")
	SimSettlementsConqueror:FactionData[] kFactionDataStores = FactionManager.FactionDataStores
	
	int i = 0
	while(i < kFactionDataStores.Length)
		; Start by correcting problems with kFactionDataStores Virtual Units, let's lean towards giving player too much
		if(kFactionDataStores[i].SpecialUnitCounts != None)
			int iFactionSPUCIndex = 0
			while(iFactionSPUCIndex < kFactionDataStores[i].SpecialUnitCounts.Length)
				if(kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].UnitData.bVirtualUnit && kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].iCount > 0)
					if(kFactionDataStores[i].VirtualUnits == None)
						kFactionDataStores[i].VirtualUnits = new SpecialUnit[0]
					endif
					
					int iVirtualIndex = kFactionDataStores[i].VirtualUnits.FindStruct("UnitData", kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].UnitData)
					
					if(iVirtualIndex >= 0)
						; Set the two to match the higher number
						if(kFactionDataStores[i].VirtualUnits[iVirtualIndex].iCount < kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].iCount)
							kFactionDataStores[i].VirtualUnits[iVirtualIndex].iCount = kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].iCount
						else
							kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].iCount = kFactionDataStores[i].VirtualUnits[iVirtualIndex].iCount
						endif
					else
						SpecialUnit newUnit = new SpecialUnit
						newUnit.UnitData = kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].UnitData
						newUnit.iCount = kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].iCount
										 
						kFactionDataStores[i].VirtualUnits.Add(newUnit)
					endif
				endif
				
				iFactionSPUCIndex += 1
			endWhile
		endif		
		
		if(kFactionDataStores[i].VirtualUnits != None)
			; Ensure Special Units has entries to match virtual units
			int iVirtualIndex = 0
			while(iVirtualIndex < kFactionDataStores[i].VirtualUnits.Length)
				int iSpecialIndex = kFactionDataStores[i].SpecialUnitCounts.FindStruct("UnitData", kFactionDataStores[i].VirtualUnits[iVirtualIndex].UnitData)
			
				if(iSpecialIndex < 0)
					SpecialUnit newUnit = new SpecialUnit
					newUnit.UnitData = kFactionDataStores[i].VirtualUnits[iVirtualIndex].UnitData
					newUnit.iCount = kFactionDataStores[i].VirtualUnits[iVirtualIndex].iCount
					
					kFactionDataStores[i].SpecialUnitCounts.Add(newUnit)
				endif
														
				iVirtualIndex += 1
			endWhile
			
		
			if(abForceVirtualToMainOutpost)
				; Copy all Virtual units to MainOutpost
				int iMainWorkshopID = kFactionDataStores[i].MainOutpost.GetWorkshopID()
				SimSettlementsConqueror:OutpostData kMainOutpostStore = OutpostManager.GetOutpostDataStore(iMainWorkshopID)
				
				kMainOutpostStore.VirtualUnits = new SpecialUnit[0] ; Clear out previous value
				kMainOutpostStore.SpecialUnitCounts = new SpecialUnit[0] ; Clear out previous value
				
				iVirtualIndex = 0
				while(iVirtualIndex < kFactionDataStores[i].VirtualUnits.Length)
					SpecialUnit newUnit = new SpecialUnit
					newUnit.UnitData = kFactionDataStores[i].VirtualUnits[iVirtualIndex].UnitData
					newUnit.iCount = kFactionDataStores[i].VirtualUnits[iVirtualIndex].iCount
					
					kMainOutpostStore.VirtualUnits.Add(newUnit)
					kMainOutpostStore.SpecialUnitCounts.Add(newUnit)
															
					iVirtualIndex += 1
				endWhile
			endif
		endif
		
		; Find all actual special units living in each outpost		
		WorkshopScript[] kOutpostRefs = kFactionDataStores[i].Outposts
		
		int j = 0
		while(j < kOutpostRefs.Length)
			int iWorkshopID = kOutpostRefs[j].GetWorkshopID()
			SimSettlementsConqueror:OutpostData kOutpostStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
			
			; Clear out previous records
			if( ! abForceVirtualToMainOutpost || kOutpostRefs[j] != kFactionDataStores[i].MainOutpost)
				kOutpostStore.SpecialUnitCounts = new SpecialUnit[0] ; Be careful not to reset if we already did for the MainOutpost virtual units
			endif
			
			ModTraceCustom(sConquerorLog, "Gathering special units to fix number for " + kOutpostRefs[j])
			Actor[] kActorRefs = GetWorkshopActors(kOutpostRefs[j])
			
			int iActorIndex = 0
			while(iActorIndex < kActorRefs.Length)
				if(kActorRefs[iActorIndex].HasKeyword(SpecialUnitKeyword))
					SimSettlements:FactionUnitData UnitForm = GetFactionUnitData(kActorRefs[iActorIndex], kFactionDataStores[i].FactionControlDataForm)
					
					if(UnitForm != None && ! UnitForm.bVirtualUnit) ; Some units like Raider bears, start out as actual units and are converted to virtual
						int index = kOutpostStore.SpecialUnitCounts.FindStruct("UnitData", UnitForm)
						
						if(index < 0)
							SpecialUnit newUnit = new SpecialUnit
							newUnit.UnitData = UnitForm
							newUnit.iCount = 1
											 
							kOutpostStore.SpecialUnitCounts.Add(newUnit)
						else
							(kOutpostStore.SpecialUnitCounts[index] as SpecialUnit).iCount += 1
						endif
					endif
				endif
				
				iActorIndex += 1
			endWhile
			
			j += 1
		endWhile
		
		; Finally - update Faction level SpecialUnitCounts based on what was actually in outposts
		int iSpecialUnitIndex = 0
		while(iSpecialUnitIndex < kFactionDataStores[i].FactionControlDataForm.SpecialUnits.Length)
			if( ! kFactionDataStores[i].FactionControlDataForm.SpecialUnits[iSpecialUnitIndex].bVirtualUnit)
				kOutpostRefs = kFactionDataStores[i].Outposts
				
				int iThisUnitActualCount = 0
				
				j = 0
				while(j < kOutpostRefs.Length)
					int iWorkshopID = kOutpostRefs[j].GetWorkshopID()
					SimSettlementsConqueror:OutpostData kOutpostStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
					
					int iOutpostSPUCIndex = kOutpostStore.SpecialUnitCounts.FindStruct("UnitData", kFactionDataStores[i].FactionControlDataForm.SpecialUnits[iSpecialUnitIndex])
					
					if(iOutpostSPUCIndex >= 0)
						iThisUnitActualCount += kOutpostStore.SpecialUnitCounts[iOutpostSPUCIndex].iCount
					endif
					
					j += 1
				endWhile
				
				int iFactionSPUCIndex = kFactionDataStores[i].SpecialUnitCounts.FindStruct("UnitData", kFactionDataStores[i].FactionControlDataForm.SpecialUnits[iSpecialUnitIndex])
				
				if(iFactionSPUCIndex >= 0)
					kFactionDataStores[i].SpecialUnitCounts[iFactionSPUCIndex].iCount = iThisUnitActualCount
				else
					SpecialUnit newUnit = new SpecialUnit
					newUnit.UnitData = kFactionDataStores[i].FactionControlDataForm.SpecialUnits[iSpecialUnitIndex]
					newUnit.iCount = iThisUnitActualCount
					
					kFactionDataStores[i].SpecialUnitCounts.Add(newUnit)
				endif
			endif
		
			iSpecialUnitIndex += 1
		endWhile
		
		i += 1
	endWhile
	
	bFixSpecialUnitCountsBlock = false
	ModTraceCustom(sConquerorLog, "FixSpecialUnitCounts completed.")	
EndFunction

Function AdjustDataStoreCounts(WorkshopScript akOutpostRef, Actor akActorRef, int aiClassIndex, int aiAdjustBy, SimSettlements:FactionUnitData aSpecialUnitData = None, Int aiLevel = -1) ; Missing data will NOT be pulled from akActorRef for the optional fields - if those are left default, it's used as a sign to determine if the NPC was a special unit or not. The only time the akActorRef field is used, is when specific assignment details are needed.

	if(akOutpostRef == None || aiClassIndex < 0)
		return
	endif
	
	; Find this unit in the Outpost data
	int iWorkshopID = akOutpostRef.GetWorkshopID()
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iWorkshopID)
	
	if(thisDataStore)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisDataStore.ControllingFactionOverrides)
		
		; Adjust our SpecialUnit arrays
		if(aSpecialUnitData != None)
			AdjustSpecialUnits(aSpecialUnitData, iWorkshopID, aiAdjustBy)
			
			if(aSpecialUnitData.bRequiresBed)
				; Adjust beds
				thisFactionDataStore.iBedsUsed += aiAdjustBy
			endif
		elseif(aiClassIndex != iNPCType_Robot)
			; Adjust beds
			thisFactionDataStore.iBedsUsed += aiAdjustBy
		endif
		
		; Adjust leveled soldiers
		if(aiLevel >= 0 && aiClassIndex == iNPCType_Warrior)
			if(thisDataStore.iRankedSoldierCounts == None || thisDataStore.iRankedSoldierCounts.Length == 0)
				thisDataStore.iRankedSoldierCounts = new Int[0]
			endif
			
			if(thisDataStore.iRankedSoldierCounts.Length < aiLevel + 1)
				int iCount = thisDataStore.iRankedSoldierCounts.Length
				while(iCount < aiLevel + 1)
					thisDataStore.iRankedSoldierCounts.Add(0)
					
					iCount += 1
				endWhile
			endif			
			
			thisDataStore.iRankedSoldierCounts[aiLevel] = thisDataStore.iRankedSoldierCounts[aiLevel] + aiAdjustBy
			thisFactionDataStore.iRankedSoldierCounts[aiLevel] = thisFactionDataStore.iRankedSoldierCounts[aiLevel] + aiAdjustBy
		endif
		
		; Adjust control provided
		Float fControlValue = ResourceManager.GetControlProvided(aiClassIndex, iWorkshopID, aiLevel, aSpecialUnitData)
		thisDataStore.fControlGenerated += fControlValue * aiAdjustBy
		
		; Adjust class based needs and counts
		if(aiClassIndex == iNPCType_Captive)
			thisDataStore.iCaptiveCount += aiAdjustBy
						
			thisFactionDataStore.iCaptiveCount += aiAdjustBy
			thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerCaptive_Base
			thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.iWagesRequiredPerCaptive_Base
			thisFactionDataStore.iNeeds_Equipment += aiAdjustBy * ResourceManager.iEquipmentRequiredPerCaptive_Base
		elseif(aiClassIndex == iNPCType_Robot)
			thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerRobot_Base
			thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.iWagesRequiredPerRobot_Base
			thisFactionDataStore.iNeeds_Equipment += aiAdjustBy * ResourceManager.iEquipmentRequiredPerRobot_Base
		elseif(aiClassIndex == iNPCType_Children || aiClassIndex == iNPCType_Civilian || aiClassIndex == iNPCType_Settler)
			thisDataStore.iCivilianCount += aiAdjustBy
			thisFactionDataStore.iCivilianCount += aiAdjustBy
			
			thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerCivilian_Base
			thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.iWagesRequiredPerCivilian_Base
			thisFactionDataStore.iNeeds_Equipment += aiAdjustBy * ResourceManager.iEquipmentRequiredPerCivilian_Base
		elseif(aiClassIndex == iNPCType_Worker)
			thisDataStore.iWorkerCount += aiAdjustBy
			
			if(aSpecialUnitData == None)
				; No equipment cost
				thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerSoldier_Base
				thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.GetWagesRequiredPerSoldier(iWorkshopID)
			else
				; No equipment cost
				
				; Ration Needs
				if(aSpecialUnitData.iRationsRequired != -1)
					thisFactionDataStore.iNeeds_Rations += aiAdjustBy * aSpecialUnitData.iRationsRequired
				else
					thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerSoldier_Base
				endif
				
				; Wage Needs
				if(aSpecialUnitData.iWagesRequired != -1)
					thisFactionDataStore.iNeeds_Wages += aiAdjustBy * aSpecialUnitData.iWagesRequired
				else
					thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.GetWagesRequiredPerSoldier(iWorkshopID)
				endif					
			endif
		else
			if(aSpecialUnitData == None)
				thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerSoldier_Base
				thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.GetWagesRequiredPerSoldier(iWorkshopID)
				thisFactionDataStore.iNeeds_Equipment += aiAdjustBy * ResourceManager.iEquipmentRequiredPerSoldier_Base
			else
				; Ration Needs
				if(aSpecialUnitData.iRationsRequired != -1)
					thisFactionDataStore.iNeeds_Rations += aiAdjustBy * aSpecialUnitData.iRationsRequired
				else
					thisFactionDataStore.iNeeds_Rations += aiAdjustBy * ResourceManager.iRationsRequiredPerSoldier_Base
				endif
				
				; Wage Needs
				if(aSpecialUnitData.iWagesRequired != -1)
					thisFactionDataStore.iNeeds_Wages += aiAdjustBy * aSpecialUnitData.iWagesRequired
				else
					thisFactionDataStore.iNeeds_Wages += aiAdjustBy * ResourceManager.GetWagesRequiredPerSoldier(iWorkshopID)
				endif
				
				; Equipment Needs
				if(aSpecialUnitData.iEquipmentRequired != -1)
					thisFactionDataStore.iNeeds_Equipment += aiAdjustBy * aSpecialUnitData.iEquipmentRequired
				else
					thisFactionDataStore.iNeeds_Equipment += aiAdjustBy * ResourceManager.iEquipmentRequiredPerSoldier_Base
				endif					
			endif
			
			if(aiClassIndex == iNPCType_Guard)
				thisDataStore.iGuardCount += aiAdjustBy
				thisFactionDataStore.iGuardCount += aiAdjustBy
			elseif(aiClassIndex == iNPCType_Leader)
				thisDataStore.iLeaderCount += aiAdjustBy
				thisFactionDataStore.iLeaderCount += aiAdjustBy
			elseif(aiClassIndex == iNPCType_Patrol)
				thisDataStore.iPatrolCount += aiAdjustBy
				thisFactionDataStore.iPatrolCount += aiAdjustBy
			elseif(aiClassIndex == iNPCType_Supplier)
				thisDataStore.iSupplierCount += aiAdjustBy
				thisFactionDataStore.iSupplierCount += aiAdjustBy
			elseif(aiClassIndex == iNPCType_Warrior)
				thisDataStore.iWarriorCount += aiAdjustBy
				thisFactionDataStore.iWarriorCount += aiAdjustBy
			endif
		endif
		
		if(aiClassIndex == iNPCType_Guard || aiClassIndex == iNPCType_Worker)
			; Workers have a production bonus
			if(akActorRef != None)
				ObjectReference[] OwnedRefs = akOutpostRef.GetWorkshopOwnedObjects(akActorRef)
				int iProducedRations = 0			
				int iProducedWages = 0
				int iProducedEquipment = 0
				
				if(OwnedRefs.Length > 0)
					Float fWorkerProductionMultiplier_Base = ResourceManager.GetWorkerProductionMultiplier(iWorkshopID)
					
					int iOwnedIndex = 0
					while(iOwnedIndex < OwnedRefs.Length)
						SimSettlements:SimPlot asPlot = OwnedRefs[iOwnedIndex] as SimSettlements:SimPlot
						if(asPlot)
							Keyword BaseType = OutpostManager.SimParent.GetBaseType(asPlot.PlotTypeKeyword)
							
							if(BaseType == AgriculturalTypeKeyword)
								iProducedRations += Math.Ceiling(((asPlot.CurrentLevel+1) * ResourceManager.GetRationsPerAgriculturalLevel(iWorkshopID)) * fWorkerProductionMultiplier_Base)
							elseif(BaseType == CommercialTypeKeyword)
								iProducedWages += Math.Ceiling(((asPlot.CurrentLevel+1) * ResourceManager.GetWagesPerCommercialLevel(iWorkshopID)) * fWorkerProductionMultiplier_Base)
							elseif(BaseType == IndustrialTypeKeyword)
								iProducedEquipment += Math.Ceiling(((asPlot.CurrentLevel+1) * ResourceManager.GetEquipmentPerIndustrialLevel(iWorkshopID)) * fWorkerProductionMultiplier_Base)
							endif
						endif
						
						iOwnedIndex += 1
					endWhile
				endif
				
				if(aiClassIndex == iNPCType_Worker)
					thisFactionDataStore.iProduction_Equipment += iProducedEquipment * aiAdjustBy
					thisFactionDataStore.iProduction_Wages += iProducedWages * aiAdjustBy
					thisFactionDataStore.iProduction_Rations += iProducedRations * aiAdjustBy
				elseif(aiClassIndex == iNPCType_Guard)
					thisFactionDataStore.iProduction_Equipment -= iProducedEquipment * aiAdjustBy
					thisFactionDataStore.iProduction_Wages -= iProducedWages * aiAdjustBy
					thisFactionDataStore.iProduction_Rations -= iProducedRations * aiAdjustBy
				endif
			endif
		endif
		
		; Update the Morale scores
		thisDataStore.fMoraleGenerated = ResourceManager.CalculateMoraleGenerated(akOutpostRef)
	endif
EndFunction



Function AdjustQueuedUnits(SimSettlements:FactionUnitData aUnitDataForm, Int aiCount)
	if( ! aUnitDataForm)
		return
	endif
	
	int iFactionIndex = FactionManager.GetFactionIndex(aUnitDataForm.FactionControlData)
	
	SimSettlementsConqueror:FactionData thisDataStore = FactionManager.FactionDataStores[iFactionIndex] as SimSettlementsConqueror:FactionData
	
	if(thisDataStore)
		if( ! thisDataStore.QueuedUnits || thisDataStore.QueuedUnits.Length == 0)
			(FactionManager.FactionDataStores[iFactionIndex] as SimSettlementsConqueror:FactionData).QueuedUnits = new SpecialUnit[0]
		endif
		
		int index = thisDataStore.QueuedUnits.FindStruct("UnitData", aUnitDataForm)
		
		if(index < 0)
			if(aiCount > 0)
				SpecialUnit newUnit = new SpecialUnit
				newUnit.UnitData = aUnitDataForm
				newUnit.iCount = aiCount
				
				(FactionManager.FactionDataStores[iFactionIndex] as SimSettlementsConqueror:FactionData).QueuedUnits.Add(newUnit)
			endif
		else
			(thisDataStore.QueuedUnits[index] as SpecialUnit).iCount += aiCount
			
			if(thisDataStore.QueuedUnits[index].iCount < 0)
				(thisDataStore.QueuedUnits[index] as SpecialUnit).iCount = 0
			endif
		endif
	endif
EndFunction


WorkshopNPCScript Function SpawnVirtualAttacker(SimSettlements:FactionUnitData aUnitDataForm, ObjectReference akSpawnPoint, int aiFromWorkshopID)
	Actor thisActor = akSpawnPoint.PlaceAtMe(aUnitDataForm.UnitForm, abDeleteWhenAble = false) as Actor
	
	WorkshopNPCScript asWorkshopNPC = thisActor as WorkshopNPCScript
	if( ! asWorkshopNPC)
		return None
	endif
	
	asWorkshopNPC.SetWorkshopID(aiFromWorkshopID)
	asWorkshopNPC.AddKeyword(VirtualUnitKeyword)
	asWorkshopNPC.AddKeyword(NPCClasses[iNPCType_Warrior].ClassKeyword)
	VirtualAttackers.AddRef(asWorkshopNPC)
	
	return asWorkshopNPC
EndFunction


Actor[] Function RecruitNewMembers(Int aiSpecificNumber, SimSettlements:FactionControlData aFactionControl, ObjectReference akSpawnAt = None, Location akPersistLocation = None)
	if(aFactionControl == None)
		return None
	endif
	
	WorkshopScript thisWorkshop
	Actor[] NewRecruits = new Actor[0]
	ActorBase RecruitForm = aFactionControl.RecruitForm
	
	if( ! RecruitForm)
		return None
	endif
	
	if( ! akSpawnAt)
		thisWorkshop = FactionManager.FindOutpostWithSpace(aFactionControl, abPreferMainOutpost = true)
	else
		thisWorkshop = akSpawnAt as WorkshopScript
	endif
	
	if(akSpawnAt)
		if(aiSpecificNumber < 0)
			aiSpecificNumber = 1
		endif
		
		SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(thisWorkshop.GetWorkshopID())		
		
		int i = 0
		while(i < aiSpecificNumber)
			if(thisDataStore && thisDataStore.bRandomizeRecruits)
				Formlist PlayerFactionControlDataPool = OutpostManager.PlayerFactionControlDataPool
				
				int iRandom = Utility.RandomInt(0, PlayerFactionControlDataPool.GetSize() - 1)
				SimSettlements:FactionControlData randomControlData = PlayerFactionControlDataPool.GetAt(iRandom) as SimSettlements:FactionControlData
				
				if(randomControlData && randomControlData.RecruitForm != None)
					RecruitForm = randomControlData.RecruitForm
				endif
			endif
		
			WorkshopNPCScript kRecruitRef = GetWorkshopSpawnPoint(thisWorkshop).PlaceActorAtMe(RecruitForm) as WorkshopNPCScript
			
			if(kRecruitRef)
				Var[] kArgs = new Var[2]
				kArgs[0] = kRecruitRef
				kArgs[1] = thisWorkshop
				SendCustomEvent("SoldierSpawned", kArgs)
			
				if(thisWorkshop != None)
					HandleNPCSpawned(kRecruitRef, thisWorkshop)
				else
					; Special handling for recruiting NPCs outside of a settlement
					ConfigureNewRecruit(kRecruitRef, None, aFactionControl)
					
					if(akPersistLocation)					
						kRecruitRef.SetPersistLoc(akPersistLocation)
					endif
				endif						
				
				NewRecruits.Add(kRecruitRef)
			endif
			
			i += 1
		endWhile
	endif
	
	return NewRecruits
EndFunction


Function ConfigureNewRecruit(Actor akActorRef, WorkshopScript akWorkshopRef = None, SimSettlements:FactionControlData aFactionControl = None)
	WarriorPackage.ApplyToRef(akActorRef)
	
	if( ! aFactionControl && akWorkshopRef)
		aFactionControl = GetFactionControlData(akWorkshopRef)
	endif
	
	if( ! aFactionControl)
		return
	endif
	
	; Tag last trained time to ensure we know when they arrived at the settlement
	if(GetWorkshopTrainingYardLevel(akWorkshopRef) > 0)
		akActorRef.SetValue(LastTrainedAV, Utility.GetCurrentGameTime())
	endif
	
	if( ! akActorRef.GetLeveledActorBase().IsUnique() && ! akActorRef.HasKeyword(SpecialUnitKeyword) && aFactionControl && aFactionControl.RankNames != None)
		aFactionControl.RankNames[0].ApplyToRef(akActorRef)
		if(aFactionControl.RankPerkOverrides != None)
			akActorRef.AddPerk(aFactionControl.RankPerkOverrides[0])
		elseif(DefaultSoldierLevelPerks[0] != None)
			akActorRef.AddPerk(DefaultSoldierLevelPerks[0])
		endif
	endif

	if(aFactionControl.bAllowPlayerToKillAllies)
		akActorRef.IgnoreFriendlyHits(true)
		akActorRef.RemoveFromFaction(WorkshopNPCFaction)
		akActorRef.AddToFaction(PlayerAllyFaction) ; 4.2.4 - Attempting to make bAllowPlayerToKillAllies more reliable
	endif
	
	; Equip from armory
	Location WorkshopLocation = akWorkshopRef.myLocation
	if( ! akActorRef.HasKeyword(SpecialUnitKeyword) && WorkshopLocation)
		if(WorkshopLocation.HasRefType(ArmoryL3))
			EquipSoldier(akActorRef, akWorkshopRef, aiArmoryRating = 3)
		elseif(WorkshopLocation.HasRefType(ArmoryL2))
			EquipSoldier(akActorRef, akWorkshopRef, aiArmoryRating = 2)
		elseif(WorkshopLocation.HasRefType(ArmoryL1))
			EquipSoldier(akActorRef, akWorkshopRef, aiArmoryRating = 1)
		endif
	endif
EndFunction


Bool Function CanRecruitSpecialUnit(SimSettlements:FactionUnitData aUnitDataForm, WorkshopScript akTargetWorkshop)
	if(aUnitDataForm.GlobalRequirements && aUnitDataForm.GlobalRequirements.Length)
		int j = 0
		while(j < aUnitDataForm.GlobalRequirements.Length)
			if(aUnitDataForm.GlobalRequirements[j].gGlobal.GetValue() != aUnitDataForm.GlobalRequirements[j].fValue)
				return false
			endif
			
			j += 1
		endWhile
	endif
	
	if(aUnitDataForm.QuestRequirements && aUnitDataForm.QuestRequirements.Length)
		int j = 0
		while(j < aUnitDataForm.QuestRequirements.Length)
			Quest thisQuest = aUnitDataForm.QuestRequirements[j].QuestToCheck
			if( ! thisQuest && aUnitDataForm.QuestRequirements[j].sPlugin != "")
				thisQuest = Game.GetFormFromFile(aUnitDataForm.QuestRequirements[j].iFormID, aUnitDataForm.QuestRequirements[j].sPlugin) as Quest
			endif
			
			if(thisQuest)								
				if( ! thisQuest.GetStageDone(aUnitDataForm.QuestRequirements[j].iStage))
					return false
				endif
			endif
			
			j += 1
		endWhile
	endif
	
	if(aUnitDataForm.iMaxPerGame <= 0 && aUnitDataForm.iMaxPerOutpost <= 0)
		return true
	endif
	
	; TODO - We need to check the queued units, otherwise the player can queue up a bunch at once
	if((aUnitDataForm.iMaxPerOutpost > 0 && GetSpecialUnitCount(aUnitDataForm, akTargetWorkshop) >= aUnitDataForm.iMaxPerOutpost) || (aUnitDataForm.iMaxPerGame > 0 && GetSpecialUnitCount(aUnitDataForm, None) >= aUnitDataForm.iMaxPerGame))
		return false
	endif
	
	return true
EndFunction


Int Function GetSpecialUnitCount(SimSettlements:FactionUnitData aUnitDataForm, WorkshopScript akTargetWorkshop = None)
	if(akTargetWorkshop != None)
		SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akTargetWorkshop.GetWorkshopID())
		
		int index = thisDataStore.SpecialUnitCounts.FindStruct("UnitData", aUnitDataForm)
		
		if(index >= 0)
			return thisDataStore.SpecialUnitCounts[index].iCount
		endif
	else
		; Get total across all
		int iCount = 0
		int i = 0
		
		while(i < OutpostDataStores.Length)
			int index = OutpostDataStores[i].SpecialUnitCounts.FindStruct("UnitData", aUnitDataForm)
			
			if(index >= 0)
				iCount += OutpostDataStores[i].SpecialUnitCounts[index].iCount
			endif
			
			i += 1
		endWhile		
		
		return iCount
	endif
	
	return 0
EndFunction



ObjectReference Function GetWorkshopSpawnPoint(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return None
	endif
	
	ObjectReference kSpawnPointRef = akWorkshopRef.GetLinkedRef(WorkshopLinkSpawn)
	
	if( ! kSpawnPointRef)
		kSpawnPointRef = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	endif
	
	if( ! kSpawnPointRef)
		kSpawnPointRef = akWorkshopRef
	endif
	
	return kSpawnPointRef
EndFunction


Function ClearAttackerBuffs(RefCollectionAlias aRaidingParty)
	int i = 0
	int iCount = aRaidingParty.GetCount()
	
	RefCollectionAlias LeaderMeleeBuff = OutpostManager.LeaderMeleeBuff
	RefCollectionAlias LeaderMessHallBonusBuff = OutpostManager.LeaderMessHallBonusBuff
	
	while(i < aRaidingParty.GetCount())
		Actor thisActor = aRaidingParty.GetAt(i) as Actor
		
		thisActor.RemoveKeyword(PlayerCanStimpakSoldierKeyword)
		thisActor.RemoveKeyword(ProtectedStatusAddedKeyword)
		
		if( ! thisActor.IsDead())
			thisActor.ResetHealthAndLimbs()
			thisActor.SetNoBleedoutRecovery(false)
		endif
		
		Attackers_Rank5.RemoveRef(thisActor)
		LeaderMeleeBuff.RemoveRef(thisActor)
		LeaderMessHallBonusBuff.RemoveRef(thisActor)
		
		SpecialBuilding[] SpecialBuildingTypes = OutpostManager.SpecialBuildingTypes
		int j = 0
		while(j < SpecialBuildingTypes.Length)
			if(SpecialBuildingTypes[j].AttackerBonusAliasL1 != None)
				SpecialBuildingTypes[j].AttackerBonusAliasL1.RemoveRef(thisActor)
			endif
			
			if(SpecialBuildingTypes[j].AttackerBonusAliasL2 != None)
				SpecialBuildingTypes[j].AttackerBonusAliasL2.RemoveRef(thisActor)
			endif
			
			if(SpecialBuildingTypes[j].AttackerBonusAliasL3 != None)
				SpecialBuildingTypes[j].AttackerBonusAliasL1.RemoveRef(thisActor)
			endif
			
			j += 1
		endWhile
		
		i += 1
	endWhile
EndFunction


Function CheckForAllSoldierLevelUps()
	int i = 0
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	while(i < Workshops.length)
		if(Workshops[i].HasKeyword(ConquerorMechanicsOutpostKeyword))
			CheckForSoldierLevelUps(Workshops[i])
		endif
		
		i += 1
	endWhile
EndFunction

; TODO - If player is around - check for NPCs near player in faction instead of using the settlement
Function CheckForSoldierLevelUps(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return
	endif
	
	SimSettlements:FactionControlData thisFactionData = GetFactionControlData(akWorkshopRef)
	
	if( ! thisFactionData)
		return
	endif
	
	Int[] GrabTypes = new Int[2]
	GrabTypes[0] = iNPCType_Warrior
	GrabTypes[1] = iNPCType_Guard
	Actor[] Soldiers = GetWorkshopActors(akWorkshopRef, GrabTypes)
	int i = 0
	while(i < Soldiers.Length)
		Float fCurrentXP = Soldiers[i].GetValue(SoldierXP)
		
		if(fCurrentXP >= GetLevelXPRequired(Soldiers[i]) && ! Soldiers[i].HasKeyword(SpecialUnitKeyword))
			LevelUpSoldier(Soldiers[i], thisFactionData)
		endif
		
		i += 1
	endWhile
EndFunction


Function LevelUpSoldier(Actor akActorRef, SimSettlements:FactionControlData aFactionControl)
	FirstSoldierLeveledUp.SetValue(1.0)
	
	int iCurrentLevel = akActorRef.GetValue(SoldierLevel) as Int
	
	if(iCurrentLevel < iMaxSoldierLevel)
		; Clear armory keywords so they can have their equipment upgraded
		int i = 0
		while(i < ArmoryEquippedKeywords.Length)
			akActorRef.RemoveKeyword(ArmoryEquippedKeywords[i])
			
			i += 1
		endWhile
		
		akActorRef.SetValue(SoldierLevel, iCurrentLevel + 1.0)
		FullHealSpell.Cast(akActorRef)
		ConscriptName.RemoveFromRef(akActorRef)
		
		if(aFactionControl.RankNames.Length > iCurrentLevel + 1)
			aFactionControl.RankNames[iCurrentLevel].RemoveFromRef(akActorRef)
			aFactionControl.RankNames[iCurrentLevel + 1].ApplyToRef(akActorRef)
			
			if(aFactionControl.RankPerkOverrides != None)
				akActorRef.AddPerk(aFactionControl.RankPerkOverrides[iCurrentLevel + 1])
			else
				akActorRef.AddPerk(DefaultSoldierLevelPerks[iCurrentLevel + 1])
			endif			
		endif
		
		if(iCurrentLevel + 1 >= iMaxSoldierLevel)
			akActorRef.AddKeyword(EncTypeLegendary)
		endif
		
		if(Settings_LevelUpEffects.GetValue() == 1.0)
			akActorRef.PlaceAtNode("Spine1", LevelUpExplosion)
			
			Utility.Wait(0.5) ; Delay slightly so the player can see them all leveling up
		endif
		
		WorkshopScript kOutpostRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		if(kOutpostRef)
			int iClassIndex = GetClassIndexFromActor(akActorRef)
			
			; Update our ranked counts
			if( ! akActorRef.HasKeyword(SpecialUnitKeyword))
				AdjustDataStoreCounts(kOutpostRef, akActorRef, iClassIndex, -1, None, iCurrentLevel)
				AdjustDataStoreCounts(kOutpostRef, akActorRef, iClassIndex, 1, None, iCurrentLevel + 1)
			endif
		endif
		
		Var[] kArgs = new Var[3]
		kArgs[0] = akActorRef
		kArgs[1] = aFactionControl
		kArgs[2] = iCurrentLevel + 1
		
		SendCustomEvent("SoldierRankUp", kArgs)
	endif
endFunction



Function EquipSoldier(Actor akSoldierRef, WorkshopScript akWorkshopRef = None, Int aiArmoryRating = 0)
	if( ! akWorkshopRef)
		akWorkshopRef = akSoldierRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	endif
	
	SimSettlements:FactionControlData thisControlData = GetFactionControlData(akWorkshopRef)
	if( ! thisControlData)
		return
	endif
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisControlData)
	
	if( ! thisFactionDataStore || aiArmoryRating < 1 || (Settings_SoldierNeedsRequirement.GetValueInt() == 1 && thisFactionDataStore.iProduction_Equipment < thisFactionDataStore.iNeeds_Equipment) || akSoldierRef.HasKeyword(SpecialUnitKeyword))
		return
	else
		SimSettlements:FactionControlData useRankData = thisControlData
		
		if(akSoldierRef.GetActorBase() != thisControlData.RecruitForm)
			if(akSoldierRef.HasKeyword(ConscriptedKeyword))
				; Check if this actor's race matches so that we can be certain the equipment will work, otherwise just exit since we don't want to equip mismatched gear
				if(akSoldierRef.GetRace() != useRankData.RecruitForm.GetRace())
					return
				endif
			else
				useRankData = GetFactionControlDataFromActor(akSoldierRef)
			endif
		endIf
		
		int iSoldierLevel = akSoldierRef.GetValue(SoldierLevel) as Int
		if(useRankData && useRankData.RankLoadouts.Length > iSoldierLevel)
			if(Settings_ArmoryOutfits.GetValue() == 1.0 && aiArmoryRating >= 1 && useRankData.RankLoadouts[iSoldierLevel].RankOutfit != None && ! akSoldierRef.HasKeyword(DoNotEquipKeyword) && ! akSoldierRef.HasKeyword(ArmoryEquippedKeywords[0]))
				akSoldierRef.AddKeyword(ArmoryEquippedKeywords[0])
				akSoldierRef.SetOutfit(useRankData.RankLoadouts[iSoldierLevel].RankOutfit)
			endif
			
			if(Settings_ArmoryWeapons.GetValue() == 1.0 && aiArmoryRating >= 2 && useRankData.RankLoadouts[iSoldierLevel].RankWeapon != None && ! akSoldierRef.HasKeyword(DoNotEquipKeyword) && ! akSoldierRef.HasKeyword(ArmoryEquippedKeywords[1]))
				akSoldierRef.AddKeyword(ArmoryEquippedKeywords[1])
				
				Weapon EquipWeapon = None
				Ammo thisAmmo = None
				if(useRankData.RankLoadouts[iSoldierLevel].RankWeapon as FormList)
					EquipWeapon = (useRankData.RankLoadouts[iSoldierLevel].RankWeapon as FormList).GetAt(Utility.RandomInt(0, (useRankData.RankLoadouts[iSoldierLevel].RankWeapon as FormList).GetSize() - 1)) as Weapon
				else
					EquipWeapon = useRankData.RankLoadouts[iSoldierLevel].RankWeapon as Weapon
				endif
				
				if(EquipWeapon)
					thisAmmo = EquipWeapon.GetAmmo()
					
					if(akSoldierRef.GetItemCount(EquipWeapon) == 0)
						akSoldierRef.AddItem(EquipWeapon)
					endif
					
					if(akSoldierRef.GetItemCount(thisAmmo) == 0)
						akSoldierRef.AddItem(thisAmmo)
					endif
					
					akSoldierRef.EquipItem(EquipWeapon)
				endif
			endif
			
			if(Settings_ArmoryEquipment.GetValue() == 1.0 && aiArmoryRating >= 3 && useRankData.RankLoadouts[iSoldierLevel].RankGear != None)
				akSoldierRef.AddKeyword(ArmoryEquippedKeywords[2])
				akSoldierRef.AddItem(useRankData.RankLoadouts[iSoldierLevel].RankGear)
			endif
		endif
	endif
EndFunction


Function StimpakSoldier(Actor akActorRef)
	bIsStimpaking = true
	
	if(PlayerRef.IsInPowerArmor())
		; No animation, so just play sound immediately
		UseStimpakSound.Play(PlayerRef)
	else
		if(PlayerRef.GetAnimationVariableBool("IsFirstPerson"))
			PlayerRef.PlayIdleWithTarget(Idle_1stPStimPakOnTarget, akActorRef)
		else
			PlayerRef.PlayIdleWithTarget(Idle_3rdPStimPakOnTarget, akActorRef)
		endif
	endif
	
	; Ensure the actor doesn't die immediately after we restore them
	Utility.Wait(1.0)

	PlayerRef.RemoveItem(Stimpak)
	
	akActorRef.SetNoBleedoutRecovery(false)
	akActorRef.ResetHealthAndLimbs()
	; TODO This idle doesn't seem to work correctly, as the NPC immediately goes down again. Look into how companion stimpaking works 
	; akActorRef.PlayIdle(Idle_BleedoutStop)
	
	akActorRef.EvaluatePackage()
	akActorRef.RemoveKeyword(PlayerCanStimpakSoldierKeyword)	
	
	UpdateProtectedStatus(akActorRef, abRemoveProtectedStatus = true)
	
	bIsStimpaking = false
endFunction


Function UpdateProtectedStatusOnArray(Actor[] akActors, Bool abRemoveProtectedStatus = false)
	int i = 0
	while(i < akActors.Length)
		Actor akActorRef = akActors[i]
		
		if(abRemoveProtectedStatus)
			if(akActorRef.HasKeyword(ProtectedStatusAddedKeyword))
				akActorRef.SetProtected(false)
				akActorRef.RemoveKeyword(ProtectedStatusAddedKeyword)
			endif
		else
			akActorRef.SetProtected(true)
			akActorRef.AddKeyword(ProtectedStatusAddedKeyword)
		endif
		
		i += 1
	endWhile
EndFunction


Function UpdateProtectedStatus(Actor akActorRef, Bool abRemoveProtectedStatus = false)
	if(abRemoveProtectedStatus)
		if(akActorRef.HasKeyword(ProtectedStatusAddedKeyword))
			akActorRef.SetProtected(false)
			akActorRef.RemoveKeyword(ProtectedStatusAddedKeyword)
		endif
	else
		akActorRef.SetProtected(true)
		akActorRef.AddKeyword(ProtectedStatusAddedKeyword)
	endif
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
	return GetExperienceBase() * ((aiCurrentRank*iRankLevelEquivalent) + aiNPCGameLevel) * iEquivalentLevelKillsPerRank
EndFunction


Float Function GetExperienceModifier(Actor akSoldier, Actor akEnemy)
	; Enemy levels are based on the vanilla game's levels, whereas Soldier Levels are our internal system
	; Ours are going to be based roughly on 10 vanilla levels each, with the Xp modified based on difficulty of the opponent relative to that. So if our soldier is level 2, and the enemy is level 10, that would be the equivalent of a level 20 versus a level 10, so they would only gain half experience. We'll place an upper and lower limit on this to avoid excess or inconsequential gains.
	
	Float fSoldierLevel = akSoldier.GetLevel() as Float + (akSoldier.GetValue(SoldierLevel)*10) ; Our levels are buffs that are worth approximately 10 levels of vanilla character buffs
	Float fEnemyLevel = akEnemy.GetLevel() as Float + (akEnemy.GetValue(SoldierLevel)*10) ; In case we apply our soldier buffs to enemy troops in the future
	Float fMultiplier = fEnemyLevel/fSoldierLevel
	
	if(fMultiplier < fLevelDifferenceExperienceMultiplier_Min)
		fMultiplier = fLevelDifferenceExperienceMultiplier_Min
	elseif(fMultiplier > fLevelDifferenceExperienceMultiplier_Max)
		fMultiplier = fLevelDifferenceExperienceMultiplier_Max
	endif
	
	WorkshopScript kOutpostRef = akSoldier.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	if(kOutpostRef)
		SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(kOutpostRef.GetWorkshopID())
		
		if(thisDataStore)
			fMultiplier += thisDataStore.fXPRateModifier + (thisDataStore.fPerCivilianXPModifier * thisDataStore.iCivilianCount)
		endif
	endif
	
	return fMultiplier
endFunction


Function GiveExperience(Actor akKilledRef)
	; TODO - Reach out to creator of Knockout Framework
	; They came up with a complex XP formula - let's find out how they got it
	;/ 
	int GainedXP = ((Math.Sqrt(Victim.GetBaseValue(Health)) * 3 + Victim.GetLevel() as float) / 2 * KFKoXPMult.GetValue()) as int
	If (GainedXP > Player.GetLevel() / 6)
		Game.RewardPlayerXP(GainedXP, False)
	EndIf
	/;
	
	Int iEnemyLevel = akKilledRef.GetLevel()
	
	ObjectReference[] NearbyWarriors = akKilledRef.FindAllReferencesWithKeyword(NPCClasses[iNPCType_Warrior].ClassKeyword, GetExperienceRange())
	ObjectReference[] NearbyGuards = akKilledRef.FindAllReferencesWithKeyword(NPCClasses[iNPCType_Guard].ClassKeyword, GetExperienceRange())
	Actor[] NearbySoldiers = new Actor[0]
	
	Int i = 0
	while(i < NearbyWarriors.Length)
		if((NearbyWarriors[i] as Actor).IsInFaction(PlayableFaction))
			NearbySoldiers.Add(NearbyWarriors[i] as Actor)
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < NearbyGuards.Length)
		if((NearbyGuards[i] as Actor).IsInFaction(PlayableFaction))
			NearbySoldiers.Add(NearbyGuards[i] as Actor)
		endif
		
		i += 1
	endWhile
	
	if(NearbySoldiers.Length > 0)
		; Provide bonus XP for higher level cities and number of remaining turrets at start of attack
		Float fXPSplit = ((1 + fXPSettlementStrengthMultiplier) * (GetExperienceBase() * iEnemyLevel))/NearbySoldiers.Length
		
		i = 0
		while(i < NearbySoldiers.Length)
			if( ! NearbySoldiers[i].HasKeyword(SpecialUnitKeyword))
				NearbySoldiers[i].ModValue(SoldierXP, fXPSplit * GetExperienceModifier(NearbySoldiers[i], akKilledRef))
			endif
			
			i += 1
		endWhile
	endif
EndFunction



Float Function GetExperienceRange()
	return fBaseGainExperienceRange
EndFunction


Float Function GetExperienceBase()
	return fBaseXP
EndFunction


Float Function GetExperienceMultiplierForCityLevel()
	return fBaseCityLevelXPMultipler
EndFunction


Float Function GetExperienceMultiplierForTurrets()
	return fBaseTurretXPMultipler
EndFunction

Function CalculateCityXPMultiplier(WorkshopScript akWorkshopRef)
	fXPSettlementStrengthMultiplier = 0.0
	
	if( ! akWorkshopRef)
		return
	endif	
	
	Int iCityLevel = 0
	
	if((AutoBuildParent.WorkshopDataStore[akWorkshopRef.GetWorkshopID()] as AutoBuilder:DynamicDataStore).SettlementPlan != None)
		iCityLevel += (AutoBuildParent.WorkshopDataStore[akWorkshopRef.GetWorkshopID()] as AutoBuilder:DynamicDataStore).iCityLevel + 1 ; +1 for Foundation level
	endif
	
	ObjectReference[] DefenseObjects = akWorkshopRef.GetWorkshopResourceObjects(SafetyAV, 2)
	
	Int iTurrets = 0
	int i = 0
	while(i < DefenseObjects.Length)
		if(DefenseObjects[i].HasKeyword(ActorTypeTurret))
			iTurrets += 1
		endif
		
		i += 1
	endWhile
	
	fXPSettlementStrengthMultiplier = (iCityLevel * GetExperienceMultiplierForCityLevel()) + (iTurrets * GetExperienceMultiplierForTurrets())
EndFunction


Int Function GetWorkshopTrainingYardLevel(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return -1
	endif
	
	; Check for training yard
	Location thisLocation = akWorkshopRef.myLocation
	if( ! thisLocation)
		thisLocation = akWorkshopRef.GetCurrentLocation()
	endif
	
	if(thisLocation.HasRefType(TrainingYardL3))
		return 3
	elseif(thisLocation.HasRefType(TrainingYardL2))
		return 2
	elseif(thisLocation.HasRefType(TrainingYardL1))
		return 1
	endif
	
	return -1
EndFunction


Function ProcessTrainingByWorkshop(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return
	endif
	
	; Check for training yard
	Location thisLocation = akWorkshopRef.myLocation
	Int iTrainingYardLevel = GetWorkshopTrainingYardLevel(akWorkshopRef)
	
	if(iTrainingYardLevel > 0)
		; Gather all unassigned warriors and whomever is assigned to training yard
		Actor[] WorkshopActors = GetWorkshopActors(akWorkshopRef)
		
		int i = 0
		while(i < WorkshopActors.Length)
			if(WorkshopActors[i].IsInFaction(PlayableFaction) && ! WorkshopActors[i].HasKeyword(SpecialUnitKeyword) && ! WorkshopActors[i].GetLeveledActorBase().IsUnique())
				ProcessTraining(WorkshopActors[i], akWorkshopRef, aiTrainingYardLevel = iTrainingYardLevel)
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function ProcessTraining(Actor akActorRef, WorkshopScript akWorkshopRef = None, Int aiTrainingYardLevel = -1)
	if( ! akActorRef || akActorRef.GetLeveledActorBase().IsUnique() || ! akActorRef.IsInFaction(PlayableFaction) || akActorRef.HasKeyword(SpecialUnitKeyword))
		return
	endif
	
	if(aiTrainingYardLevel < 0)
		if( ! akWorkshopRef)
			akWorkshopRef = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
			
			if( ! akWorkshopRef)
				return
			endif
		endif
		
		aiTrainingYardLevel = GetWorkshopTrainingYardLevel(akWorkshopRef)
		if(aiTrainingYardLevel < 0)
			return
		endif
	endif
	
	if((GetClassIndexFromActor(akActorRef) == iNPCType_Warrior && ! DoesActorHaveJob(akActorRef)) || AssignedAtTrainingYard(akActorRef))
		int iWorkshopID = akWorkshopRef.GetWorkshopID()
		Float fSoldierRank = akActorRef.GetValue(SoldierLevel)
		int iMaxTrainedLevel = GetMaxTrainedLevel(iWorkshopID)
		
		if(fSoldierRank >= iMaxTrainedLevel)
			return
		endif
		
		; Check for last training time
		Float fLastTrained = akActorRef.GetValue(LastTrainedAV)
		Float fNow = Utility.GetCurrentGameTime()
		if(fLastTrained <= 0) ; We failed to record an initial time for this soldier
			fLastTrained = fNow
		endif		
		
		Float fTrainedTime = (fNow - fLastTrained)*24.0
		Float fTrainedHours = Math.Floor(fTrainedTime)
		
		; Record training time
		Float fLastTrainedUpdate = fNow - ((fTrainedTime - fTrainedHours)/24)
		
		if(fLastTrainedUpdate < 0)
			return
		endIf
		
		akActorRef.SetValue(LastTrainedAV, fLastTrainedUpdate) ; Make sure that if there were extra minutes of training we don't lose those by just recording "Now" as the last trained time
		
		; Calculate amount of XP earned in that time via fBaseTrainingXPRateHourly and GetLevelXPRequired
		Float fNextRankXP = GetXPRequiredToRankUp(fSoldierRank as Int, akActorRef.GetLevel())				
		Float fCurrentXP = akActorRef.GetValue(SoldierXP)
		Float fTotalXPForNextrank = GetLevelXPRequired(akActorRef)
		Float fRemainingXPNeededToRankUp = fTotalXPForNextrank - fCurrentXP
		
		Float fEarnedXP = fNextRankXP * fBaseTrainingXPRateHourly * fTrainedHours * aiTrainingYardLevel
		
		
		fEarnedXP += fEarnedXP * OutpostManager.GetOutpostDataStore(iWorkshopID).fTrainingYardBonus
		
		if(fSoldierRank == (iMaxTrainedLevel - 1) && fEarnedXP > fNextRankXP - fRemainingXPNeededToRankUp)
			fEarnedXP = fNextRankXP - fRemainingXPNeededToRankUp ; Don't allow any progress beyond the max rank
		endif
		
		;Debug.Trace("ProcessTraining results for actor " + akActorRef + ". fSoldierRank=" + fSoldierRank + ", fLastTrained=" + fLastTrained + ", fTrainedTime (in hours plus decimal)=" + fTrainedTime + ", fTrainedHours=" + fTrainedHours + ", fNextRankXP=" + fNextRankXP + ", fCurrentXP=" + fCurrentXP + ", fTotalXPForNextrank=" + fTotalXPForNextrank + ", fRemainingXPNeededToRankUp=" + fRemainingXPNeededToRankUp + ", fEarnedXP=" + fEarnedXP)
		
		; Give XP, level up if eligible
		akActorRef.ModValue(SoldierXP, fEarnedXP)
		
		if(fCurrentXP + fEarnedXP >= fTotalXPForNextrank)
			LevelUpSoldier(akActorRef, GetFactionControlData(akWorkshopRef))
		endif
	endif
EndFunction


Bool Function AssignedAtTrainingYard(Actor akActorRef)
	if( ! akActorRef)
		return false
	endif
	
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	ObjectReference[] OwnedObjects = thisWorkshop.GetWorkshopOwnedObjects(akActorRef)

	int i = 0
	while(i < OwnedObjects.Length)
		if( ! OwnedObjects[i].IsDisabled())
			SimSettlements:SimPlot asPlot = OwnedObjects[i] as SimSettlements:SimPlot
			
			if(asPlot)
				if(asPlot.CurrentLevelSubPlan.PlotTypeOverride == PlotType_TrainingYard)
					return true
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	return false
EndFunction


Int Function GetRecruitmentResourceCost(SimSettlements:FactionControlData aFactionControlData)
	return iRecruitmentCostBase
EndFunction

Int Function GetMaxRecruitmentPerDay(SimSettlements:FactionControlData aFactionControlData)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionControlData)
	WorkshopScript[] kWorkshops = thisFactionDataStore.Outposts
	
	int i = 0
	while(i < kWorkshops.Length)
		if(kWorkshops[i].myLocation != None)
			if(kWorkshops[i].myLocation.HasRefType(RecruitmentCenterL3))
				iBaseMaxRecruitmentPerDay += 1 ; Guarantee
			elseif(kWorkshops[i].myLocation.HasRefType(RecruitmentCenterL2))
				if(Utility.RandomFloat() < 0.67) ; 66% chance
					iBaseMaxRecruitmentPerDay += 1
				endif
			elseif(kWorkshops[i].myLocation.HasRefType(RecruitmentCenterL1))
				if(Utility.RandomFloat() < 0.34) ; 33% chance
					iBaseMaxRecruitmentPerDay += 1
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	return iBaseMaxRecruitmentPerDay
EndFunction


Bool Function HasEnoughResourcesToRecruit(SimSettlementsConqueror:FactionData aFactionDataRef, SimSettlements:FactionUnitData aUnitDataForm = None, Bool abOnlyCheckWRE = false)
	int iResourceCost = GetRecruitmentResourceCost(aFactionDataRef.FactionControlDataForm) 
	if(aUnitDataForm && aUnitDataForm.iRecruitmentCost)
		iResourceCost = aUnitDataForm.iRecruitmentCost
	endif
	
	if(abOnlyCheckWRE || aFactionDataRef.iRecruitmentResources >= iResourceCost)
		if(Settings_SoldierNeedsRequirement.GetValueInt() == 0)
			return true
		else
			if(aFactionDataRef.iNeeds_Equipment <= aFactionDataRef.iProduction_Equipment && \ 
			aFactionDataRef.iNeeds_Rations <= aFactionDataRef.iProduction_Rations && \ 
			aFactionDataRef.iNeeds_Wages <= aFactionDataRef.iProduction_Wages)
				return true
			else
				return false
			endif
		endif
	else
		return false
	endif
EndFunction

Function BA2Check()
	Debug.MessageBox("This file correctly loaded from the ba2")
EndFunction

Function SpendRecruitmentResources()
	; Recruitment points should be spent each day up to a max amount per day
	SimSettlementsConqueror:FactionData[] FactionDataStores = FactionManager.FactionDataStores
	
	int i = 0
	while(i < FactionDataStores.Length)
		int iMaxPerDay = GetMaxRecruitmentPerDay(FactionDataStores[i].FactionControlDataForm)			
		int iCost = GetRecruitmentResourceCost(FactionDataStores[i].FactionControlDataForm) 
		bool bNoSpace = false
		; TODO - Switch to using a universal Queue so the player can weave normal unit recruitment in with special units
		int iRecruitedForFaction = RecruitQueuedSpecialUnits(FactionDataStores[i].FactionControlDataForm)
		
		ModTraceCustom(sConquerorLog, "[SoldierManager] Beginning daily recruitment for " + FactionDataStores[i].FactionControlDataForm.FactionForm + ", can recruit up to " + iMaxPerDay + ". Checking resources...")
		;/if(HasEnoughResourcesToRecruit(FactionDataStores[i]))
			Debug.MessageBox("Has enough resources!")
		else
			Debug.TraceAndBox("Max Recruits = " + iMaxPerDay + "; Cost Per Recruit = " + iCost + "; Available Resources = " + FactionDataStores[i].iRecruitmentResources + "; Recruited Special Units = " + iRecruitedForFaction + "; Faction: " + FactionDataStores[i].FactionControlDataForm) 
		endif
		/;
		
		while(iRecruitedForFaction < iMaxPerDay && HasEnoughResourcesToRecruit(FactionDataStores[i]) && ! bNoSpace)
			WorkshopScript kRecruitAt = FactionManager.FindOutpostWithSpace(FactionDataStores[i].FactionControlDataForm, None, abPreferMainOutpost = true)
					
			if(kRecruitAt)
				Actor[] NewRecruits = RecruitNewMembers(1, FactionDataStores[i].FactionControlDataForm, kRecruitAt)
				
				if(NewRecruits.Length > 0)
					iRecruitedForFaction += NewRecruits.Length
					FactionDataStores[i].iRecruitmentResources -= iCost * NewRecruits.Length
				endif
			else
				ModTraceCustom(sConquerorLog, "[SoldierManager] Failed to find space for a new recruit...")
				bNoSpace = true
			endif
		endWhile
		
		if(iRecruitedForFaction < iMaxPerDay)
			ModTraceCustom(sConquerorLog, "[SoldierManager] Recruited " + iRecruitedForFaction + " soldiers.")
			
			if( ! HasEnoughResourcesToRecruit(FactionDataStores[i]))
				Bool bSoldierNeeds = (Settings_SoldierNeedsRequirement.GetValueInt() == 1)
				ModTraceCustom(sConquerorLog, "[SoldierManager] Lacked enough resources to recruit the full " + iMaxPerDay + " soldiers. Soldier Needs?: " + bSoldierNeeds)
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function CheckForConscription()
	int i = 0
	SimSettlementsConqueror:OutpostData[] DataRefs = OutpostManager.OutpostDataStores
	while(i < DataRefs.Length)
		if(DataRefs[i].fConscriptionChance > 0 && DataRefs[i].iCivilianCount > 0 && DataRefs[i].ControllingFactionOverrides != None)
			Float fRoll = Utility.RandomFloat()
			
			if(fRoll < DataRefs[i].fConscriptionChance)
				Int[] iNPCTypes = new Int[2]
				iNPCTypes[0] = iNPCType_Civilian
				iNPCTypes[1] = iNPCType_Settler
				Actor[] Civilians = GetWorkshopActors(WorkshopParent.GetWorkshop(DataRefs[i].iWorkshopID), iNPCTypes)
				
				if(Civilians && Civilians.Length > 0)
					Bool bConscripted = false
					int j = 0
					while(j < Civilians.Length && ! bConscripted)
						if( ! Civilians[i].GetLeveledActorBase().IsUnique())
							bConscripted = true
							
							Conscript(Civilians[i], DataRefs[i].ControllingFactionOverrides)
						endif
						
						j += 1
					endWhile
				endif
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function Conscript(Actor akActorRef, SimSettlements:FactionControlData aFactionControl, WorkshopScript akWorkshopRef = None)
	if( ! akActorRef || aFactionControl == None)
		return
	endif
	
	; Add to Playable Faction
	akActorRef.AddToFaction(PlayableFaction)
	; Add keyword
	akActorRef.AddKeyword(ConscriptedKeyword)
	
	; Configure recruit
	ConfigureNewRecruit(akActorRef, akWorkshopRef, aFactionControl)
	
	; Name conscript
	aFactionControl.RankNames[0].RemoveFromRef(akActorRef)
	ConscriptName.ApplyToRef(akActorRef)
	
	; Send to akWorkshopRef or faction HQ
	if(akWorkshopRef != None)
		AddActorToOutpost(akActorRef, akWorkshopRef)
	else
		AddActorToOutpost(akActorRef, FactionManager.GetFactionDataStore(aFactionControl).MainOutpost)
	endif
	
	; Convert to warrior
	ChangeNPCClass(akActorRef, iNPCType_Warrior, akWorkshopRef)
EndFunction


Int Function RecruitQueuedSpecialUnits(SimSettlements:FactionControlData aFactionControlData)
	int i = 0
	int iRecruitedCount = 0
	; Recruit up to max per day for this faction
	int iMaxPerDay = GetMaxRecruitmentPerDay(aFactionControlData)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionControlData)
	
	if(thisFactionDataStore.QueuedUnits != None && thisFactionDataStore.QueuedUnits.Length > 0)
		WorkshopScript kOutpostRef = FactionManager.FindOutpostWithSpace(thisFactionDataStore.FactionControlDataForm, None, abPreferMainOutpost = true)
		int j = 0
		
		while(j < thisFactionDataStore.QueuedUnits.Length && iRecruitedCount < iMaxPerDay)
			if(thisFactionDataStore.QueuedUnits[j].iCount > 0)
				int iLoopCounter = 0
				int iThisUnitRecruitedCount = 0
				while(iLoopCounter < thisFactionDataStore.QueuedUnits[j].iCount && iRecruitedCount < iMaxPerDay && HasEnoughResourcesToRecruit(thisFactionDataStore, thisFactionDataStore.QueuedUnits[j].UnitData, true))
					Actor kSpecialUnitRef = TryToRecruitSpecialUnit(aFactionControlData, thisFactionDataStore.QueuedUnits[j].UnitData, kOutpostRef)
					
					if(kSpecialUnitRef)
						iThisUnitRecruitedCount += 1
						iRecruitedCount += 1
					endif
					
					iLoopCounter += 1
				endWhile
				
				AdjustQueuedUnits(thisFactionDataStore.QueuedUnits[j].UnitData, -1 * iThisUnitRecruitedCount)
			endif
			
			j += 1
		endWhile
	endif
	
	return iRecruitedCount
EndFunction


SimSettlementsConqueror:OutpostData Function GetOutpostDataStore(int aiWorkshopID)
	if(OutpostDataStores.Length > aiWorkshopID)
		return OutpostDataStores[aiWorkshopID]
	else
		; Let OutpostManager correct the stores
		return OutpostManager.GetOutpostDataStore(aiWorkshopID)
	endif
EndFunction


SimSettlements:FactionControlData Function GetFactionControlData(WorkshopScript akWorkshopRef)
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	if(thisDataStore && thisDataStore.ControllingFactionOverrides)
		return thisDataStore.ControllingFactionOverrides
	else
		; Check for data on the AutoBuildParent data store
		AutoBuilder:DynamicDataStore SettlementDataStore = AutoBuildParent.GetDataStore(akWorkshopRef.GetWorkshopID())
		
		if(SettlementDataStore && SettlementDataStore.ControllingFactionOverrides)
			return SettlementDataStore.ControllingFactionOverrides
		endif
	endif
	
	return None
EndFunction


Function AddToAutoAssignmentQueue(WorkshopObjectScript akObjectRef, WorkshopScript akWorkshopScript = None)
	if( ! akWorkshopScript)
		akWorkshopScript = akObjectRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
		
		if( ! akWorkshopScript)
			return
		endif
	endif
	ModTraceCustom(sConquerorLog, "Checking akWorkshopScript " + akWorkshopScript + " for Outpost/Vassal status to send " + akObjectRef + " to assignment queue...")
	if(akWorkshopScript.HasKeyword(ConquerorMechanicsOutpostKeyword))
		UnassignedObjectsInOutposts.AddRef(akObjectRef)
	elseif(akWorkshopScript.HasKeyword(ConquerorMechanicsVassalKeyword))
		UnassignedObjectsInVassals.AddRef(akObjectRef)
	endif
EndFunction


Function ClearUnassignedFromAliases(WorkshopScript akWorkshopRef)
	ObjectReference[] kWorkshopResources = akWorkshopRef.GetWorkshopResourceObjects()
	
	bool bIsOutpost = akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword)
	
	int i = 0
	while(i < kWorkshopResources.Length)
		if(kWorkshopResources[i] as SimSettlements:SimPlot && ! (kWorkshopResources[i] as WorkshopObjectScript).IsActorAssigned())
			AutoBuildParent.AwaitingAutoAssignmentAlias.AddRef(kWorkshopResources[i])
		endif
			
			
		if(bIsOutpost)			
			UnassignedObjectsInOutposts.RemoveRef(kWorkshopResources[i])
			UnassignedResidentsInOutposts.RemoveRef(kWorkshopResources[i])
		else
			UnassignedObjectsInVassals.RemoveRef(kWorkshopResources[i])
			UnassignedResidentsInVassals.RemoveRef(kWorkshopResources[i])
		endif
	
		i += 1
	endWhile
EndFunction


Function HandleAutoAssignment()
	if(bAutoAssignmentInProgress)
		return
	endif
	
	bAutoAssignmentInProgress = true
	
	; Outposts
	int iResidentIndex = UnassignedResidentsInOutposts.GetCount() - 1
	
	while(iResidentIndex >= 0 && UnassignedObjectsInOutposts.GetCount() > 0)
		Actor akActorRef = UnassignedResidentsInOutposts.GetAt(iResidentIndex) as Actor
		
		if(akActorRef != None)
			int iObjectIndex = UnassignedObjectsInOutposts.GetCount() - 1
			Bool bActorAssigned = false			
			while(iObjectIndex >= 0 && ! bActorAssigned)
				WorkshopObjectScript akWorkshopObject = UnassignedObjectsInOutposts.GetAt(iObjectIndex) as WorkshopObjectScript
				
				if(akWorkshopObject as SimSettlements:SimPlot && ! (akWorkshopObject as SimSettlements:SimPlot).bUseAutoAssignment)
					; Player has SS auto assignment disabled 
					UnassignedObjectsInOutposts.RemoveRef(akWorkshopObject)
				else
					if(TryToAssignObject(akActorRef, akWorkshopObject, abAutoassign = true))
						bActorAssigned = DoesActorHaveAllAssignments(akActorRef)
						
						if(bActorAssigned)
							UnassignedResidentsInOutposts.RemoveRef(akActorRef)
						endif
						
						UnassignedObjectsInOutposts.RemoveRef(akWorkshopObject)
					endif
				endif
				
				iObjectIndex -= 1
			endWhile
		endif
	
		iResidentIndex -= 1
	endWhile
	
	; Vassals
	iResidentIndex = UnassignedResidentsInVassals.GetCount() - 1
	
	while(iResidentIndex >= 0 && UnassignedObjectsInVassals.GetCount() > 0)
		Actor akActorRef = UnassignedResidentsInVassals.GetAt(iResidentIndex) as Actor
		
		int iObjectIndex = UnassignedObjectsInVassals.GetCount() - 1
		Bool bActorAssigned = false		
		while(iObjectIndex >= 0 && ! bActorAssigned)
			WorkshopObjectScript akWorkshopObject = UnassignedObjectsInVassals.GetAt(iObjectIndex) as WorkshopObjectScript
			
			if(akWorkshopObject as SimSettlements:SimPlot && ! (akWorkshopObject as SimSettlements:SimPlot).bUseAutoAssignment)
				; Player has SS auto assignment disabled 
				UnassignedObjectsInVassals.RemoveRef(akWorkshopObject)
			else
				if(TryToAssignObject(akActorRef, akWorkshopObject, abAutoassign = true))
					bActorAssigned = DoesActorHaveAllAssignments(akActorRef)
					
					if(bActorAssigned)
						UnassignedResidentsInVassals.RemoveRef(akActorRef)
					endif
					
					UnassignedObjectsInVassals.RemoveRef(akWorkshopObject)
				endif
			endif
			
			iObjectIndex -= 1
		endWhile
	
		iResidentIndex -= 1
	endWhile
	
	bAutoAssignmentInProgress = false
EndFunction


Bool Function CountsAsHome(WorkshopObjectScript akObjectRef)
	if( ! akObjectRef)
		return false
	endif
	
	SimSettlements:SimPlot asPlot = akObjectRef as SimSettlements:SimPlot
	if(asPlot && asPlot.HasKeyword(ResidentialTypeKeyword))
		return true
	else
		if(akObjectRef.IsBed())
			return true
		endif
	endif
	
	return false
EndFunction


Bool Function CountsAsJob(WorkshopObjectScript akObjectRef)
	if( ! akObjectRef)
		return false
	endif
	
	SimSettlements:SimPlot asPlot = akObjectRef as SimSettlements:SimPlot
	if(asPlot && ! asPlot.HasKeyword(ResidentialTypeKeyword))
		return true
	else
		if( ! akObjectRef.IsBed())
			return true
		endif
	endif
	
	return false
EndFunction


Bool Function TryToAssignObject(Actor akActorRef, WorkshopObjectScript akWorkshopObject, Bool abIsVassal = false, Bool abAutoassign = false)
	if( ! (akActorRef as WorkshopNPCScript))
		return false ; TODO: Once we implement non-workshopNPC assignment in WSFW, let's add support here
	endif
	
	if(abAutoassign)
		; Prevent overwriting assignments when done via autoassign
		Bool bIsHome = CountsAsHome(akWorkshopObject)
		if(bIsHome)
			if(DoesActorHaveHome(akActorRef))
				return false
			endif
		elseif(DoesActorHaveJob(akActorRef))
			return false
		endif
		
		akActorRef.AddKeyword(AutoAssignedKeyword)
	endif
	
	if(CanNPCBeAssignedToObject(akActorRef, akWorkshopObject, abIsVassal))
		SimSettlements:SimPlot asPlotRef = akWorkshopObject as SimSettlements:SimPlot
		
		;ModTraceCustom(sConquerorLog, "<><><><><>< [SoldierManager] Assigning " + akActorRef + " to " + akWorkshopObject)
		if(asPlotRef)
			return asPlotRef.AssignActorToPlot(akActorRef as WorkshopNPCScript)
		else
			WorkshopParent.AssignActorToObjectPUBLIC(akActorRef as WorkshopNPCScript, akWorkshopObject)
			
			return true
		endif
	endif
	
	return false
EndFunction


Bool Function CanNPCBeAssignedToObject(Actor akActorRef, WorkshopObjectScript akWorkshopObject, Bool abIsVassal = true)
	WorkshopNPCScript asWorkshopNPC = akActorRef as WorkshopNPCScript
	if( ! asWorkshopNPC)
		return false ; TODO: Once we implement non-workshopNPC assignment in WSFW, let's add support here
	endif
	
	if(asWorkshopNPC.GetWorkshopID() != akWorkshopObject.workshopID)
		return false
	endif
	
	SimSettlements:SimPlot asPlotRef = akWorkshopObject as SimSettlements:SimPlot
	Bool bSafetyObject = akWorkshopObject.HasKeyword(WorkshopGuardObject)
	if(asPlotRef)
		Keyword BaseType = OutpostManager.SimParent.GetBaseType(asPlotRef.PlotTypeKeyword)
		
		if(BaseType == MartialTypeKeyword)
			bSafetyObject = true
		endif
		
		if(asWorkshopNPC)
			if(asWorkshopNPC.bCommandable || (asWorkshopNPC.bCountsForPopulation && akWorkshopObject.IsBed()))
				if(asPlotRef != None)
					if( ! asPlotRef.CanOwnPlot(akActorRef, true))
						return false
					endif
				endif
			else
				return false ; Don't assign non-commandable npcs - this is how certain unique NPCs end up screwed up like the minuteman radio operator
			endif
		else	
			if(asPlotRef != None)
				if( ! asPlotRef.CanOwnPlot(akActorRef, true))
					return false
				endif
			endif
		endif
	endif
	
	; Prevent non-Faction guards
	if(abIsVassal)
		if(akActorRef.IsInFaction(PlayableFaction))
			if( ! bSafetyObject && Settings_LimitFactionToGuardsInVassals.GetValueInt() == 1)
				; Check if bed/residential plot
				if(asPlotRef)
					if(asPlotRef.PlotTypeKeyword != ResidentialTypeKeyword)
						return false
					endif
				elseif( ! akWorkshopObject.HasKeyword(SleepFurnitureKeyword))
					return false
				endif
			endif
		elseif(bSafetyObject && Settings_DisallowNonFactionGuardsInVassals.GetValueInt() == 1)
			return false
		endif
	endif
	
	int iClassIndex = GetClassIndexFromActor(akActorRef)
	Bool bShopObject = (akWorkshopObject.VendorType >= 0)
	if(asPlotRef)
		Keyword BaseType = OutpostManager.SimParent.GetBaseType(asPlotRef.PlotTypeKeyword)
		if(BaseType == CommercialTypeKeyword)
			bShopObject = true
		endif
	endif
	
	; Prevent captives from working defense objects and stores
	if(iClassIndex == iNPCType_Captive)
		; Prevent assignment to defense objects and stores
		if(bSafetyObject || bShopObject)
			return false
		endif
	elseif(iClassIndex == iNPCType_Patrol)
		Bool bIsHomeObject = akWorkshopObject.IsBed()
		if(asPlotRef && asPlotRef.PlotTypeKeyword == ResidentialTypeKeyword)
			bIsHomeObject = true
		endif
		
		if( ! bIsHomeObject)
			return false
		endif
	endif
	
	return true
EndFunction


Function AddToBattlefieldScavengerAlias(Actor akActorRef, Int aiLevel)
	Int iL3Count = BodiesAwaitingScavengingL3.GetCount()
	Int iL2Count = BodiesAwaitingScavengingL2.GetCount()
	Int iL1Count = BodiesAwaitingScavengingL1.GetCount()
	if(iL3Count + iL2Count + iL1Count >= 30)
		; Scavenge another body in the queue to make space
		if(iL3Count > 0)
			ScavengeBody(BodiesAwaitingScavengingL3.GetAt(0) as Actor, 3)
		elseif(iL2Count > 0)
			ScavengeBody(BodiesAwaitingScavengingL2.GetAt(0) as Actor, 2)
		else
			ScavengeBody(BodiesAwaitingScavengingL1.GetAt(0) as Actor, 1)
		endif
	endif
	
	if(aiLevel == 1)
		BodiesAwaitingScavengingL1.AddRef(akActorRef)
	elseif(aiLevel == 2)
		BodiesAwaitingScavengingL2.AddRef(akActorRef)
	elseif(aiLevel == 3)
		BodiesAwaitingScavengingL3.AddRef(akActorRef)
	endif
EndFunction


Function ProcessBattlefieldScavenging()
	; TODO - Add power armor scavenging to L3. 
	int i = 0
	int iCount = BodiesAwaitingScavengingL3.GetCount()
	while(i < iCount)
		ScavengeBody(BodiesAwaitingScavengingL3.GetAt(i) as Actor, 3)
		
		i += 1
	endWhile	
	BodiesAwaitingScavengingL3.RemoveAll()	
	
	i = 0
	iCount = BodiesAwaitingScavengingL2.GetCount()
	while(i < iCount)
		ScavengeBody(BodiesAwaitingScavengingL2.GetAt(i) as Actor, 2)
		
		i += 1
	endWhile
	BodiesAwaitingScavengingL2.RemoveAll()
	
	i = 0
	iCount = BodiesAwaitingScavengingL1.GetCount()
	while(i < iCount)
		ScavengeBody(BodiesAwaitingScavengingL1.GetAt(i) as Actor, 1)
		
		i += 1
	endWhile
	BodiesAwaitingScavengingL1.RemoveAll()
EndFunction


Function ScavengeBody(Actor akActorRef, Int aiLevel)
	WorkshopScript thisWorkshop = WorkshopFramework:WSFW_API.GetNearestWorkshop(akActorRef)
	
	; Confirm player controls this
	SimSettlementsConqueror:OutpostData thisData = OutpostManager.GetOutpostDataStore(thisWorkshop.GetWorkshopID())
	if(thisData.bPlayerOperated)
		akActorRef.RemoveAllItems(akTransferTo = thisWorkshop)
		
		Float fDieRoll = Utility.RandomFloat() - thisData.fBattlefieldScavengerBonusChance
		if((aiLevel == 2 && fDieRoll < 0.2) || (aiLevel == 3 && fDieRoll < 0.35))
			thisWorkshop.AddItem(BattlefieldScavengersBonusItem)
		endif
	endif
EndFunction


Function FixSettlerClassifications(WorkshopScript akWorkshopRef)
	; Occasionally, NPCs will be incorrectly classified as settlers, this will allow us to correct this
	int[] iNPCTypes = new Int[1]
	iNPCTypes[0] = iNPCType_Settler
	
	Actor[] kSettlerRefs = GetWorkshopActors(akWorkshopRef, iNPCTypes)
	
	int i = 0
	while(i < kSettlerRefs.Length)
		int iClassIndex = GetClassIndexFromActor(kSettlerRefs[i])
		
		if(iClassIndex >= 0)
			ChangeNPCClass(kSettlerRefs[i], iClassIndex, akWorkshopRef)
		endif
		
		i += 1
	endWhile
EndFunction


Function FindUnassigned(WorkshopScript akWorkshopRef)
	Bool bIsOutpost = akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword)
	Bool bIsVassal = akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword)
	
	if( ! bIsOutpost && ! bIsVassal)
		return
	endif
	
	Actor[] WorkshopActors = GetWorkshopActors(akWorkshopRef)
	int i = 0
	while(i < WorkshopActors.Length)
		if( ! DoesActorHaveAllAssignments(WorkshopActors[i]))
			if(bIsOutpost)
				UnassignedResidentsInOutposts.AddRef(WorkshopActors[i])
			else
				UnassignedResidentsInVassals.AddRef(WorkshopActors[i])
			endif
		endif
		
		i += 1
	endWhile
	
	if(akWorkshopRef.Is3dLoaded())
		ObjectReference[] WorkshopObjects = akWorkshopRef.GetWorkshopResourceObjects()
		
		i = 0
		while(i < WorkshopObjects.Length)
			WorkshopObjectScript asWorkshopObject = WorkshopObjects[i] as WorkshopObjectScript
			if(asWorkshopObject && asWorkshopObject.RequiresActor() && ! asWorkshopObject.IsActorAssigned())
				if(bIsOutpost)
					UnassignedObjectsInOutposts.AddRef(asWorkshopObject)
				else
					UnassignedObjectsInVassals.AddRef(asWorkshopObject)
				endif
			endif
			
			i += 1
		endWhile
		
		StartTimerGameTime(0.33, iTimerID_Autoassignment)
	endif
EndFunction


SimSettlements:FactionControlData Function GetReinforcementsControlData(WorkshopScript akOriginWorkshopRef)
	if( ! akOriginWorkshopRef)
		return None
	endif
	
	Int iWorkshopID = akOriginWorkshopRef.GetWorkshopID()
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	
	if( ! thisDataStore || thisDataStore.ReinforcementsFaction == None)
		return None
	endif
	
	SimSettlements:LeaderCard thisLeaderCard = (AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LeaderCard
	
	SimSettlements:FactionControlData PotentialControlData = None
	
	Formlist FactionControlDataPool = OutpostManager.FactionControlDataPool
	SimSettlements:FactionControlData[] DefaultFactionControlForms = OutpostManager.DefaultFactionControlForms
	int i = 0
	while(i < FactionControlDataPool.GetSize())
		SimSettlements:FactionControlData thisControlData = FactionControlDataPool.GetAt(i) as SimSettlements:FactionControlData
		
		if(thisControlData.FactionForm == thisDataStore.ReinforcementsFaction)
			if(PotentialControlData == None || DefaultFactionControlForms.Find(PotentialControlData) >= 0)
				; If not found, or if one of our defaults, replace with the one found in the pool
				PotentialControlData = thisControlData
			endif
		endif
		
		i += 1
	endWhile
	
	return PotentialControlData
EndFunction


Function SpawnAssaultReinforcements()
	; Check if player is in an assault
	bool bCurrentAssaultFound = false
	SimSettlements:FactionControlData ReinforcementsControlData = None
	ObjectReference kSpawnAt = PlayerRef
	WorkshopFramework:AssaultSettlement asAssault
	WorkshopScript kOriginWorkshopRef = None
	Faction ActivateAIFaction
	int iActiveAssaultIndex = 0
	while(iActiveAssaultIndex < OutpostManager.ActiveAssaults.Length && ! bCurrentAssaultFound)
		if(OutpostManager.ActiveAssaults[iActiveAssaultIndex].bRaidStarted)
			bCurrentAssaultFound = true
			
			if( ! OutpostManager.ActiveAssaults[iActiveAssaultIndex].bReinforcementsSpawned)
				ReinforcementsControlData = GetReinforcementsControlData(OutpostManager.ActiveAssaults[iActiveAssaultIndex].kOriginWorkshopRef)
				
				if(ReinforcementsControlData != None)
					kOriginWorkshopRef = OutpostManager.ActiveAssaults[iActiveAssaultIndex].kOriginWorkshopRef
					
					if(OutpostManager.ActiveAssaults[iActiveAssaultIndex].iReserveID >= 0)
						asAssault = AssaultManager.FindAssaultQuest(OutpostManager.ActiveAssaults[iActiveAssaultIndex].iReserveID) as WorkshopFramework:AssaultSettlement
						ActivateAIFaction = asAssault.ActivateAIFaction
						
						if(asAssault)
							kSpawnAt = asAssault.AttackFromAlias.GetRef()
						endif
					endif
				endif
			endif
		endif
		
		iActiveAssaultIndex += 1
	endWhile
	
	ActorBase ReinforcementForm = None
	SimSettlements:LeaderCard thisLeaderCard = AutoBuildParent.GetDataStore(kOriginWorkshopRef.GetWorkshopID()).LeaderCard
	if(ReinforcementsControlData)
		ReinforcementForm = ReinforcementsControlData.LightAttackerForm
	endif
	
	if(ReinforcementForm == None)
		; Check for SupportUnit definition on leader card
		ReinforcementForm = thisLeaderCard.SupportUnit
	endif
	
	if(ReinforcementForm != None)
		ActorValue AggressionAV = Game.GetAggressionAV()
		
		int iMinReinforcements = 3
		int iMaxReinforcements = OutpostManager.ActiveAssaults[iActiveAssaultIndex].RaidingParty.GetCount()/2 ; Max is 1/2 the size of the original attack squad
		if(iMaxReinforcements < iMinReinforcements)
			iMaxReinforcements = iMinReinforcements
		endif
		
		int iReinforcementsCount = Utility.RandomInt(iMinReinforcements, iMaxReinforcements)
		
		int i = 0
		while(i < iReinforcementsCount)
			if(ReinforcementsControlData)
				int iHeavyAttacker = Utility.RandomInt(0, 4) ; 20% chance
				
				if(iHeavyAttacker == 0 && ReinforcementsControlData.HeavyAttackerForm != None)
					ReinforcementForm = ReinforcementsControlData.HeavyAttackerForm
				else
					ReinforcementForm = ReinforcementsControlData.LightAttackerForm
				endif
			endif
			
			; Spawn attacker, configure aggression and faction, add them to attackers array so player doesn't fail, and order them to follow the player
			Actor thisReinforcement = kSpawnAt.PlaceAtMe(ReinforcementForm, abInitiallyDisabled = true) as Actor
			thisReinforcement.RemoveFromAllFactions()
			thisReinforcement.AddToFaction(PlayerFaction)
			thisReinforcement.AddToFaction(ActivateAIFaction)
			thisReinforcement.SetValue(AggressionAV, 1.0)
			
			asAssault.Attackers.AddRef(thisReinforcement)
			asAssault.AttackerFactionAlias.AddRef(thisReinforcement)
			asAssault.PlayerAllies.AddRef(thisReinforcement)
			CombatManager.AIPackage_FollowPlayerUntilCombat.AddRef(thisReinforcement)
			
			thisReinforcement.Enable()
			thisReinforcement.EvaluatePackage()
			
			i += 1
		endWhile
		
		if(ReinforcementsControlData)
			; Trigger message that reinforcements arrived "Leader sent reinforcements from Faction!"
			Actor kLeaderRef = CityPlanManager.GetLeader(thisLeaderCard)
			
			AssaultLeader.ForceRefTo(kLeaderRef)
			ReinforcentFaction.ForceRefTo(SafeSpawnPoint.GetRef().PlaceAtMe(ReinforcementsControlData))
			
			ReinforcementsArrived.Show()
		endif
	endif
EndFunction

Function CallSoldierMeeting(WorkshopScript akWorkshopRef)
	int iAllRoleOrRank = Menu_SoldierMeeting.Show()
	
	int[] iNPCTypes = new Int[0]
	int iSpecificRank = -1
	if(iAllRoleOrRank == 0)
		iNPCTypes = None
	elseif(iAllRoleOrRank == 1) ; Role
		int iRole = Menu_SoldierMeeting_Role.Show()
		
		if(iRole == 0)
			return
		endif
		
		iNPCTypes.Add(iRole)		
	elseif(iAllRoleOrRank == 2) ; Rank
		iSpecificRank = Menu_SoldierMeeting_Rank.Show()
		
		if(iSpecificRank == 0)
			return
		endif
		
		iSpecificRank -= 1 ; Rank 1 is at position 1 in the message, but is technically position 0 in our arrays and soldier level AV
		
		iNPCTypes.Add(iNPCType_Guard)
		iNPCTypes.Add(iNPCType_Patrol)
		iNPCTypes.Add(iNPCType_Warrior)
		iNPCTypes.Add(iNPCType_Worker)
	else
		return
	endif
	
	; Fade out			
	Game.FadeOutGame(true, true, 0.0, 1.0, true)
	
	StartTimer(fTimerLength_SoldierMeetingFade, iTimerID_SoldierMeetingFade) ; Start a timer to unfade - that way if there's a problem with the loop, the player doesn't get stuck in a fade
	
	Actor[] kActors = GetWorkshopActors(akWorkshopRef, iNPCTypes)
	
	bSoldierMeetingInProgress = true
	
	ObjectReference kDestinationTarget = PlayerRef
	if(Setting_FollowTownMeeting.GetValue() != 1)
		kDestinationTarget = PlayerRef.PlaceAtMe(XMarkerHeading)
	endif
	
	MeetingPoint.ForceRefTo(kDestinationTarget)
	
	if(SoldierMeetingSounds.Length)
		int soundIndex = 0
		
		while(soundIndex < SoldierMeetingSounds.Length)
			SoldierMeetingSounds[soundIndex].Play(PlayerRef)
			
			soundIndex += 1
		endWhile
	endif			
	
	int i = 0
	while(i < kActors.Length)
		Bool bSummon = true
		if(iSpecificRank >= 0)
			if(iSpecificRank == 5) ; Reminder: Special Unit in the message is index 6, but we subtract 1 because the soldier ranks are 0-based
				if( ! kActors[i].HasKeyword(SpecialUnitKeyword))
					bSummon = false
				endif
			elseif(kActors[i].GetValue(SoldierLevel) as Int != iSpecificRank)
				bSummon = false
			endif
		endif
		
		if(bSummon)
			kActors[i].MoveTo(kDestinationTarget)
			kActors[i].MoveToNearestNavmeshLocation()
			MeetingSoldiers.AddRef(kActors[i])
		endif
				
		i += 1
	endWhile	

	StartTimer(fTimerLength_SoldierMeeting, iTimerID_SoldierMeeting)
		
	bSoldierMeetingInProgress = false
EndFunction


Function ToggleTracking(Int aiObjective, Bool abInvertToggle = false)
	if(aiObjective < 0)
		; Clear All
		int i = 0
		while(i < SoldierTracking.Length)
			SoldierTracking[i].gGlobal.SetValueInt(0)
			SetObjectiveDisplayed(SoldierTracking[i].iObjective, false)
			SoldierTracking[i].rCollection.RemoveAll()
			
			i += 1
		endWhile
		
		return
	endIf
	
	if( ! bExplanationShown_TrackingSoldiers)
		; One-time pop-up explaining cost of tracking 
		Explanation_TrackingSoldiers.Show()
		bExplanationShown_TrackingSoldiers = true
	endif
	
	int iIndex = SoldierTracking.FindStruct("iObjective", aiObjective)
	
	if(iIndex >= 0)
		int iCurrentSetting = SoldierTracking[iIndex].gGlobal.GetValueInt()
		
		if(( ! abInvertToggle && iCurrentSetting == 0) || (abInvertToggle && iCurrentSetting == 1))
			TrackingSearch.Show()
			SoldierTracking[iIndex].gGlobal.SetValueInt(1)
			SetObjectiveDisplayed(aiObjective, true)
			
			; Grab soldier type			
			WorkshopScript[] Workshops = WorkshopParent.Workshops
			
			int[] iNPCTypes = new Int[0]
			Bool bByRank = false
			if(aiObjective < 80)
				iNPCTypes.Add(SoldierTracking[iIndex].iRole)
			else
				iNPCTypes.Add(iNPCType_Guard)
				iNPCTypes.Add(iNPCType_Patrol)
				iNPCTypes.Add(iNPCType_Warrior)
				iNPCTypes.Add(iNPCType_Worker)
				
				bByRank = true
			endif
			
			int i = 0
			
			while(i < OutpostDataStores.Length)
				if(OutpostDataStores[i].ControllingFactionOverrides != None && OutpostDataStores[i].bPlayerOperated)
					Actor[] kSoldiers = GetWorkshopActors(Workshops[OutpostDataStores[i].iWorkshopID], iNPCTypes)
					
					if(kSoldiers.Length > 0)
						int j = 0
						while(j < kSoldiers.Length)
							Bool bAddSoldier = false
							if(bByRank)
								if(SoldierTracking[iIndex].iRole == 5)
									if(kSoldiers[j].HasKeyword(SpecialUnitKeyword))
										bAddSoldier = true
									endif
								elseif(kSoldiers[j].GetValue(SoldierLevel) as Int == SoldierTracking[iIndex].iRole)
									bAddSoldier = true
								endif
							else
								bAddSoldier = true
							endif
							
							if(bAddSoldier)
								SoldierTracking[iIndex].rCollection.AddRef(kSoldiers[j])
							endif
							
							j += 1
						endWhile
					endif
				endif
				
				i += 1
			endWhile
			
			if(aiObjective == 40) ; Leadership
				SoldierTracking[iIndex].rCollection.AddRefCollection(PermanentLeadership)
			endif
			
			TrackingSearchComplete.Show()
		else
			SoldierTracking[iIndex].gGlobal.SetValueInt(0)
			SetObjectiveDisplayed(aiObjective, false)
			
			; Clear soldier type
			SoldierTracking[iIndex].rCollection.RemoveAll()
		endif
	endif
EndFunction

Event Actor.OnCommandModeGiveCommand(Actor akSender, int aeCommandType, ObjectReference akTarget)
	if(aeCommandType == 12) ; enter power armor
		akSender.SetDoingFavor(false, false)
		AssignPowerArmor(akSender, akTarget)
		
		UnregisterForRemoteEvent(akSender, "OnCommandModeGiveCommand")
	endif
endEvent

Function PowerArmorAssignmentMode(Actor akActorRef)
	RegisterForRemoteEvent(akActorRef, "OnCommandModeGiveCommand")
	akActorRef.SetDoingFavor(true, false)
EndFunction

Function EquipOwnedPowerArmor(Actor akActorRef)
	if(akActorRef == None || akActorRef.IsInPowerArmor())
		return
	endIf
	
	ObjectReference kPowerArmorRef = akActorRef.GetLinkedRef(LinkPowerArmor)
	if(kPowerArmorRef && ! akActorRef.IsInPowerArmor())
		kPowerArmorRef.MoveTo(akActorRef)
		akActorRef.SwitchToPowerArmor(kPowerArmorRef)
		akActorRef.SnapIntoInteraction(kPowerArmorRef)
	endif
EndFunction

Function ExitPowerArmor(Actor akActorRef)
	akActorRef.SwitchToPowerArmor(None)
EndFunction

Function AssignPowerArmor(Actor akActorRef, ObjectReference akPowerArmorRef)
	; Clear previous owner
	ObjectReference[] kLinkedChildren = akPowerArmorRef.GetLinkedRefChildren(LinkPowerArmor)
	
	int i = 0
	while(i < kLinkedChildren.Length)
		kLinkedChildren[i].SetLinkedRef(None, LinkPowerArmor)
		
		i += 1
	endWhile
	
	; Make new owner
	akActorRef.SetLinkedRef(akPowerArmorRef, LinkPowerArmor)
EndFunction

Function UnassignPowerArmor(Actor akActorRef)
	ExitPowerArmor(akActorRef)
	akActorRef.SetLinkedRef(None, LinkPowerArmor)
EndFunction


Function MCMClearTracking()
	ToggleTracking(-1)
EndFunction

Function ToggleTrackingFromMCM(Int aiObjective)
	; MCM Sets the global, so we need to invert the check
	ToggleTracking(aiObjective, abInvertToggle = true)
EndFunction

;
;
;
; Test Functions
;
;
;


Function TestSpawnSoldiers(Int aiSpecificNumber = 1, WorkshopScript akWorkshopRef = None)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		Debug.MessageBox("Must be in a settlement controlled by a faction to use this command.")
		return
	endif
	
	SimSettlements:FactionControlData aFactionControl = GetFactionControlData(akWorkshopRef)
	
	if( ! aFactionControl)
		Debug.MessageBox("Must be in a settlement controlled by a faction to use this command.")
		return
	endif
	
	Actor[] NewRecruits = new Actor[0]
	ActorBase RecruitForm = aFactionControl.RecruitForm
	
	if( ! RecruitForm)
		return None
	endif
	
	if(aiSpecificNumber <= 0)
		aiSpecificNumber = 1
	endif
	
	int i = 0
	while(i < aiSpecificNumber)
		WorkshopNPCScript kRecruitRef = GetWorkshopSpawnPoint(akWorkshopRef).PlaceActorAtMe(RecruitForm) as WorkshopNPCScript
		
		if(kRecruitRef)
			HandleNPCSpawned(kRecruitRef, akWorkshopRef)
			
			Var[] kArgs = new Var[2]
			kArgs[0] = kRecruitRef
			kArgs[1] = akWorkshopRef
			SendCustomEvent("SoldierSpawned", kArgs)			
		endif
		
		i += 1
	endWhile
EndFunction


Function TestLevelUpSoldier(Actor akActorRef)
	WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if( ! thisWorkshop || ! akActorRef.IsInFaction(PlayableFaction))
		Debug.MessageBox("This actor cannot be ranked up.")
		return
	endif
	
	SimSettlements:FactionControlData aFactionControl = GetFactionControlData(thisWorkshop)
	LevelUpSoldier(akActorRef, aFactionControl)
EndFunction


Actor[] Function TestGetAllSoldiers()
	int[] iNPCTypes = new Int [4]
	iNPCTypes[0] = iNPCType_Guard
	iNPCTypes[1] = iNPCType_Warrior
	iNPCTypes[2] = iNPCType_Worker
	iNPCTypes[3] = iNPCType_Patrol
	
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	Actor[] kSoldiers = new Actor[0]
	
	int i = 0
	while(i < Workshops.Length)
		Actor[] kTemp = GetWorkshopActors(Workshops[i], iNPCTypes)
		
		int j = 0
		while(j < kTemp.Length && kSoldiers.Length < 128)
			kSoldiers.Add(kTemp[j])
			
			j += 1
		endWhile
		
		i += 1
	endWhile
	
	return kSoldiers
EndFunction


Function TestOutputSoldierLevelsRemotely()
	Actor[] kSoldiers = TestGetAllSoldiers()
	
	int i = 0
	while(i < kSoldiers.Length)
		ModTraceCustom(sConquerorLog, "Soldier " + kSoldiers[i] + " level: " + kSoldiers[i].GetValue(SoldierLevel))
		
		i += 1
	endWhile
EndFunction

Function TestLevelUpAllSoldiers()
	Actor[] kSoldiers = TestGetAllSoldiers()
	
	int i = 0
	while(i < kSoldiers.Length)
		TestLevelUpSoldier(kSoldiers[i])
		
		i += 1
	endWhile
EndFunction