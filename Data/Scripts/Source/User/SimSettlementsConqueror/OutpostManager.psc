; ---------------------------------------------
; SimSettlementsConqueror:OutpostManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:OutpostManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions
import SimSettlementsConqueror:DataStructures
import SimSettlements:SimStructures

CustomEvent MainOutpostChanged
CustomEvent OutpostEstablished
CustomEvent OutpostDismantled
CustomEvent VassalEstablished
CustomEvent VassalDismantled
; Assault = Player offense, Raid = Player defense
CustomEvent AssaultPlanned
CustomEvent AssaultStarted  
CustomEvent AssaultAbandoned 
CustomEvent AssaultCompleted

CustomEvent AssaultPlanRanksSelected

CustomEvent RaidQueued
CustomEvent RaidStarted
CustomEvent RaidCompleted

; -------------------------------------------
; Consts
; -------------------------------------------

String sConquerorLog = "Conqueror" Const

String sPlugin_NukaWorld = "DLCNukaWorld.esm" Const
Int iFormID_NukaWorldRedRocket = 0x0000BCE7 Const
Int iFormID_NukaKickedOut = 0x000CCC1 Const

int iRaidAI_Default = 0 Const
int iRaidAI_Sandbox = 1 Const

int Property iTimerID_Attacks = 101 autoReadOnly

Int Property iTimerID_RecalculateResourceData = 103 autoReadOnly
Int Property iTimerID_PostProcessDonation = 104 autoReadOnly
Int Property iTimerID_ClearFinishedRaids = 105 autoReadOnly
int Property iTimerID_UpdateAddonFactionControlData = 106 autoReadOnly
int Property iTimerID_ScoutMission = 107 autoReadOnly

Int Property iTimerRangeStartID_OutpostAttack = 200 autoReadOnly ; 200 - 327 

Float fTimerLength_ScoutMission = 24.0 Const
float Property fTimerLength_Attacks = 96.0 autoReadOnly ; every 4 days
Float fLastTimerStart_Attacks = 0.0 ; Not a const - used to ensure that the attacks timer restarts if it is ever terminated for some reason

float Property fTimerLength_StartOutpostAttack = 10.0 autoReadOnly ; Super short timer, just want to give other quests/mods a chance to alter the attack with the RaidQueued event handlers

float Property fDaysBeforeHostileTakeoversBegin = 14.0 autoReadOnly

int Property iMaxSimultaneousQueuedRaids = 3 autoReadOnly ; Saving some number of slots for Assaults as it only support 5 simultaneously active currently
int Property iMaxSimultaneousActiveAssaults = 1 autoReadOnly

Int Property iMaxSimultaneousDonations = 10 autoReadOnly

int Property iCaptureType_Outpost = 1 autoReadOnly
int Property iCaptureType_Vassal = 2 autoReadOnly
int Property iCaptureType_Enslave = 3 autoReadOnly
int Property iCaptureType_MainBase = 4 autoReadOnly

int Property iFactionType_Conqueror = 1 autoReadOnly
int Property iFactionType_Liberator = 2 autoReadOnly

int Property iRaidResult_Victory = 1 autoReadOnly
int Property iRaidResult_Loss = 2 autoReadOnly
int Property iRaidResult_NoShow = 3 autoReadOnly

; Indexes of the NPCClasses array - Copy from SoldierManager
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

int Property iRecruitmentResourceBase_Major = 20 autoReadOnly
int Property iRecruitmentResourceBase_Minor = 5 autoReadOnly

Float Property fMaxTimeBetweenMainBaseAttacks = 10.0 autoReadOnly ; TODO: Setup modifiers (also, this currently feels poorly named as it's actually being used as the minimum time
Float Property fMinDaysBetweenRaids = 10.0 autoReadOnly

Int Property iMinAddedDefenders = 5 Auto Const
Int Property iMaxAddedDefenders = 15 Auto Const

Int Property iMinAttackersForAssault = 5 Auto Const ; TODO - This could be an interesting leader trait - some sort of subterfuge or strike team named trait where you can go with a much smaller squad
Int Property iMaxAttackersForAssault = 15 Auto Const
Int Function GetMaxAttackersForAssault(Int aiWorkshopID)
	return iMaxAttackersForAssault + GetOutpostDataStore(aiWorkshopID).iMaxAssaultSoldierCountModifier
EndFunction

Float Property fBaseOutpostReach = 70000.0 autoReadOnly ; Based on NukaWorld mechanic


Int Property iObjective_ScoutedTurrets = 10 autoReadOnly

; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	WorkshopFramework:WorkshopControlManager Property ControlManager Auto Const Mandatory
	WorkshopFramework:AssaultManager Property AssaultManager Auto Const Mandatory
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	SimSettlements:SimParentScript Property SimParent Auto Const Mandatory
	KGHelpers:OptionsManagerScript Property OptionsManager Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
	SimSettlements:WorkshopFrameworkIntegration:FactionControlManager Property FactionControlManager Auto Const Mandatory
	SimSettlements:RecruitmentManager Property RecruitmentManager Auto Const Mandatory
	SimSettlements:CityPlanManager Property CityPlanManager Auto Const Mandatory
	
	SimSettlementsConqueror:WorkshopNPCGrabber[] Property WorkshopNPCGrabbers Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	SimSettlementsConqueror:FactionManager Property FactionManager Auto Const Mandatory
	SimSettlementsConqueror:ResourceManager Property ResourceManager Auto Const Mandatory
	SimSettlementsConqueror:SquadManager Property SquadManager Auto Const Mandatory
	
	Float[] Property MaxCasualtyPercentagePerRating Auto Const Mandatory
	{ This is used in our calculation for scoring attacks. It should be a number between 0 and 1 indicating a percentage of forces that can be lost to gain that rating, with the first entry being the max acceptable losses for receiving a a 1 star rating, the next entry for a 2 star rating, etc. There should be one entry per "star" rating in our system. So if we're doing a 5 star system, this needs 5 entries. These numbers will be dynamically altered on the fly to account for massive force differentials so that if you win against much stronger forces, you can have a higher casualty count and still get a high rating. }
EndGroup

Group ActorValues
	ActorValue Property PopulationAV Auto Const Mandatory
	ActorValue Property BedAV Auto Const Mandatory
	ActorValue Property PlotAV Auto Const Mandatory
	ActorValue Property SafetyAV Auto Const Mandatory
	ActorValue Property SoldierLevel Auto Const Mandatory	
	ActorValue Property DaysSinceLastAttackAV Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property NAPlaceholderName Auto Const Mandatory
	ReferenceAlias Property CaptiveNameAlias Auto Const Mandatory
	ReferenceAlias Property CaptiveNoNameAlias Auto Const Mandatory
	
	ReferenceAlias Property SafeSpawnPointAlias Auto Const Mandatory
	ReferenceAlias Property HoldMapMarkersHereAlias Auto Const Mandatory
	ReferenceAlias Property MainBaseRename_MapMarkerAlias Auto Const Mandatory
	ReferenceAlias Property MainBaseRename_DummyWorkshopAlias Auto Const Mandatory
	ReferenceAlias Property WorkshopActorApply Auto Const Mandatory
	{ Copy of WorkshopParent's version - for ensuring our QuickAddActorToOutpost function can setup AI correctly }
	ReferenceAlias Property AttackerMoveInTemporaryPackage Auto Const Mandatory
	
	ReferenceAlias Property FactionNameAlias Auto Const Mandatory
		
	RefCollectionAlias Property ForceTravelHome Auto Const Mandatory
	RefCollectionAlias Property ForceToFlee Auto Const Mandatory
	RefCollectionAlias[] Property RaidingParties Auto Const Mandatory
	RefCollectionAlias[] Property SettlementDefenders Auto Const Mandatory
	RefCollectionAlias Property BoundSettlers Auto Const Mandatory ; 4.0.4
	
	RefCollectionAlias Property Attackers_Rank5 Auto Const Mandatory ; 4.0.5
	RefCollectionAlias Property LeaderMeleeBuff Auto Const Mandatory ; 4.1.5
	RefCollectionAlias Property LeaderMessHallBonusBuff Auto Const Mandatory ; 4.1.5
	SpecialBuilding[] Property SpecialBuildingTypes Auto Const Mandatory ; 4.0.5
	{ Configures plots to act as special buildings that provide benefits to Outposts }
	
	RefCollectionAlias Property SpecialPlotAlias Auto Const Mandatory
	
	ReferenceAlias Property CurrentUnitNameAlias Auto Const Mandatory
	{ 4.0.7 }
	ReferenceAlias Property CurrentRankNameAlias Auto Const Mandatory
	ReferenceAlias[] Property RankNameAliases Auto Const Mandatory
	
	ReferenceAlias Property TakeoverAIAlias Auto Const Mandatory
	ReferenceAlias Property PreconquerEnemyAIAlias Auto Const Mandatory
	ReferenceAlias Property PreconquerNeutralAIAlias Auto Const Mandatory
	LocationAlias Property SettlementLocationNameAlias Auto Const Mandatory
	ReferenceAlias Property OutpostLeader Auto Const Mandatory
	
	RefCollectionAlias Property ScoutedTurrets Auto Const Mandatory
	LocationAlias Property SoftenTargetLocation Auto Const Mandatory
EndGroup

Group Assets
	MiscObject Property Caps001 Auto Const Mandatory
	SimSettlements:FactionControlData[] Property DefaultFactionControlForms Auto Const Mandatory
	{ Conqueror defined faction control data }
	Form Property OutpostDataHolderForm Auto Const Mandatory
	{ Miscobject with SimSettlementsConqueror:OutpostData form applied for spawning with each new Outpost }
	Container Property DonationContainerForm Auto Const Mandatory
	Form Property BoundFurnitureForm Auto Const Mandatory
	{ 4.0.4 - Furniture for NPCs to sit with hands behind back awaiting rescue }
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
	LocationRefType Property WSFW_NonBossSettler Auto Const Mandatory
	Explosion Property TurretExplosionForm Auto Const Mandatory
EndGroup

Group Factions
	Faction Property PlayableFaction Auto Const Mandatory
	{ Special faction to tag NPCs the player can control as soldiers }
	Faction Property PlayerFaction Auto Const Mandatory
	Faction Property PlayerFriendFaction Auto Const Mandatory
	Faction Property WorkshopNPCFaction Auto Const Mandatory
	Faction Property PotentialCompanionFaction Auto Const Mandatory
	Faction Property HasBeenCompanionFaction Auto Const Mandatory
	Faction[] Property SettlementFriendFactions Auto Const Mandatory
	{ Factions the settlements use that WSFW puts the defenders in. Need to ensure the player is not in these factions during an assault }
	
	Faction Property MinRadiantDialogueThankful Auto Const Mandatory
	ActorBase Property DefaultCivilianForm Auto Const Mandatory
EndGroup

Group Formlists
	Formlist Property ExcludeRaidTargetList Auto Const Mandatory
	{ Formlist of Keywords to test workshops for to ensure they aren't offered as targets }	
	Formlist Property PlayerFactionControlDataPool Auto Const Mandatory
	{ Formlist to place all PLAYABLE FactionControlData objects for offering player choices from War Planner's Desk. }
	Formlist Property FactionControlDataPool Auto Const Mandatory
	{ Formlist to place all FactionControlData objects, even non-playable, for use when populating enemy controlled settlements. }
EndGroup

Group Globals
	GlobalVariable Property gSettings_AutoAssignGuardsToVassals Auto Const Mandatory
	GlobalVariable Property gSettings_DisallowNonFactionGuardsInVassals Auto Const Mandatory
	GlobalVariable Property gSettings_PreventHostileTakeover Auto Const Mandatory
	GlobalVariable Property gSettings_PreventAttacksOnOutposts Auto Const Mandatory
	GlobalVariable Property gSettings_PreventAttacksOnVassals Auto Const Mandatory
	GlobalVariable Property gNukaRedRocketGang Auto Const
	GlobalVariable Property BoSPrydwenArrived Auto Const Mandatory
	GlobalVariable Property PlayerBeenToInstitute Auto Const Mandatory
	GlobalVariable Property Unlock_Scouting Auto Const Mandatory
	
	GlobalVariable Property gOutpostMenu_ShowDismantleOutpost Auto Const Mandatory
	GlobalVariable Property gOutpostMenu_ShowAbandonVassal Auto Const Mandatory
	GlobalVariable Property gOutpostMenu_ShowConvertToOutpost Auto Const Mandatory
	GlobalVariable Property gOutpostMenu_ShowConvertToSettlement Auto Const Mandatory
	GlobalVariable Property gOutpostMenu_ShowChangeMainBase Auto Const Mandatory
	GlobalVariable Property gRecruitmentMenu_ShowDonateResources Auto Const Mandatory
	GlobalVariable Property gRecruitmentMenu_ShowSpecialUnitRecruitment Auto Const Mandatory
	GlobalVariable Property gSpecialUnitRecruitment_ShowQueue Auto Const Mandatory
	GlobalVariable Property gSpecialUnitRecruitment_ShowRemove Auto Const Mandatory
	GlobalVariable Property gRaidMenu_ShowAttackMenu Auto Const Mandatory
	GlobalVariable Property gRaidMenu_NoAttackMenu_NotEnoughSoldiers Auto Const Mandatory
	GlobalVariable Property gRaidMenu_NoAttackMenu_NoTargets Auto Const Mandatory
	GlobalVariable Property gRaidMenu_NoAttackMenu_Error Auto Const Mandatory
	GlobalVariable Property gRaidMenu_NoAttackMenu_NotEnoughWarriors Auto Const Mandatory
	
	GlobalVariable Property Settings_UseRankAttackerMenu Auto Const Mandatory
	GlobalVariable Property gAttackerMenu_ShowFullMenu Auto Const Mandatory
	{ 4.0.7 }
	
	GlobalVariable Property MessHallBuffRandomizer Auto Const Mandatory
	
	GlobalVariable Property gRankAttackerMenu_CurrentRankAvailableCount Auto Const Mandatory
	GlobalVariable Property gRankAttackerMenu_CurrentRankIncludedCount Auto Const Mandatory	
	
	GlobalVariable Property gSpecialUnitAttackerMenu_CurrentUnitAvailableCount Auto Const Mandatory
	{ 4.0.7 }
	GlobalVariable Property gSpecialUnitAttackerMenu_CurrentUnitIncludedCount Auto Const Mandatory	
	{ 4.0.7 }
	
	GlobalVariable Property Setting_CityBuildingLocalSet Auto Const Mandatory
	{ 4.2.8 - Using to quickly set up involvement to low for uncontrolled vassals }
EndGroup

Group Keywords
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Keyword Property WorkshopKeyword Auto Const Mandatory
	Keyword Property WorkshopType02 Auto Const Mandatory
	Keyword Property WorkshopType02AlwaysExclude Auto Const Mandatory
	Keyword Property WorkshopType02Vassal Auto Const Mandatory
	Keyword Property WorkshopLinkCenter Auto Const Mandatory
	Keyword Property WorkshopLinkSandbox Auto Const Mandatory
	Keyword Property WorkshopLinkHome Auto Const Mandatory
	Keyword Property WorkshopLinkSpawn Auto Const Mandatory
	
	Keyword Property LocTypeSettlement Auto Const Mandatory
	Keyword Property LocTypeWorkshop Auto Const Mandatory
	Keyword Property ActorTypeTurret Auto Const Mandatory
	Keyword Property CitySpawned Auto Const Mandatory
	Keyword Property CitySpawnedPlot Auto Const Mandatory
	Keyword Property ResidentialTypeKeyword Auto Const Mandatory
	
	Keyword Property OutpostKeyword Auto Const Mandatory
	{ Special keyword Sim Settlements uses to identify a settlement as using its raid mechanics, and not Nukaworld's. Used for things like showing the menu for transferring enslaved NPCs. }
	Keyword Property VassalKeyword Auto Const Mandatory
	{ Special keyword Sim Settlements uses to identify a settlement as using its raid mechanics, and not Nukaworld's. }
	
	Keyword Property CaptiveKeyword Auto Const Mandatory
	
	Keyword Property ExcludeRaidTargetKeyword Auto Const Mandatory
	
	Keyword Property PlayerKnowsSettlement Auto Const Mandatory
	{ Keyword to be applied to settlements they've been close to, so we can approximate "scouting" }
	
	Keyword Property EventKeyword_GrabWorkshopNPCs Auto Const Mandatory
	
	Keyword Property LinkCustom01 Auto Const Mandatory
	{ Autofill }
	
	Keyword Property MartialTypeKeyword Auto Const Mandatory
	Keyword Property FieldHospitalKeyword Auto Const Mandatory
	Keyword Property MessHallKeyword Auto Const Mandatory
	Keyword Property ArmoryKeyword Auto Const Mandatory
	Keyword[] Property OutpostSpecialPlotTypeKeywords Auto Const Mandatory
	
	Keyword Property VirtualUnitKeyword Auto Const Mandatory
	Keyword Property SpecialUnitKeyword Auto Const Mandatory
	
	Keyword Property RELinkGuard Auto Const Mandatory
	Keyword Property WarPlannersDeskKeyword Auto Const Mandatory
	Keyword Property PreventAutoAddToAssault Auto Const Mandatory
	
	Keyword Property SlaveCollarKeyword Auto Const Mandatory
	Keyword Property WorkshopPlusActivationOverride Auto Const Mandatory
	{ HC_IgnoreAsFood keyword is used to prevent the alternate activation from WorkshopPlus from showing up on an NPC/Object }
EndGroup


Group Messages
	Message Property SettlementConfirmLabel Auto Const Mandatory
	Message Property NewHQConfirmLabel Auto Const Mandatory
	Message Property AttackerFullMenu Auto Const Mandatory
	{ 4.0.7 }
	Message Property AttackerCountMenu Auto Const Mandatory
	Message Property AttackerCountFromFullMenu Auto Const Mandatory
	{ 4.0.7 }
	Message Property SpecialUnitMenu Auto Const Mandatory
	{ 4.0.7 }
	Message Property SelectMoreAttackers Auto Const Mandatory
	Message[] Property RankedAttackerMenus Auto Const Mandatory
	
	Message Property FindingAvailableFactionsMessage Auto Const Mandatory
	{ Notification to let player know the menu is being generated as it might take a few moments to display }
	Message Property AssaultStartingMessage Auto Const Mandatory
	{ Notification to let player know the assault is starting as it can take a moment for the quest to display }
	
	Message Property TooManyRaidsRunning Auto Const Mandatory
	Message Property ProblemStartingAssault Auto Const Mandatory
	Message Property CouldNotFindOutpostAtLocation Auto Const Mandatory
	Message Property NoFactionsAvailableMessage Auto Const Mandatory
	Message Property FactionPacksLockedMessage Auto Const Mandatory
	Message Property ConquerorsMustConquerExplanation Auto Const Mandatory
			
	Message Property SettlementUnowned Auto Const Mandatory
	
	Message Property ScoutedSettlement Auto Const Mandatory
	
	Message Property UnlockMessage_Outposts Auto Const Mandatory
	Message Property UnlockMessage_Vassals Auto Const Mandatory
	Message Property UnlockMessage_Scouting Auto Const Mandatory
	
	Message Property OutpostManageMenu Auto Const Mandatory
	Message Property ConfirmOverride_ViewReport Auto Const Mandatory
	Message Property ConfirmOverride_AssignLeader Auto Const Mandatory
	Message Property ConfirmOverride_DismissLeader Auto Const Mandatory
	Message Property ConfirmOverride_SoftenTarget Auto Const Mandatory
	 
	Message Property OutpostRequiredMenu Auto Const Mandatory
	Message Property OutpostRequiredWarning Auto Const Mandatory
	Message Property OutpostRecruitmentExplanation Auto Const Mandatory
	
	Message Property AbandonVassalMenu Auto Const Mandatory
	Message Property OutpostDismantleMenu Auto Const Mandatory
	Message Property OutpostConfirmDismantle Auto Const Mandatory
	Message Property OutpostConfirmEstablish Auto Const Mandatory
	Message Property OutpostNoFactionOptionsWarning Auto Const Mandatory
	
	Message Property RaidMenu Auto Const Mandatory
	Message Property AttackMenu Auto Const Mandatory
	
	Message Property RecruitmentMenu Auto Const Mandatory
	Message Property RecruitmentMenu_SpecialUnits Auto Const Mandatory
	Message[] Property SpecialUnitRecruitmentExplanations Auto Const Mandatory
	Message Property RecruitmentMenu_Caps Auto Const Mandatory
	Message Property ResourceExplanationMessage_Default Auto Const Mandatory
	Message Property DonationsProcessingMessage Auto Const Mandatory
	Message Property TooManyItemsAtOnceMessage Auto Const Mandatory
	
	Message Property Warning_RecruitmentLackingResources Auto Const Mandatory
	
	Message Property OutpostLiberatedFromYou Auto Const Mandatory
	Message Property VassalLiberatedFromYou Auto Const Mandatory
	Message Property OutpostConqueredFromYou Auto Const Mandatory
	Message Property VassalConqueredFromYou Auto Const Mandatory
	
	Message Property Explanation_MaintainingControl Auto Const Mandatory
	Message Property Explanation_OutpostMorale Auto Const Mandatory
	Message Property Explanation_VassalMorale Auto Const Mandatory
	Message Property Explanation_WarriorsNeededToAttack Auto Const Mandatory
	
	Message Property Explanation_SoftenTarget Auto Const Mandatory
	Message Property Explanation_SendingScouts Auto Const Mandatory
	
	Message Property LeaderPreventedHostileTakeover Auto Const Mandatory
	Message[] Property CommanderTraitsTutorials Auto Const Mandatory
	Message Property CommanderTraitsDefinitions Auto Const Mandatory
	
	Message Property DimissYourPersonalGuardsFromOtherFactionsToStartAnAssault Auto Const Mandatory
	Message Property Warning_NoGuardsAtVassal Auto Const Mandatory
	Message Property Warning_NoGuardsOrWarriorsAtOutpost Auto Const Mandatory
	Message Property Warning_NoScoutingTargetsFound Auto Const Mandatory
	Message Property SoftenTargetSelected Auto Const Mandatory
EndGroup


Group NPCs
	SimSettlements:FactionControlData Property ConquerorDefaultEnemyFactionData Auto Const Mandatory
	SimSettlements:FactionControlData Property LiberatorDefaultEnemyFactionData Auto Const Mandatory
EndGroup


Group Regions
	Formlist Property RegionList_NorthwestCorner Auto Const Mandatory
	Formlist Property RegionList_NorthCentral Auto Const Mandatory
	Formlist Property RegionList_NorthLexington Auto Const Mandatory
	Formlist Property RegionList_Wakefield Auto Const Mandatory
	Formlist Property RegionList_SalemNahant Auto Const Mandatory
	Formlist Property RegionList_Harbor Auto Const Mandatory
	Formlist Property RegionList_Cambridge Auto Const Mandatory
	Formlist Property RegionList_Southern Auto Const Mandatory
	Formlist Property RegionList_SquantumChannel Auto Const Mandatory
EndGroup


Group Sounds
	Sound Property ConquerorUnlockSound Auto Const Mandatory
	Sound Property ConquerorWarningSound Auto Const Mandatory
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

Bool Property bInitilizationComplete = false Auto Hidden
SimSettlementsConqueror:OutpostData[] Property OutpostDataStores Auto Hidden

ActiveAssault[] Property ActiveAssaults Auto Hidden
ActiveRaid[] Property ActiveRaids Auto Hidden

Float Property fLastAttackOnMainBase = 0.0 Auto Hidden Conditional ; 4.2.8 - Obsolete: Moved to FactionControlDataStore

int Property iBuildRaidingPartyResult = -1 Auto Hidden Conditional
int Property iLoopingMenuResult = -1 Auto Hidden Conditional ; 4.0.7 - More generic version above above

Bool Property bOutpostTargetsAvailableForCurrentOutpost = false Auto Hidden Conditional
Bool Property bVassalTargetsAvailableForCurrentOutpost = false Auto Hidden Conditional
Bool Property bAlternateMainOutpostsAvailableForCurrentOutpostFaction = false Auto Hidden Conditional
Int Property iAvailableWarriorsForCurrentOutpostFaction = 0 Auto Hidden Conditional 
Int Property iAvailableRank1Warriors = 0 Auto Hidden Conditional ; Used by non-ranked attack menu
Int Property iQueuedRaids = 0 Auto Hidden Conditional

Bool Property bIsNukaWorldInstalled = false Auto Hidden Conditional
Bool Property bAreNukaGangsDead = false Auto Hidden Conditional

Bool Property bAttackOnCurrentOutpostInProgress = false Auto Hidden Conditional

; Personal guard counts updated when an assault configuration begins
Int Property iLastKnownPersonalGuardCount = 0 Auto Hidden Conditional 
Int Property iLastKnownPersonalGuardCount_Rank1 = 0 Auto Hidden Conditional 
Int Property iLastKnownPersonalGuardCount_Rank2 = 0 Auto Hidden Conditional 
Int Property iLastKnownPersonalGuardCount_Rank3 = 0 Auto Hidden Conditional 
Int Property iLastKnownPersonalGuardCount_Rank4 = 0 Auto Hidden Conditional 
Int Property iLastKnownPersonalGuardCount_Rank5 = 0 Auto Hidden Conditional 
Int Property iLastKnownPersonalGuardCount_Special = 0 Auto Hidden Conditional 

Int Property iHighestRankReached = 0 Auto Hidden Conditional
Int Property iRank1_Available = 0 Auto Hidden Conditional
Int Property iRank1_Sending = 0 Auto Hidden Conditional
Int Property iRank2_Available = 0 Auto Hidden Conditional
Int Property iRank2_Sending = 0 Auto Hidden Conditional
Int Property iRank3_Available = 0 Auto Hidden Conditional
Int Property iRank3_Sending = 0 Auto Hidden Conditional
Int Property iRank4_Available = 0 Auto Hidden Conditional
Int Property iRank4_Sending = 0 Auto Hidden Conditional
Int Property iRank5_Available = 0 Auto Hidden Conditional
Int Property iRank5_Sending = 0 Auto Hidden Conditional
Bool Property bSpecialUnitsAvailable = false Auto Hidden Conditional
Int Property iSpecialUnits_Sending = 0 Auto Hidden Conditional
Int[] Property iSpecialUnitsAvailable Auto Hidden ; Array to be built while the player is handling selection
Int[] Property iSpecialUnitsRequested Auto Hidden ; Array to be built while the player is handling selection
Int[] Property iSpecialUnitsInPersonGuards Auto Hidden ; Array to be built while the player is handling selection
ObjectReference[] Property SpecialUnitNameHolderRefs Auto Hidden ; Array to be built while the player is handling selection
Bool Property bCurrentSpecialUnitHasDescription = false Auto Hidden Conditional

; 4.2.8 - Scout/Soften Target systems
Bool Property bScoutingInProgress = false Auto Hidden Conditional
Bool Property bScoutingReportAvailable = false Auto Hidden Conditional
Bool Property bSoftenTargetQueued = false Auto Hidden Conditional
WorkshopScript Property kSoftenAssaultTarget Auto Hidden

ObjectReference Property DonationContainerRef Auto Hidden
ObjectReference Property DonationProcessingContainerRef Auto Hidden
WorkshopScript Property DonatedAtOutpost Auto Hidden


; -------------------------------------------
; Vars
; -------------------------------------------

Int iLastRegisteredSettlementForScouting = -1
Int iDonationsProcessing = 0
Int iAwaitingProcessingItemCount = 0

; Used for displaying info to player about installed packs
int Property iPlayableFactions = 0 Auto Hidden 
int Property iLiberatorFactions = 0 Auto Hidden
int Property iConquerorFactions = 0 Auto Hidden
int Property iLockedFactions = 0 Auto Hidden 

Bool bUpdateOutpostDataStoresBlock = false
Bool bSpecialUnitRecruitmentExplained = false
Bool bExplanationShown_MaintainingControl = false
Bool bExplanationShown_OutpostMorale = false
Bool bExplanationShown_VassalMorale = false
Bool bExplanationShown_CommanderTraits = false
Bool bExplanationShown_WarriorsNeededToAttack = false

Bool bExplanationShown_SoftenTarget = false
Bool bExplanationShown_SendingScouts = false

WorkshopScript kRecalculateOutpost ; The outpost that RecalculateResourceData timer was triggered for

WorkshopScript Property MainOutpost Auto Hidden ; 4.1.0 - OBSOLETE: Only keeping so we can copy it over to the faction data store
WorkshopScript[] Property OutpostWorkshops Auto Hidden ; 4.1.0 - OBSOLETE: Only keeping so we can copy it over to the faction data store
WorkshopScript[] Property VassalWorkshops Auto Hidden ; 4.1.0 - OBSOLETE: Only keeping so we can copy it over to the faction data store

WorkshopScript NukaWorldDummyWorkshop

NPCClass[] NPCClasses ; To be copied from SoldierManager at runtime

; Lists to buffer donations
Form[] DonatedItemList00
Form[] DonatedItemList01
Form[] DonatedItemList02
Form[] DonatedItemList03
Form[] DonatedItemList04
Form[] DonatedItemList05
Form[] DonatedItemList06
Form[] DonatedItemList07 ; 8 lists = 1024 item types at once

; -------------------------------------------
; Events
; -------------------------------------------


Event OnTimer(Int aiTimerID)
	if(aiTimerID >= iTimerRangeStartID_OutpostAttack && aiTimerID < iTimerRangeStartID_OutpostAttack + 128)
		int iWorkshopID = aiTimerID - iTimerRangeStartID_OutpostAttack
		
		int iRaidIndex = ActiveRaids.FindStruct("kTargetWorkshopRef", WorkshopParent.GetWorkshop(iWorkshopID))
		
		if(iRaidIndex >= 0)
			TriggerRaid(iRaidIndex)
		endif
	elseif(aiTimerID == iTimerID_RecalculateResourceData)
		; Force trigger of recalculation after an assault setup fails
		if(kRecalculateOutpost != None)
			ResourceManager.ForceUpdateHUD(kRecalculateOutpost)
		endif
	elseif(aiTimerID == iTimerID_PostProcessDonation)
		; TODO If we want to display any messages to the player - this is where we would handle it
	elseif(aiTimerID == iTimerID_ClearFinishedRaids)
		ClearFinishedRaids()
	elseif(aiTimerID == iTimerID_UpdateAddonFactionControlData)
		if( ! SimParent.bPostAddonProcessingComplete)
			StartTimer(3.0, iTimerID_UpdateAddonFactionControlData)
		else
			UpdateAddonFactionControlData()
		endif
	endif
EndEvent

Event OnTimerGameTime(Int aiTimerID)
	if(aiTimerID == iTimerID_Attacks)
		CheckForAttacks()
		
		StartAttacksTimer()
	elseif(aiTimerID == iTimerID_ScoutMission)
		bScoutingReportAvailable = true
		bScoutingInProgress = false
	endif
EndEvent


Event OnMenuOpenCloseEvent(string asMenuName, bool abOpening)
	if(asMenuName == "ContainerMenu" && ! abOpening)
		UnregisterForMenuOpenCloseEvent("ContainerMenu")
		
		iDonationsProcessing = 0 ; Reset this to make sure it doesn't get stuck permanently
		ProcessDonations()
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == PlayerRef || akObj2 == PlayerRef)
		if(Unlock_Scouting.GetValue() == 1.0)
			if(akObj1 as WorkshopScript)
				ScoutSettlement(akObj1)
				
				UnregisterForDistanceEvents(akObj1, akObj2)
			elseif(akObj2 as WorkshopScript)
				ScoutSettlement(akObj2)
				
				UnregisterForDistanceEvents(akObj1, akObj2)
			endif
		endif
	else
		if(akObj1 as WorkshopNPCScript || akObj2 as WorkshopNPCScript)
			if(akObj1 as WorkshopNPCScript && akObj2 == akObj1.GetLinkedRef(WorkshopItemKeyword))
				ForceTravelHome.RemoveRef(akObj1)
				
				UnregisterForDistanceEvents(akObj1, akObj2)
			elseif(akObj2 as WorkshopNPCScript && akObj1 == akObj2.GetLinkedRef(WorkshopItemKeyword))
				ForceTravelHome.RemoveRef(akObj2)
				
				UnregisterForDistanceEvents(akObj1, akObj2)
			endif
		endif
	endif
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akAddedTo, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	; For initial donation container - sort the different items added one at a time, rather than processing them all at once via RemoveAllItems
	if(akAddedTo == DonationContainerRef)
		if( ! SortDonatedItem(akBaseItem))
			TooManyItemsAtOnceMessage.Show()
			DonationContainerRef.RemoveItem(akBaseItem, aiItemCount, True, Game.GetPlayer())
			iAwaitingProcessingItemCount -= aiItemCount
		endif
	elseif(akAddedTo == DonationProcessingContainerRef)
		while(iDonationsProcessing > iMaxSimultaneousDonations)
			Utility.Wait(0.04)
		endWhile
		
		iDonationsProcessing += 1
		
		Bool bDonated = ProcessDonatedItem(DonatedAtOutpost, akBaseItem, aiItemCount)
				
		iAwaitingProcessingItemCount -= aiItemCount
		akAddedTo.RemoveItem(akBaseItem, aiItemCount)
		iDonationsProcessing -= 1
	endif
EndEvent


Event ObjectReference.OnActivate(ObjectReference akSenderRef, ObjectReference akActivatedBy)
	if(akSenderRef as WorkshopScript)
		CheckForPreconquerClear(akSenderRef as WorkshopScript)
	endif
EndEvent


Event ObjectReference.OnCellDetach(ObjectReference akSenderRef)
	; Player is far enough away from attacked workshop that we can return the raiding party home
	UnregisterForRemoteEvent(akSenderRef, "OnCellDetach")
	int iRaidIndex = ActiveAssaults.FindStruct("kTargetWorkshopRef", akSenderRef as WorkshopScript)
	
	if(ActiveAssaults[iRaidIndex].bRaidingPartyWaitingToReturnHome)
		ReturnRaidingPartyHome(ActiveAssaults[iRaidIndex].RaidingParty, akSenderRef)
	endif
EndEvent


Event ObjectReference.OnCellLoad(ObjectReference akSenderRef)
	if(akSenderRef as WorkshopScript)
		Bool bRemainingBoundSettlersHere = false
				
		int i = 0
		while(i < BoundSettlers.GetCount())
			Actor thisActor = BoundSettlers.GetAt(i) as Actor
			
			BindNPC(thisActor)
			
			if( ! bRemainingBoundSettlersHere && thisActor.GetLinkedRef(WorkshopItemKeyword) == akSenderRef)
				bRemainingBoundSettlersHere = true
			endif
			
			i += 1
		endWhile
		
		if( ! bRemainingBoundSettlersHere)
			UnregisterForRemoteEvent(akSenderRef, "OnLoad")
		endif
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSenderRef)
	if(akSenderRef as Actor && akSenderRef.GetLinkedRef(RELinkGuard) != None)
		(akSenderRef as Actor).SetValue(Game.GetAggressionAV(), 1.0)
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(akSender.GetLinkedRef(RELinkGuard) != None)
		akSender.SetLinkedRef(None, RELinkGuard)
		TakeoverAIAlias.RemoveFromRef(akSender)
		
		UnregisterForRemoteEvent(akSender, "OnDeath")
		UnregisterForRemoteEvent(akSender, "OnLoad") ; No longer need to worry about changing their aggression
	endif
EndEvent



Event SimSettlements:RecruitmentManager.LocationLoadedNPCsPlaced(SimSettlements:RecruitmentManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = kWorkshop
	akArgs[1] = Guard count
	akArgs[2] = Non-settler npc count (called civilians in RecruitmentManager code, but this was before we had the Civilian type of custom settlers)
	akArgs[3] = Visitor count
	/;
	
	WorkshopScript kWorkshop = akArgs[0] as WorkshopScript
	if(kWorkshop)
		int iWorkshopID = kWorkshop.GetWorkshopID()
		int iAssaultIndex = ActiveAssaults.FindStruct("kTargetWorkshopRef", kWorkshop)
		
		if(iAssaultIndex >= 0)
			; Make all non-combatants run away
			ForceToFlee.AddRefCollection(RecruitmentManager.ActiveGenericVisitors)
			ForceToFlee.AddRefCollection(RecruitmentManager.ActiveUniqueVisitors)
			ForceToFlee.AddRefCollection(RecruitmentManager.ActiveCivilians)
			
			if(ActiveAssaults[iAssaultIndex].bPlayerLeading)
				WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(ActiveAssaults[iAssaultIndex].iReserveID) as WorkshopFramework:AssaultSettlement
				
				if(asAssault)
					ActorValue SettlementIDAV = RecruitmentManager.SettlementID
					int i = 0
					
					while(i < RecruitmentManager.StationaryGuards.GetCount())
						Actor thisActor = RecruitmentManager.StationaryGuards.GetAt(i) as Actor
						if(thisActor.GetValue(SettlementIDAV) == iWorkshopID)
							asAssault.Defenders.AddRef(thisActor)
							asAssault.DefenderFactionAlias.AddRef(thisActor)
							asAssault.SpawnedDefendersAlias.AddRef(thisActor)
							asAssault.PlayerEnemies.AddRef(thisActor)
						endif
						
						i += 1
					endWhile
					
					i = 0
					
					while(i < RecruitmentManager.ActiveGuards.GetCount())
						Actor thisActor = RecruitmentManager.ActiveGuards.GetAt(i) as Actor
						if(thisActor.GetValue(SettlementIDAV) == iWorkshopID)
							asAssault.Defenders.AddRef(thisActor)
							asAssault.DefenderFactionAlias.AddRef(thisActor)
							asAssault.SpawnedDefendersAlias.AddRef(thisActor)
							asAssault.PlayerEnemies.AddRef(thisActor)
						endif
						i += 1
					endWhile
				endif
			endif
		endif
	endif
EndEvent


Event SimSettlements:CityPlanManager.LeaderAssigned(SimSettlements:CityPlanManager akSender, Var[] akArgs)
	WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
	
	if(thisWorkshop)
		WorkshopNPCScript kLeader = akArgs[1] as WorkshopNPCScript
		
		if(kLeader)
			ObjectReference[] kLinkedRefs = thisWorkshop.GetLinkedRefChildren(WorkshopItemKeyword)
			
			int i = 0
			bool bDeskFound = false
			int iWorkshopID = thisWorkshop.GetWorkshopID()
			while(i < kLinkedRefs.Length && ! bDeskFound)
				WorkshopObjectScript thisObject = kLinkedRefs[i] as WorkshopObjectScript
				
				if(thisObject && thisObject.HasKeyword(WarPlannersDeskKeyword) && thisObject.workshopID == iWorkshopID)
					thisObject.AssignActor(kLeader)
					bDeskFound = true
				endif
				
				i += 1
			endWhile
		endif
	endif
EndEvent


Event WorkshopFramework:AssaultManager.AssaultStarted(WorkshopFramework:AssaultManager akSender, Var[] akArgs)
	;/
	akArgs[1] = iReserveID
	akArgs[2] = akWorkshopRef
	akArgs[3] = aiAssaultType
	akArgs[4] = akAttackingFaction
	akArgs[5] = akDefendingFaction
	/;
	int iReserveID = akArgs[1] as Int
	WorkshopScript thisWorkshop = akArgs[2] as WorkshopScript
	int iType = akArgs[3] as Int
	
	int iAssaultIndex = ActiveAssaults.FindStruct("iReserveID", iReserveID)
	int iRaidIndex = ActiveRaids.FindStruct("iReserveID", iReserveID)
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	if(iAssaultIndex >= 0)		
		; Make sure Personal Guards are in appropriate alias so they are flagged with factions and are included in calculating force
		int iActiveSquadIndex = SquadManager.iActiveSquadIndex
		if(iActiveSquadIndex >= 0 && SquadManager.SquadFactionControlData[iActiveSquadIndex] == ActiveAssaults[iAssaultIndex].AttackingFactionData)
			asAssault.AttackerFactionAlias.AddRefCollection(SquadManager.Squads[iActiveSquadIndex])
		endIf
		
		ActiveAssaults[iAssaultIndex].bRaidConfigured = true
		ActiveAssaults[iAssaultIndex].bRaidStarted = true
		ActiveAssaults[iAssaultIndex].iStartingAttackers = asAssault.Attackers.GetCount()
		ActiveAssaults[iAssaultIndex].iStartingDefenders = asAssault.Defenders.GetCount()
		ActiveAssaults[iAssaultIndex].fAttackerForceValue = CalculateForceValue(asAssault.Attackers)
		ActiveAssaults[iAssaultIndex].fDefenderForceValue = CalculateForceValue(asAssault.Defenders)
	
		RegisterForCustomEvent(RecruitmentManager, "LocationLoadedNPCsPlaced")
			
		; Make all non-combatants run away
		ForceToFlee.AddRefCollection(RecruitmentManager.ActiveGenericVisitors)
		ForceToFlee.AddRefCollection(RecruitmentManager.ActiveUniqueVisitors)
		ForceToFlee.AddRefCollection(RecruitmentManager.ActiveCivilians)
		
		; Make sure everyone is hostile to the player
		ControlManager.TurnSettlementAgainstPlayer(thisWorkshop)
		ConfigurePlotTurrets(iAssaultIndex, abMakeDefenders = true)
		
		
		; Ensure non-unique, non-Workshop NPCs are put in the kill alias instead of subdue
		int i = 0
		Actor[] kFoundNonWorkshopNPCs = new Actor[0]
		while(i < asAssault.SubdueToComplete.GetCount())
			Actor kActorRef = asAssault.SubdueToComplete.GetAt(i) as Actor
			
			if(kActorRef != None && ! (kActorRef as WorkshopNPCScript) && ! kActorRef.GetActorBase().IsUnique())
				kFoundNonWorkshopNPCs.Add(kActorRef)
				asAssault.KillToComplete.AddRef(kActorRef)
			endif
			
			i += 1
		endWhile
		
		i = 0
		while(i < kFoundNonWorkshopNPCs.Length)
			asAssault.SubdueToComplete.RemoveRef(kFoundNonWorkshopNPCs[i])
			
			i += 1
		endWhile	
		
		; Check for SoftenTarget
		if(thisWorkshop == kSoftenAssaultTarget)
			SoftenTarget(iAssaultIndex)
		endif
		
		
		Var[] kArgs = new Var[1]	
		kArgs[0] = iAssaultIndex
		
		SendCustomEvent("AssaultStarted", kArgs)
	elseif(iRaidIndex >= 0)
		; Defense	
		ActiveRaids[iRaidIndex].bRaidStarted = true
				
		; Record the number of people we started the raid with
		ActiveRaids[iRaidIndex].iStartingDefenders = thisWorkshop.GetBaseValue(PopulationAV) as Int
				
		if(asAssault)
			ActiveRaids[iRaidIndex].iStartingAttackers = asAssault.Attackers.GetCount()
			ActiveRaids[iRaidIndex].fAttackerForceValue = CalculateForceValue(asAssault.Attackers)
			ActiveRaids[iRaidIndex].fDefenderForceValue = CalculateForceValue(asAssault.Defenders)
			
			; Remove all attackers from the WorkshopNPCFaction so they will be aggressive against our defenders
			asAssault.SpawnedAttackersAlias.RemoveFromFaction(WorkshopNPCFaction)
			
			; Ensure other soldier classes join in the fight, even though they won't be part of the win/loss conditions
			int[] iNonDefenderSoldierTypes = new Int[0] ; Defender in this case is what we call NPCs that will fight to the death for a settlement
			iNonDefenderSoldierTypes.Add(iNPCType_Patrol)
			iNonDefenderSoldierTypes.Add(iNPCType_Leader)
			iNonDefenderSoldierTypes.Add(iNPCType_Worker)
			iNonDefenderSoldierTypes.Add(iNPCType_PersonalGuard)
			
			if(ActiveRaids[iRaidIndex].DefendingFactionData.iFactionType == iFactionType_Liberator)
				iNonDefenderSoldierTypes.Add(iNPCType_Civilian)
				iNonDefenderSoldierTypes.Add(iNPCType_Settler)
			endif
						
			Actor[] NonDefenderSoldiers = SoldierManager.GetWorkshopActors(thisWorkshop, iNonDefenderSoldierTypes)
			
			if(NonDefenderSoldiers.Length > 0)
				int i = 0 
				while(i < NonDefenderSoldiers.length)
					asAssault.Defenders.AddRef(NonDefenderSoldiers[i])
					asAssault.DefenderFactionAlias.AddRef(NonDefenderSoldiers[i])
					
					i += 1
				endWhile
			endif
			
			; Setup certain classes to flee							
			int[] iFleeingClasses = new Int[0]
			iFleeingClasses.Add(iNPCType_Captive)
			iFleeingClasses.Add(iNPCType_Children)
			iFleeingClasses.Add(iNPCType_Supplier)
			
			if(ActiveRaids[iRaidIndex].DefendingFactionData.iFactionType == iFactionType_Conqueror)
				iFleeingClasses.Add(iNPCType_Civilian)
				iFleeingClasses.Add(iNPCType_Settler)
			endif
			
			Actor[] Cowards = GetWorkshopActors(thisWorkshop, iFleeingClasses)
			int i = 0
			while(i < Cowards.Length)
				ForceToFlee.AddRef(Cowards[i])
			
				i += 1
			endWhile
		endif
		
		
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(ActiveRaids[iRaidIndex].kTargetWorkshopRef)
		
		if(ActiveRaids[iRaidIndex].kTargetWorkshopRef == thisFactionDataStore.MainOutpost)
			thisFactionDataStore.fLastAttackOnMainBase = Utility.GetCurrentGameTime()
			thisFactionDataStore.bAttackOnMainBaseInProgress = true
		endif
		
		if(ActiveRaids[iRaidIndex].kTargetWorkshopRef.Is3dLoaded())
			bAttackOnCurrentOutpostInProgress = true
			
			if(ActiveRaids[iRaidIndex].DefendingNPCs != None)
				ActiveRaids[iRaidIndex].DefendingNPCs.EvaluateAll()
			endif
			
			ForceToFlee.EvaluateAll()
		endif
				
		iQueuedRaids -= 1 ; Raid is now running
		
		Var[] kArgs = new Var[1]	
		kArgs[0] = iRaidIndex
		
		SendCustomEvent("RaidStarted", kArgs)
	endif
EndEvent


Event WorkshopFramework:AssaultManager.AssaultCompleted(WorkshopFramework:AssaultManager akSender, Var[] akArgs)
	;/
	akArgs[1] = iReserveID
	akArgs[2] = akWorkshopRef
	akArgs[3] = aiAssaultType
	akArgs[4] = akAttackingFaction
	akArgs[5] = akDefendingFaction
	akArgs[6] = abPlayerSideWon
	/;
	;Debug.StartStackProfiling()
	Bool bPlayerSideWon = akArgs[6] as Bool
	WorkshopScript thisWorkshop = akArgs[2] as WorkshopScript
	SimSettlementsConqueror:OutpostData thisDataStore
	Float fAssaultCompleteStarted = Utility.GetCurrentRealTime()
	
	int iReserveID = akArgs[1] as Int
	int iAssaultIndex = ActiveAssaults.FindStruct("iReserveID", iReserveID)
	int iRaidIndex = ActiveRaids.FindStruct("iReserveID", iReserveID)
	int iAttackScore = 0
	int iCasualties = 0
	int iKills = 0
	
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
	
	if(asAssault)
		asAssault.bAutoShutdownQuest = false ; Prevent timers from starting
		asAssault.CancelTimer(101) ; shutdown existing timer if it already started 101 = asAssault.iTimerID_Shutdown
	endIf
	
	ForceToFlee.RemoveAll()

	if(iAssaultIndex >= 0)
		thisDataStore = GetOutpostDataStore(ActiveAssaults[iAssaultIndex].kOriginWorkshopRef.GetWorkshopID())
		
		ActiveAssaults[iAssaultIndex].bRaidCompleted = true
		ActiveAssaults[iAssaultIndex].bRaidStarted = true
		
		if( ! thisWorkshop)
			Debug.Trace("[Conqueror] Warning: Failed to acquire workshop from the AssaultCompleted event. Grabbing from location alias.")
			
			; Get workshop from last raid location
			thisWorkshop = WorkshopParent.GetWorkshopFromLocation(ActiveAssaults[iAssaultIndex].RaidTargetLocation)
		endif
		
		; Most immediately important is to shut down the turrets
		ConfigurePlotTurrets(iAssaultIndex, abMakeDefenders = false)
		
		if(bPlayerSideWon == true)
			ActiveAssaults[iAssaultIndex].iRaidResult = iRaidResult_Victory			
		else
			ActiveAssaults[iAssaultIndex].iRaidResult = iRaidResult_Loss
		endif
		
		; Fire off AssaultCompleted event ; 4.0.10 - Moved this before the capture segment which can take several minutes
		Var[] kArgs = new Var[12]
		kArgs[0] = thisWorkshop
		kArgs[1] = bPlayerSideWon
		kArgs[2] = akArgs[3] as Int ; Assault type
		kArgs[3] = akArgs[4] as Faction ; Attacker
		kArgs[4] = akArgs[5] as Faction ; Defender
		kArgs[5] = ActiveAssaults[iAssaultIndex].AttackingFactionData
		kArgs[6] = ActiveAssaults[iAssaultIndex].DefendingFactionData
		kArgs[7] = ActiveAssaults[iAssaultIndex].kOriginWorkshopRef
		kArgs[8] = ActiveAssaults[iAssaultIndex].iCaptureType
		kArgs[9] = ActiveAssaults[iAssaultIndex].iStartingAttackers
		kArgs[10] = iReserveID
		kArgs[11] = iAssaultIndex
		
		SendCustomEvent("AssaultCompleted", kArgs)
		
		SoldierManager.CheckForAllSoldierLevelUps()
		SoldierManager.ClearAttackerBuffs(ActiveAssaults[iAssaultIndex].RaidingParty)
		
		
		if(bPlayerSideWon)
			iKills = ActiveAssaults[iAssaultIndex].iStartingDefenders
			
			int iSurvivors = 0
			int i = 0
			while(i < asAssault.Attackers.GetCount())
				if( ! (asAssault.Attackers.GetAt(i) as Actor).IsDead())
					iSurvivors += 1
				else
					iCasualties += 1
				endif
				
				i += 1
			endWhile
			
			iAttackScore = CalculateAttackScore(ActiveAssaults[iAssaultIndex].iStartingAttackers, ActiveAssaults[iAssaultIndex].iStartingDefenders, iCasualties, ActiveAssaults[iAssaultIndex].fAttackerForceValue, ActiveAssaults[iAssaultIndex].fDefenderForceValue)
			
			thisWorkshop.RadioBeaconFirstRecruit = true ; If the settlement was prebuilt, it will likely have a Radio beacon and if this is false, NPCs will immediately be spawned, they will likely be hostile and cause the whole settlement to start attacking
			
			; Handle capture of settlement			
			CaptureSettlement(thisWorkshop, iAssaultIndex)
			
			; Stop turrets from attacking
			ObjectReference[] ResourceObjects = thisWorkshop.GetWorkshopResourceObjects()
			Actor[] WorkshopActors = new Actor[0]
			int iResourceObject = 0
			while(iResourceObject < ResourceObjects.Length)
				Actor thisActor = ResourceObjects[iResourceObject] as Actor
				
				if(thisActor != None)
					if(thisActor.HasKeyword(ActorTypeTurret))
						thisActor.StopCombat()
						; TODO - This is probably not a great solution - WSFW Should be solving the turret issue anyway
						thisActor.AddToFaction(PlayerFaction)
						thisActor.StopCombat()
					else
						WorkshopActors.Add(thisActor)
					endif
				endif
				
				iResourceObject += 1
			endWhile
			
			; 4.0.4 - Free all captives
			if(ActiveAssaults[iAssaultIndex].AttackingFactionData.iFactionType == iFactionType_Liberator)
				FactionManager.MakeNPCsThankful(BoundSettlers)
			endIf
			
			UnbindAllSettlers(thisWorkshop, (ActiveAssaults[iAssaultIndex].iCaptureType == iCaptureType_Enslave))
			
			if(ActiveAssaults[iAssaultIndex].iCaptureType == iCaptureType_Enslave)
				int iWorkerIndex = 0
				while(iWorkerIndex < WorkshopActors.Length)
					if( ! WorkshopActors[iWorkerIndex].IsDead() && ! WorkshopActors[iWorkerIndex].IsInFaction(PlayableFaction) && ! WorkshopActors[iWorkerIndex].IsInFaction(PotentialCompanionFaction) && ! WorkshopActors[iWorkerIndex].IsInFaction(HasBeenCompanionFaction))
						WorkshopActors[iWorkerIndex].AddKeyword(CaptiveKeyword)
					
						if(WorkshopActors[iWorkerIndex].GetLeveledActorBase().IsUnique())
							CaptiveNoNameAlias.ApplyToRef(WorkshopActors[iWorkerIndex])
						else
							CaptiveNameAlias.ApplyToRef(WorkshopActors[iWorkerIndex])
						endif
						
						if(ActiveAssaults[iAssaultIndex].AttackingFactionData.CaptiveOutfit)
							WorkshopActors[iWorkerIndex].SetOutfit(ActiveAssaults[iAssaultIndex].AttackingFactionData.CaptiveOutfit)
						endif
						
						if( ! SoldierManager.bExplanationShown_Captive)
							ConquerorUnlockSound.Play(PlayerRef)
							SoldierManager.Explanation_Class_Captive.Show()
							SoldierManager.bExplanationShown_Captive = true
						endif
					endif
					
					iWorkerIndex += 1
				endWhile
			endif
			
			if(CountFactionControlledWorkshops(ActiveAssaults[iAssaultIndex].AttackingFactionData.FactionForm) > 2)
				if( ! bExplanationShown_MaintainingControl)
					ConquerorUnlockSound.Play(PlayerRef)
					Explanation_MaintainingControl.Show()
					bExplanationShown_MaintainingControl = true
				elseif( ! bExplanationShown_OutpostMorale && thisWorkshop.HasKeyword(OutpostKeyword))
					ConquerorUnlockSound.Play(PlayerRef)
					Explanation_OutpostMorale.Show()
					bExplanationShown_OutpostMorale = true
				elseif( ! bExplanationShown_VassalMorale && thisWorkshop.HasKeyword(VassalKeyword))
					ConquerorUnlockSound.Play(PlayerRef)
					Explanation_VassalMorale.Show()
					bExplanationShown_VassalMorale = true
				endif
			endif
		else
			iCasualties = asAssault.Attackers.GetCount() ; Player lost everyone
						
			; Player lost - how bad was it? To determine this, score the attack from the defenders side and invert the score		
			int iSurvivors = 0
			int i = 0
			while(i < asAssault.Defenders.GetCount())
				if( ! (asAssault.Defenders.GetAt(i) as Actor).IsDead())
					iSurvivors += 1
				else
					iKills += 1 ; Player side killed dead actors
				endif
				
				i += 1
			endWhile
			
			iAttackScore = -1 * (CalculateAttackScore(ActiveAssaults[iAssaultIndex].iStartingDefenders, ActiveAssaults[iAssaultIndex].iStartingAttackers, ActiveAssaults[iAssaultIndex].iStartingDefenders - iSurvivors, ActiveAssaults[iAssaultIndex].fDefenderForceValue, ActiveAssaults[iAssaultIndex].fAttackerForceValue))			
		endif
	elseif(iRaidIndex >= 0)
		; Defense Quest
		thisDataStore = GetOutpostDataStore(thisWorkshop.GetWorkshopID())
		
		ActiveRaids[iRaidIndex].bRaidCompleted = true
		ActiveRaids[iRaidIndex].bRaidStarted = true
				
		int iAssaultType = akArgs[3] as Int
		Faction AttackingFaction = akArgs[4] as Faction
		
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(thisWorkshop)
		
		if(thisWorkshop == thisFactionDataStore.MainOutpost)
			thisFactionDataStore.bAttackOnMainBaseInProgress = false
		endif
		
		if(ActiveRaids[iRaidIndex].kTargetWorkshopRef.Is3dLoaded())
			bAttackOnCurrentOutpostInProgress = false
		endif
		
		SoldierManager.CheckForSoldierLevelUps(thisWorkshop)	
		
		; Make sure any Guard/Warrior class NPCs have protected status restored
		int[] iNPCTypes = new Int[2]
		iNPCTypes[0] = iNPCType_Guard
		iNPCTypes[1] = iNPCType_Warrior
		
		Actor[] Guards = SoldierManager.GetWorkshopActors(thisWorkshop, iNPCTypes)
		SoldierManager.UpdateProtectedStatusOnArray(Guards, abRemoveProtectedStatus = false)
		
		; Clear legends from "Essential" alias
		int i = 0
		while(i < asAssault.PlayerAllies.GetCount())
			Attackers_Rank5.RemoveRef(asAssault.PlayerAllies.GetAt(i))
			
			i += 1
		endWhile
				
		; Calculate score and casualties for Morale purposes
		if(bPlayerSideWon)
			iKills = ActiveRaids[iRaidIndex].iStartingAttackers
			
			int iSurvivors = 0
			i = 0
			while(i < asAssault.Defenders.GetCount())
				if( ! (asAssault.Defenders.GetAt(i) as Actor).IsDead())
					iSurvivors += 1
				else
					iCasualties += 1
				endif
				
				i += 1
			endWhile
			
			iAttackScore = CalculateAttackScore(ActiveRaids[iRaidIndex].iStartingDefenders, ActiveRaids[iRaidIndex].iStartingAttackers, iCasualties, ActiveRaids[iRaidIndex].fDefenderForceValue, ActiveRaids[iRaidIndex].fAttackerForceValue)		
		else
			iCasualties = asAssault.Defenders.GetCount() ; Player lost everyone
			
			; Player lost - how bad was it? To determine this, score the attack from the defenders side and invert the score			
			int iSurvivors = 0
			i = 0
			while(i < asAssault.Attackers.GetCount())
				if( ! (asAssault.Attackers.GetAt(i) as Actor).IsDead())
					iSurvivors += 1
				else
					iKills += 1 ; Player side killed
				endif
				
				i += 1
			endWhile
			
			iAttackScore = -1 * (CalculateAttackScore(ActiveRaids[iRaidIndex].iStartingAttackers, ActiveRaids[iRaidIndex].iStartingDefenders, ActiveRaids[iRaidIndex].iStartingAttackers - iSurvivors, ActiveRaids[iRaidIndex].fAttackerForceValue, ActiveRaids[iRaidIndex].fDefenderForceValue))
		endif
		
		
		; Fire off RaidCompleted event
		Var[] kArgs = new Var[11]
		kArgs[0] = thisWorkshop
		kArgs[1] = bPlayerSideWon
		kArgs[2] = akArgs[4] as Faction ; Attacker
		kArgs[3] = akArgs[5] as Faction ; Defender
		kArgs[4] = ActiveRaids[iRaidIndex].AttackingFactionData
		kArgs[5] = ActiveRaids[iRaidIndex].DefendingFactionData
		kArgs[6] = ActiveRaids[iRaidIndex].kTargetWorkshopRef
		kArgs[7] = ActiveRaids[iRaidIndex].iCaptureType
		kArgs[8] = ActiveRaids[iRaidIndex].iStartingDefenders
		kArgs[9] = iReserveID
		kArgs[10] = iRaidIndex
		
		SendCustomEvent("RaidCompleted", kArgs)

		; Clear the finished raids after a few seconds - just need to give other quests a chance to grab the ActiveRaid info first
		StartTimer(10.0, iTimerID_ClearFinishedRaids)
	endif
	
	if(asAssault)
		asAssault.SetStage(1000) ; 1000 = iStage_Shutdown
	endif
		
	; Record score and casualties
	thisDataStore.fLastAttackScore = iAttackScore as Float
	thisDataStore.iTotalCasualties += iCasualties		
	thisDataStore.iTotalKills += iKills
	
	; TODO: Show a post combat report
	;Debug.MessageBox("Lost " + iCasualties + " Men, Scored " + iAttackScore + " Stars!")
	
	if(thisWorkshop.Is3dLoaded() && PlayerRef.IsWithinBuildableArea(thisWorkshop))
		if(iRaidIndex >= 0) ; Defensive
			ResourceManager.UpdateHUD(thisWorkshop)
		elseif(bPlayerSideWon) ; Assault and player took settlement		
			; Display HUD - NPCs will have finished being added to this settlement - show the HUD
			ResourceManager.ShowOutpostHUD(thisWorkshop)
			ResourceManager.ShowFactionHUD(thisWorkshop)
				
			ResourceManager.ForceUpdateHUD(thisWorkshop)
		endif
	endif
	;Debug.StopStackProfiling()
	;Debug.MessageBox("AssaultCompleted handling finished in " + (Utility.GetCurrentRealTime() - fAssaultCompleteStarted) + " seconds.")
EndEvent

Event WorkshopFramework:AssaultManager.AssaultStopped(WorkshopFramework:AssaultManager akSender, Var[] akArgs)
	int iReserveID = akArgs[1] as Int
	int iRaidIndex = ActiveAssaults.FindStruct("iReserveID", iReserveID)
	if(iRaidIndex >= 0)
		ActiveAssaults[iRaidIndex].iRaidResult = iRaidResult_NoShow
		CancelAssault(iRaidIndex)
	endif
EndEvent


Event WorkshopFramework:WorkshopControlManager.SettlementControlled(WorkshopFramework:WorkshopControlManager akSenderRef, Var[] akArgs)
	; akArgs[0] = akWorkshopRef
	; akArgs[1] = thisFaction
	; akArgs[2] = PreviousControllingFaction	
	WorkshopScript kWorkshopRef = akArgs[0] as WorkshopScript
	Faction thisFaction = akArgs[1] as Faction
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(kWorkshopRef)
	SimSettlements:FactionControlData thisFactionControlData = thisFactionDataStore.FactionControlDataForm
		
	if(thisFaction != None && thisFaction != thisFactionControlData.FactionForm)
		if(thisFactionDataStore.Outposts != None && thisFactionDataStore.Outposts.Find(kWorkshopRef) >= 0)		
			DismantleOutpost(kWorkshopRef, true, abClearNPCRelated = false)
		elseif(thisFactionDataStore.Vassals != None && thisFactionDataStore.Vassals.Find(kWorkshopRef) >= 0)
			DismantleVassal(kWorkshopRef, true, abClearNPCRelated = false)
		endif
	endif
EndEvent 


Event WorkshopFramework:MainQuest.PlayerEnteredSettlement(WorkshopFramework:MainQuest akSenderRef, Var[] akArgs)
	;/
	kArgs[0] = currentWorkshop
	kArgs[1] = lastWorkshop
	kArgs[2] = bLastSettlementUnloaded ; If lastWorkshop == currentWorkshop && bLastSettlementUnloaded - it means the player traveled far enough to unload the last settlement, but never visited a new one in between
	/;
	WorkshopScript enteredSettlement = akArgs[0] as WorkshopScript
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(enteredSettlement)
	
	if(thisFactionDataStore != None && ((thisFactionDataStore.Outposts != None && thisFactionDataStore.Outposts.Find(enteredSettlement) >= 0) || (thisFactionDataStore.Vassals != None &&thisFactionDataStore.Vassals.Find(enteredSettlement) >= 0)))
		SoldierManager.ReturnPrisoners(enteredSettlement)
		ClearInvalidAssignments(enteredSettlement)
		SoldierManager.FindUnassigned(enteredSettlement)
		SoldierManager.CheckForSoldierLevelUps(enteredSettlement)
		SoldierManager.ProcessTrainingByWorkshop(enteredSettlement)
		UpdateSpecialPlots()
		
		SoldierManager.GroupPatrols(enteredSettlement)
	endif
EndEvent


Event AutoBuilder:AutoBuildParentScript.OnPlotLevelChanged(AutoBuilder:AutoBuildParentScript akSender, Var[] akArgs)
	; 0 = PlotRef, 1 = previous level, 2 = next level, 3 = isBuildingComplete
	SimSettlements:SimPlot akPlotRef = akArgs[0] as SimSettlements:SimPlot
	
	if(akPlotRef.CurrentLevelSubPlan != None && akPlotRef.CurrentLevelSubPlan.PlotTypeOverride != None && OutpostSpecialPlotTypeKeywords.Find(akPlotRef.CurrentLevelSubPlan.PlotTypeOverride) >= 0)
		SpecialPlotAlias.AddRef(akPlotRef)
		ConfigurePlotSpecialType(akPlotRef)
	else
		if(SpecialPlotAlias.Find(akPlotRef) >= 0)
			SpecialPlotAlias.RemoveRef(akPlotRef)
			ConfigurePlotSpecialType(akPlotRef, abClearAll = true)
		endif
	endif
EndEvent


; -------------------------------------------
; Maintenance Functions
; -------------------------------------------

Function HandleQuestInit()
	Parent.HandleQuestInit()
	
	ActiveAssaults = new ActiveAssault[0]
	ActiveRaids = new ActiveRaid[0]
	
	QuestEventFallbackCode()
	
	HandleGameLoaded()	
	UpdateOupostDataStores()	
	StartAttacksTimer()
	
	bInitilizationComplete = true
EndFunction


Function HandleGameLoaded()
	Parent.HandleGameLoaded()
	
	StartUserLogCustom(sConquerorLog)

	QuestEventFallbackCode()
	
	NPCClasses = SoldierManager.NPCClasses
	
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	int i = 0		
	while(i < Workshops.Length)
		if(Workshops[i] != None && ! Workshops[i].HasKeyword(PlayerKnowsSettlement))
			RegisterForDistanceLessThanEvent(Workshops[i], PlayerRef, 5000.0)
		endif
		
		i += 1 
	endWhile
	
	; SimParent needs at least 20 seconds to process, so need to check sooner than that
	StartTimer(20.0, iTimerID_UpdateAddonFactionControlData)
	
	; Ensure timers are looping correctly
	Float fCurrentGametime = Utility.GetCurrentRealTime()
	
	; Should assignment timer have restarted by now?
	if(fLastTimerStart_Attacks < fCurrentGametime - (fTimerLength_Attacks/24.0))
		StartAttacksTimer()
	endif
EndFunction


Function QuestEventFallbackCode()	
	; Setup an event to monitor whenever the player arrives at a settlement
	RegisterForCustomEvent(WSFWMain, "PlayerEnteredSettlement")
	; Monitor for plot level changes so we can find special building types and inject the appropriate ref type objects
	RegisterForCustomEvent(AutoBuildParent, "OnPlotLevelChanged")
	RegisterForCustomEvent(CityPlanManager, "LeaderAssigned")
	
	RegisterForCustomEvent(AssaultManager, "AssaultStarted")
	RegisterForCustomEvent(AssaultManager, "AssaultCompleted")
	RegisterForCustomEvent(AssaultManager, "AssaultStopped")
	RegisterForCustomEvent(ControlManager, "SettlementControlled")	
	
	if(Game.IsPluginInstalled(sPlugin_NukaWorld))
		bIsNukaWorldInstalled = true
		
		GlobalVariable NukaKickedOut = Game.GetFormFromFile(iFormID_NukaKickedOut, sPlugin_NukaWorld) as GlobalVariable
		
		if(NukaKickedOut.GetValue() == 1)
			bAreNukaGangsDead = true
		else
			bAreNukaGangsDead = false
		endif
			
		ScriptObject InterfaceScript = CastAs("SimSettlements:NukaWorldInterface")
		if(InterfaceScript)
			InterfaceScript.SetPropertyValue("sCastSelfAs", "SimSettlementsConqueror:OutpostManager")
			InterfaceScript.SetPropertyValue("sCustomEventFunction", "HandleNukaWorldWorkshopEvent")
			Var[] kArgs = new Var[0]
			
			InterfaceScript.CallFunction("CheckForNukaWorldInstalled", kArgs)
			InterfaceScript.CallFunction("RegisterForNukaWorldRaidEvents", kArgs)			
		endif
		
		NukaWorldDummyWorkshop = Game.GetFormFromFile(0x00047DFB, "DLCNukaWorld.esm") as WorkshopScript
	endif
EndFunction


Function StartScoutingMission()
	; First time display explanation
	if( ! bExplanationShown_SendingScouts)
		bExplanationShown_SendingScouts = true
		
		ConquerorUnlockSound.Play(PlayerRef)
		Explanation_SendingScouts.Show()
	endif
	
	; Start timer
	StartTimerGameTime(fTimerLength_ScoutMission, iTimerID_ScoutMission)
	bScoutingInProgress = true
EndFunction


Function ShowScoutingReport()
	if(bScoutingReportAvailable)
		bScoutingReportAvailable = false
		
		; Search for raid targets that the player doesn't know about yet
		WorkshopScript[] PotentialTargets = new WorkshopScript[0]
		WorkshopScript[] kWorkshops = WorkshopFramework:WorkshopFunctions.GetSettlements(abIncludeOutposts = true, abIncludeVassals = true, abIncludeVirtual = false, abIncludeHelpers = false)
		
		; Make sure travel map markers for NukaWorld and Far Harbor are revealed before choosing those
		WorldSpace FarHarborWorldspace = None
		WorldSpace NukaWorldWorldspace = None
		Bool bFarHarborRevealed = false
		Bool bNukaWorldRevealed = false
		
		if(Game.IsPluginInstalled("DLCCoast.esm"))
			ObjectReference kEnableParent = Game.GetFormFromFile(0x0003FEE7, "DLCCoast.esm") as ObjectReference
			FarHarborWorldspace = Game.GetFormFromFile(0x00000B0F, "DLCCoast.esm") as WorldSpace
			if(kEnableParent)
				bFarHarborRevealed = ! kEnableParent.IsDisabled()
			endif
		endif
		
		if(Game.IsPluginInstalled("DLCNukaWorld.esm"))
			ObjectReference kMapMarkerRef = Game.GetFormFromFile(0x00025515, "DLCNukaWorld.esm") as ObjectReference
			NukaWorldWorldspace = Game.GetFormFromFile(0x0000290F, "DLCNukaWorld.esm") as WorldSpace
			if(kMapMarkerRef)
				bNukaWorldRevealed = ! kMapMarkerRef.IsDisabled()
			endif
		endif
		
	
		int i = 0
		int iAvailable = 0
		while(i < kWorkshops.Length)
			if(kWorkshops[i] != NukaWorldDummyWorkshop && (bFarHarborRevealed || kWorkshops[i].GetWorldspace() != FarHarborWorldspace) && (bNukaWorldRevealed || kWorkshops[i].GetWorldspace() != NukaWorldWorldspace) && ( ! kWorkshops[i].HasKeyword(PlayerKnowsSettlement) || (kWorkshops[i].myMapMarker && ! kWorkshops[i].myMapMarker.IsMapMarkerVisible())))
				PotentialTargets.Add(kWorkshops[i])
			endif
			
			i += 1
		endWhile
		
		
		if(PotentialTargets.Length > 0)
			WorkshopScript ScoutedTarget = PotentialTargets[Utility.RandomInt(0, PotentialTargets.Length - 1)]
			ScoutedTarget.AddKeyword(PlayerKnowsSettlement) ; Flag it as a potential raid target
	
			if(ScoutedTarget && ScoutedTarget.myMapMarker != None && ! ScoutedTarget.myMapMarker.IsMapMarkerVisible())
				ScoutedTarget.myMapMarker.AddToMap(false)
			endif
			
			; Arrange so turrets will be tracked during assault
			(OutpostDataStores[ScoutedTarget.GetWorkshopID()] as SimSettlementsConqueror:OutpostData).bTrackTurrets = true
			
			ResourceManager.ViewScoutReport(ScoutedTarget)
			
			return
		endif
	endif
	
	Warning_NoScoutingTargetsFound.Show()
EndFunction


Function PresentSoftenTargetMenu()
	; First time display explanation
	if( ! bExplanationShown_SoftenTarget)
		bExplanationShown_SoftenTarget = true
		
		ConquerorUnlockSound.Play(PlayerRef)
		Explanation_SoftenTarget.Show()
	endif
	
	; Display list of available raid targets with Confirm Soften Target
	PrepareRaidOptions(WorkshopFramework:WSFW_API.GetNearestWorkshop(PlayerRef), aiCaptureType = iCaptureType_Outpost)
	
	Bool bExcludeZeroPopulation = false
	Bool bExcludeUnownedWorkshops = false
	Bool bPotentialVassalOnly = false
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, ConfirmOverride_SoftenTarget, None, akExcludeKeywordList = ExcludeRaidTargetList, abExcludeZeroPopulation = bExcludeZeroPopulation, abOnlyOwnedWorkshops = bExcludeUnownedWorkshops, abTurnOffHeader = true, abOnlyPotentialVassalSettlements = bPotentialVassalOnly, abDisableReservedByQuests = false)
	
	ClearRaidOptionFlags()
	
	if(ChosenLocation != None)
		WorkshopScript TargetWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(TargetWorkshop != None)
			bSoftenTargetQueued = true
			kSoftenAssaultTarget = TargetWorkshop
		endif
	endif
	
	if(kSoftenAssaultTarget == None)
		bSoftenTargetQueued = false
	else
		SoftenTargetLocation.ForceLocationTo(kSoftenAssaultTarget.myLocation)
		SoftenTargetSelected.Show()
	endif
EndFunction


Function SoftenTarget(Int aiAssaultIndex)	
	; Destroy 15% of turrets and defenders	
	
	; Fetch turrets
	ObjectReference[] kSafetyRefs = kSoftenAssaultTarget.GetWorkshopResourceObjects(SafetyAV)
	ObjectReference[] kTurretRefs = new ObjectReference[0]
	int i = 0
	while(i < kSafetyRefs.Length)
		if(kSafetyRefs[i].HasKeyword(ActorTypeTurret))
			kTurretRefs.Add(kSafetyRefs[i])
		endif
		
		i += 1
	endWhile
	
	; Get defenders
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(ActiveAssaults[aiAssaultIndex].iReserveID) as WorkshopFramework:AssaultSettlement
	
	int iDefenders = asAssault.Defenders.GetCount()
	int iTotalToSoften = Math.Ceiling((kTurretRefs.Length + iDefenders) * 0.15)
	int iSplit = Math.Ceiling(iTotalToSoften * 0.5)
	
	; Destroy turrets
	int iDestroy = iSplit
	if(kTurretRefs.Length < iDestroy)
		iDestroy = kTurretRefs.Length - 1 ; Leave one
	endIf
	
	i = 0
	while(i < iDestroy)
		kTurretRefs[i].PlaceAtMe(TurretExplosionForm)
		kTurretRefs[i].DamageObject(1000.0)
		(kTurretRefs[i] as Actor).Kill()
		
		i += 1
	endWhile
	
	; Kill defenders 
	int iKill = iTotalToSoften - iDestroy
	i = 0
	while(i < iKill)
		Actor kTarget = asAssault.Defenders.GetAt(i) as Actor
		
		kTarget.Kill(PlayerRef)
		
		i += 1
	endWhile
	
	bSoftenTargetQueued = false
	kSoftenAssaultTarget = None
EndFunction


Function StartAttacksTimer()
	fLastTimerStart_Attacks = Utility.GetCurrentGameTime()
	StartTimerGameTime(fTimerLength_Attacks, iTimerID_Attacks)
EndFunction

Function UpdateAddonFactionControlData()
	;Debug.MessageBox("Starting UpdateAddonFactionControlData")
	int i = 0
	bool bInvalidFound = false
	int iSize = FactionControlManager.FactionControlForms.GetSize()
	Form[] PotentialControlData = new Form[0]
	while(i < iSize)
		Form thisControlData = FactionControlManager.FactionControlForms.GetAt(i)
		
		if(thisControlData != None && thisControlData.GetFormID() != 0x00000000)
			PotentialControlData.Add(thisControlData)
		else
			bInvalidFound = true
		endif
		
		i += 1
	endWhile
	
	if(bInvalidFound)
		CleanFormList(FactionControlManager.FactionControlForms)
	endif
	
	CleanFormList(PlayerFactionControlDataPool)
	CleanFormList(FactionControlDataPool)
	
	i = 0
	while(i < PotentialControlData.Length)
		SimSettlements:FactionControlData asFCD = PotentialControlData[i] as SimSettlements:FactionControlData
		
		if(asFCD)
			if( ! FactionControlDataPool.HasForm(asFCD))
				FactionControlDataPool.AddForm(asFCD)
			endif
			
			if(asFCD.bPlayable && ! PlayerFactionControlDataPool.HasForm(asFCD))
				PlayerFactionControlDataPool.AddForm(asFCD)
			endif
		endif
		
		i += 1
	endWhile
	
	;Debug.MessageBox("Finished updating addon control data")
EndFunction


Function HandleLocationChange(Location akLocationRef)
	if(akLocationRef.HasKeyword(LocTypeSettlement) || akLocationRef.HasKeyword(LocTypeWorkshop))
		WorkshopScript kWorkshopRef = WorkshopParent.GetWorkshopFromLocation(akLocationRef)
	
		if(kWorkshopRef)
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(kWorkshopRef)
			
			if(thisFactionDataStore && thisFactionDataStore.Outposts != None && thisFactionDataStore.Outposts.Find(kWorkshopRef) >= 0)
				if(kWorkshopRef == thisFactionDataStore.MainOutpost)
					if(thisFactionDataStore.bAttackOnMainBaseInProgress)
						bAttackOnCurrentOutpostInProgress = true
					endif
				else
					; TODO - Check if a raid is queued for this settlement, if so - trigger it now and set this to true
					bAttackOnCurrentOutpostInProgress = false
				endif
			endif
		endif
	endif
EndFunction


Function HandleInstallModChanges()
	; Handle changes
	UpdateOupostDataStores()
	
	if(iInstalledVersion < 37) ; 4.2.8
		; Clear out SettlementDefenders collections of dead actors
		int i = 0
		while(i < SettlementDefenders.Length)
			int j = SettlementDefenders[i].GetCount() - 1
			while(j >= 0)
				Actor thisActor = SettlementDefenders[i].GetAt(j) as Actor
				
				if(thisActor && thisActor.IsDead())
					SettlementDefenders[i].RemoveRef(thisActor)
				endif
				
				j -= 1
			endWhile
			i += 1
		endWhile
		
		; Rerun raid timers as there were circumstances that previous could fail that we've fixed
		i = 0
		while(i < ActiveRaids.Length)
			if( ! ActiveRaids[i].bRaidCompleted)
				StartTimer(fTimerLength_StartOutpostAttack, iTimerRangeStartID_OutpostAttack + ActiveRaids[i].kTargetWorkshopRef.GetWorkshopID())
			endif
			
			i += 1
		endWhile
	endif
	
	if(iInstalledVersion < 31) ; 4.2.2  - TEMP as 31 because our test saves already have 30
		; Loop through all prestarted settlements and remove civilians from the faction unless the faction control data defined them
		
		int i = 0
		WorkshopScript[] kWorkshops = WorkshopParent.Workshops
		while(i < kWorkshops.Length)
			SimSettlements:FactionControlData thisFactionControlData = GetFactionControlData(kWorkshops[i])
			
			if(thisFactionControlData != None)
				kWorkshops[i].RadioBeaconFirstRecruit = true ; This can cause NPCs to spawn after an attack
				
				int[] iNPCTypes = new Int[2]
				iNPCTypes[0] = iNPCType_Civilian
				iNPCTypes[1] = iNPCType_Settler
				
				Actor[] Civilians = GetWorkshopActors(kWorkshops[i], iNPCTypes)
				
				if(Civilians.Length > 0)					
					int j = 0
					while(j < Civilians.Length)
						if(thisFactionControlData.CivilianForm == None)
							Civilians[j].RemoveFromFaction(thisFactionControlData.FactionForm)
						
							if(Civilians[j].GetBaseObject() == DefaultCivilianForm)
								Civilians[j].SetLocRefType(kWorkshops[i].myLocation, WSFW_NonBossSettler)
							endif
						else
							if(Civilians[j].GetBaseObject() == thisFactionControlData.CivilianForm)
								Civilians[j].SetLocRefType(kWorkshops[i].myLocation, WSFW_NonBossSettler)
							endif
						endif
						
						Civilians[j].ClearFromOldLocations()
						
						j += 1
					endWhile
				endif
			endif
			
			i += 1
		endWhile
	endIf
	
	if(iInstalledVersion < 25) ; 4.1.5
		; Find all Training Yards and register them
		Keyword PlotType_TrainingYard = SoldierManager.PlotType_TrainingYard
		int i = 0
		while(i < OutpostDataStores.Length)
			WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(OutpostDataStores[i].iWorkshopID)
			Bool bNPCsTrainingStamped = false
			ObjectReference[] PlotRefs = thisWorkshop.GetWorkshopResourceObjects(PlotAV)
			
			int j = 0
			while(j < PlotRefs.Length)
				SimSettlements:SimPlot asPlot = PlotRefs[j] as SimSettlements:SimPlot
				
				if(asPlot.CurrentLevelSubPlan.PlotTypeOverride == PlotType_TrainingYard)
					if( ! bNPCsTrainingStamped)
						Actor[] kActors = GetWorkshopActors(thisWorkshop)
						int k = 0
						while(k < kActors.Length)
							kActors[k].SetValue(SoldierManager.LastTrainedAV, Utility.GetCurrentGameTime())
							
							k += 1
						endWhile
						
						bNPCsTrainingStamped = true
					endIf
					
					ConfigurePlotSpecialType(asPlot)
				endif
				
				j += 1
			endWhile
			
			i += 1
		endWhile
	endif
	
	if(iInstalledVersion < 24) ; 4.1.4
		; Loop through all outposts and vassals, find liberator controlled locations, and remove the keyword data that triggers certain things in Nukaworld (such as dialogue)
		int i = 0
		while(i < OutpostDataStores.Length)
			WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(OutpostDataStores[i].iWorkshopID)
			
			SimSettlements:FactionControlData thisFactionData = GetFactionControlData(thisWorkshop)
			
			if(thisFactionData && thisFactionData.iFactionType == iFactionType_Liberator)
				thisWorkshop.myLocation.SetKeywordData(WorkshopType02Vassal, 0.0)
				thisWorkshop.myLocation.SetKeywordData(WorkshopType02, 0.0)
			endif
			
			i += 1
		endWhile
	endif
	
	
	if(iInstalledVersion < 20) ; 4.1.0b
		; Grab all NPCs, and ensure they are configured their class at the actual outpost they live at. A previous bug could have an NPC living in one settlement, but reftyped to another
		int i = 0
		while(i < OutpostDataStores.Length)
			WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(OutpostDataStores[i].iWorkshopID)
			Actor[] WorkshopActors = GetWorkshopActors(thisWorkshop)
			
			int j = 0
			while(j < WorkshopActors.Length)
				WorkshopScript actualWorkshop = WorkshopActors[j].GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
				
				if(actualWorkshop != thisWorkshop)
					int iClassIndex = SoldierManager.GetClassIndexFromActor(WorkshopActors[j])
					
					if(iClassIndex == iNPCType_Patrol)
						WorkshopScript kPatrolEnd = SoldierManager.GetLinkedPatrolWorkshop(WorkshopActors[j], abStartingOutpost = false)
						
						SoldierManager.ClearNPCClasses(WorkshopActors[j], thisWorkshop)
						SoldierManager.SetupPatrolRoute(WorkshopActors[j], actualWorkshop, kPatrolEnd)
					else
						SoldierManager.ClearNPCClasses(WorkshopActors[j], thisWorkshop)
						SoldierManager.ChangeNPCClass(WorkshopActors[j], iClassIndex, actualWorkshop)
					endif
				endif
				
				j += 1
			endWhile
			
			i += 1
		endWhile
	endif
EndFunction
 
 
Function HandleNukaWorldWorkshopEvent(String sEventName, WorkshopScript akWorkshopRef, Bool abGainedControl, Float afGangValue)
	if(sEventName == "DLC04WorkshopRaiderSettlementEvent")
		if(akWorkshopRef == Game.GetFormFromFile(iFormID_NukaWorldRedRocket, sPlugin_NukaWorld) as ObjectReference)
			if(abGainedControl == true)
				gNukaRedRocketGang.SetValue(afGangValue)
			else
				gNukaRedRocketGang.SetValue(0)
			endif
		endif
		
		if(GetFactionControlData(akWorkshopRef) != None) ; Clear Conqueror faction control data so Nukaworld data functions
			DismantleOutpost(akWorkshopRef, abClearFactionControl = true, abClearPlayerControl = false)
	
			akWorkshopRef.AddKeyword(WorkshopType02)
			akWorkshopRef.myLocation.SetKeywordData(WorkshopType02, 1.0)
		endif
	elseif(sEventName == "DLC04WorkshopVassalSettlementEvent")
		if(GetFactionControlData(akWorkshopRef) != None) ; Clear Conqueror faction control data so Nukaworld data functions
			DismantleVassal(akWorkshopRef, abClearFactionControl = true, abClearPlayerControl = false)
	
			akWorkshopRef.AddKeyword(WorkshopType02Vassal)
			akWorkshopRef.myLocation.SetKeywordData(WorkshopType02Vassal, 1.0)
		endif
	endif
EndFunction



; -------------------------------------------
; Functions
; -------------------------------------------

Float Function GetMaxOutpostAttackDistance(WorkshopScript akOriginRef)
	; TODO - Hook in leader traits to adjust this
	return fBaseOutpostReach
EndFunction


Int Function GetMinAttackersNeeded(WorkshopScript akOriginRef)
	; TODO - Hook in leader traits to adjust this
	return iMinAttackersForAssault
EndFunction


Int Function GetMaxSimultaneousRaidsAgainstFaction(SimSettlements:FactionControlData aFactionControl)
	if( ! aFactionControl)
		return 0
	endif
	
	return 1 ; TODO: Having multiple attacks simultaneously will be fun once we have off-camera raiding solved
	
	int iFactionOwnedSettlements = CountFactionControlledWorkshops(aFactionControl.FactionForm)
	
	if(iFactionOwnedSettlements < 10)
		return 1
	elseif(iFactionOwnedSettlements < 15)
		return 2
	else
		return 3
	endif
EndFunction


Function DumpAssaultData()
	ModTraceCustom(sConquerorLog, "============= Starting Assault Data Dump =============")
	int i = 0
	bool bAssaultsFound = false
	while(i < ActiveAssaults.Length)
		if(ActiveAssaults[i].kTargetWorkshopRef != None)
			bAssaultsFound = true
			ModTraceCustom(sConquerorLog, "============= Assault Entry for " + ActiveAssaults[i].kTargetWorkshopRef + " =============")
			ModTraceCustom(sConquerorLog, "bRaidSlotAvailable: " + ActiveAssaults[i].bRaidSlotAvailable)	
			ModTraceCustom(sConquerorLog, "iReserveID: " + ActiveAssaults[i].iReserveID)
			ModTraceCustom(sConquerorLog, "iCaptureType: " + ActiveAssaults[i].iCaptureType)
			ModTraceCustom(sConquerorLog, "iRaidResult: " + ActiveAssaults[i].iRaidResult)
			ModTraceCustom(sConquerorLog, "AttackingFactionData: " + ActiveAssaults[i].AttackingFactionData)
			ModTraceCustom(sConquerorLog, "DefendingFactionData: " + ActiveAssaults[i].DefendingFactionData)
			ModTraceCustom(sConquerorLog, "kTargetWorkshopRef: " + ActiveAssaults[i].kTargetWorkshopRef)
			ModTraceCustom(sConquerorLog, "kOriginWorkshopRef: " + ActiveAssaults[i].kOriginWorkshopRef)
			ModTraceCustom(sConquerorLog, "RaidingParty: " + ActiveAssaults[i].RaidingParty)
			ModTraceCustom(sConquerorLog, "bPlayerLeading: " + ActiveAssaults[i].bPlayerLeading)
			ModTraceCustom(sConquerorLog, "bRaidConfigured: " + ActiveAssaults[i].bRaidConfigured)
			ModTraceCustom(sConquerorLog, "bRaidCanceled: " + ActiveAssaults[i].bRaidCanceled)
			ModTraceCustom(sConquerorLog, "bRaidStarted: " + ActiveAssaults[i].bRaidStarted)
			ModTraceCustom(sConquerorLog, "bRaidCompleted: " + ActiveAssaults[i].bRaidCompleted)
			ModTraceCustom(sConquerorLog, "bRaidingPartyWaitingToReturnHome: " + ActiveAssaults[i].bRaidingPartyWaitingToReturnHome)
			
			ModTraceCustom(sConquerorLog, "fAttackerForceValue: " + ActiveAssaults[i].fAttackerForceValue)
			ModTraceCustom(sConquerorLog, "iStartingAttackers: " + ActiveAssaults[i].iStartingAttackers)
			ModTraceCustom(sConquerorLog, "fDefenderForceValue: " + ActiveAssaults[i].fDefenderForceValue)
			ModTraceCustom(sConquerorLog, "iStartingDefenders: " + ActiveAssaults[i].iStartingDefenders)
		endif
		
		i += 1
	endWhile
	
	if( ! bAssaultsFound)
		ModTraceCustom(sConquerorLog, "No Assault Entries Found")
	endif
	
	ModTraceCustom(sConquerorLog, "============= End Assault Data Dump =============")
EndFunction


Function DumpRaidData()
	ModTraceCustom(sConquerorLog, "============= Starting Raid Data Dump =============")
	bool bRaidsFound = false
	int i = 0
	while(i < ActiveRaids.Length)
		if(ActiveRaids[i].kTargetWorkshopRef != None)
			bRaidsFound = true
			ModTraceCustom(sConquerorLog, "============= Raid Entry for " + ActiveRaids[i].kTargetWorkshopRef + " =============")
			ModTraceCustom(sConquerorLog, "bRaidSlotAvailable: " + ActiveRaids[i].bRaidSlotAvailable)	
			ModTraceCustom(sConquerorLog, "iReserveID: " + ActiveRaids[i].iReserveID)
			ModTraceCustom(sConquerorLog, "iCaptureType: " + ActiveRaids[i].iCaptureType)
			ModTraceCustom(sConquerorLog, "iRaidResult: " + ActiveRaids[i].iRaidResult)
			ModTraceCustom(sConquerorLog, "AttackingFactionData: " + ActiveRaids[i].AttackingFactionData)
			ModTraceCustom(sConquerorLog, "DefendingFactionData: " + ActiveRaids[i].DefendingFactionData)
			ModTraceCustom(sConquerorLog, "kTargetWorkshopRef: " + ActiveRaids[i].kTargetWorkshopRef)
			ModTraceCustom(sConquerorLog, "bRaidConfigured: " + ActiveRaids[i].bRaidConfigured)
			ModTraceCustom(sConquerorLog, "bRaidStarted: " + ActiveRaids[i].bRaidStarted)
			ModTraceCustom(sConquerorLog, "bRaidCompleted: " + ActiveRaids[i].bRaidCompleted)
			ModTraceCustom(sConquerorLog, "fTimeQueued: " + ActiveRaids[i].fTimeQueued)
			ModTraceCustom(sConquerorLog, "DefendingNPCs: " + ActiveRaids[i].DefendingNPCs)
			
			ModTraceCustom(sConquerorLog, "fAttackerForceValue: " + ActiveRaids[i].fAttackerForceValue)
			ModTraceCustom(sConquerorLog, "iStartingAttackers: " + ActiveRaids[i].iStartingAttackers)
			ModTraceCustom(sConquerorLog, "fDefenderForceValue: " + ActiveRaids[i].fDefenderForceValue)
			ModTraceCustom(sConquerorLog, "iStartingDefenders: " + ActiveRaids[i].iStartingDefenders)
		endif
		
		i += 1
	endWhile
	
	if( ! bRaidsFound)
		ModTraceCustom(sConquerorLog, "No Raid Entries Found")
	endif
	
	ModTraceCustom(sConquerorLog, "============= End Raid Data Dump =============")
EndFunction

Function DumpOutpostDataStore(WorkshopScript akWorkshopRef)
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	ModTraceCustom(sConquerorLog, "============= Starting Outpost Data Dump [" + akWorkshopRef + "] =============")
	ModTraceCustom(sConquerorLog, "iWarriorCount: " + thisDataStore.iWarriorCount)
	ModTraceCustom(sConquerorLog, "iGuardCount: " + thisDataStore.iGuardCount)
	ModTraceCustom(sConquerorLog, "iWorkerCount: " + thisDataStore.iWorkerCount)
	ModTraceCustom(sConquerorLog, "iPatrolCount: " + thisDataStore.iPatrolCount)
	ModTraceCustom(sConquerorLog, "iSupplierCount: " + thisDataStore.iSupplierCount)
	ModTraceCustom(sConquerorLog, "iCaptiveCount: " + thisDataStore.iCaptiveCount)
	ModTraceCustom(sConquerorLog, "iCivilianCount: " + thisDataStore.iCivilianCount)
	ModTraceCustom(sConquerorLog, "iLeaderCount: " + thisDataStore.iLeaderCount)
	ModTraceCustom(sConquerorLog, "fControlGenerated: " + thisDataStore.fControlGenerated)
	ModTraceCustom(sConquerorLog, "fControlNeeds: " + thisDataStore.fControlNeeds)
	ModTraceCustom(sConquerorLog, "fMoraleGenerated: " + thisDataStore.fMoraleGenerated)
	ModTraceCustom(sConquerorLog, "iMoraleBonus: " + thisDataStore.iMoraleBonus)
	ModTraceCustom(sConquerorLog, "iWorkshopID: " + thisDataStore.iWorkshopID)
	ModTraceCustom(sConquerorLog, "SpecialUnitCounts: " + thisDataStore.SpecialUnitCounts)
	ModTraceCustom(sConquerorLog, "VirtualUnits: " + thisDataStore.VirtualUnits)
	ModTraceCustom(sConquerorLog, "iRankedWarriorCounts: " + thisDataStore.iRankedWarriorCounts)
	ModTraceCustom(sConquerorLog, "bPlayerOperated: " + thisDataStore.bPlayerOperated)
	ModTraceCustom(sConquerorLog, "ControllingFaction: " + thisDataStore.ControllingFaction)
	ModTraceCustom(sConquerorLog, "ControllingFactionOverrides: " + thisDataStore.ControllingFactionOverrides)
	ModTraceCustom(sConquerorLog, "kFactionNameHolderRef: " + thisDataStore.kFactionNameHolderRef)
	ModTraceCustom(sConquerorLog, "bFactionNameHolderIsTemporary: " + thisDataStore.bFactionNameHolderIsTemporary)
	ModTraceCustom(sConquerorLog, "VassalToFaction: " + thisDataStore.VassalToFaction)
	ModTraceCustom(sConquerorLog, "bSettlersAreCaptives: " + thisDataStore.bSettlersAreCaptives)
	
	ModTraceCustom(sConquerorLog, "============= End Outpost Data Dump [" + akWorkshopRef + "] =============")
EndFunction


Function DumpAllDataByVariable(String asVarName)
	ModTraceCustom(sConquerorLog, "============= Dumping [" + asVarName + "] for all settlements =============")
	
	int i = 0
	while(i < OutpostDataStores.Length)
		ModTraceCustom(sConquerorLog, WorkshopParent.GetWorkshop(OutpostDataStores[i].iWorkshopID) + "." + asVarName + ": " + OutpostDataStores[i].GetPropertyValue(asVarName))
		
		i += 1
	endWhile
	
	ModTraceCustom(sConquerorLog, "============= End Dump of [" + asVarName + "] =============")
EndFunction



Function UpdateSpecialPlots()
	int i = SpecialPlotAlias.GetCount()
	while(i > 0)
		int iPlotIndex = i - 1
		SimSettlements:SimPlot kPlotRef = SpecialPlotAlias.GetAt(iPlotIndex) as SimSettlements:SimPlot
		
		if(kPlotRef && kPlotRef.bObjectExists)
			ConfigurePlotSpecialType(kPlotRef)
		else
			SpecialPlotAlias.RemoveRef(kPlotRef)
		endif
		
		
		i -= 1
	endWhile
EndFunction


Function ConfigurePlotSpecialType(SimSettlements:SimPlot akPlotRef, Bool abClearAll = false)
	WorkshopScript kWorkshopRef = akPlotRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if(abClearAll || ! akPlotRef.isActive || akPlotRef.CurrentLevelSubPlan == None || akPlotRef.CurrentLevelSubPlan.PlotTypeOverride == None)
		akPlotRef.SetLocRefType(kWorkshopRef.myLocation, None)
		akPlotRef.ClearFromOldLocations()
		return
	endif
	
	Keyword thisPlotTypeOverride = akPlotRef.CurrentLevelSubPlan.PlotTypeOverride
	Int iPlotLevel = akPlotRef.CurrentLevel
		
	int i = 0
	while(i < SpecialBuildingTypes.Length)			
		if(thisPlotTypeOverride == SpecialBuildingTypes[i].PlotTypeOverrideKeyword)
			SpecialPlotAlias.AddRef(akPlotRef) ; Make sure this is in our Alias - TODO: Switch SpecialPlotAlias to use an EventGrabber system instead since we already have loc ref types configured
			
			if(iPlotLevel == 3)
				akPlotRef.SetLocRefType(kWorkshopRef.myLocation, SpecialBuildingTypes[i].L3RefType)
			elseif(iPlotLevel == 2)
				akPlotRef.SetLocRefType(kWorkshopRef.myLocation, SpecialBuildingTypes[i].L2RefType)
			elseif(iPlotLevel == 1)
				akPlotRef.SetLocRefType(kWorkshopRef.myLocation, SpecialBuildingTypes[i].L1RefType)
			endif
		endif
		
		i += 1
	endWhile
	
	if(thisPlotTypeOverride == SoldierManager.PlotType_TrainingYard)
		if(SoldierManager.GetWorkshopTrainingYardLevel(kWorkshopRef) < iPlotLevel)
			 ; Newly added training yard - tag everyone has starting training right now
			if(iPlotLevel == 1)
				Actor[] kActors = GetWorkshopActors(kWorkshopRef)
				i = 0
				while(i < kActors.Length)
					kActors[i].SetValue(SoldierManager.LastTrainedAV, Utility.GetCurrentGameTime())
					
					i += 1
				endWhile
			else
				; Process training at current level before we update, this will update training stamp as well
				SoldierManager.ProcessTrainingByWorkshop(kWorkshopRef)
			endif
		endif
	endif
	
	akPlotRef.ClearFromOldLocations()
EndFunction



Function ScoutSettlement(ObjectReference akWorkshopRef)
	akWorkshopRef.AddKeyword(PlayerKnowsSettlement) ; Flag it as a potential raid target
	
	WorkshopScript thisWorkshop = akWorkshopRef as WorkshopScript
	if(thisWorkshop && thisWorkshop.myMapMarker != None && ! thisWorkshop.myMapMarker.IsMapMarkerVisible())
		; TODO: Add settings to allow players to disable the message and map marker functionality
		ScoutedSettlement.Show()
		thisWorkshop.myMapMarker.AddToMap(false)
	endif
EndFunction


Bool Function CanPlayerStartAssaultFromHere(WorkshopScript akOriginWorkshopRef)
	iAvailableWarriorsForCurrentOutpostFaction = 0
	iAvailableRank1Warriors = 0
	bAlternateMainOutpostsAvailableForCurrentOutpostFaction = false
	bOutpostTargetsAvailableForCurrentOutpost = false
	bVassalTargetsAvailableForCurrentOutpost = false
	
	gRaidMenu_NoAttackMenu_Error.SetValue(0.0)
	gRaidMenu_NoAttackMenu_NoTargets.SetValue(0.0)
	gRaidMenu_NoAttackMenu_NotEnoughSoldiers.SetValue(0.0)
	gRaidMenu_NoAttackMenu_NotEnoughWarriors.SetValue(0.0)
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akOriginWorkshopRef)
	
	if( ! akOriginWorkshopRef || ! akOriginWorkshopRef.OwnedByPlayer || thisFactionDataStore.Outposts.Find(akOriginWorkshopRef) < 0)
		gRaidMenu_NoAttackMenu_Error.SetValue(1.0)
		return false
	endif
	
	; Calculate that there are targets
	CheckForTargets(akOriginWorkshopRef)
	
	if( ! bAlternateMainOutpostsAvailableForCurrentOutpostFaction && ! bOutpostTargetsAvailableForCurrentOutpost && ! bVassalTargetsAvailableForCurrentOutpost)
		gRaidMenu_NoAttackMenu_NoTargets.SetValue(1.0)
	
		return false
	endif
	
	CountWarriorsForCurrentOutpostFaction(akOriginWorkshopRef, abDetailedCountsNeeded = false)
	iLastKnownPersonalGuardCount = 0
	int iActiveSquadIndex = SquadManager.iActiveSquadIndex
	if(SquadManager.SquadFactionControlData[iActiveSquadIndex] == thisFactionDataStore.FactionControlDataForm)
		iLastKnownPersonalGuardCount = SquadManager.Squads[iActiveSquadIndex].GetCount()
	endIf
	
	Int iMinAttackersNeeded = GetMinAttackersNeeded(akOriginWorkshopRef)
	
	if(iAvailableWarriorsForCurrentOutpostFaction + iLastKnownPersonalGuardCount >= iMinAttackersNeeded)
		return true
	else
		if((thisFactionDataStore.iGuardCount + thisFactionDataStore.iWorkerCount + thisFactionDataStore.iPatrolCount + iAvailableWarriorsForCurrentOutpostFaction + iLastKnownPersonalGuardCount) >= iMinAttackersNeeded)
			gRaidMenu_NoAttackMenu_NotEnoughWarriors.SetValue(1.0) ; Specifically we don't have enough warriors
			
			if( ! bExplanationShown_WarriorsNeededToAttack)
				bExplanationShown_WarriorsNeededToAttack = true
				
				ConquerorUnlockSound.Play(PlayerRef)
				Explanation_WarriorsNeededToAttack.Show()
			endif
		else
			gRaidMenu_NoAttackMenu_NotEnoughSoldiers.SetValue(1.0)
		endif
		
		return false
	endif
EndFunction


Function CountWarriorsForCurrentOutpostFaction(WorkshopScript akOriginWorkshopRef, Bool abDetailedCountsNeeded = true)
	iAvailableWarriorsForCurrentOutpostFaction = 0
	; Calculate that they have enough warriors for the faction controlling this workshop
	SimSettlements:FactionControlData MatchFaction = GetFactionControlData(akOriginWorkshopRef)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(MatchFaction)
	
	iRank1_Available = 0
	iRank1_Sending = 0
	iRank2_Available = 0
	iRank2_Sending = 0
	iRank3_Available = 0
	iRank3_Sending = 0
	iRank4_Available = 0
	iRank4_Sending = 0
	iRank5_Available = 0
	iRank5_Sending = 0	
	bSpecialUnitsAvailable = false
	iSpecialUnits_Sending = 0
	iSpecialUnitsAvailable = new Int[0]
	iSpecialUnitsRequested = new Int[0]
	iSpecialUnitsInPersonGuards = new Int[0]
	
	if(MatchFaction.SpecialUnits != None)
		iSpecialUnitsAvailable = new Int[MatchFaction.SpecialUnits.Length]
		iSpecialUnitsRequested = new Int[MatchFaction.SpecialUnits.Length]
		iSpecialUnitsInPersonGuards = new Int[MatchFaction.SpecialUnits.Length]
	endif
	
	if( ! MatchFaction)
		return
	else
		iAvailableWarriorsForCurrentOutpostFaction = thisFactionDataStore.iWarriorCount
		iAvailableRank1Warriors = thisFactionDataStore.iRankedSoldierCounts[0]
		iRank1_Available = thisFactionDataStore.iRankedSoldierCounts[0]
		iRank2_Available = thisFactionDataStore.iRankedSoldierCounts[1]
		iRank3_Available = thisFactionDataStore.iRankedSoldierCounts[2]
		iRank4_Available = thisFactionDataStore.iRankedSoldierCounts[3]
		iRank5_Available = thisFactionDataStore.iRankedSoldierCounts[4]
		
		int j = 0
		while(j < MatchFaction.SpecialUnits.Length && (abDetailedCountsNeeded || ! bSpecialUnitsAvailable))
			; Datastored special unit counts are not necessarily in order
			int index = thisFactionDataStore.SpecialUnitCounts.FindStruct("UnitData", MatchFaction.SpecialUnits[j])
			
			if(index >= 0 && thisFactionDataStore.SpecialUnitCounts[index].iCount > 0)
				bSpecialUnitsAvailable = true
				
				if(abDetailedCountsNeeded)
					iSpecialUnitsAvailable[j] = thisFactionDataStore.SpecialUnitCounts[index].iCount
				endif
			endif
			
			j += 1
		endWhile
		
		j = 0
		RefCollectionAlias PersonalGuards = SquadManager.Squads[SquadManager.iActiveSquadIndex]
		while(j < PersonalGuards.GetCount())
			Actor thisActor = PersonalGuards.GetAt(j) as Actor
			ActorBase thisGuardType = thisActor.GetActorBase()
			
			int k = 0
			while(k < MatchFaction.SpecialUnits.Length)
				if(thisGuardType == MatchFaction.SpecialUnits[k].UnitForm)
					iSpecialUnitsInPersonGuards[k] += 1
				endIf
				
				k += 1
			endWhile
				
			j += 1
		endWhile
	endif
	
	if(iRank5_Available > 0)
		iHighestRankReached = 5
	elseif(iRank4_Available > 0)
		iHighestRankReached = 4
	elseif(iRank3_Available > 0)
		iHighestRankReached = 3
	elseif(iRank2_Available > 0)	
		iHighestRankReached = 2
	else
		iHighestRankReached = 1
	endif
EndFunction


Function CheckForTargets(WorkshopScript akOriginWorkshopRef)
	if(akOriginWorkshopRef == None || akOriginWorkshopRef.GetFormID() == 0x00000000)
		return
	endif
	
	bAlternateMainOutpostsAvailableForCurrentOutpostFaction = false
	bOutpostTargetsAvailableForCurrentOutpost = false
	bVassalTargetsAvailableForCurrentOutpost = false
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akOriginWorkshopRef.GetWorkshopID())
	
	if( ! thisDataStore)
		return
	endif
	
	SimSettlements:FactionControlData AttackingFactionData = thisDataStore.ControllingFactionOverrides
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(AttackingFactionData)
	if(thisFactionDataStore.Outposts.Find(akOriginWorkshopRef) < 0)
		return
	endif
	
	WorkshopScript[] kWorkshops = WorkshopFramework:WorkshopFunctions.GetSettlements(abIncludeOutposts = true, abIncludeVassals = true, abIncludeVirtual = false, abIncludeHelpers = false)

	int i = 0
	int iAvailable = 0
	while(i < kWorkshops.Length && ( ! bAlternateMainOutpostsAvailableForCurrentOutpostFaction || ! bOutpostTargetsAvailableForCurrentOutpost || ! bVassalTargetsAvailableForCurrentOutpost))
		if(kWorkshops[i] != akOriginWorkshopRef)
			thisDataStore = GetOutpostDataStore(kWorkshops[i].GetWorkshopID())
			
			if(thisFactionDataStore.Outposts.Find(kWorkshops[i]) >= 0 && thisDataStore.ControllingFactionOverrides.FactionForm == AttackingFactionData.FactionForm)
				bAlternateMainOutpostsAvailableForCurrentOutpostFaction = true
			endif
			
			;Debug.Trace("Scouting Report for " + kWorkshops[i] + ": Map Marker Found? " + bFoundMapMarker + ", Player Seen? " + bPlayerHasSeen + ", Player Knows? " + bPlayerKnowsOfSettlement)
			
			if(thisFactionDataStore.Outposts.Find(kWorkshops[i]) < 0 || thisDataStore.ControllingFactionOverrides.FactionForm != AttackingFactionData.FactionForm)
				;Debug.Trace("Distance from " + akOriginWorkshopRef + " to workshop " + kWorkshops[i] + ": " + akOriginWorkshopRef.GetDistance(kWorkshops[i]))
				;Debug.Trace("Max Outpost Attack Distance: " + GetMaxOutpostAttackDistance(akOriginWorkshopRef))
				
				Bool bFoundMapMarker = (kWorkshops[i].myMapMarker != None)
				Bool bPlayerHasSeen = false
				
				if(kWorkshops[i].myMapMarker)
					bPlayerHasSeen = kWorkshops[i].myMapMarker.IsMapMarkerVisible()
				endif
				
				Bool bPlayerKnowsOfSettlement = kWorkshops[i].HasKeyword(PlayerKnowsSettlement)
				
				if(IsSettlementInRangeForAttack(kWorkshops[i], akOriginWorkshopRef) && ((bFoundMapMarker && bPlayerHasSeen) || bPlayerKnowsOfSettlement))
					bOutpostTargetsAvailableForCurrentOutpost = true
					
					if(thisFactionDataStore.Vassals.Find(kWorkshops[i]) < 0 && kWorkshops[i].GetBaseValue(PopulationAV) > 0)
						bVassalTargetsAvailableForCurrentOutpost = true
					endif					
				endif
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Bool Function IsSettlementInRangeForAttack(ObjectReference akTarget, WorkshopScript akOriginWorkshopRef)
	ObjectReference akOrigin = akOriginWorkshopRef
	; Check if this is Mech Lair
	if(Game.IsPluginInstalled("DLCRobot.esm"))
		WorkshopScript DLC01Lair = Game.GetFormFromFile(0x00000E4C, "DLCRobot.esm") as WorkshopScript
		
		if(akOriginWorkshopRef == DLC01Lair)
			akOrigin = akOriginWorkshopRef.myMapMarker
		endif
	endif
	
	if(Game.IsPluginInstalled("DLCworkshop03.esm"))
		WorkshopScript DLC06Vault = Game.GetFormFromFile(0x00000FEF, "DLCworkshop03.esm") as WorkshopScript
		
		if(akOriginWorkshopRef == DLC06Vault)
			akOrigin = akOriginWorkshopRef.myMapMarker
		endif
	endif
	
	if(akOrigin.GetDistance(akTarget) < GetMaxOutpostAttackDistance(akOriginWorkshopRef) || akTarget.GetWorldspace() != akOriginWorkshopRef.GetWorldspace())
		return true
	endif
	
	return false
EndFunction


Function PrepareRaidOptions(WorkshopScript akOriginWorkshopRef, Int aiCaptureType)
	if(akOriginWorkshopRef == None || akOriginWorkshopRef.GetFormID() == 0x00000000)
		return
	endif
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akOriginWorkshopRef.GetWorkshopID())
		
	if( ! thisDataStore)
		return
	endif
	
	SimSettlements:FactionControlData AttackingFactionData = thisDataStore.ControllingFactionOverrides
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(AttackingFactionData)
	
	if(thisFactionDataStore.Outposts.Find(akOriginWorkshopRef) < 0)
		return
	endif
		
	; Loop through and prepare which workshops can be raided
	WorkshopScript[] kWorkshops = WorkshopParent.Workshops
	
	int i = 0
	int iAvailable = 0
	while(i < kWorkshops.Length)
		if(kWorkshops[i] == akOriginWorkshopRef)
			kWorkshops[i].AddKeyword(ExcludeRaidTargetKeyword)
		else
			thisDataStore = GetOutpostDataStore(kWorkshops[i].GetWorkshopID())
			
			if(aiCaptureType == iCaptureType_MainBase) ; Only offer existing outposts
				if(thisFactionDataStore.Outposts.Find(kWorkshops[i]) < 0 || thisDataStore.ControllingFactionOverrides != AttackingFactionData)
					kWorkshops[i].AddKeyword(ExcludeRaidTargetKeyword)
				endif
			else
				if((thisFactionDataStore.Outposts.Find(kWorkshops[i]) >= 0 && (thisDataStore.ControllingFactionOverrides.FactionForm == AttackingFactionData.FactionForm || thisDataStore.bPlayerOperated || aiCaptureType == iCaptureType_Vassal)) || (aiCaptureType == iCaptureType_Vassal && thisFactionDataStore.Vassals.Find(kWorkshops[i]) >= 0 && (thisDataStore.ControllingFactionOverrides.FactionForm == AttackingFactionData.FactionForm || thisDataStore.bPlayerOperated)) || ( ! thisDataStore.bAllowAssaultingUnscoutedLocations && ( ! kWorkshops[i].myMapMarker || ! kWorkshops[i].myMapMarker.IsMapMarkerVisible()) && ! kWorkshops[i].HasKeyword(PlayerKnowsSettlement)) || (aiCaptureType == iCaptureType_Vassal && ! IsSettlementInRangeForAttack(kWorkshops[i], akOriginWorkshopRef)))
					kWorkshops[i].AddKeyword(ExcludeRaidTargetKeyword)
				else
					kWorkshops[i].RemoveKeyword(ExcludeRaidTargetKeyword)
					iAvailable += 1
				endif
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function ClearRaidOptionFlags()
	WorkshopScript[] kWorkshops = WorkshopParent.Workshops
	
	; Clear our temporary keyword
	int i = 0
	while(i < kWorkshops.Length)
		kWorkshops[i].RemoveKeyword(ExcludeRaidTargetKeyword)
		
		i += 1
	endWhile
EndFunction


Function ClearFinishedAssaults()
	; Check if our previous is still running
	int i = ActiveAssaults.Length
	
	while(i > 0)
		int iActiveAssaultIndex = i - 1
		Quest kQuestRef = AssaultManager.FindAssaultQuest(ActiveAssaults[iActiveAssaultIndex].iReserveID)
	
		; Check if raid has started and maybe didn't get cleaned up yet
		if(ActiveAssaults[iActiveAssaultIndex].kTargetWorkshopRef == None || ((ActiveAssaults[iActiveAssaultIndex].bRaidStarted || ActiveAssaults[iActiveAssaultIndex].bRaidCanceled) && ( ! kQuestRef || ! kQuestRef.IsRunning())))
			ClearActiveAssault(iActiveAssaultIndex)
		endif
		
		i -= 1
	endWhile
	
	; Check for raiding parties that weren't correctly sent home due to bugs in previous versions
	i = 0
	while(i < RaidingParties.Length)
		if(RaidingParties[i].GetCount() > 0)
			int iAssaultIndex = ActiveAssaults.FindStruct("RaidingParty", RaidingParties[i])
			
			if(iAssaultIndex < 0)
				ReturnRaidingPartyHome(RaidingParties[i])
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function ClearFinishedRaids()
	; Check if our previous is still running
	int i = ActiveRaids.Length
	
	while(i > 0)
		int iActiveRaidIndex = i - 1
		Quest kQuestRef = AssaultManager.FindAssaultQuest(ActiveRaids[iActiveRaidIndex].iReserveID)
	
		; Check if raid has started and maybe didn't get cleaned up yet
		if(ActiveRaids[iActiveRaidIndex].kTargetWorkshopRef == None || (ActiveRaids[iActiveRaidIndex].bRaidStarted && ( ! kQuestRef || ! kQuestRef.IsRunning())))
			ClearActiveRaid(iActiveRaidIndex)
		endif
		
		i -= 1
	endWhile
EndFunction


; Returns our ActiveAssault index
Int Function StartAssault(WorkshopScript akOriginWorkshopRef, Location akTargetLocation, int aiCaptureType, SimSettlements:FactionControlData aSpecificDefenders = None, Int aiSpecificDefenderCount = -1)
	int i = 0
	; Player should not be in the default settlement factions
	while(i < SettlementFriendFactions.Length)
		PlayerRef.RemoveFromFaction(SettlementFriendFactions[i])
		
		i += 1
	endWhile
	
	; Make sure all events are correctly registered
	RegisterForCustomEvent(AssaultManager, "AssaultStarted")
	RegisterForCustomEvent(AssaultManager, "AssaultCompleted")
	RegisterForCustomEvent(AssaultManager, "AssaultStopped")
	RegisterForCustomEvent(ControlManager, "SettlementControlled")
	; TODO: Long-term, we need to support more than just settlement locations
	WorkshopScript targetWorkshop = WorkshopParent.GetWorkshopFromLocation(akTargetLocation)
	
	if( ! targetWorkshop)
		return -1
	endif
	
	if(ActiveAssaults.Length >= iMaxSimultaneousActiveAssaults)
		; Check if we cleared out enough old ones, otherwise return fail
		if(CountActiveAssaults() >= iMaxSimultaneousActiveAssaults)
			TooManyRaidsRunning.Show()
			return -1
		endif
	endif	
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akOriginWorkshopRef.GetWorkshopID())
	SimSettlements:FactionControlData attackingFactionData = thisDataStore.ControllingFactionOverrides
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(attackingFactionData)
	int iFactionType = attackingFactionData.iFactionType
	int iWorkshopID = targetWorkshop.GetWorkshopID()
	SimSettlements:FactionControlData CurrentFactionControl = (AutoBuildParent.WorkshopDataStore[targetWorkshop.GetWorkshopID()] as AutoBuilder:DynamicDataStore).ControllingFactionOverrides
	
	Int iSettlementDefenderIndex = -1
	
	if(CurrentFactionControl != None)
		; Check for guards
		int[] iNPCTypes = new Int[1]
		iNPCTypes[0] = iNPCType_Guard
		
		Actor[] ExistingGuardRefs = GetWorkshopActors(targetWorkshop, iNPCTypes)
		
		if(ExistingGuardRefs.Length > 0)
			; Find an empty defender party so we can stash them and send the party as part of other defenders
			i = 0
			
			while(i < SettlementDefenders.Length && iSettlementDefenderIndex <= 0)
				if(SettlementDefenders[i].GetCount() == 0)
					iSettlementDefenderIndex = i
					
					int j = 0
					while(j < ExistingGuardRefs.Length)
						SettlementDefenders[iSettlementDefenderIndex].AddRef(ExistingGuardRefs[j])					
						
						j += 1
					endWhile
				endif
				
				i += 1
			endWhile
		endif
	endif
	
	if(aSpecificDefenders == None)
		; Check for an existing controlling faction		
		aSpecificDefenders = CurrentFactionControl
		
		if(aSpecificDefenders != None && aSpecificDefenders.FactionForm == attackingFactionData.FactionForm)
			if(thisFactionDataStore.Outposts.Find(targetWorkshop) >= 0)
				return -1 ; While we will allow converting vassals into workshops, we don't want to have outposts fighting among the same faction
			endif
			
			; Don't make defenders the same as the attackers or this will force this into a defend quest
			aSpecificDefenders == None
		endif
	elseif(iSettlementDefenderIndex >= 0)
		; Override specific defenders with this faction
		aSpecificDefenders = CurrentFactionControl
	endif
	
	
	; Make a save here so the player can roll back if something gets stuck (that won't be a concern long term when we solve all of the corner cases)
	Game.RequestAutoSave() ; TODO: Offer setting to allow this to be a hard save instead of an auto
	
	int iAssaultType = AssaultManager.iType_Attack_Wipeout
	
	if(aiCaptureType == iCaptureType_Vassal || aiCaptureType == iCaptureType_Enslave)
		iAssaultType = AssaultManager.iType_Attack_Subdue
	endif
	
	int iReserveID = AssaultManager.SetupNewAssault(akTargetLocation, iAssaultType)
	
	if(iReserveID < 0)
		return -1
	else
		; Double-check our special plots to ensure the player gets the expected benefits
		UpdateSpecialPlots()
		
		; Prep assault
		Quest kQuestRef = AssaultManager.FindAssaultQuest(iReserveID)
		kQuestRef.CancelTimer(100) ; Prevent auto startup as we need the player to configure the attackers
		AssaultManager.SetupAutoCompleteRules(iReserveID, afAutoEndTime = 24.0, abAutoCalculateVictor = false)
		
		Bool bSettlersAreDefenders = true
		Bool bRobotsAreDefenders = true
		if(iFactionType == iFactionType_Liberator && (aSpecificDefenders == None || aSpecificDefenders.iFactionType == iFactionType_Conqueror))
			int iCurrentSettlers = targetWorkshop.GetValue(PopulationAV) as Int
			if(iCurrentSettlers < 3)
				int iSpawnMe = Utility.RandomInt(3, 5)
				int x = 0
				
				while(x < iSpawnMe)
					WorkshopNPCScript thisNPC = RecruitmentManager.CreateSettler(targetWorkshop, None)
					
					thisNPC.MoveTo(thisNPC, Utility.RandomFloat(-32.0, 32), Utility.RandomFloat(-32.0, 32), 16.0)
					
					x += 1
				endWhile
			endif
		
			bSettlersAreDefenders = false
		endif
		
		AssaultManager.SetupOptionsV2(iReserveID, abSettlersAreDefenders = bSettlersAreDefenders, abRobotsAreDefenders = bRobotsAreDefenders, abAutoStartAssaultOnLoad = false, abAlwaysSubdueUniques = false, abGuardsKillableEvenOnSubdue = true, abForceAttackersKillable = true) ; Make sure our guys are mortal
		
		; TODO: Make defender count a function, we should have things to influence this - for example, our Spymaster character could reduce the number of defenders a settlement will have when attacks originate from the settlement she is leading - once we do, use this in the TriggerAITakeover function as well
		int iDefenderCount = aiSpecificDefenderCount
		
		if(iDefenderCount < 0)
			iDefenderCount = iMinAddedDefenders
			
			iDefenderCount += thisFactionDataStore.Outposts.Length + thisFactionDataStore.Vassals.Length
		endif		
		
		if(iDefenderCount > iMaxAddedDefenders)
			iDefenderCount = iMaxAddedDefenders
		endif	
		
		; Add our modifier after max to ensure player notices difference late game
		iDefenderCount += thisDataStore.iAssaultDefenderCountModifier

		if( ! bSettlersAreDefenders) 
			; 4.2.0 - Changed this to check for bSettlersAreDefenders since other situations can impact this beyond just liberator status of attackers
			; 4.0.4 - Add 50% more defenders for liberators since they don't have to fight civilians - we may adjust this number in the future
			iDefenderCount += Math.Floor(iDefenderCount/2)
		endif
		
		if(iSettlementDefenderIndex >= 0)
			; Count the starting guards as part of this
			iDefenderCount -= SettlementDefenders[iSettlementDefenderIndex].GetCount()
			
			if(iDefenderCount < 0)
				iDefenderCount = 0
			endif
		endif
		
		Faction DefendingFaction = None
		ActorBase DefendingUnit = None
		
		if( ! aSpecificDefenders)
			aSpecificDefenders = PickEnemyFactionForAttack(thisDataStore.ControllingFactionOverrides, targetWorkshop, abChoosingDefender = true)
		endif
		
		DefendingFaction = aSpecificDefenders.FactionForm
		DefendingUnit = GetCityGuards(targetWorkshop, aSpecificDefenders)
					
		if(DefendingUnit == None)
			; Grab a default unit
			if(iFactionType == iFactionType_Conqueror)
				DefendingUnit = GetCityGuards(targetWorkshop, ConquerorDefaultEnemyFactionData)
			elseif(iFactionType == iFactionType_Liberator)
				DefendingUnit = GetCityGuards(targetWorkshop, LiberatorDefaultEnemyFactionData)
			endif
		endif
		
		RefCollectionAlias PreplacedDefenders = None
		if(iSettlementDefenderIndex >= 0)
			PreplacedDefenders = SettlementDefenders[iSettlementDefenderIndex]
			
			AssaultManager.SetupDefenders(iReserveID, DefendingFaction, DefendingUnit, iDefenderCount, aOtherDefenders = PreplacedDefenders)
		else
			AssaultManager.SetupDefenders(iReserveID, DefendingFaction, DefendingUnit, iDefenderCount)
		endif
		
		;Debug.MessageBox("Assault ready. Storing details in ActiveAssaults array.")
		
		int iActiveAssaultIndex = RecordActiveAssault(iReserveID, aiCaptureType, targetWorkshop, akOriginWorkshopRef, thisDataStore.ControllingFactionOverrides, aSpecificDefenders, aPreplacedDefenders = PreplacedDefenders)
		
		if(iFactionType == iFactionType_Liberator)
			; 4.0.4 - Start settlers as held captive by the enemy
			if(aSpecificDefenders.iFactionType == iFactionType_Conqueror)
				BoundAllSettlers(targetWorkshop, aSpecificDefenders)
			endif
			
			; Setup the settlement as controlled by the enemy so they will have appropriate guards created by SS
			if( ! targetWorkshop.OwnedByPlayer && (AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ControllingFaction == None && (AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).VassalToFaction == None)
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ControllingFaction = aSpecificDefenders.FactionForm
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ControllingFactionOverrides = aSpecificDefenders
			endif
		endif
		
		; Fire AssaultPlanned event - this will give other mods (and our raider gang quest) a chance to intercept and override the default settings we configured
		Var[] kArgs = new Var[2]
		kArgs[0] = iReserveID
		kArgs[1] = iActiveAssaultIndex
		
		SendCustomEvent("AssaultPlanned", kArgs)
		
		return iActiveAssaultIndex
	endif
EndFunction

; 4.0.4
Function BoundAllSettlers(WorkshopScript akWorkshopRef, SimSettlements:FactionControlData aControllingFaction = None)
	if( ! aControllingFaction)
		aControllingFaction = GetFactionControlData(akWorkshopRef)
	endif
	
	RegisterForRemoteEvent(akWorkshopRef, "OnCellLoad")
	
	Int[] iSettlerTypes = new Int[0]
	
	iSettlerTypes.Add(iNPCType_Captive)
	iSettlerTypes.Add(iNPCType_Civilian)
	iSettlerTypes.Add(iNPCType_Settler)
	
	Actor[] Settlers = GetWorkshopActors(akWorkshopRef, iSettlerTypes)
	
	int i = 0
	while(i < Settlers.Length)
		if( ! Settlers[i].IsInFaction(PlayableFaction) && ! Settlers[i].IsInFaction(aControllingFaction.FactionForm))
			BoundSettlers.AddRef(Settlers[i])
			
			Race thisRace = Settlers[i].GetRace()
			
			if(thisRace == HumanRace || thisRace == GhoulRace)
				ModTraceCustom(sConquerorLog, "Binding " + Settlers[i])
				BindNPC(Settlers[i])
			endif
						
			if(akWorkshopRef.SettlementOwnershipFaction != None)
				Settlers[i].AddToFaction(PlayerFriendFaction)
				Settlers[i].AddToFaction(PlayableFaction)
				
				Settlers[i].RemoveFromFaction(akWorkshopRef.SettlementOwnershipFaction)
				Settlers[i].RemoveFromFaction(WorkshopNPCFaction)				
				Settlers[i].SetCrimeFaction(None)
				Settlers[i].SetFactionOwner(None)
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function UnbindAllSettlers(WorkshopScript akWorkshopRef, Bool abRemainCaptives = false)
	int i = BoundSettlers.GetCount()
	while(i > 0)
		int iIndex = i - 1
		Actor thisActor = BoundSettlers.GetAt(iIndex) as Actor
		if(thisActor.GetLinkedRef(WorkshopItemKeyword) == akWorkshopRef)
			UnbindNPC(thisActor)
			
			if( ! abRemainCaptives)
				thisActor.AddToFaction(MinRadiantDialogueThankful)
			endif
			
			thisActor.AddToFaction(WorkshopNPCFaction)
			thisActor.RemoveFromFaction(PlayerFriendFaction)
			thisActor.RemoveFromFaction(PlayableFaction)
			thisActor.RemoveKeyword(WorkshopPlusActivationOverride)
			
			WorkshopNPCScript asWorkshopNPC = thisActor as WorkshopNPCScript
			if(akWorkshopRef.SettlementOwnershipFaction && akWorkshopRef.UseOwnershipFaction && ( ! asWorkshopNPC || asWorkshopNPC.bApplyWorkshopOwnerFaction))
				if(asWorkshopNPC && asWorkshopNPC.bCountsForPopulation)
					thisActor.SetCrimeFaction(akWorkshopRef.SettlementOwnershipFaction)
				else
					thisActor.SetFactionOwner(akWorkshopRef.SettlementOwnershipFaction)
				endif
			endif
		endif
		
		i -= 1
	endWhile
EndFunction

; 4.0.4
Function BindNPC(Actor akActorRef)	
	ObjectReference kBoundFurnitureRef = akActorRef.GetLinkedRef(LinkCustom01)
	if(kBoundFurnitureRef == None)
		kBoundFurnitureRef = akActorRef.PlaceAtMe(BoundFurnitureForm, abDeleteWhenAble = false)
		
		if(kBoundFurnitureRef)
			akActorRef.SetLinkedRef(kBoundFurnitureRef, LinkCustom01)
			
			if(akActorRef.Is3dLoaded())
				akActorRef.EvaluatePackage()
			endif
		endif
	else
		kBoundFurnitureRef.MoveTo(akActorRef)
		akActorRef.SnapIntoInteraction(kBoundFurnitureRef)
		akActorRef.EvaluatePackage()
	endif
endFunction

; 4.0.4
Function UnbindNPC(Actor akActorRef)
	BoundSettlers.RemoveRef(akActorRef)
	
	akActorRef.UnequipItem(SlaveCollarKeyword)
	akActorRef.RemoveItem(SlaveCollarKeyword)
			
	; Likely the NPCs will have been flagged as Captives, so let's clear that
	int iClassIndex = SoldierManager.GetClassIndexFromActor(akActorRef)
	if(iClassIndex == iNPCType_Captive)
		SoldierManager.ChangeNPCClass(akActorRef, iNPCType_Settler)
	endif
	
	ObjectReference kBoundFurnitureRef = akActorRef.GetLinkedRef(LinkCustom01)
	if(kBoundFurnitureRef)
		akActorRef.SetLinkedRef(None, LinkCustom01)
		
		kBoundFurnitureRef.Disable(false)
		kBoundFurnitureRef.Delete()
	endif
	
	if(akActorRef.Is3dLoaded())
		akActorRef.EvaluatePackage()
	endif
EndFunction


Int Function CountActiveAssaults(Bool abClearFinished = true)
	if(abClearFinished)
		ClearFinishedAssaults()
	endif
	
	int i = 0 
	int iActiveAssaults = 0
	while(i < ActiveAssaults.Length)
		if( ! ActiveAssaults[i].bRaidSlotAvailable)
			iActiveAssaults += 1
		endif
	
		i += 1
	endWhile
	
	return iActiveAssaults
EndFunction


Int Function CountActiveRaids(Bool abClearFinished = true)
	if(abClearFinished)
		ClearFinishedRaids()
	endif
	
	int i = 0 
	int iActiveRaids = 0
	while(i < ActiveRaids.Length)
		if( ! ActiveRaids[i].bRaidSlotAvailable)
			iActiveRaids += 1
		endif
	
		i += 1
	endWhile
	
	return iActiveRaids
EndFunction


ActorBase Function GetCityGuards(WorkshopScript akWorkshopRef, SimSettlements:FactionControlData aFactionControl, Bool abUseHeavy = false)
	AutoBuilder:DynamicDataStore thisDataStore = AutoBuildParent.GetDataStore(akWorkshopRef.GetWorkshopID())
	
	ActorBase[] GuardForms = aFactionControl.LightGuardForms
	
	if(abUseHeavy && aFactionControl.HeavyGuardForms != None && aFactionControl.HeavyGuardForms.Length > 0)
		GuardForms = aFactionControl.HeavyGuardForms
	endif
	
	ActorBase Guards = GuardForms[0]
	
	if(thisDataStore.iCityLevel > 0)
		int i = 0
		
		while(i <= thisDataStore.iCityLevel)
			if(GuardForms.Length > i)
				Guards = GuardForms[i]
			endif
			
			i += 1
		endWhile
	endif
	
	return Guards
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


Function ClearAliasesFromCorpses()
	; TODO - Find all corpses in the area and remove any applied rank refs
EndFunction


Location Function PresentSettlementRaidMenu(WorkshopScript akOriginOutpost, Int aiCaptureType)
	PrepareRaidOptions(akOriginOutpost, aiCaptureType)
	
	; TODO: Either make it so we can't raid Vassals we have guards/patrols at - or just eliminate raiding our own Vassals altogether and come up with another way to change between the two types
	Bool bExcludeZeroPopulation = (aiCaptureType == iCaptureType_Vassal || aiCaptureType == iCaptureType_Enslave)
	Bool bExcludeUnownedWorkshops = (aiCaptureType == iCaptureType_MainBase)
	Bool bPotentialVassalOnly = false ; Make this always false, our PrepareRaidOptions function will handle this - that way we can have special requirements on Vassals
	
	Message ConfirmLabel = SettlementConfirmLabel
	
	if(aiCaptureType == iCaptureType_MainBase)
		ConfirmLabel = NewHQConfirmLabel
	endif
	
	Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, ConfirmLabel, None, akExcludeKeywordList = ExcludeRaidTargetList, abExcludeZeroPopulation = bExcludeZeroPopulation, abOnlyOwnedWorkshops = bExcludeUnownedWorkshops, abTurnOffHeader = true, abOnlyPotentialVassalSettlements = bPotentialVassalOnly, abDisableReservedByQuests = false)
	
	ClearRaidOptionFlags()
	
	return ChosenLocation	
EndFunction



Bool Function PresentAttackerMenu(Int aiRaidIndex)
	if(aiRaidIndex >= ActiveAssaults.Length || ActiveAssaults[aiRaidIndex] == None || ActiveAssaults[aiRaidIndex].iReserveID == -1)
		String sMessage = "[OutpostManager] Failed to call PresentAttackerMenu on raid index " + aiRaidIndex + "."
		
		if(ActiveAssaults.Length > aiRaidIndex)
			sMessage += ActiveAssaults[aiRaidIndex]
		else
			sMessage += " ActiveAssaults array doesn't have that index used yet."
		endif
		
		ModTraceCustom(sConquerorLog, sMessage)
		
		return false
	endif
	
	WorkshopScript kStartingOutpost = ActiveAssaults[aiRaidIndex].kOriginWorkshopRef
	
	; Prepare attacker menu - ie. how many people are available
	CountWarriorsForCurrentOutpostFaction(kStartingOutpost, abDetailedCountsNeeded = bSpecialUnitsAvailable)
	
	if(iLastKnownPersonalGuardCount + iAvailableWarriorsForCurrentOutpostFaction < GetMinAttackersNeeded(kStartingOutpost))
		ModTraceCustom(sConquerorLog, "[OutpostManager] Only " + iAvailableWarriorsForCurrentOutpostFaction + " attackers available to make an attack from outpost " + kStartingOutpost + ", versus " + GetMinAttackersNeeded(kStartingOutpost) + " needed.")
		CancelAssault(aiRaidIndex)
		
		; This should not have been displayed - recalculate all of the classes and warrior counts
		kRecalculateOutpost = kStartingOutpost
		StartTimer(1.0, iTimerID_RecalculateResourceData)
		
		return false
	endif
	
	Actor[] kAttackers = new Actor[0]
		
	iBuildRaidingPartyResult = -1
	
	if(bSpecialUnitsAvailable)
		gAttackerMenu_ShowFullMenu.SetValue(1.0)
		kAttackers = PresentFullAttackerMenu(aiRaidIndex)
	else
		gAttackerMenu_ShowFullMenu.SetValue(0.0)
		if(iHighestRankReached > 1 && Settings_UseRankAttackerMenu.GetValue() == 1.0)
			kAttackers = PresentRankedAttackerMenu(aiRaidIndex)
		endif
		
		if(iHighestRankReached == 0 || iBuildRaidingPartyResult == -1) ; If iBuildRaidingPartyResult = -1, then it means something failed in displaying the menus or the player has them disabled
			; Present pop-up allowing the player to select number of rank 1
			int iCount = AttackerCountMenu.Show() + 1 ; 0-based index
			
			if(iCount == 16) ; 15 = Menu Entry for "Just Bring My Personal Guards" + 1 for 0-based adjustment
				; Player opted just to bring personal guards - this option only appears if player 5 personal guards or more
				iCount = 0 
			endif
			
			AssaultStartingMessage.Show()
			
			kAttackers = GetAttackersForAssault(kStartingOutpost, iCount)
		endif
	endif
	
	if(kAttackers.Length + iLastKnownPersonalGuardCount < iMinAttackersForAssault)
		CancelAssault(aiRaidIndex)
		kRecalculateOutpost = kStartingOutpost
		; This should not have been displayed - recalculate all of the classes and warrior counts
		StartTimer(1.0, iTimerID_RecalculateResourceData)
		
		return false
	endif	
		
	Var[] kArgs = new Var[1]
	kArgs[0] = aiRaidIndex
	SendCustomEvent("AssaultPlanRanksSelected", kArgs)
	
	int iWorkshopID = kStartingOutpost.GetWorkshopID()
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iWorkshopID)
	if(thisDataStore)
		; Should we send the leader with the assault?
		if(thisDataStore.bLeaderGoesOnAssaults)
			Actor kLeaderRef = AutoBuildParent.GetDataStore(iWorkshopID).kLeader
			if(kLeaderRef != None)
				kAttackers.Add(kLeaderRef)
			endif
		endif
		
		; Should we send any support units with the assault?
		if(thisDataStore.AssaultSupportUnit != None)
			Actor kSupportUnit = kAttackers[0].PlaceAtMe(thisDataStore.AssaultSupportUnit) as Actor
			if(kSupportUnit)
				kAttackers.Add(kSupportUnit)
			endif
		endif
		
		; Should we scout the turrets?
		if(thisDataStore.bTrackTurrets)
			TrackTurrets(ActiveAssaults[aiRaidIndex].kTargetWorkshopRef)
		endif
	endif
	
	
	SetupRaidingParty(aiRaidIndex, kAttackers)
	
	return true
EndFunction


Actor[] Function PresentFullAttackerMenu(Int aiRaidIndex)
	if(aiRaidIndex >= ActiveAssaults.Length || ActiveAssaults[aiRaidIndex] == None || ActiveAssaults[aiRaidIndex].iReserveID == -1)
		String sMessage = "[OutpostManager] Failed to call PresentFullAttackerMenu on raid index " + aiRaidIndex + "."
		
		if(ActiveAssaults.Length > aiRaidIndex)
			sMessage += ActiveAssaults[aiRaidIndex]
		else
			sMessage += " ActiveAssaults array doesn't have that index used yet."
		endif
		
		ModTraceCustom(sConquerorLog, sMessage)
		return None
	endif
	
	WorkshopScript kStartingOutpost = ActiveAssaults[aiRaidIndex].kOriginWorkshopRef
	SimSettlements:FactionControlData AttackingFactionData = ActiveAssaults[aiRaidIndex].AttackingFactionData
	
	; Allow player to setup soldiers and special units independently
	int iSoldierCount = iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending
	int iPersonalGuardCount = iLastKnownPersonalGuardCount_Rank1 + iLastKnownPersonalGuardCount_Rank2 + iLastKnownPersonalGuardCount_Rank3 + iLastKnownPersonalGuardCount_Rank4 + iLastKnownPersonalGuardCount_Rank5
	int iSpecialUnitCount = iSpecialUnits_Sending + iLastKnownPersonalGuardCount_Special
	
	int iFullAttackMenuResult = AttackerFullMenu.Show((iSoldierCount + iPersonalGuardCount + iSpecialUnitCount) as Float, iSoldierCount as Float, iSpecialUnitCount as Float, iPersonalGuardCount as Float)
	
	if(iFullAttackMenuResult == 0)
		return None
	elseif(iFullAttackMenuResult == 1)
		; Display appropriate soldier menu
		Bool bShowedRankMenu = false
		if(iHighestRankReached > 1 && Settings_UseRankAttackerMenu.GetValue() == 1.0)
			Actor[] kCatch = PresentRankedAttackerMenu(aiRaidIndex, abFromFullMenu = true)
			bShowedRankMenu = true
		endif
		
		if( ! bShowedRankMenu || iHighestRankReached == 0 || iBuildRaidingPartyResult == -1) ; If iBuildRaidingPartyResult = -1, then it means something failed in displaying the menus or the player has them disabled
			; Present pop-up allowing the player to select a number
			iRank1_Sending = AttackerCountMenu.Show() + 1 ; 0-based index
			
			if(iRank1_Sending == 16) ; 15 = Menu Entry for "Just Bring My Personal Guards" + 1 for the 0-based index adjustment
				; Player opted just to bring personal guards - this option only appears if player 5 personal guards or more
				iRank1_Sending = 0 
			endif
		endif
	elseif(iFullAttackMenuResult == 2)
		; Display Special Unit menu
		Actor[] kCatch = PresentSpecialUnitsMenu(aiRaidIndex, abFromFullMenu = true)
	endif
		
	if(iFullAttackMenuResult == 3) ; Start Assault
		AssaultStartingMessage.Show()
		
		Actor[] kAttackers = GatherRequestedSoldiers(AttackingFactionData, kStartingOutpost)
		
		return kAttackers
	else
		return PresentFullAttackerMenu(aiRaidIndex)
	endif	

	return None
EndFunction


Actor[] Function PresentSpecialUnitsMenu(Int aiRaidIndex = -1, Bool abFromFullMenu = false)
	if(aiRaidIndex >= ActiveAssaults.Length || ActiveAssaults[aiRaidIndex] == None || ActiveAssaults[aiRaidIndex].iReserveID == -1)
		String sMessage = "[OutpostManager] Failed to call PresentSpecialUnitsMenu on raid index " + aiRaidIndex + "."
		
		if(ActiveAssaults.Length > aiRaidIndex)
			sMessage += ActiveAssaults[aiRaidIndex]
		else
			sMessage += " ActiveAssaults array doesn't have that index used yet."
		endif
		
		ModTraceCustom(sConquerorLog, sMessage)
		return None
	endif
	
	WorkshopScript kStartingOutpost = ActiveAssaults[aiRaidIndex].kOriginWorkshopRef
	SimSettlements:FactionControlData kFactionData = ActiveAssaults[aiRaidIndex].AttackingFactionData
	
	if(kFactionData.SpecialUnits == None || kFactionData.SpecialUnits.Length == 0)
		return None
	endif
	
	; Setup name holders
	SpecialUnitNameHolderRefs = new ObjectReference[0]
	
	int i = 0
	ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
	while(i < kFactionData.SpecialUnits.Length)
		SpecialUnitNameHolderRefs.Add(kSpawnAt.PlaceAtMe(kFactionData.SpecialUnits[i]))
	
		i += 1
	endWhile
	
	; Display actual special unit selection menu
	if( ! ShowAddSpecialUnitsToRaidingPartyMenu())
		return new Actor[0] ; Player canceled
	endif
	
	; Build attack squad based on selected numbers
	if( ! abFromFullMenu)
		AssaultStartingMessage.Show()
		
		return GatherRequestedSoldiers(kFactionData, kStartingOutpost)
	else
		return None
	endif
EndFunction


Actor[] Function PresentRankedAttackerMenu(Int aiRaidIndex = -1, Bool abFromFullMenu = false)
	if(aiRaidIndex >= ActiveAssaults.Length || ActiveAssaults[aiRaidIndex] == None || ActiveAssaults[aiRaidIndex].iReserveID == -1)
		String sMessage = "[OutpostManager] Failed to call PresentRankedAttackerMenu on raid index " + aiRaidIndex + "."
		
		if(ActiveAssaults.Length > aiRaidIndex)
			sMessage += ActiveAssaults[aiRaidIndex]
		else
			sMessage += " ActiveAssaults array doesn't have that index used yet."
		endif
		
		ModTraceCustom(sConquerorLog, sMessage)
		return None
	endif
	
	WorkshopScript kStartingOutpost = ActiveAssaults[aiRaidIndex].kOriginWorkshopRef
	SimSettlements:FactionControlData kFactionData = ActiveAssaults[aiRaidIndex].AttackingFactionData
	
	if(kFactionData.RankNameHolders.Length < SoldierManager.iMaxSoldierLevel + 1)
		return None
	endif
	
	; Setup aliases
	int i = 0
	ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
	while(i < kFactionData.RankNameHolders.Length)
		ObjectReference kNameHolderRef = kSpawnAt.PlaceAtMe(kFactionData.RankNameHolders[i])
		
		RankNameAliases[i].ForceRefTo(kNameHolderRef)
		
		i += 1
	endWhile
	
	; Display actual ranked selection loop
	if( ! ShowBuildRaidingPartyMenu(kStartingOutpost.GetWorkshopID()))
		return new Actor[0] ; Player canceled
	endif
	
	if( ! abFromFullMenu)
		AssaultStartingMessage.Show()
		
		return GatherRequestedSoldiers(kFactionData, kStartingOutpost)
	else
		return None
	endif 
EndFunction

Function MapMarkerTest()
	int i = 0
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	while(i < Workshops.Length)
		Debug.Trace("Workshop Output: " + Workshops[i] + " Map Marker: " + Workshops[i].myMapMarker)
		
		i += 1 
	endWhile
EndFunction

Actor[] Function GatherRequestedSoldiers(SimSettlements:FactionControlData aFactionData, WorkshopScript akStartingOutpost)
	; Build attack squad based on selected numbers
	Actor[] kAttackers = new Actor[0]
	
	int iAssembledRank1 = 0
	int iAssembledRank2 = 0
	int iAssembledRank3 = 0
	int iAssembledRank4 = 0
	int iAssembledRank5 = 0
	int[] iAssembledSpecialUnits = None
	bool bAllSpecialUnitsAssembled = false
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionData)
	
	if(aFactionData.SpecialUnits != None)
		iAssembledSpecialUnits = new Int[aFactionData.SpecialUnits.Length]
	endif
	
	int iMaxAttackers = GetMaxAttackersForAssault(akStartingOutpost.GetWorkshopID())
	int iSendingTotal = iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending + iSpecialUnits_Sending
	
	; Start with current outpost attackers
	Actor[] kTemp = GetAttackers(akStartingOutpost, 128)
	
	if(kTemp.Length > 0)
		int j = 0
		while(j < kTemp.Length && kAttackers.Length < iMaxAttackers && kAttackers.Length < iSendingTotal)
			int iSoldierLevel = kTemp[j].GetValue(SoldierLevel) as Int
			Bool bIsSpecialUnit = false
			
			
			SimSettlements:FactionUnitData thisUnitData = GetFactionUnitData(kTemp[j], aFactionData)
			
			if(thisUnitData)
				bIsSpecialUnit = true
				
				if( ! bAllSpecialUnitsAssembled)
					int iIndex = aFactionData.SpecialUnits.Find(thisUnitData)
					if(iIndex >= 0 && iSpecialUnitsRequested[iIndex] > 0 && iAssembledSpecialUnits[iIndex] < iSpecialUnitsRequested[iIndex])
						kAttackers.Add(kTemp[j])
						iAssembledSpecialUnits[iIndex] += 1
						
						; Test if all special units are assembled
						bAllSpecialUnitsAssembled = true
						int k = 0
						while(k < iSpecialUnitsRequested.Length && bAllSpecialUnitsAssembled) 
							if(iAssembledSpecialUnits[k] < iSpecialUnitsRequested[k])
								bAllSpecialUnitsAssembled = false
							endif
							
							k += 1
						endWhile
					endif
				endif
			endif
			
			if( ! bIsSpecialUnit)
				if(iSoldierLevel == 0)
					if(iAssembledRank1 < iRank1_Sending)
						kAttackers.Add(kTemp[j])
						iAssembledRank1 += 1
					endif
				elseif(iSoldierLevel == 1)	
					if(iAssembledRank2 < iRank2_Sending)
						kAttackers.Add(kTemp[j])
						iAssembledRank2 += 1
					endif
				elseif(iSoldierLevel == 2)
					if(iAssembledRank3 < iRank3_Sending)
						kAttackers.Add(kTemp[j])
						iAssembledRank3 += 1
					endif
				elseif(iSoldierLevel == 3)
					if(iAssembledRank4 < iRank4_Sending)
						kAttackers.Add(kTemp[j])
						iAssembledRank4 += 1
					endif
				elseif(iSoldierLevel == 4)
					if(iAssembledRank5 < iRank5_Sending)
						kAttackers.Add(kTemp[j])
						iAssembledRank5 += 1
					endif
				endif
			endif
			
			j += 1
		endWhile
	endif
				
	; Grab remaining from other outposts	
	int i = 0
	WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
	while(i < FactionOutposts.Length && kAttackers.Length < iMaxAttackers && kAttackers.Length < iSendingTotal)
		if(FactionOutposts[i] != akStartingOutpost)
			SimSettlements:FactionControlData thisData = thisFactionDataStore.FactionControlDataForm
			
			if(thisData.FactionForm == aFactionData.FactionForm)
				kTemp = GetAttackers(FactionOutposts[i], 128)
				
				if(kTemp.Length > 0)
					int j = 0
					while(j < kTemp.Length && kAttackers.Length < iMaxAttackers)
						int iSoldierLevel = kTemp[j].GetValue(SoldierLevel) as Int
						
						Bool bIsSpecialUnit = false
			
						
						SimSettlements:FactionUnitData thisUnitData = GetFactionUnitData(kTemp[j], aFactionData)
						
						if(thisUnitData)
							bIsSpecialUnit = true
							if( ! bAllSpecialUnitsAssembled)
								int iIndex = aFactionData.SpecialUnits.Find(thisUnitData)
								
								if(iIndex >= 0 && iSpecialUnitsRequested[iIndex] > 0 && iAssembledSpecialUnits[iIndex] < iSpecialUnitsRequested[iIndex])
									kAttackers.Add(kTemp[j])
									iAssembledSpecialUnits[iIndex] += 1
									
									; Test if all special units are assembled
									bAllSpecialUnitsAssembled = true
									int k = 0
									while(k < iSpecialUnitsRequested.Length && bAllSpecialUnitsAssembled) 
										if(iAssembledSpecialUnits[k] < iSpecialUnitsRequested[k])
											bAllSpecialUnitsAssembled = false
										endif
										
										k += 1
									endWhile
								endif
							endif
						endif
						
						if( ! bIsSpecialUnit)
							if(iSoldierLevel == 0)
								if(iAssembledRank1 < iRank1_Sending)
									kAttackers.Add(kTemp[j])
									iAssembledRank1 += 1
								endif
							elseif(iSoldierLevel == 1)	
								if(iAssembledRank2 < iRank2_Sending)
									kAttackers.Add(kTemp[j])
									iAssembledRank2 += 1
								endif
							elseif(iSoldierLevel == 2)
								if(iAssembledRank3 < iRank3_Sending)
									kAttackers.Add(kTemp[j])
									iAssembledRank3 += 1
								endif
							elseif(iSoldierLevel == 3)
								if(iAssembledRank4 < iRank4_Sending)
									kAttackers.Add(kTemp[j])
									iAssembledRank4 += 1
								endif
							elseif(iSoldierLevel == 4)
								if(iAssembledRank5 < iRank5_Sending)
									kAttackers.Add(kTemp[j])
									iAssembledRank5 += 1
								endif
							endif
						endif
						
						j += 1
					endWhile
				endif
			endif
		endIf
		
		i += 1
	endWhile
	
	if( ! bAllSpecialUnitsAssembled)
		; Create any Virtual Attackers needed
		int iWorkshopID = akStartingOutpost.GetWorkshopID()
		SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iWorkshopID)
		ObjectReference kVirtualSpawnPoint = SafeSpawnPointAlias.GetRef()
		
		i = 0
		
		while(i < iSpecialUnitsRequested.Length)
			if(iAssembledSpecialUnits[i] < iSpecialUnitsRequested[i] && aFactionData.SpecialUnits[i].bVirtualUnit)
				; First check requested outpost
				int iIndex = thisDataStore.VirtualUnits.FindStruct("UnitData", aFactionData.SpecialUnits[i])
				if(iIndex >= 0)
					if(thisDataStore.VirtualUnits[iIndex].iCount > 0)
						int iUsedFromOutpost = 0
						
						while(iAssembledSpecialUnits[i] < iSpecialUnitsRequested[i] && iUsedFromOutpost < thisDataStore.VirtualUnits[iIndex].iCount)
							WorkshopNPCScript kVirtualRef = SoldierManager.SpawnVirtualAttacker(aFactionData.SpecialUnits[i], kVirtualSpawnPoint, iWorkshopID)
							
							if(kVirtualRef)
								kAttackers.Add(kVirtualRef)
							endif
							
							; Put these counters here even if the virtual refs fail to spawn as we don't want to get stuck in an infinite loop
							iAssembledSpecialUnits[i] += 1
							iUsedFromOutpost += 1
						endWhile
					endif
				else
					;ModTraceCustom(sConquerorLog, "Could not find special unit " + aFactionData.SpecialUnits[i] + " in VirtualUnits array of data store for settlement " + akStartingOutpost + " VirtualUnits: " + thisDataStore.VirtualUnits)
				endif
			else
				;ModTraceCustom(sConquerorLog, "Skipping Unit " + i + ". iAssembledSpecialUnits[" + i + "]: " + iAssembledSpecialUnits[i] + ", iSpecialUnitsRequested[" + i + "]: " + iSpecialUnitsRequested[i] + ", aFactionData.SpecialUnits[" + i + "].bVirtualUnit: " + aFactionData.SpecialUnits[i].bVirtualUnit)
			endif
			
			i += 1
		endWhile	

		; Test if all special units are assembled
		bAllSpecialUnitsAssembled = true
		int k = 0
		while(k < iSpecialUnitsRequested.Length && bAllSpecialUnitsAssembled) 
			if(iAssembledSpecialUnits[k] < iSpecialUnitsRequested[k])
				bAllSpecialUnitsAssembled = false
			endif
			
			k += 1
		endWhile
		
		if( ! bAllSpecialUnitsAssembled)
			; Check other outposts for Virtual units
			i = 0
			while(i < FactionOutposts.Length && ! bAllSpecialUnitsAssembled)
				if(FactionOutposts[i] != akStartingOutpost)
					SimSettlements:FactionControlData thisData = thisFactionDataStore.FactionControlDataForm
					iWorkshopID = FactionOutposts[i].GetWorkshopID()
					thisDataStore = GetOutpostDataStore(iWorkshopID)
					
					int j = 0
					while(j < iSpecialUnitsRequested.Length)
						if(iAssembledSpecialUnits[j] < iSpecialUnitsRequested[j] && aFactionData.SpecialUnits[j].bVirtualUnit)
							; First check requested outpost
							int iIndex = thisDataStore.VirtualUnits.FindStruct("UnitData", aFactionData.SpecialUnits[j])
							if(iIndex >= 0)
								if(thisDataStore.VirtualUnits[iIndex].iCount > 0)
									int iUsedFromOutpost = 0
									
									while(iAssembledSpecialUnits[j] < iSpecialUnitsRequested[j] && iUsedFromOutpost < thisDataStore.VirtualUnits[iIndex].iCount && ! bAllSpecialUnitsAssembled)
										WorkshopNPCScript kVirtualRef = SoldierManager.SpawnVirtualAttacker(aFactionData.SpecialUnits[j], kVirtualSpawnPoint, iWorkshopID)
										
										if(kVirtualRef)
											kAttackers.Add(kVirtualRef)
										endif
										
										; Put these counters here even if the virtual refs fail to spawn as we don't want to get stuck in an infinite loop
										iAssembledSpecialUnits[j] += 1
										iUsedFromOutpost += 1
										
										; Test if all special units are assembled
										bAllSpecialUnitsAssembled = true
										k = 0
										while(k < iSpecialUnitsRequested.Length && bAllSpecialUnitsAssembled) 
											if(iAssembledSpecialUnits[k] < iSpecialUnitsRequested[k])
												bAllSpecialUnitsAssembled = false
											endif
											
											k += 1
										endWhile
									endWhile
								endif
							endif
						endif
						
						j += 1
					endWhile
				endif
				
				i += 1
			endWhile
		endif
	endif
	
	return kAttackers
EndFunction



; Copy from SoldierManager
SimSettlements:FactionUnitData Function GetFactionUnitData(Actor akActorRef, SimSettlements:FactionControlData aFactionControlData = None)
	if( ! aFactionControlData)
		int iWorkshopID = (akActorRef as WorkshopNPCScript).GetWorkshopID()
		
		if(iWorkshopID < 0)
			return None
		endif
		
		WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(iWorkshopID)
		
		aFactionControlData = GetFactionControlData(thisWorkshop)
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


Bool Function ShowAddSpecialUnitsToRaidingPartyMenu()
	iBuildRaidingPartyResult = -1
	
	; Find first available unit so we can skip the rest
	int i = 0
	int iStartingIndex = -1
	while(i < iSpecialUnitsAvailable.Length && iStartingIndex < 0)
		if(iSpecialUnitsAvailable[i] > 0)
			iStartingIndex = i
		endif
		
		i += 1
	endWhile
	
	if(iStartingIndex < 0)
		return false
	endif
		
	HandleSpecialUnitMenu(iStartingIndex)
	
	; There's a strong chance that nesting calls to HandleRankMenu would result in exceeding the stack size limit, so we'll use a loop to watch for the player to finish an async menu
	while(iBuildRaidingPartyResult < 0)
		Utility.Wait(1.0)
	endWhile
	
	if(iBuildRaidingPartyResult == 0)
		; Cancel
		return false
	else
		return true
	endif
EndFunction


Function HandleSpecialUnitMenu(Int aiWorkshopID, Int aiUnitIndex = 0)
	int iTroopsSelected = iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending + iSpecialUnits_Sending
	
	int iCurrentUnit_Sending = iSpecialUnitsRequested[aiUnitIndex] + iSpecialUnitsInPersonGuards[aiUnitIndex]
	int iCurrentUnit_Available = iSpecialUnitsAvailable[aiUnitIndex] - iCurrentUnit_Sending
	
	;Debug.Trace(">>>>>>>>>>>>>>> HandleSpecialUnitMenu called on index " + aiUnitIndex + ", SpecialUnitNameHolderRefs: " + SpecialUnitNameHolderRefs)
	CurrentUnitNameAlias.ForceRefTo(SpecialUnitNameHolderRefs[aiUnitIndex])
	
	gSpecialUnitAttackerMenu_CurrentUnitAvailableCount.SetValue(iCurrentUnit_Available)
	gSpecialUnitAttackerMenu_CurrentUnitIncludedCount.SetValue(iCurrentUnit_Sending)
	
	int iSelect = SpecialUnitMenu.Show(iTroopsSelected as Float, (iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending) as Float, iCurrentUnit_Sending as Float, iCurrentUnit_Available as Float)
	
	int iNextUnit = aiUnitIndex
	
	if(iSelect == 0)
		; Next
		iNextUnit = aiUnitIndex + 1
		if(iNextUnit >= iSpecialUnitsAvailable.Length) 
			iNextUnit = 0
		endif	
		
		int iFirstChecked = iNextUnit
		Bool bFullLoop = false
			
		while( ! bFullLoop && iSpecialUnitsAvailable[iNextUnit] <= 0)
			iNextUnit += 1
			
			if(iNextUnit >= iSpecialUnitsAvailable.Length) 
				iNextUnit = 0
			endif
			
			if(iNextUnit == iFirstChecked)
				bFullLoop = true
			endif
		endWhile
	elseif(iSelect == 1)
		; Previous
		iNextUnit = aiUnitIndex - 1
		if(iNextUnit < 0) 
			iNextUnit = iSpecialUnitsAvailable.Length - 1
		endif	
		
		int iFirstChecked = iNextUnit
		Bool bFullLoop = false
		
		while( ! bFullLoop && iSpecialUnitsAvailable[iNextUnit] <= 0)
			iNextUnit -= 1
			
			if(iNextUnit < 0) 
				iNextUnit = iSpecialUnitsAvailable.Length - 1
			endif
			
			if(iNextUnit == iFirstChecked)
				bFullLoop = true
			endif
		endWhile
	elseif(iSelect == 2)
		ChangeTroopCount(aiWorkshopID, 0, 1, aiUnitIndex)
	elseif(iSelect == 3)
		ChangeTroopCount(aiWorkshopID, 0, 5, aiUnitIndex)
	elseif(iSelect == 4)
		SetMaxTroopCount(aiWorkshopID, 0, aiUnitIndex)
	elseif(iSelect == 5)
		ChangeTroopCount(aiWorkshopID, 0, -1, aiUnitIndex)
	elseif(iSelect == 6)
		ChangeTroopCount(aiWorkshopID, 0, -5, aiUnitIndex)
	elseif(iSelect == 7)
		RemoveAllTroopCount(0, aiUnitIndex)
	elseif(iSelect == 8)
		; Return to main attack menu
		iBuildRaidingPartyResult = 1
		return
	endif
	
	; Async menu to avoid exceeding stack limit
	Var[] kArgs = new Var[2]
	kArgs[0] = aiWorkshopID
	kArgs[1] = iNextUnit
	CallFunctionNoWait("HandleSpecialUnitMenu", kArgs)
EndFunction


Int Function ShowTraitsDefinition()
	if( ! bExplanationShown_CommanderTraits)
		bExplanationShown_CommanderTraits = true
		
		int i = 0
		while(i < CommanderTraitsTutorials.Length)
			CommanderTraitsTutorials[i].Show()
			
			i += 1
		endWhile
	endif
	
	return CommanderTraitsDefinitions.Show()
EndFunction


Bool Function ShowBuildRaidingPartyMenu(Int aiWorkshopID)
	iBuildRaidingPartyResult = -1
	
	Message RankMenu = RankedAttackerMenus[(iHighestRankReached - 2)] ; RankedAttackerMenus is 0 based and only has entries for 2+ ranks as if we only have 1 rank, the player can just select a number, hence the "- 2"
	
	int iRank = 1
	if(iRank1_Available > 0)
		iRank = 1
	elseif(iRank2_Available > 0)
		iRank = 2
	elseif(iRank3_Available > 0)
		iRank = 3
	elseif(iRank4_Available > 0)
		iRank = 4
	elseif(iRank5_Available > 0)
		iRank = 5
	endif
	
	if( ! RankMenu)
		return false
	endif
	
	HandleRankMenu(aiWorkshopID, RankMenu, iRank)
	
	; There's a strong chance that nesting calls to HandleRankMenu would result in exceeding the stack size limit, so we'll use a loop to watch for the player to finish an async menu
	while(iBuildRaidingPartyResult < 0)
		Utility.Wait(1.0)
	endWhile
	
	if(iBuildRaidingPartyResult == 0)
		; Cancel
		return false
	else
		return true
	endif
EndFunction


Function HandleRankMenu(Int aiWorkshopID, Message aRankMenu, Int aiCurrentRank = 1)
	int iTroopsSelected = iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending + iSpecialUnits_Sending + iLastKnownPersonalGuardCount_Rank1 + iLastKnownPersonalGuardCount_Rank2 + iLastKnownPersonalGuardCount_Rank3 + iLastKnownPersonalGuardCount_Rank4 + iLastKnownPersonalGuardCount_Rank5 + iLastKnownPersonalGuardCount_Special
	
	int iCurrentRank_Available = 0
	int iCurrentRank_Sending = 0
	int iTotal_SpecialUnits_Sending = iSpecialUnits_Sending + iLastKnownPersonalGuardCount_Special
	int iTotal_Rank1_Sending = iRank1_Sending + iLastKnownPersonalGuardCount_Rank1
	int iTotal_Rank2_Sending = iRank2_Sending + iLastKnownPersonalGuardCount_Rank2
	int iTotal_Rank3_Sending = iRank3_Sending + iLastKnownPersonalGuardCount_Rank3
	int iTotal_Rank4_Sending = iRank4_Sending + iLastKnownPersonalGuardCount_Rank4
	int iTotal_Rank5_Sending = iRank5_Sending + iLastKnownPersonalGuardCount_Rank5
	
	if(aiCurrentRank == 1)
		iCurrentRank_Available = iRank1_Available - iRank1_Sending
		iCurrentRank_Sending = iTotal_Rank1_Sending
	elseif(aiCurrentRank == 2)
		iCurrentRank_Available = iRank2_Available - iRank2_Sending
		iCurrentRank_Sending = iTotal_Rank2_Sending
	elseif(aiCurrentRank == 3)
		iCurrentRank_Available = iRank3_Available - iRank3_Sending
		iCurrentRank_Sending = iTotal_Rank3_Sending
	elseif(aiCurrentRank == 4)
		iCurrentRank_Available = iRank4_Available - iRank4_Sending
		iCurrentRank_Sending = iTotal_Rank4_Sending
	elseif(aiCurrentRank == 5)
		iCurrentRank_Available = iRank5_Available - iRank5_Sending
		iCurrentRank_Sending = iTotal_Rank5_Sending
	endif
	
	CurrentRankNameAlias.ForceRefTo(RankNameAliases[(aiCurrentRank - 1)].GetRef())
	
	gRankAttackerMenu_CurrentRankAvailableCount.SetValue(iCurrentRank_Available)
	gRankAttackerMenu_CurrentRankIncludedCount.SetValue(iCurrentRank_Sending)
	
	int iSelect = -1
	
	if(iHighestRankReached == 5)
		iSelect = aRankMenu.Show(iTroopsSelected as Float, iTotal_SpecialUnits_Sending as Float, iTotal_Rank1_Sending as Float, iTotal_Rank2_Sending as Float, iTotal_Rank3_Sending as Float, iTotal_Rank4_Sending as Float, iTotal_Rank5_Sending as Float, iCurrentRank_Available as Float)
	elseif(iHighestRankReached == 4)
		iSelect = aRankMenu.Show(iTroopsSelected as Float, iTotal_SpecialUnits_Sending as Float, iTotal_Rank1_Sending as Float, iTotal_Rank2_Sending as Float, iTotal_Rank3_Sending as Float, iTotal_Rank4_Sending as Float, iCurrentRank_Available as Float)
	elseif(iHighestRankReached == 3)
		iSelect = aRankMenu.Show(iTroopsSelected as Float, iTotal_SpecialUnits_Sending as Float, iTotal_Rank1_Sending as Float, iTotal_Rank2_Sending as Float, iTotal_Rank3_Sending as Float, iCurrentRank_Available as Float)
	elseif(iHighestRankReached == 2)
		iSelect = aRankMenu.Show(iTroopsSelected as Float, iTotal_SpecialUnits_Sending as Float, iTotal_Rank1_Sending as Float, iTotal_Rank2_Sending as Float, iCurrentRank_Available as Float)
	endif
	
	int iNextRank = aiCurrentRank
	
	if(iSelect == 0)
		; Next
		iNextRank = aiCurrentRank + 1
		if(iNextRank > iHighestRankReached) 
			iNextRank = 1
		endif
			
		int iFirstChecked = iNextRank
		Bool bFullLoop = false
		while( ! bFullLoop && ! RankSoldiersAvailable(iNextRank))
			iNextRank += 1
			
			if(iNextRank > iHighestRankReached) 
				iNextRank = 1
			endif
			
			if(iFirstChecked == iNextRank)
				bFullLoop
			endif
		endWhile
	elseif(iSelect == 1)
		; Previous
		iNextRank = aiCurrentRank - 1
		if(iNextRank < 1) 
			iNextRank = iHighestRankReached
		endif
		
		int iFirstChecked = iNextRank
		Bool bFullLoop = false
		while( ! bFullLoop && ! RankSoldiersAvailable(iNextRank))
			iNextRank -= 1
			
			if(iNextRank < 1) 
				iNextRank = iHighestRankReached
			endif
			
			if(iFirstChecked == iNextRank)
				bFullLoop
			endif
		endWhile
	elseif(iSelect == 2)
		ChangeTroopCount(aiWorkshopID, aiCurrentRank, 1)
	elseif(iSelect == 3)
		ChangeTroopCount(aiWorkshopID, aiCurrentRank, 5)
	elseif(iSelect == 4)
		SetMaxTroopCount(aiWorkshopID, aiCurrentRank)
	elseif(iSelect == 5)
		ChangeTroopCount(aiWorkshopID, aiCurrentRank, -1)
	elseif(iSelect == 6)
		ChangeTroopCount(aiWorkshopID, aiCurrentRank, -5)
	elseif(iSelect == 7)
		RemoveAllTroopCount(aiCurrentRank)
	elseif(iSelect == 8)
		; Start assault
		if(iTroopsSelected >= iMinAttackersForAssault)
			iBuildRaidingPartyResult = 1
			return ; Break loop
		else
			SelectMoreAttackers.Show(iMinAttackersForAssault)
		endif
	elseif(iSelect == 9)
		; Cancel
		iBuildRaidingPartyResult = 0
		return ; Break loop
	elseif(iSelect == 10)
		; Return to main attack menu
		iBuildRaidingPartyResult = 1
		return
	endif
	
	; Async menu to avoid exceeding stack limit
	Var[] kArgs = new Var[3]
	kArgs[0] = aiWorkshopID
	kArgs[1] = aRankMenu
	kArgs[2] = iNextRank
	CallFunctionNoWait("HandleRankMenu", kArgs)
EndFunction


Bool Function RankSoldiersAvailable(Int aiRank)
	if(aiRank == 1)
		if(iRank1_Available > 0)
			return true
		else
			return false
		endif
	elseif(aiRank == 2)
		if(iRank2_Available > 0)
			return true
		else
			return false
		endif
	elseif(aiRank == 3)
		if(iRank3_Available > 0)
			return true
		else
			return false
		endif
	elseif(aiRank == 4)
		if(iRank4_Available > 0)
			return true
		else
			return false
		endif
	elseif(aiRank == 5)
		if(iRank5_Available > 0)
			return true
		else
			return false
		endif
	endif
EndFunction


Function ChangeTroopCount(Int aiWorkshopID, Int aiRank, Int aiChange, Int aiSpecialUnitIndex = -1)
	int iTroopsSelected = iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending + iSpecialUnits_Sending + iLastKnownPersonalGuardCount_Rank1 + iLastKnownPersonalGuardCount_Rank2 + iLastKnownPersonalGuardCount_Rank3 + iLastKnownPersonalGuardCount_Rank4 + iLastKnownPersonalGuardCount_Rank5 + iLastKnownPersonalGuardCount_Special
	
	int iActualChange = aiChange
	
	int iMaxAttackers = GetMaxAttackersForAssault(aiWorkshopID)
	if(aiChange > 0 && iTroopsSelected + aiChange > iMaxAttackers)
		iActualChange = iMaxAttackers - iTroopsSelected
	endif
	
	if(aiSpecialUnitIndex >= 0)
		if(iSpecialUnitsRequested[aiSpecialUnitIndex] + iActualChange < 0)
			iSpecialUnitsRequested[aiSpecialUnitIndex] = 0
		else
			iSpecialUnitsRequested[aiSpecialUnitIndex] += iActualChange
		endif
		
		if(iSpecialUnits_Sending + iActualChange < 0)
			iSpecialUnits_Sending = 0
		else
			iSpecialUnits_Sending += iActualChange
		endif
	elseif(aiRank == 1)
		if(iRank1_Sending + iActualChange < 0)
			iRank1_Sending = 0
		else
			iRank1_Sending += iActualChange		
		endif
	elseif(aiRank == 2)
		if(iRank2_Sending + iActualChange < 0)
			iRank2_Sending = 0
		else
			iRank2_Sending += iActualChange		
		endif
	elseif(aiRank == 3)
		if(iRank3_Sending + iActualChange < 0)
			iRank3_Sending = 0
		else
			iRank3_Sending += iActualChange		
		endif
	elseif(aiRank == 4)
		if(iRank4_Sending + iActualChange < 0)
			iRank4_Sending = 0
		else
			iRank4_Sending += iActualChange		
		endif
	elseif(aiRank == 5)
		if(iRank5_Sending + iActualChange < 0)
			iRank5_Sending = 0
		else
			iRank5_Sending += iActualChange		
		endif
	endif
EndFunction


Function SetMaxTroopCount(Int aiWorkshopID, Int aiRank, Int aiSpecialUnitIndex = -1)
	int iTroopsSelected = iRank1_Sending + iRank2_Sending + iRank3_Sending + iRank4_Sending + iRank5_Sending + iSpecialUnits_Sending + iLastKnownPersonalGuardCount_Rank1 + iLastKnownPersonalGuardCount_Rank2 + iLastKnownPersonalGuardCount_Rank3 + iLastKnownPersonalGuardCount_Rank4 + iLastKnownPersonalGuardCount_Rank5 + iLastKnownPersonalGuardCount_Special
	
	if(aiSpecialUnitIndex >= 0)
		int iSlotsAvailable = GetMaxAttackersForAssault(aiWorkshopID) - iTroopsSelected - iSpecialUnitsRequested[aiSpecialUnitIndex] - iLastKnownPersonalGuardCount_Special
		if(iSlotsAvailable < 0)
			iSlotsAvailable = 0
		endif
		
		int iPreviouslyRequested = iSpecialUnitsRequested[aiSpecialUnitIndex]
		
		if(iSlotsAvailable >= iSpecialUnitsAvailable[aiSpecialUnitIndex])
			iSpecialUnitsRequested[aiSpecialUnitIndex] = iSpecialUnitsAvailable[aiSpecialUnitIndex]
		else
			iSpecialUnitsRequested[aiSpecialUnitIndex] = iSlotsAvailable
		endif
		
		iSpecialUnits_Sending += (iSpecialUnitsRequested[aiSpecialUnitIndex] - iPreviouslyRequested)
	elseif(aiRank == 1)
		int iSlotsAvailable = GetMaxAttackersForAssault(aiWorkshopID) - iTroopsSelected - iRank1_Sending - iLastKnownPersonalGuardCount_Rank1
		if(iSlotsAvailable < 0)
			iSlotsAvailable = 0
		endif
		
		if(iSlotsAvailable >= iRank1_Available)
			iRank1_Sending = iRank1_Available
		else
			iRank1_Sending = iSlotsAvailable
		endif
	elseif(aiRank == 2)
		int iSlotsAvailable = GetMaxAttackersForAssault(aiWorkshopID) - iTroopsSelected - iRank2_Sending - iLastKnownPersonalGuardCount_Rank2
		if(iSlotsAvailable < 0)
			iSlotsAvailable = 0
		endif
		
		if(iSlotsAvailable >= iRank2_Available)
			iRank2_Sending = iRank2_Available
		else
			iRank2_Sending = iSlotsAvailable
		endif
	elseif(aiRank == 3)
		int iSlotsAvailable = GetMaxAttackersForAssault(aiWorkshopID) - iTroopsSelected - iRank3_Sending - iLastKnownPersonalGuardCount_Rank3
		if(iSlotsAvailable < 0)
			iSlotsAvailable = 0
		endif
		
		if(iSlotsAvailable >= iRank3_Available)
			iRank3_Sending = iRank3_Available
		else
			iRank3_Sending = iSlotsAvailable
		endif
	elseif(aiRank == 4)
		int iSlotsAvailable = GetMaxAttackersForAssault(aiWorkshopID) - iTroopsSelected - iRank4_Sending - iLastKnownPersonalGuardCount_Rank4
		if(iSlotsAvailable < 0)
			iSlotsAvailable = 0
		endif
		
		if(iSlotsAvailable >= iRank4_Available)
			iRank4_Sending = iRank4_Available
		else
			iRank4_Sending = iSlotsAvailable
		endif
	elseif(aiRank == 5)
		int iSlotsAvailable = GetMaxAttackersForAssault(aiWorkshopID) - iTroopsSelected - iRank5_Sending - iLastKnownPersonalGuardCount_Rank5
		if(iSlotsAvailable < 0)
			iSlotsAvailable = 0
		endif
		
		if(iSlotsAvailable >= iRank5_Available)
			iRank5_Sending = iRank5_Available
		else
			iRank5_Sending = iSlotsAvailable
		endif
	endif
EndFunction


Function RemoveAllTroopCount(Int aiRank, Int aiSpecialUnitIndex = -1)
	if(aiSpecialUnitIndex >= 0)
		iSpecialUnits_Sending -= iSpecialUnitsRequested[aiSpecialUnitIndex]
		iSpecialUnitsRequested[aiSpecialUnitIndex] = 0		
	elseif(aiRank == 1)
		iRank1_Sending = 0
	elseif(aiRank == 2)
		iRank2_Sending = 0
	elseif(aiRank == 3)
		iRank3_Sending = 0
	elseif(aiRank == 4)
		iRank4_Sending = 0
	elseif(aiRank == 5)
		iRank5_Sending = 0
	endif
EndFunction


Actor[] Function GetAttackersForAssault(WorkshopScript akOriginOutpost, Int aiNeeded)
	Actor[] kAttackers = GetAttackers(akOriginOutpost, aiNeeded)
	int iFound = 0
	iFound += kAttackers.Length
	if(iFound < aiNeeded)
		WorkshopScript[] ExcludeOuposts = new WorkshopScript[1]
		ExcludeOuposts[0] = akOriginOutpost
		
		Actor[] kAdditionalAttackers = FindAvailableAttackers(GetFactionControlData(akOriginOutpost), aiNeeded - iFound, ExcludeOuposts)
		
		if(kAdditionalAttackers.Length > 0)
			int i = 0
			while(i < kAdditionalAttackers.Length)
				kAttackers.Add(kAdditionalAttackers[i])
				
				i += 1
			endWhile
		endif
	endif
	
	return kAttackers
EndFunction


Actor[] Function GetAttackers(WorkshopScript akOutpostRef, Int aiNeeded)
	Actor[] AvailableAttackers = new Actor[0]
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akOutpostRef)
	
	WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
	; Make sure not in raiding party	
	if(FactionOutposts.Find(akOutpostRef) >= 0)
		Int[] GrabTypes = new Int[1]
		GrabTypes[0] = iNPCType_Warrior
		
		Actor[] WarriorRefs = GetWorkshopActors(akOutpostRef, GrabTypes)
		
		int j = 0
		while(j < WarriorRefs.Length && aiNeeded > 0)
			Bool bInRaidingParty = InRaidingParty(WarriorRefs[j])
			Bool bInFaction = WarriorRefs[j].IsInFaction(PlayableFaction)
		
			if(WarriorRefs[j] && ! WarriorRefs[j].IsDead() && ! bInRaidingParty && bInFaction && ! WarriorRefs[j].HasKeyword(PreventAutoAddToAssault))
				AvailableAttackers.Add(WarriorRefs[j])
				aiNeeded -= 1
			endif
			
			j += 1
		endWhile
	endif
	
	return AvailableAttackers
EndFunction


Bool Function InRaidingParty(Actor akActorRef)
	int i = 0
	while(i < RaidingParties.Length)
		if(RaidingParties[i].Find(akActorRef) >= 0)
			return true
		endif
		
		i += 1
	endWhile
	
	return false
EndFunction


Actor[] Function FindAvailableAttackers(SimSettlements:FactionControlData aFromFaction, Int aiNeeded, WorkshopScript[] akExcludeOutposts = None)
	Actor[] kAttackers = new Actor[0]
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFromFaction)
	
	WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts

	int i = 0
	while(i < FactionOutposts.Length && aiNeeded > 0)
		Actor[] kTheseAttackers = new Actor[0]
		
		if(akExcludeOutposts.Find(FactionOutposts[i]) < 0)
			kTheseAttackers = GetAttackers(FactionOutposts[i], aiNeeded)
			
			aiNeeded -= kTheseAttackers.Length
			
			int j = 0
			while(j < kTheseAttackers.Length)
				kAttackers.Add(kTheseAttackers[j])
				
				j += 1
			endWhile
		endif
		
		i += 1
	endWhile
	
	return kAttackers
EndFunction


Bool Function SetupRaidingParty(Int aiRaidIndex, Actor[] akAttackerRefs)
	; Find an empty raiding party
	int i = 0
	int iRaidPartyIndex = -1
	while(i < RaidingParties.Length && iRaidPartyIndex < 0)
		if(RaidingParties[i].GetCount() == 0)
			iRaidPartyIndex = i
		endif
		
		i += 1
	endWhile
	
	Bool bRunRaid = true
	if(iRaidPartyIndex < 0)
		TooManyRaidsRunning.Show()
		bRunRaid = false
	endif
	
	if(aiRaidIndex >= ActiveAssaults.Length || ActiveAssaults[aiRaidIndex].iReserveID < 0 || ActiveAssaults[aiRaidIndex].kOriginWorkshopRef == None)
		ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to setup the raiding party. Requested raid index: " + aiRaidIndex + ", ActiveAssaults array: " + ActiveAssaults)
		ProblemStartingAssault.Show()
		bRunRaid = false
	endif
	
	if(bRunRaid)
		; Check if we're attacking our own Vassal, in which case we need to pull out our guards
		if(ActiveAssaults[aiRaidIndex].AttackingFactionData == GetFactionControlData(ActiveAssaults[aiRaidIndex].kTargetWorkshopRef))
			Int[] iGrabTypes = new Int[0]
			iGrabTypes.Add(iNPCType_Guard)
			
			Actor[] VassalGuards = SoldierManager.GetWorkshopActors(ActiveAssaults[aiRaidIndex].kTargetWorkshopRef, iGrabTypes)
			i = 0
			while(i < VassalGuards.Length)
				SoldierManager.AddActorToOutpost(VassalGuards[i], ActiveAssaults[aiRaidIndex].kOriginWorkshopRef)
				VassalGuards[i].EvaluatePackage()
				
				i += 1
			endWhile
		endif
		
		
		Float fFoodBuff = Utility.RandomFloat()
		MessHallBuffRandomizer.SetValue(fFoodBuff)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(ActiveAssaults[aiRaidIndex].AttackingFactionData)
		
		i = 0
		while(i < akAttackerRefs.Length)
			RaidingParties[iRaidPartyIndex].AddRef(akAttackerRefs[i])
			
			WorkshopScript thisWorkshop = akAttackerRefs[i].GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
			int iThisWorkshopID = thisWorkshop.GetWorkshopID()
			
			SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iThisWorkshopID)
			
			; Move the attacker to this settlement so the actor values will load correctly
			akAttackerRefs[i].MoveTo(thisWorkshop)
			
			; Ensure each is in their power armor if they own it
			SoldierManager.EquipOwnedPowerArmor(akAttackerRefs[i])
			
			; Check if they trained to a level up off camera
			SoldierManager.ProcessTraining(akAttackerRefs[i])
			
			; Add all attacker buffs based on leader and special buildings in the settlement each attacker is from
			Float fRank = akAttackerRefs[i].GetValue(SoldierLevel)
			if(fRank >= 4)
				Attackers_Rank5.AddRef(akAttackerRefs[i])
			endif
			
			Bool bLeaderBoostToMessHall = false
			if(thisDataStore)
				bLeaderBoostToMessHall = thisDataStore.bMessHallBuff
				
				if(thisDataStore.bLeaderProvidedMeleeDamageBuff)
					LeaderMeleeBuff.AddRef(akAttackerRefs[i])
				endif
			endIf
			
			if(thisWorkshop)
				int j = 0
				while(j < SpecialBuildingTypes.Length)
					Bool bAddBuff = true
					Bool bMessHall = false
					if(SpecialBuildingTypes[j].PlotTypeOverrideKeyword == FieldHospitalKeyword)
						if(fRank > 4)
							bAddBuff = false
						endif
					elseif(SpecialBuildingTypes[j].PlotTypeOverrideKeyword == MessHallKeyword)
						bMessHall = true
						
						if(SoldierManager.Settings_SoldierNeedsRequirement.GetValueInt() == 1 && thisFactionDataStore.iProduction_Rations < thisFactionDataStore.iNeeds_Rations)
							bAddBuff = false
						endif
					endif
					
					if(bAddBuff)
						if(bLeaderBoostToMessHall && bMessHall && thisWorkshop.myLocation.HasRefType(SpecialBuildingTypes[j].L3RefType))
							; Use our super food boost
							LeaderMessHallBonusBuff.AddRef(akAttackerRefs[i])
						elseif(thisWorkshop.myLocation.HasRefType(SpecialBuildingTypes[j].L3RefType) || (bLeaderBoostToMessHall && bMessHall && thisWorkshop.myLocation.HasRefType(SpecialBuildingTypes[j].L2RefType)))
							; If leader boost, then allow L3 buff with L2 mess hall
							if(SpecialBuildingTypes[j].AttackerBonusAliasL3 != None)
								SpecialBuildingTypes[j].AttackerBonusAliasL3.AddRef(akAttackerRefs[i])
							endif
							
							if(SpecialBuildingTypes[j].PlotTypeOverrideKeyword == ArmoryKeyword)
								SoldierManager.EquipSoldier(akAttackerRefs[i], thisWorkshop, 3)
							endif
						elseif(thisWorkshop.myLocation.HasRefType(SpecialBuildingTypes[j].L2RefType) || (bLeaderBoostToMessHall && bMessHall && thisWorkshop.myLocation.HasRefType(SpecialBuildingTypes[j].L1RefType)))
							; If leader boost, then allow L2 buff with L1 mess hall
							if(SpecialBuildingTypes[j].AttackerBonusAliasL2 != None)
								SpecialBuildingTypes[j].AttackerBonusAliasL2.AddRef(akAttackerRefs[i])
							endif
							
							if(SpecialBuildingTypes[j].PlotTypeOverrideKeyword == ArmoryKeyword)
								SoldierManager.EquipSoldier(akAttackerRefs[i], thisWorkshop, 2)
							endif
						elseif(thisWorkshop.myLocation.HasRefType(SpecialBuildingTypes[j].L1RefType))
							if(SpecialBuildingTypes[j].AttackerBonusAliasL1 != None)
								SpecialBuildingTypes[j].AttackerBonusAliasL1.AddRef(akAttackerRefs[i])
							endif
							
							if(SpecialBuildingTypes[j].PlotTypeOverrideKeyword == ArmoryKeyword)
								SoldierManager.EquipSoldier(akAttackerRefs[i], thisWorkshop, 1)
							endif
						endif
					endif
				
					j += 1
				endWhile
			endif
			
			i += 1
		endWhile
		
		RaidingParties[iRaidPartyIndex].RemoveFromFaction(WorkshopNPCFaction)
		
		; Send our raiding party to the assault quest/location
		SimSettlements:FactionControlData thisFactionControlData = ActiveAssaults[aiRaidIndex].AttackingFactionData
		AssaultManager.SetupAttackers(ActiveAssaults[aiRaidIndex].iReserveID, thisFactionControlData.FactionForm, aOtherAttackers = RaidingParties[iRaidPartyIndex])
		
		ActiveAssaults[aiRaidIndex].RaidingParty = RaidingParties[iRaidPartyIndex]
		ActiveAssaults[aiRaidIndex].bRaidConfigured = true
		
		; Add Personal Guards to assault count and some of the ref collections needed for them to participate
		if(iLastKnownPersonalGuardCount > 0) ; Using this count check as a proxy to avoid having to double-check faction data, if we later add support for mixed faction squads, this will have to be reconsidered
			ActiveAssaults[aiRaidIndex].iStartingAttackers += iLastKnownPersonalGuardCount
			WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(ActiveAssaults[aiRaidIndex].iReserveID) as WorkshopFramework:AssaultSettlement
			RefCollectionAlias PersonalGuards = SquadManager.Squads[SquadManager.iActiveSquadIndex]
			asAssault.Attackers.AddRefCollection(PersonalGuards)
			asAssault.PlayerAllies.AddRefCollection(PersonalGuards)
		endif 
		
		; Tell the assault manager we're ready to start
		AssaultManager.SetupComplete(ActiveAssaults[aiRaidIndex].iReserveID)
		
		return true
	else
		CancelAssault(aiRaidIndex)
		
		return false
	endif
EndFunction


Function CancelAssault(Int aiRaidIndex)
	ReturnRaidingPartyHome(ActiveAssaults[aiRaidIndex].RaidingParty, ActiveAssaults[aiRaidIndex].kOriginWorkshopRef)
	
	ActiveAssaults[aiRaidIndex].bRaidCanceled = true
	
	Quest AssaultQuest = AssaultManager.FindAssaultQuest(ActiveAssaults[aiRaidIndex].iReserveID)
	
	if(AssaultQuest)
		AssaultQuest.Stop()
	endif
	
	Var[] kArgs = new Var[6]
	kArgs[0] = ActiveAssaults[aiRaidIndex].iReserveID
	kArgs[1] = ActiveAssaults[aiRaidIndex].kOriginWorkshopRef
	kArgs[2] = ActiveAssaults[aiRaidIndex].kTargetWorkshopRef
	; SimSettlements:FactionControlData entries
	kArgs[3] = ActiveAssaults[aiRaidIndex].AttackingFactionData 
	kArgs[4] = ActiveAssaults[aiRaidIndex].DefendingFactionData
	kArgs[5] = aiRaidIndex

	SendCustomEvent("AssaultAbandoned", kArgs)
endFunction



Function ReturnRaidingPartyHome(RefCollectionAlias aRaidingParty = None, ObjectReference akHomeWorkshop = None)
	int iRaidIndex
	;Debug.TraceStack(">>>>>>> ReturnRaidingPartyHome. Vars Sent: aRaidingParty " + aRaidingParty + ", akHomeWorkshop " + akHomeWorkshop)
	if(aRaidingParty == None)
		if(akHomeWorkshop != None)
			iRaidIndex = ActiveAssaults.FindStruct("kOriginWorkshopRef", akHomeWorkshop as WorkshopScript)
			
			if(iRaidIndex >= 0)
				aRaidingParty = ActiveAssaults[iRaidIndex].RaidingParty
			endif
		endif
	else
		iRaidIndex = ActiveAssaults.FindStruct("RaidingParty", aRaidingParty)
	endif

	if(iRaidIndex >= 0 && ! akHomeWorkshop)
		akHomeWorkshop = ActiveAssaults[iRaidIndex].kOriginWorkshopRef
	endif
	
	if( ! aRaidingParty)
		ModTraceCustom(sConquerorLog, "[OutpostManager] ReturnRaidingPartyHome called without a raiding party (or workshop to find a raiding party for).")
		
		return
	endif
	
	int i = 0
	while(i < aRaidingParty.GetCount())
		Actor thisActor = aRaidingParty.GetAt(i) as Actor
		RefCollectionAlias VirtualAttackers = SoldierManager.VirtualAttackers
		
		if(VirtualAttackers.Find(thisActor) >= 0 || thisActor.HasKeyword(VirtualUnitKeyword))
			;Debug.Trace(">>>>>>>>>>>>>> Virtual actor " + thisActor + " found - disabling")
			VirtualAttackers.RemoveRef(thisActor)
			thisActor.SetLinkedRef(None, WorkshopLinkHome)
			thisActor.Disable(false)
			thisActor.Delete()
		elseif( ! thisActor.IsDead())
			ObjectReference kHomeRef = thisActor.GetLinkedRef(WorkshopLinkSpawn)
			
			if(kHomeRef)
				thisActor.MoveTo(kHomeRef)
			elseif(akHomeWorkshop)
				thisActor.MoveTo(akHomeWorkshop)
			else
				ObjectReference kWorkshop = thisActor.GetLinkedRef(WorkshopItemKeyword)
				if(kWorkshop)
					thisActor.MoveTo(kWorkshop)
				endif					
			endif
		endif
		
		i += 1
	endWhile
	
	aRaidingParty.RemoveAll()
EndFunction


; 4.1.0 - Moved this to SoldierManager
Actor[] Function GetWorkshopActors(WorkshopScript akWorkshopRef, Int[] aiNPCTypes = None)
	return SoldierManager.GetWorkshopActors(akWorkshopRef, aiNPCTypes)
EndFunction


Function ConfigureSettlementControl(SimSettlements:FactionControlData aFactionControl, WorkshopScript akWorkshopRef)
	; Update Data Store
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	thisDataStore.ControllingFactionOverrides = aFactionControl
	thisDataStore.ControllingFaction = aFactionControl.FactionForm
	
	; Also store the data in the default sim settlements data store, which will be used for applying decorations and soundscape overrides
	AutoBuilder:DynamicDataStore SSDataStore = AutoBuildParent.GetDataStore(akWorkshopRef.GetWorkshopID())
	
	if(akWorkshopRef.HasKeyword(OutpostKeyword))
		SSDataStore.ControllingFactionOverrides = aFactionControl
		SSDataStore.ControllingFaction = aFactionControl.FactionForm	
	else
		SSDataStore.VassalToFaction = aFactionControl.FactionForm	
	endif
EndFunction


Bool Function IsConquerorOutpostOrVassal(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)	
		return false
	endif
	
	if(akWorkshopRef.HasKeyword(OutpostKeyword) || akWorkshopRef.HasKeyword(VassalKeyword))
		return true
	endif
	
	return false
endFunction


SimSettlementsConqueror:OutpostData[] Function FindOutpostDataStoresForFaction(Faction akFaction)
	SimSettlementsConqueror:OutpostData[] DataStores = new SimSettlementsConqueror:OutpostData[0]
	
	int i = 0
	while(i < OutpostDataStores.Length)
		if(OutpostDataStores[i].ControllingFaction == akFaction)
			DataStores.Add(OutpostDataStores[i])
		endif
		
		i += 1
	endWhile
	
	return DataStores
EndFunction


Function ClearSettlementControlDataFromOutpostDataStore(WorkshopScript akWorkshopRef, Bool abClearPlayerControl = false)
	; Update Data Store
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	thisDataStore.ControllingFactionOverrides = None
	thisDataStore.ControllingFaction = None
	
		; 4.1.0 Leaving the below code in for legacy support, but the faction name holder is now kept in the FactionManager quest
	if(thisDataStore.kFactionNameHolderRef && thisDataStore.bFactionNameHolderIsTemporary)
		thisDataStore.kFactionNameHolderRef.Disable(false)
		thisDataStore.kFactionNameHolderRef.Delete()
	endif
	
	if(abClearPlayerControl)
		thisDataStore.bPlayerOperated = false
	endif
	
	thisDataStore.kFactionNameHolderRef = None
EndFunction


Function MakeMainOutpost(WorkshopScript akWorkshopRef, SimSettlements:FactionControlData aFactionControl)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionControl)
	
	if(thisFactionDataStore.Outposts.Find(akWorkshopRef) < 0)
		EstablishOutpost(aFactionControl, akWorkshopRef)
	endif
	
	thisFactionDataStore.MainOutpost = akWorkshopRef
	
	Var[] kArgs = new Var[2]
	kArgs[0] = akWorkshopRef
	kArgs[1] = aFactionControl
	
	SendCustomEvent("MainOutpostChanged", kArgs)
EndFunction


Function EstablishOutpost(SimSettlements:FactionControlData aFactionControl, WorkshopScript akWorkshopRef)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionControl)
	
	ConfigureSettlementControl(aFactionControl, akWorkshopRef)
	
	; Setup workshop as outpost
	akWorkshopRef.AddKeyword(WorkshopType02)
	if(aFactionControl.iFactionType == iFactionType_Conqueror) 
		akWorkshopRef.myLocation.SetKeywordData(WorkshopType02, 1.0) ; Controls dialogue variables
	endif
	
	akWorkshopRef.AddKeyword(OutpostKeyword)
	akWorkshopRef.myLocation.SetKeywordData(OutpostKeyword, 1.0)
	
	
	if(thisFactionDataStore.Outposts == None)
		thisFactionDataStore.Outposts = new WorkshopScript[0]
		; Faction being established for fist time, record this time as the last attack so the first eligible attack happens after this
		thisFactionDataStore.fLastAttackOnMainBase = Utility.GetCurrentGameTime()
	endif
	
	if(thisFactionDataStore.Outposts.Find(akWorkshopRef) < 0)
		thisFactionDataStore.Outposts.Add(akWorkshopRef)
	endif
	
	SoldierManager.ConfigureDefaultNPCClassForResidents(akWorkshopRef, aFactionControl)
	
	Var[] kArgs = new Var[2]
	kArgs[0] = akWorkshopRef
	kArgs[1] = aFactionControl
	
	SendCustomEvent("OutpostEstablished", kArgs)	
EndFunction


Function DismantleOutpost(WorkshopScript akWorkshopRef, Bool abClearFactionControl = true, Bool abClearPlayerControl = false, Bool abClearNPCRelated = true)
	; Clear Outpost status from this workshop
	SimSettlements:FactionControlData LastControlledBy = GetFactionControlData(akWorkshopRef)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(LastControlledBy)
	
	int iIndex = thisFactionDataStore.Outposts.Find(akWorkshopRef)
	if(iIndex > -1)
		thisFactionDataStore.Outposts.Remove(iIndex)
	endif
	
	akWorkshopRef.RemoveKeyword(WorkshopType02)
	akWorkshopRef.myLocation.SetKeywordData(WorkshopType02, 0.0)
	akWorkshopRef.RemoveKeyword(OutpostKeyword)
	akWorkshopRef.myLocation.SetKeywordData(OutpostKeyword, 0.0)
	
	if(abClearNPCRelated)
		; Clear NPC Class for all residents - this will remove them from any counters
		SoldierManager.ClearNPCClassesFromResidents(akWorkshopRef)
		; Break any patrols ending at this settlement
		SoldierManager.EndPatrolsToSettlement(akWorkshopRef)
	endIf
	
	if(abClearFactionControl)
		ClearSettlementControlDataFromOutpostDataStore(akWorkshopRef, abClearPlayerControl)
		
		; Also claer the data in the default sim settlements data store, which will be used for applying decorations and soundscape overrides
		AutoBuilder:DynamicDataStore SSDataStore = AutoBuildParent.GetDataStore(akWorkshopRef.GetWorkshopID())
		
		SSDataStore.ControllingFactionOverrides = None
		SSDataStore.ControllingFaction = None
	endif
	
	if(abClearPlayerControl)
		akWorkshopRef.SetOwnedByPlayer(false)
		
		SoldierManager.ClearUnassignedFromAliases(akWorkshopRef)
	endif
	
	Var[] kArgs = new Var[4]
	kArgs[0] = akWorkshopRef
	kArgs[1] = LastControlledBy
	kArgs[2] = abClearFactionControl
	kArgs[3] = abClearPlayerControl
	SendCustomEvent("OutpostDismantled", kArgs)
EndFunction


Function EstablishVassal(SimSettlements:FactionControlData aFactionControl, WorkshopScript akWorkshopRef)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionControl)
	
	ConfigureSettlementControl(aFactionControl, akWorkshopRef)
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	; Setup workshop as vassal
	akWorkshopRef.AddKeyword(WorkshopType02Vassal)
	if(aFactionControl.iFactionType == iFactionType_Conqueror) 
		akWorkshopRef.myLocation.SetKeywordData(WorkshopType02Vassal, 1.0) ; sets anti-raider dialogue
	endif
	akWorkshopRef.AddKeyword(VassalKeyword)
	akWorkshopRef.myLocation.SetKeywordData(VassalKeyword, 1.0)	
	(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).VassalToFaction = aFactionControl.FactionForm
	OutpostDataStores[iWorkshopID].VassalToFaction = aFactionControl.FactionForm
	
	if(thisFactionDataStore.Vassals == None)
		thisFactionDataStore.Vassals = new WorkshopScript[0]
	endif
	
	if(thisFactionDataStore.Vassals.Find(akWorkshopRef) < 0)
		thisFactionDataStore.Vassals.Add(akWorkshopRef)
	endif
	
	if(FactionControlManager.Settings_PlayerOwnsVassals.GetValue() == 0)
		; Set Involvement settings to low for non-owned vassals
			; Involvement is a global, so just set it temporarily so that CityPlanManager.SetupLocalCityOptions uses that value
		Int iPreviousValue = Setting_CityBuildingLocalSet.GetValueInt()
		Setting_CityBuildingLocalSet.SetValueInt(0)
		
		; Update actual options
		CityPlanManager.SetupLocalCityOptions(iWorkshopID)
		
		; Restore previous setting player had
		Setting_CityBuildingLocalSet.SetValueInt(iPreviousValue)
	endif
	
	SoldierManager.ConfigureDefaultNPCClassForResidents(akWorkshopRef, aFactionControl)
	
	Var[] kArgs = new Var[2]
	kArgs[0] = akWorkshopRef
	kArgs[1] = aFactionControl
	
	SendCustomEvent("VassalEstablished", kArgs)
EndFunction


Function DismantleVassal(WorkshopScript akWorkshopRef, Bool abClearFactionControl = true, Bool abClearPlayerControl = false, Bool abClearNPCRelated = true)
	; Clear Vassal status from this workshop
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
	
	int iIndex = thisFactionDataStore.Vassals.Find(akWorkshopRef)
	if(iIndex > -1)
		thisFactionDataStore.Vassals.Remove(iIndex)
	endif
	
	akWorkshopRef.RemoveKeyword(WorkshopType02Vassal)
	akWorkshopRef.myLocation.SetKeywordData(WorkshopType02Vassal, 0.0)
	akWorkshopRef.RemoveKeyword(VassalKeyword)
	akWorkshopRef.myLocation.SetKeywordData(VassalKeyword, 0.0)
	(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).VassalToFaction = None
	OutpostDataStores[iWorkshopID].VassalToFaction = None
	
	if(abClearNPCRelated)
		; Clear NPC Class for all residents - this will remove them from any counters
		SoldierManager.ClearNPCClassesFromResidents(akWorkshopRef)
		; Break any patrols ending at this settlement
		SoldierManager.EndPatrolsToSettlement(akWorkshopRef)
	endIf
	
	SimSettlements:FactionControlData LastControlledBy = GetFactionControlData(akWorkshopRef)
	
	if(abClearFactionControl)
		ClearSettlementControlDataFromOutpostDataStore(akWorkshopRef, abClearPlayerControl)
		
		; Also clear the data in the default sim settlements data store, which will be used for applying decorations and soundscape overrides
		AutoBuilder:DynamicDataStore SSDataStore = AutoBuildParent.GetDataStore(akWorkshopRef.GetWorkshopID())
		
		SSDataStore.VassalToFaction = None
	endif
	
	if(abClearPlayerControl)
		akWorkshopRef.SetOwnedByPlayer(false)
		
		SoldierManager.ClearUnassignedFromAliases(akWorkshopRef)
	endif
	
	Var[] kArgs = new Var[4]
	kArgs[0] = akWorkshopRef
	kArgs[1] = LastControlledBy
	kArgs[2] = abClearFactionControl
	kArgs[3] = abClearPlayerControl
	SendCustomEvent("VassalDismantled", kArgs)
EndFunction


SimSettlementsConqueror:OutpostData Function GetOutpostDataStore(int aiWorkshopID)
	if(OutpostDataStores.Length > aiWorkshopID)
		return OutpostDataStores[aiWorkshopID]
	else
		UpdateOupostDataStores()
		
		return GetOutpostDataStore(aiWorkshopID)
	endif
EndFunction


Function UpdateOupostDataStores()
	if(bUpdateOutpostDataStoresBlock || ! WorkshopParent)
		return
	endif
		
	bUpdateOutpostDataStoresBlock = true
	
	if(OutpostDataStores == None || ! OutpostDataStores.Length)
		OutpostDataStores = new SimSettlementsConqueror:OutpostData[0]
	endif
	
	
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	int i = 0
	if(OutpostDataStores.Length != Workshops.Length)
		while(i < Workshops.Length)
			if(OutpostDataStores.Length <= i || OutpostDataStores[i].IsDisabled() || ! (OutpostDataStores[i] as SimSettlementsConqueror:OutpostData).IsBoundGameObjectAvailable())
				ConfigureOutpostDataStore(i)
			endif
			
			i += 1
		endWhile
	endif
	
	bUpdateOutpostDataStoresBlock = false
EndFunction


Function ConfigureOutpostDataStore(int aiWorkshopID)
	if(OutpostDataStores.Length <= aiWorkshopID || ! (OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).IsBoundGameObjectAvailable())
		ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
	
		ObjectReference storageRef = kSpawnAt.PlaceAtMe(OutpostDataHolderForm, 1, true, false, false)
		storageRef.AddKeyword(OptionsManager.PreventTSExport)
		
		SimSettlementsConqueror:OutpostData storage = storageRef as SimSettlementsConqueror:OutpostData
		if(storage)
			InitializeOutpostDataStore(storage)
			
			; Store the workshop ID so we can always back reference it
			storage.iWorkshopID = aiWorkshopID
			
			if(OutpostDataStores.Length < (aiWorkshopID+1))
				OutpostDataStores.Add(storage)
			else
				OutpostDataStores[aiWorkshopID] = None
				OutpostDataStores[aiWorkshopID] = storage
			endif
		else
			if(storageRef)
				ModTraceCustom(sConquerorLog, "[OutpostManager] Could not cast placed object as SimSettlementsConqueror:OutpostData for workshop " + aiWorkshopID)
			else
				ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to create data store ref for workshop " + aiWorkshopID)
			endif
		endif
	endif
EndFunction


Function InitializeOutpostDataStore(SimSettlementsConqueror:OutpostData akDataStore)
	; Placeholder function in case we add arrays to the datastores
EndFunction



Int Function RecordActiveAssault(Int aiReserveID, Int aiCaptureType, WorkshopScript akTargetWorkshopRef, WorkshopScript akOriginWorkshopRef = None, SimSettlements:FactionControlData aAttackingFaction = None, SimSettlements:FactionControlData aDefendingFaction = None, RefCollectionAlias aRaidingParty = None, RefCollectionAlias aPreplacedDefenders = None)
	; Get Edit Lock 
	int iLockKey = GetLock()
	if(iLockKey <= GENERICLOCK_KEY_NONE)
        ModTraceCustom(sConquerorLog, "[OutpostManager] RecordActiveAssault Unable to get lock!", 2)
		
		return -1
	endif
	
	;
	; Lock acquired - do work
	;	
	
	if( ! ActiveAssaults || ActiveAssaults.Length == 0)
		ActiveAssaults = new ActiveAssault[0]
	endif
	
	Int iActiveAssaultIndex
	
	ActiveAssault newRaid = new ActiveAssault
	
	newRaid.bRaidSlotAvailable = false
	newRaid.iReserveID = aiReserveID
	newRaid.iCaptureType = aiCaptureType
	newRaid.AttackingFactionData = aAttackingFaction
	newRaid.DefendingFactionData = aDefendingFaction
	newRaid.RaidTargetLocation = akTargetWorkshopRef.myLocation
	newRaid.kTargetWorkshopRef = akTargetWorkshopRef
	newRaid.kOriginWorkshopRef = akOriginWorkshopRef
	newRaid.RaidingParty = aRaidingParty
	newRaid.DefendingNPCs = aPreplacedDefenders
	
	;iRaidResult = -1
	;iStartingDefenders = 0
	;bRaidConfigured = false
	;bRaidCanceled = false
	;bRaidStarted = false
	;bRaidCompleted = false
	;bRaidingPartyWaitingToReturnHome = false
	
	int i = 0
	int iOverwriteRaidIndex = -1
	while(i < ActiveAssaults.Length && iOverwriteRaidIndex < 0)
		if(ActiveAssaults[i].bRaidCompleted || ActiveAssaults[i].bRaidCanceled || ActiveAssaults[i].kTargetWorkshopRef == None)
			iOverwriteRaidIndex = i
			
			ReturnRaidingPartyHome(ActiveAssaults[i].RaidingParty, ActiveAssaults[i].kOriginWorkshopRef)
			
			
			Quest AssaultQuest = AssaultManager.FindAssaultQuest(ActiveAssaults[i].iReserveID)
		
			if(AssaultQuest)
				AssaultQuest.Stop()
			endif
		endif
		
		i += 1
	endWhile
	
	if(iOverwriteRaidIndex >= 0)
		ActiveAssaults[iOverwriteRaidIndex] = newRaid
		iActiveAssaultIndex = iOverwriteRaidIndex
	else
		ActiveAssaults.Add(newRaid)
		iActiveAssaultIndex = ActiveAssaults.Length - 1
	endif	
	
	; Release Edit Lock
	if(ReleaseLock(iLockKey) < GENERICLOCK_KEY_NONE )
         ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to release lock " + iLockKey + "!", 2)
    endif
	
	return iActiveAssaultIndex
EndFunction


Function ClearActiveAssault(int aiActiveAssaultIndex)
	; Get Edit Lock 
	int iLockKey = GetLock()
	if(iLockKey <= GENERICLOCK_KEY_NONE)
        ModTraceCustom(sConquerorLog, "[OutpostManager] ClearActiveAssault Unable to get lock!", 2)
		
		return
	endif
	
	;
	; Lock acquired - do work
	;
	
	if(ActiveAssaults.Length > aiActiveAssaultIndex)
		if(ActiveAssaults[aiActiveAssaultIndex].RaidingParty != None)
			ReturnRaidingPartyHome(ActiveAssaults[aiActiveAssaultIndex].RaidingParty)
		endif
		
		if(ActiveAssaults[aiActiveAssaultIndex].DefendingNPCs != None)
			ActiveAssaults[aiActiveAssaultIndex].DefendingNPCs.RemoveAll()
		endif
		
		Quest AssaultQuest = AssaultManager.FindAssaultQuest(ActiveAssaults[aiActiveAssaultIndex].iReserveID)
	
		if(AssaultQuest)
			AssaultQuest.Stop()
		endif
		
		ActiveAssaults[aiActiveAssaultIndex] = new ActiveAssault
	endif
	
	; Release Edit Lock
	if(ReleaseLock(iLockKey) < GENERICLOCK_KEY_NONE )
         ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to release lock " + iLockKey + "!", 2)
    endif
EndFunction



Int Function RecordActiveRaid(Int aiReserveID, Int aiCaptureType, WorkshopScript akTargetWorkshopRef, SimSettlements:FactionControlData aAttackingFaction = None, SimSettlements:FactionControlData aDefendingFaction = None)
	; Get Edit Lock 
	int iLockKey = GetLock()
	if(iLockKey <= GENERICLOCK_KEY_NONE)
        ModTraceCustom(sConquerorLog, "[OutpostManager] RecordActiveRaid Unable to get lock!", 2)
		
		return -1
	endif
	
	;
	; Lock acquired - do work
	;	
	
	if( ! ActiveRaids || ActiveRaids.Length == 0)
		ActiveRaids = new ActiveRaid[0]
	endif
	
	Int iActiveRaidIndex
	
	; Find an empty defender party
	int i = 0
	int iDefenderAliasIndex = -1
	while(i < SettlementDefenders.Length && iDefenderAliasIndex < 0)
		if(SettlementDefenders[i].GetCount() == 0)
			iDefenderAliasIndex = i
		endif
		
		i += 1
	endWhile
	
	ActiveRaid newRaid = new ActiveRaid
	
	newRaid.bRaidSlotAvailable = false
	newRaid.iReserveID = aiReserveID
	newRaid.iCaptureType = aiCaptureType
	newRaid.AttackingFactionData = aAttackingFaction
	newRaid.DefendingFactionData = aDefendingFaction
	newRaid.kTargetWorkshopRef = akTargetWorkshopRef
	newRaid.fTimeQueued = Utility.GetCurrentGameTime()
	newRaid.DefendingNPCs = SettlementDefenders[iDefenderAliasIndex]
	;bool bRaidConfigured = false
	;bool bRaidStarted = false
	;bool bRaidCompleted = false
	
	i = 0
	int iOverwriteRaidIndex = -1
	while(i < ActiveRaids.Length && iOverwriteRaidIndex < 0)
		if(ActiveRaids[i].bRaidCompleted || ActiveRaids[i].kTargetWorkshopRef == None)
			iOverwriteRaidIndex = i
			
			; Confirm quest isn't still running - if so stop it
			Quest AssaultQuest = AssaultManager.FindAssaultQuest(ActiveRaids[i].iReserveID)
		
			if(AssaultQuest)
				AssaultQuest.Stop()
			endif
		endif
		
		i += 1
	endWhile
	
	if(iOverwriteRaidIndex >= 0)
		ActiveRaids[iOverwriteRaidIndex] = newRaid
		iActiveRaidIndex = iOverwriteRaidIndex
	else
		ActiveRaids.Add(newRaid)
		iActiveRaidIndex = ActiveRaids.Length - 1
	endif	
	
	; Release Edit Lock
	if(ReleaseLock(iLockKey) < GENERICLOCK_KEY_NONE )
         ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to release lock " + iLockKey + "!", 2)
    endif
	
	return iActiveRaidIndex
EndFunction


Function ClearActiveRaid(int aiActiveRaidIndex)
	; Get Edit Lock 
	int iLockKey = GetLock()
	if(iLockKey <= GENERICLOCK_KEY_NONE)
        ModTraceCustom(sConquerorLog, "[OutpostManager] ClearActiveRaid Unable to get lock!", 2)
		
		return
	endif
	
	;
	; Lock acquired - do work
	;
	
	if(ActiveRaids.Length > aiActiveRaidIndex)
		; Confirm quest isn't still running - if so stop it
		Quest AssaultQuest = AssaultManager.FindAssaultQuest(ActiveRaids[aiActiveRaidIndex].iReserveID)
	
		if(AssaultQuest)
			AssaultQuest.Stop()
		endif
		
		if(ActiveRaids[aiActiveRaidIndex].DefendingNPCs != None)
			ActiveRaids[aiActiveRaidIndex].DefendingNPCs.RemoveAll()
		endif
		
		ActiveRaids[aiActiveRaidIndex] = new ActiveRaid
	endif
	
	; Release Edit Lock
	if(ReleaseLock(iLockKey) < GENERICLOCK_KEY_NONE )
         ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to release lock " + iLockKey + "!", 2)
    endif
EndFunction


Int Function GetVirtualPopulation(WorkshopScript akOutpostRef, Bool abOnlyCountIfBedRequired = true)
	int iVirtualPopulation = 0
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akOutpostRef.GetWorkshopID())
	
	if(thisDataStore && thisDataStore.VirtualUnits != None && thisDataStore.VirtualUnits.Length > 0)
		int i = 0
		while(i < thisDataStore.VirtualUnits.Length)
			if( ! abOnlyCountIfBedRequired || thisDataStore.VirtualUnits[i].UnitData.bRequiresBed)
				iVirtualPopulation += thisDataStore.VirtualUnits[i].iCount
			endif
			
			i += 1
		endWhile
	endif
	
	return iVirtualPopulation
EndFunction


Bool Function OutpostHasSpace(WorkshopScript akOutpostRef)
	int iCurrentPopulation = akOutpostRef.GetBaseValue(PopulationAV) as Int + GetVirtualPopulation(akOutpostRef)
	int iBeds = ResourceManager.GetTotalBeds(akOutpostRef)
		
	return iBeds > iCurrentPopulation
EndFunction


Bool Function DonateCaps(Int aiWorkshopID, Int aiCaps, Bool abFromPlayer = true)
	if(OutpostDataStores[aiWorkshopID].ControllingFactionOverrides == None)
		return false
	endIf
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(OutpostDataStores[aiWorkshopID].ControllingFactionOverrides)
	
	if(thisFactionDataStore)
		if(abFromPlayer)
			if(PlayerRef.GetItemCount(Caps001) >= aiCaps)
				PlayerRef.RemoveItem(Caps001, aiCaps)
			else
				return false
			endif
		endif
		
		thisFactionDataStore.iRecruitmentResources += aiCaps
	
		return true
	else
		return false
	endif
EndFunction


Int Function CountFactionControlledWorkshops(Faction aControllingFaction, Bool abOutpostsOnly = false)
	int iControlled = 0
	
	int i = 0
	while(i < OutpostDataStores.Length)
		if(OutpostDataStores[i].ControllingFaction == aControllingFaction && ( ! abOutpostsOnly || OutpostDataStores[i].VassalToFaction == None))
			iControlled += 1
		endif
		
		i += 1
	endWhile
	
	return iControlled
EndFunction


Function CheckForAttacks()
	int iCurrentActiveRaids = CountActiveRaids(abClearFinished = true)
	
	if(iCurrentActiveRaids >= iMaxSimultaneousQueuedRaids)
		return
	endif
	
	SimSettlementsConqueror:FactionData[] FactionDataStores = FactionManager.FactionDataStores
	int i = 0
	while(i < FactionDataStores.Length)
		int iTriggeredAttacksAgainstFaction = 0
		int iMaxAttacksAgainstFaction = GetMaxSimultaneousRaidsAgainstFaction(FactionDataStores[i].FactionControlDataForm) ; The more territory a faction controls, the more places can be attacked simultaneously
		
		WorkshopScript[] FactionSettlements = new WorkshopScript[0]
		int j = 0
		; 4.1.0 - Allow Vassals to be attacked
		if(gSettings_PreventAttacksOnVassals.GetValueInt() == 0)
			while(j < FactionDataStores[i].Vassals.Length)
				FactionSettlements.Add(FactionDataStores[i].Vassals[j])
				
				j += 1
			endWhile
		endif
		
		j = 0
		if(gSettings_PreventAttacksOnOutposts.GetValueInt() == 0)
			while(j < FactionDataStores[i].Outposts.Length)
				FactionSettlements.Add(FactionDataStores[i].Outposts[j])
				j += 1
			endWhile
		endif
		
		ModTraceCustom(sConquerorLog, "Checking " + FactionSettlements.Length + " settlements controlled by " + FactionDataStores[i].FactionControlDataForm + " for raid eligibility... ActiveRaids: " + CountActiveRaids() + ", iMaxSimultaneousQueuedRaid: " + iMaxSimultaneousQueuedRaids + ", iMaxAttacksAgainstFaction: " + iMaxAttacksAgainstFaction)
		j = 0
		while(j < FactionSettlements.Length)
			if(iTriggeredAttacksAgainstFaction < iMaxAttacksAgainstFaction && ShouldBeRaided(FactionSettlements[j]))
				iTriggeredAttacksAgainstFaction += 1
				
				int[] NPCTypes = new Int[2]
				NPCTypes[0] = iNPCType_Guard
				NPCTypes[1] = iNPCType_Warrior
				
				int iWorkshopID = FactionSettlements[j].GetWorkshopID()
				
				Actor[] kGuards = GetWorkshopActors(FactionSettlements[j], NPCTypes)
				if(kGuards.Length == 0 && FactionSettlements[j] != FactionDataStores[i].MainOutpost && gSettings_PreventHostileTakeover.GetValueInt() == 0 && FactionDataStores[i].fFactionEstablishedTimestamp + fDaysBeforeHostileTakeoversBegin < Utility.GetCurrentGameTime())
					; No one defending, make a faction take over outpost - warn player they lost control
					if(GetOutpostDataStore(iWorkshopID).bLeaderPreventsHostileTakeover)
						OutpostLeader.ForceRefTo((AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).kLeader)
						SettlementLocationNameAlias.ForceLocationTo(FactionSettlements[j].myLocation)
						
						; Notify player the trait worked
						LeaderPreventedHostileTakeover.Show()
					else
						TriggerAITakeover(FactionSettlements[j])
					endif
				elseif(CountActiveRaids() < iMaxSimultaneousQueuedRaids)					
					QueueRaid(FactionSettlements[j])
				endif
			endIf
			
			j += 1
		endWhile
		
		i += 1
	endWhile
EndFunction


SimSettlements:FactionControlData Function PickEnemyFactionForAttack(SimSettlements:FactionControlData aFactionControl, WorkshopScript akAttackTarget, Bool abChoosingDefender = false)
	; Using the FactionControlData, choose an opponent for an attack
	
	SimSettlements:FactionControlData EnemyFactionControl = None
	SimSettlements:FactionControlData[] Enemies = new SimSettlements:FactionControlData[0]
	
	if(aFactionControl.EnemyFactions != None || (aFactionControl.bTreatAllNonFriendlyFactionsAsEnemies && aFactionControl.FriendlyFactions != None) || (aFactionControl.FriendlyFactions == None && aFactionControl.EnemyFactions == None))
		SimSettlements:LeaderCard thisLeaderCard = (AutoBuildParent.WorkshopDataStore[akAttackTarget.GetWorkshopID()] as AutoBuilder:DynamicDataStore).LeaderCard
		
		int i = 0
		while(i < FactionControlDataPool.GetSize())
			SimSettlements:FactionControlData thisControlData = FactionControlDataPool.GetAt(i) as SimSettlements:FactionControlData
			
			if(thisControlData.FactionForm != aFactionControl.FactionForm && ( ! thisLeaderCard || thisLeaderCard.LimitToFactions == None || thisLeaderCard.LimitToFactions.Length == 0 || thisLeaderCard.LimitToFactions.Find(thisControlData.FactionForm) <= 0) && (aFactionControl.iFactionType != iFactionType_Liberator || thisControlData.iFactionType != iFactionType_Liberator)) ; 4.1.4: Prevent liberators from fighting each other unless explicit enemies via the EnemyFactions formlist
				if((abChoosingDefender && thisControlData.LightGuardForms && thisControlData.LightGuardForms.Length > 0) || ( ! abChoosingDefender && thisControlData.LightAttackerForm != None))
					if(aFactionControl.bTreatAllNonFriendlyFactionsAsEnemies && aFactionControl.FriendlyFactions != None && aFactionControl.FriendlyFactions.Find(thisControlData.FactionForm) < 0)
						Enemies.Add(thisControlData)
					elseif(aFactionControl.EnemyFactions == None || aFactionControl.EnemyFactions.Find(thisControlData.FactionForm) >= 0)
						Enemies.Add(thisControlData)
					endif
				endif
			endif
			
			i += 1
		endWhile
	endif
	
	if(Enemies.Length > 0)
		int iSelectedIndex = Utility.RandomInt(0, Enemies.Length - 1)
		EnemyFactionControl = Enemies[iSelectedIndex]
	endif
		
	if(EnemyFactionControl == None)
		; Use our Conqueror or Liberator defaults
		if(aFactionControl.iFactionType == iFactionType_Conqueror)
			EnemyFactionControl = ConquerorDefaultEnemyFactionData
		else
			EnemyFactionControl = LiberatorDefaultEnemyFactionData
		endif
	endif
	
	return EnemyFactionControl
EndFunction


Function ApplyTrait(int aiWorkshopID, LeaderTrait aTrait, Bool abRemove = false)
	;/
	; Conqueror types
		40 = XP Multiplier
		41 = Wages Per Plot
		42 = Rations Per Plot
		43 = Equipment Per Plot
		44 = Wages Adjustment - Flat
		45 = Rations Adjustment - Flat
		46 = Equipment Adjustment - Flat
		47 = Wages Per Soldier
		48 = Rations Per Soldier
		49 = Equipment Per Soldier
		50 = Wages Per Civilian
		51 = Rations Per Civilian
		52 = Equipment Per Civilian
		53 = Wages Per Captive
		54 = Rations Per Captive
		55 = Equipment Per Captive
		56 = Wages Per Robot
		57 = Rations Per Robot
		58 = Equipment Per Robot
		59 = Control Required Wages Multiplier
		60 = Control Required Rations Multiplier
		61 = Control Required Equipment Multiplier
		62 = Control Per Soldier
		63 = Control Per Captive
		64 = Warrior Control Multiplier
		65 = Patrol Control Multiplier
		66 = Worker Control Multiplier
		67 = Guard Control Multiplier
		68 = Rank Control Multiplier
		69 = Bonus Control per Patrol Linked Warrior
		70 = Control Boost - Flat
		71 = Morale Boost - Flat
		72 = Time to Complete Defensive Raids
		73 = Worker Production Multiplier
		74 = Worker Production Adjustment - Flat
		75 = Prevent Hostile Takeover
		76 = Max Assault Soldiers
		77 = Max Raid Attackers
		78 = Max Assault Defenders Spawned
		79 = Min Time Between Raids (make raids against the settlement more/less frequent)
		80 = Faction Reinforcements (Use the leader card PrimaryFaction to look up the FactionControlData and grab attackers that will get spawned and added to the player's assault force if the player loses X% of their squad)
		81 = Morale Production Bonus Multiplier
		82 = Prevent Hostile Takeover
	/;
	
	Float fAdjust = aTrait.fStrength
	
	if(abRemove)
		fAdjust = -1 * fAdjust
	endif
	
	;/
	String sTraitName
	Int iTraitClass
		{ 0 = Major, 1 = Minor, 2 = Weakness }
	Int iTraitType
	Float fStrength
	Bool bConquerorOnly = false
	/;
	if(aTrait.iTraitType == 40)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fXPRateModifier += fAdjust
	elseif(aTrait.iTraitType == 41)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWagesPerCommercialLevelModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 42)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRationsPerAgriculturalLevelModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 43)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iEquipmentPerIndustrialLevelModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 44)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWagesModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 45)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRationsModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 46)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iEquipmentModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 47)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWagesRequiredPerSoldierModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 48)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRationsRequiredPerSoldierModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 49)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iEquipmentRequiredPerSoldierModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 50)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWagesRequiredPerCivilianModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 51)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRationsRequiredPerCivilianModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 52)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iEquipmentRequiredPerCivilianModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 53)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWagesRequiredPerCaptiveModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 54)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRationsRequiredPerCaptiveModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 55)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iEquipmentRequiredPerCaptiveModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 56)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWagesRequiredPerRobotModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 57)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRationsRequiredPerRobotModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 58)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iEquipmentRequiredPerRobotModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 59)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlRequiredWagesModifier += fAdjust
	elseif(aTrait.iTraitType == 60)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlRequiredRationsModifier += fAdjust
	elseif(aTrait.iTraitType == 61)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlRequiredEquipmentModifier += fAdjust
	elseif(aTrait.iTraitType == 62)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedSoldierModifier += fAdjust
	elseif(aTrait.iTraitType == 63)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedCaptiveModifier += fAdjust
	elseif(aTrait.iTraitType == 64)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedWarriorMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 65)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedPatrolMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 66)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedWorkerMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 67)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedGuardMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 68)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedRankMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 69)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlProvidedLinkedPatrolPerWarriorModifier += fAdjust
	elseif(aTrait.iTraitType == 70)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fControlModifier += fAdjust
	elseif(aTrait.iTraitType == 71)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fMoraleModifier += fAdjust
	elseif(aTrait.iTraitType == 72)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fMaxTimeToDefendRaidModifier += fAdjust
	elseif(aTrait.iTraitType == 73)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fWorkerProductionMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 74)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iWorkerProductionModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 75)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderPreventsHostileTakeover = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderPreventsHostileTakeover = true
		endif
	elseif(aTrait.iTraitType == 76)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iMaxAssaultSoldierCountModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 77)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iRaidAttackerCountModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 78)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iAssaultDefenderCountModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 79)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fMinTimeBetweenRaidsModifier += fAdjust
	elseif(aTrait.iTraitType == 80)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).ReinforcementsFaction = None
		else
			SimSettlements:LeaderCard thisCard = (AutoBuildParent.WorkshopDataStore[aiWorkshopID] as AutoBuilder:DynamicDataStore).LeaderCard
			
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).ReinforcementsFaction = thisCard.PrimaryFaction
		endif
	elseif(aTrait.iTraitType == 81)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fMoraleProductionBonusMultiplierModifier += fAdjust
	elseif(aTrait.iTraitType == 82)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderPreventsHostileTakeover = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderPreventsHostileTakeover = true
		endif
	elseif(aTrait.iTraitType == 83)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderProvidedMeleeDamageBuff = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderProvidedMeleeDamageBuff = true
		endif
	elseif(aTrait.iTraitType == 84)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bTrackTurrets = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bTrackTurrets = true
		endif
	elseif(aTrait.iTraitType == 85)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).AssaultSupportUnit = None
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).RaidSupportUnit = None
		else
			SimSettlements:LeaderCard thisCard = (AutoBuildParent.WorkshopDataStore[aiWorkshopID] as AutoBuilder:DynamicDataStore).LeaderCard
			
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).AssaultSupportUnit = thisCard.SupportUnit
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).RaidSupportUnit = thisCard.SupportUnit
		endif
	elseif(aTrait.iTraitType == 86)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fConscriptionChance += fAdjust
	elseif(aTrait.iTraitType == 87)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLegendOfTheFog = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLegendOfTheFog = true
		endif
	elseif(aTrait.iTraitType == 88)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bCountRobotsTowardsPatrolBenefits = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bCountRobotsTowardsPatrolBenefits = true
		endif
	elseif(aTrait.iTraitType == 89)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fNoCombatUnitProductionBoost += fAdjust
	elseif(aTrait.iTraitType == 90)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bRandomizeRecruits = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bRandomizeRecruits = true
		endif
	elseif(aTrait.iTraitType == 91)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fPerCivilianXPModifier += fAdjust
	elseif(aTrait.iTraitType == 92)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderGoesOnAssaults = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bLeaderGoesOnAssaults = true
		endif
	elseif(aTrait.iTraitType == 93)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bAllowAssaultingUnscoutedLocations = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bAllowAssaultingUnscoutedLocations = true
		endif
	elseif(aTrait.iTraitType == 94)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iMaxRankFromTrainingModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 95)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fVassalsWithinRangeControlModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 96)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fFieldHospitalBonus += fAdjust
	elseif(aTrait.iTraitType == 97)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fBattlefieldScavengerBonusChance += fAdjust
	elseif(aTrait.iTraitType == 98)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).fTrainingYardBonus += fAdjust
	elseif(aTrait.iTraitType == 99)
		(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).iPrisonCountMaxModifier += fAdjust as Int
	elseif(aTrait.iTraitType == 100)
		if(abRemove)
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bMessHallBuff = false
		else
			(OutpostDataStores[aiWorkshopID] as SimSettlementsConqueror:OutpostData).bMessHallBuff = true
		endif
	endif
	
	;TODO - trigger hud update
EndFunction


Bool Function ShouldBeRaided(WorkshopScript akWorkshopRef)
	int iExistingRaidIndex = ActiveRaids.FindStruct("kTargetWorkshopRef", akWorkshopRef)
	
	if(iExistingRaidIndex >= 0)
		; Another raid is already in progress or queued up for this outpost
		ModTraceCustom(sConquerorLog, akWorkshopRef + " is already being raided...")
		
		return false
	endif
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
	
	; TODO - introduce MCM/holo controls for attack frequency - We are going to need a separate holotape for Conqueror. This will prepare us for when we need to switch to supporting the new SS code base
	if(akWorkshopRef == thisFactionDataStore.MainOutpost)
		if( ! thisFactionDataStore.bAttackOnMainBaseInProgress && thisFactionDataStore.fLastAttackOnMainBase + fMaxTimeBetweenMainBaseAttacks < Utility.GetCurrentGameTime())
			ModTraceCustom(sConquerorLog, "Main Base " + akWorkshopRef + " for " + akWorkshopRef.ControllingFaction + " is eligible to be raided.")
			return true
		else
			ModTraceCustom(sConquerorLog, akWorkshopRef + " is being attacked already, or was attacked recently (Last attack timestamp: " + thisFactionDataStore.fLastAttackOnMainBase + ", Current timestamp: " + Utility.GetCurrentGameTime() + ").")
			return false
		endif
	endif
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iWorkshopID)
	
	; Check DaysSinceLastAttack on Workshop
	float daysSinceLastAttack = akWorkshopRef.GetValue(DaysSinceLastAttackAV) 
	ModTraceCustom(sConquerorLog, akWorkshopRef + " has not been attacked in " + daysSinceLastAttack + " days.")
	if(daysSinceLastAttack >= fMinDaysBetweenRaids + thisDataStore.fMinTimeBetweenRaidsModifier)
		; Eligible for another, use control score as a die roll		
		Float fRoll = Utility.RandomFloat()
		Float fControlPercentage = thisDataStore.fControlGenerated/Math.Min(ResourceManager.fMinControlNeeds, thisDataStore.fControlNeeds)		
		
		if(thisDataStore && fRoll > fControlPercentage)
			return true
		else
			ModTraceCustom(sConquerorLog, akWorkshopRef + " rolled: " + fRoll + ", needs to roll higher than: " + fControlPercentage)
		endif
	else
		ModTraceCustom(sConquerorLog, akWorkshopRef + " has been raided in the last " + (fMinDaysBetweenRaids + thisDataStore.fMinTimeBetweenRaidsModifier) + " days.")
	endif
	
	return false
EndFunction


Function QueueRaid(WorkshopScript akWorkshopRef)
	; TODO - Rather than auto-triggering these off of a timer, let's have them start when the player arrives in the settlement (with the exception of HQ). We can then build a new plot type (Watch/Lookout Tower) and Unit type (Scout) to force these to trigger early so the player can go deal with them. Otherwise, they will just happen silently and the player doesn't find out about them until after they have finished.
	
	ModTraceCustom(sConquerorLog, "QueueRaid called on " + akWorkshopRef)
	if( ! akWorkshopRef)
		return
	endif
	
	iQueuedRaids += 1
	
	SimSettlements:FactionControlData DefendingFactionData = GetFactionControlData(akWorkshopRef)
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(DefendingFactionData)
	
	ModTraceCustom(sConquerorLog, "Calling RecordActiveRaid akTargetWorkshopRef = " + akWorkshopRef + ", aDefendingFaction = " + DefendingFactionData)
	int iActiveRaidIndex = RecordActiveRaid(aiReserveID = -1, aiCaptureType = -1, akTargetWorkshopRef = akWorkshopRef, aAttackingFaction = None, aDefendingFaction = DefendingFactionData)
	
	; TODO: Setup a timer to auto-complete queued raids if player never goes to that settlement, in which case we should have TriggerRaid run with autocomplete rules and just run instantly, so we can leverage WSFW's system to handle this
	
	; TODO: This timer should only auto-start for MainOutpost, that's the one we want to notify the player of - the rest should be silent unless player has the means of spotting them in advance
	StartTimer(fTimerLength_StartOutpostAttack, iTimerRangeStartID_OutpostAttack + akWorkshopRef.GetWorkshopID())
	
	Var[] kArgs = new Var[3]
	
	kArgs[0] = iActiveRaidIndex
	kArgs[1] = akWorkshopRef
	kArgs[2] = DefendingFactionData
	
	SendCustomEvent("RaidQueued", kArgs)
EndFunction


Int Function GetAttackerCountForRaid(SimSettlements:FactionControlData aFactionControl, WorkshopScript akTargetWorkshopRef)
	int iAttackerCount = 7 + CountFactionControlledWorkshops(aFactionControl.FactionForm)
	
	if(iAttackerCount > 20)
		iAttackerCount = 20 ; TODO - Add support for waves and multiple attack points to AssaultSettlement in WSFW so we can make larger attacks more interesting. Once we've done that, eliminate this cap - it's only here to prevent crashing systems. Once we have waves in place and spread the enemies around, it should be stable enough to handle as many as we want to throw at them.
	endif
	
	; Apply our modifier at the end so that it affects after the cap to ensure the player notices a difference late game
	iAttackerCount += GetOutpostDataStore(akTargetWorkshopRef.GetWorkshopID()).iRaidAttackerCountModifier
	
	return iAttackerCount
EndFunction


Function TriggerRaid(int aiActiveRaidIndex)
	WorkshopScript kWorkshopRef = ActiveRaids[aiActiveRaidIndex].kTargetWorkshopRef
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(kWorkshopRef)
	
	if(kWorkshopRef == None)
		ClearActiveRaid(aiActiveRaidIndex)
		
		return
	endif

	if(kWorkshopRef == thisFactionDataStore.MainOutpost && thisFactionDataStore.bAttackOnMainBaseInProgress) ; Prevent multiple simultaneous attacks on the main base - we use this flag when manually forcing attacks on the base from quests and don't want the loop to hit it as well
		StartTimer(fTimerLength_StartOutpostAttack, iTimerRangeStartID_OutpostAttack + kWorkshopRef.GetWorkshopID())
		return
	endif
	
	Bool bMainOutpostAttack = (kWorkshopRef == thisFactionDataStore.MainOutpost)
	
	SimSettlements:FactionControlData FactionControl = thisFactionDataStore.FactionControlDataForm
	
	if( ! FactionControl)
		ClearActiveRaid(aiActiveRaidIndex)
		
		return
	endif
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(kWorkshopRef.GetWorkshopID())
	
	int iReserveID = AssaultManager.SetupNewAssault(kWorkshopRef.myLocation, AssaultManager.iType_Defend)
	Bool bRaidTriggered = false
	
	if(iReserveID >= 0)
		if(ActiveRaids[aiActiveRaidIndex].DefendingNPCs != None)
			; Add appropriate classes to the defending NPCs alias - these determine the win/loss scenario
			int[] iDefendingClasses = new Int[0]
			iDefendingClasses.Add(iNPCType_Guard)
			iDefendingClasses.Add(iNPCType_Warrior)
												
			Actor[] Defenders = GetWorkshopActors(kWorkshopRef, iDefendingClasses)
			
			int i = 0
			while(i < Defenders.Length)
				ActiveRaids[aiActiveRaidIndex].DefendingNPCs.AddRef(Defenders[i])
				
				Float fRank = Defenders[i].GetValue(SoldierLevel)
				if(fRank >= 4) ; Give legends "Essential" status
					Attackers_Rank5.AddRef(Defenders[i])
				endif
			
				i += 1
			endWhile
			
			if(thisDataStore.RaidSupportUnit != None)
				ObjectReference kSupportUnit = kWorkshopRef.PlaceAtMe(thisDataStore.RaidSupportUnit)
				if(kSupportUnit)
					ActiveRaids[aiActiveRaidIndex].DefendingNPCs.AddRef(kSupportUnit)
				endif
			endif
		endif
		
		if( ! AssaultManager.SetupDefenders(iReserveID, FactionControl.FactionForm, aOtherDefenders = ActiveRaids[aiActiveRaidIndex].DefendingNPCs))
			ModTraceCustom(sConquerorLog, "[OutpostManager] TriggerRaid failed to configure defenders.")
		endif
		
		Bool bMoveAttackers = true
		
		SimSettlements:FactionControlData EnemyFactionControl = ActiveRaids[aiActiveRaidIndex].AttackingFactionData
		
		if( ! EnemyFactionControl)
			EnemyFactionControl = PickEnemyFactionForAttack(FactionControl, kWorkshopRef)
		endif
		
		;Debug.TraceAndBox("Setting up defenders: " + FactionControl + ", and attackers: " + EnemyFactionControl + ", Faction: " + EnemyFactionControl.FactionForm + ", Attacker: " + EnemyFactionControl.LightAttackerForm)
		
		if( ! AssaultManager.SetupAttackers(iReserveID, EnemyFactionControl.FactionForm, EnemyFactionControl.LightAttackerForm, GetAttackerCountForRaid(FactionControl, kWorkshopRef), None))
			ModTraceCustom(sConquerorLog, "[OutpostManager] TriggerRaid failed to configure attackers for raid on " + kWorkshopRef + ".")
		endif
		
		if( ! AssaultManager.SetupOptionsV2(iReserveID, abDisableFastTravel = false, abSettlersAreDefenders = false, abRobotsAreDefenders = false, abAutoStartAssaultOnLoad = true, abMoveAttackersToStartPoint = bMoveAttackers, abMoveDefendersToCenterPoint = false, abAutoHandleObjectives = true, abForceAttackersKillable = true, abForceDefendersKillable = true)) ; Make sure our guys and the attackers are killable
			ModTraceCustom(sConquerorLog, "[OutpostManager] TriggerRaid failed to configure options.")			
		endif
		
		Float fAutoEndInHours = 72.0 + GetOutpostDataStore(kWorkshopRef.GetWorkshopID()).fMaxTimeToDefendRaidModifier
		
		if(bMainOutpostAttack)
			fAutoEndInHours = 0.0 ; Don't auto end main outpost attack 
		endif
		
		if( ! AssaultManager.SetupAutoCompleteRules(iReserveID, afAutoEndTime = fAutoEndInHours, abAutoCalculateVictor = false))
			ModTraceCustom(sConquerorLog, "[OutpostManager] TriggerRaid failed to configure auto-complete rules.")
		endif
		
		
		; Update our ActiveRaids array
		ActiveRaids[aiActiveRaidIndex].iReserveID = iReserveID
		ActiveRaids[aiActiveRaidIndex].iStartingDefenders = kWorkshopRef.GetBaseValue(PopulationAV) as Int
		ActiveRaids[aiActiveRaidIndex].AttackingFactionData = EnemyFactionControl
		ActiveRaids[aiActiveRaidIndex].DefendingFactionData = FactionControl
		ActiveRaids[aiActiveRaidIndex].bRaidConfigured = true
		
		if(AssaultManager.SetupComplete(iReserveID))
			bRaidTriggered = true
			WorkshopParent.RecordAttack(kWorkshopRef, FactionControl.FactionForm)
		else
			; Kill this raid so we can release the quest
			WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
			asAssault.SetStage(1000) ; Shutdown stage which will clean it up and stop it
			
			ActiveRaids.Remove(aiActiveRaidIndex)
			
			ModTraceCustom(sConquerorLog, "[OutpostManager] TriggerRaid failed to trigger setup complete.")
		endif
	endif
	
	if( ! bRaidTriggered)
		ClearActiveRaid(aiActiveRaidIndex)
	endif
EndFunction


Bool Function AddActorToOutpost(Actor akActorRef, WorkshopScript akWorkshopRef)
	; 4.1.0 - Relaying to SoldierManager
	SoldierManager.AddActorToOutpost(akActorRef, akWorkshopRef)
EndFunction

Bool Function RemoveActorFromOutpost(Actor akActorRef, WorkshopScript akWorkshopRef = None)
	; 4.1.0 - Relaying to SoldierManager
	SoldierManager.RemoveActorFromOutpost(akActorRef, akWorkshopRef)
EndFunction


Bool Function QuickAddActorToOutpost(WorkshopNPCScript akActorRef, WorkshopScript akWorkshopRef)
	if(akActorRef == PlayerRef || ! akWorkshopRef || ( ! akWorkshopRef.HasKeyword(OutpostKeyword) &&  ! akWorkshopRef.HasKeyword(VassalKeyword)) || ! akActorRef || akActorRef.IsDead())
		return false
	endif
	
	;Debug.MessageBox("Quick adding npc.")
	
	; Minimalist adding actor to outpost so their AI package can shift, as the workshop scripts can take a few minutes to properly add NPCs and handle all of their unassignment from previous settlements
	
	; Make friendly to any new NPCs/Turrets spawned here
	if(akWorkshopRef.SettlementOwnershipFaction && akWorkshopRef.UseOwnershipFaction && akActorRef.bApplyWorkshopOwnerFaction)
		if(akActorRef.bCountsForPopulation)
			akActorRef.SetCrimeFaction(akWorkshopRef.SettlementOwnershipFaction)
		else
			akActorRef.SetFactionOwner(akWorkshopRef.SettlementOwnershipFaction)
		endif
	endif
	
	; Set up things necessary for AI package
	akActorRef.SetLinkedRef(akWorkshopRef, WorkshopItemKeyword)
	
	; Do NOT setup workshop ID yet, or we won't be able to unassign from previous location
	; akActorRef.SetWorkshopID(akWorkshopRef.GetWorkshopID())
					
	ObjectReference homeMarker = akWorkshopRef.GetLinkedRef(WorkshopLinkSandbox)
	if(homeMarker == None)
		homeMarker = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	endif
	
	akActorRef.SetLinkedRef(homeMarker, WorkshopLinkHome)
	
	WorkshopActorApply.ApplyToRef(akActorRef)
	
	; Setup persistence
	if(akActorRef.IsCreated())
		akActorRef.SetPersistLoc(akWorkshopRef.myLocation)
		akActorRef.SetAsBoss(akWorkshopRef.myLocation)
		akActorRef.ClearFromOldLocations()
	endif
	
	return true
EndFunction



FactionControl Function CreateWSFWControlData(SimSettlements:FactionControlData aControlData)
	FactionControl WSFWControlData = new FactionControl
		
	WSFWControlData.FactionForm = aControlData.FactionForm
	WSFWControlData.bTreatAllOtherFactionsAsEnemies = aControlData.bTreatAllNonFriendlyFactionsAsEnemies
	WSFWControlData.FriendlyFactions = aControlData.FriendlyFactions
	WSFWControlData.EnemyFactions = aControlData.EnemyFactions
			
	if(aControlData.SettlerForm != None)
		WSFWControlData.SettlerOverride = aControlData.SettlerForm
	endif
	
	if(aControlData.LightGuardForms != None)
		WSFWControlData.Guards = aControlData.LightGuardForms[0]
	endif
	
	return WSFWControlData
endFunction



Function ConfigureFactionNameAlias(WorkshopScript akWorkshopRef)
	; While it would seem to make more sense for this to be on the FactionManager quest, we can only attach message objects to one quest for the sake of text replacement - which means all aliases for that purpose have to be on the same quest. There's an argument for it all to be centralized on multiple different quests, so instead we're just leaving it all configured on OutpostManager since that was the first quest we setup in the patches.
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)	
	
	if(thisFactionDataStore.kFactionNameHolderRef)
		FactionNameAlias.ForceRefTo(thisFactionDataStore.kFactionNameHolderRef)
	else
		FactionManager.CreateFactionNameHolder(GetFactionControlData(akWorkshopRef))
		thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
		
		if(thisFactionDataStore.kFactionNameHolderRef)
			FactionNameAlias.ForceRefTo(thisFactionDataStore.kFactionNameHolderRef)
		else
			ModTraceCustom(sConquerorLog, "[OutpostManager] Could not create or find kFactionNameHolderRef in Faction Data Store " + thisFactionDataStore + ".")
		endif
	endif
EndFunction



Function CaptureSettlement(WorkshopScript akWorkshopRef, Int aiRaidIndex)
	DismantleOutpost(akWorkshopRef, abClearFactionControl = true, abClearNPCRelated = false)
	DismantleVassal(akWorkshopRef, abClearFactionControl = true, abClearNPCRelated = false)
				
	Bool bReassignGuardObjects = (ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Enslave)
	QuickMovedAttackers = new Actor[0]
	
	if(ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Outpost || ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Enslave)
		akWorkshopRef.SetOwnedByPlayer(true)
		
		; Outposts can't be lost from happiness
		akWorkshopRef.AllowUnownedFromLowHappiness = false 
		
		EstablishOutpost(ActiveAssaults[aiRaidIndex].AttackingFactionData, akWorkshopRef)
		
		; Handle actual capture via WorkshopFramework Control Manager
		FactionControl WSFWControlData = CreateWSFWControlData(ActiveAssaults[aiRaidIndex].AttackingFactionData)
		
		; Make any remaining settlers neutral to our attackers(for example, any uniques we subdued)
		if(akWorkshopRef.UseOwnershipFaction)
			akWorkshopRef.SettlementOwnershipFaction.SetEnemy(ActiveAssaults[aiRaidIndex].AttackingFactionData.FactionForm, true, true) ; true/true = Neutral
		endif
		
		ControlManager.CaptureSettlement(akWorkshopRef, WSFWControlData, abSeverEnemySupplyLines = true, abRemoveEnemySettlers = false, abKillEnemySettlers = false, abCaptureTurrets = true, abCaptureContainers = true, abSettlersJoinFaction = false, abTogglePlayerOwnership = true, abPlayerIsEnemy = false)
		
		; Add all attackers as workshop actors if they have WorkshopNPCScript, otherwise just persist them there.
		int iWorkshopID = akWorkshopRef.GetWorkshopID()
		int iAttackerCount = ActiveAssaults[aiRaidIndex].RaidingParty.GetCount()
		int iAddedPopulation = 0
		
		int i = 0
		while(i < iAttackerCount)
			Actor thisActor = ActiveAssaults[aiRaidIndex].RaidingParty.GetAt(i) as Actor
			
			if(thisActor && ! thisActor.IsDead())
				if(thisActor.HasKeyword(VirtualUnitKeyword))
					; Set their sandbox location so they stay here for now
					thisActor.SetLinkedRef(akWorkshopRef.GetLinkedRef(WorkshopLinkSandbox), WorkshopLinkHome)
				else
					WorkshopNPCScript asWorkshopNPC = thisActor as WorkshopNPCScript
					
					if(asWorkshopNPC != None)
						; Doing a quick pass to ensure the AI doesn't wander home if the workshop scripts are backed up, we'll do it properly in the next loop
						if(QuickAddActorToOutpost(asWorkshopNPC, akWorkshopRef))
							QuickMovedAttackers.Add(asWorkshopNPC)
							AttackerMoveInTemporaryPackage.ApplyToRef(asWorkshopNPC)
							if(asWorkshopNPC.bCountsForPopulation)
								iAddedPopulation += 1
							endif
						endif
					else
						thisActor.SetPersistLoc(akWorkshopRef.myLocation)
					endif
				endif
			endif
			
			i += 1
		endWhile
		
		ActiveAssaults[aiRaidIndex].RaidingParty.EvaluateAll()
		
		Float fCurrentPopulation = akWorkshopRef.GetBaseValue(PopulationAV)
		akWorkshopRef.SetValue(PopulationAV, fCurrentPopulation + iAddedPopulation)
		
		; Now properly add them to the outpost so they get assigned/unassigned from old settlement
		Var[] kArgs = new Var[2]
		kArgs[0] = akWorkshopRef
		kArgs[1] = false
		CallFunctionNoWait("CompleteAttackersMove", kArgs)
						
		ActiveAssaults[aiRaidIndex].RaidingParty.RemoveAll()
	elseif(ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Vassal)
		akWorkshopRef.SetOwnedByPlayer(false)
		
		EstablishVassal(ActiveAssaults[aiRaidIndex].AttackingFactionData, akWorkshopRef)
		
		; Have all of our attackers sandbox until the area is unloaded, at which point send them home
		ActiveAssaults[aiRaidIndex].bRaidingPartyWaitingToReturnHome = true
		RegisterForRemoteEvent(akWorkshopRef, "OnCellDetach")
		
		
		; Make these settlers neutral to our attackers
		if(akWorkshopRef.UseOwnershipFaction)
			akWorkshopRef.SettlementOwnershipFaction.SetEnemy(ActiveAssaults[aiRaidIndex].AttackingFactionData.FactionForm, true, true) ; true/true = Neutral
		endif
		
		
		; Clear enemy status via WorkshopFramework Control Manager
		ControlManager.CaptureSettlement(akWorkshopRef, None, abSeverEnemySupplyLines = false, abRemoveEnemySettlers = false, abKillEnemySettlers = false, abCaptureTurrets = false, abCaptureContainers = false, abSettlersJoinFaction = false, abTogglePlayerOwnership = (FactionControlManager.Settings_PlayerOwnsVassals.GetValue() == 1.0), abPlayerIsEnemy = false)
		
		bReassignGuardObjects = true
	endif
	
	if(bReassignGuardObjects)
		if(ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Enslave || gSettings_DisallowNonFactionGuardsInVassals.GetValueInt() == 1)
			Var[] kArgs = new Var[1]
			kArgs[0] = akWorkshopRef
			
			CallFunctionNoWait("UnassignGuardObjects", kArgs)
		endIf
		
		if(ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Vassal && gSettings_AutoAssignGuardsToVassals.GetValueInt() == 1)
			; Count guard objects
			int iGuardObjectCount = 0
			ObjectReference[] PlotRefs = akWorkshopRef.GetWorkshopResourceObjects(PlotAV)
			int i = 0
			while(i < PlotRefs.Length)
				if(SimParent.GetBaseType((PlotRefs[i] as SimSettlements:SimPlot).PlotTypeKeyword) == MartialTypeKeyword)
					iGuardObjectCount += 1
				endif
				
				i += 1
			endWhile
			
			ObjectReference[] SafetyRefs = akWorkshopRef.GetWorkshopResourceObjects(SafetyAV)
			i = 0
			while(i < SafetyRefs.Length)
				if( ! (SafetyRefs[i] as Actor) && SafetyRefs[i].GetValue(PlotAV) == 0)
					WorkshopObjectScript asWorkshopObject = SafetyRefs[i] as WorkshopObjectScript
					
					if(asWorkshopObject.RequiresActor())
						iGuardObjectCount += 1
					endif
				endif
				
				i += 1
			endWhile
			
			; Assign an attacker to the vassal for each martial plot and guard post			
			int iAttackerCount = ActiveAssaults[aiRaidIndex].RaidingParty.GetCount()
			
			i = 0
			while(i < Math.Max(1, iGuardObjectCount) && i < iAttackerCount)
				Actor thisActor = ActiveAssaults[aiRaidIndex].RaidingParty.GetAt(i) as Actor
				
				if(thisActor && ! thisActor.IsDead())
					if( ! thisActor.HasKeyword(VirtualUnitKeyword))
						WorkshopNPCScript asWorkshopNPC = thisActor as WorkshopNPCScript
						
						if(asWorkshopNPC != None)
							bool bCanBeGuard = asWorkshopNPC.bCommandable
							if(thisActor.HasKeyword(SpecialUnitKeyword))
								; Check if this is flagged to be unable to be a guard
								SimSettlements:FactionUnitData thisUnitData = GetFactionUnitData(thisActor)
								
								if(thisUnitData && ! thisUnitData.bCanBeGuard)
									bCanBeGuard = false
								endif
							endif
							
						
							if(bCanBeGuard)
								; Doing a quick pass to ensure the AI doesn't wander home if the workshop scripts are backed up, we'll do it properly in the next loop
								if(QuickAddActorToOutpost(asWorkshopNPC, akWorkshopRef))
									QuickMovedAttackers.Add(asWorkshopNPC)
									AttackerMoveInTemporaryPackage.ApplyToRef(asWorkshopNPC)
									ActiveAssaults[aiRaidIndex].RaidingParty.RemoveRef(asWorkshopNPC) ; Ensure they aren't teleported back to an outpost
								endif
							endif
						endif
					endif
				endif
				
				i += 1
			endWhile
						
			ActiveAssaults[aiRaidIndex].RaidingParty.EvaluateAll()
			
			Var[] kArgs = new Var[2]
			kArgs[0] = akWorkshopRef
			kArgs[1] = true
			CallFunctionNoWait("CompleteAttackersMove", kArgs)
		endif
	endif
	
	FactionControlManager.UpdateSupplyLines()
	
	; Warn player if no one moved in
	if(QuickMovedAttackers.Length == 0)
		ConquerorWarningSound.Play(PlayerRef)
		
		if(ActiveAssaults[aiRaidIndex].iCaptureType == iCaptureType_Vassal)
			Warning_NoGuardsAtVassal.Show()
		else
			Warning_NoGuardsOrWarriorsAtOutpost.Show()
		endif
	endif
EndFunction


Actor[] QuickMovedAttackers
Function CompleteAttackersMove(WorkshopScript akWorkshopRef, Bool abMakeGuards = false)
	; Now properly add them to the outpost so they get assigned/unassigned from old settlement
	int i = 0
	
	while(i < QuickMovedAttackers.Length)
		AddActorToOutpost(QuickMovedAttackers[i], akWorkshopRef)
		
		if(abMakeGuards)
			SoldierManager.ChangeNPCClass(QuickMovedAttackers[i], iNPCType_Guard, akWorkshopRef)
		endIf
		
		AttackerMoveInTemporaryPackage.RemoveFromRef(QuickMovedAttackers[i])
		
		i += 1
	endWhile
	
	Var[] kArgs = new Var[0]
	SoldierManager.CallFunctionNoWait("HandleAutoAssignment", kArgs)
EndFunction

Function UnassignGuardObjects(WorkshopScript akWorkshopRef)
	; Grab Martial plots and guard posts and unassign the locals
	WorkshopObjectScript[] GuardObjects = new WorkshopObjectScript[0]
	ObjectReference[] PlotRefs = akWorkshopRef.GetWorkshopResourceObjects(PlotAV)
	int i = 0
	while(i < PlotRefs.Length)
		if(SimParent.GetBaseType((PlotRefs[i] as SimSettlements:SimPlot).PlotTypeKeyword) == MartialTypeKeyword)
			WorkshopParent.UnassignObject(PlotRefs[i] as WorkshopObjectScript)
		endif
		
		i += 1
	endWhile
	
	ObjectReference[] SafetyRefs = akWorkshopRef.GetWorkshopResourceObjects(SafetyAV)
	i = 0
	while(i < SafetyRefs.Length)
		if( ! (SafetyRefs[i] as Actor) && SafetyRefs[i].GetValue(PlotAV) == 0)
			WorkshopObjectScript asWorkshopObject = SafetyRefs[i] as WorkshopObjectScript
			
			if(asWorkshopObject.RequiresActor())
				WorkshopParent.UnassignObject(asWorkshopObject)
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function ClearInvalidAssignments(WorkshopScript akWorkshopRef)
	if(akWorkshopRef.HasKeyword(VassalKeyword) && gSettings_DisallowNonFactionGuardsInVassals.GetValueInt() == 1)
		ObjectReference[] PlotRefs = akWorkshopRef.GetWorkshopResourceObjects(PlotAV)
		int i = 0
		while(i < PlotRefs.Length)
			SimSettlements:SimPlot asPlot = PlotRefs[i] as SimSettlements:SimPlot
		
			if(asPlot)
				WorkshopNPCScript thisOwner = asPlot.GetAssignedActor()
				if( ! thisOwner.IsInFaction(PlayableFaction) && SimParent.GetBaseType(asPlot.PlotTypeKeyword) == MartialTypeKeyword)
					WorkshopParent.UnassignObject(PlotRefs[i] as WorkshopObjectScript)
				endif
			endif
				
			i += 1
		endWhile
			
		ObjectReference[] SafetyRefs = akWorkshopRef.GetWorkshopResourceObjects(SafetyAV)
		i = 0
		while(i < SafetyRefs.Length)
			SimSettlements:SimPlot asPlot = SafetyRefs[i] as SimSettlements:SimPlot
			if( ! (SafetyRefs[i] as Actor) && ! asPlot)
				WorkshopObjectScript asWorkshopObject = SafetyRefs[i] as WorkshopObjectScript
				
				if(asWorkshopObject.RequiresActor())
					WorkshopNPCScript thisOwner = asWorkshopObject.GetAssignedActor()
					
					if( ! thisOwner.IsInFaction(PlayableFaction))
						WorkshopParent.UnassignObject(asWorkshopObject)
					endif
				endif
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function DisplayRaidMenu(WorkshopScript akOriginOutpost)
	; Prepare raid menu
	if( ! akOriginOutpost.HasKeyword(OutpostKeyword) || ! akOriginOutpost.OwnedByPlayer)
		OutpostRequiredWarning.Show()
		return
	endif
	
	if(Unlock_Scouting.GetValue() == 0.0)
		ConquerorUnlockSound.Play(PlayerRef)
		Unlock_Scouting.SetValue(1.0)
		UnlockMessage_Scouting.Show()
	endif
	
	int iActiveSquadIndex = SquadManager.iActiveSquadIndex
	if(SquadManager.Squads[iActiveSquadIndex].GetCount() > 0 && SquadManager.SquadFactionControlData[iActiveSquadIndex] != GetFactionControlData(akOriginOutpost))
		DimissYourPersonalGuardsFromOtherFactionsToStartAnAssault.Show()
		
		return
	endif
	
		; Get faction name and fill the alias
	ConfigureFactionNameAlias(akOriginOutpost)
	
		; Check Warrior count, and display it
	int iWarriorCount = SoldierManager.GetWarriorCountOfOutpostFaction(akOriginOutpost)
	
	if( ! CanPlayerStartAssaultFromHere(akOriginOutpost))
		gRaidMenu_ShowAttackMenu.SetValue(0.0)
	else
		gRaidMenu_ShowAttackMenu.SetValue(1.0)
	endif
	
	; TODONOW - Add an option to cancel the current raid from the board
	int iActiveAssaultCount = CountActiveAssaults()
	if(CountActiveAssaults() >= iMaxSimultaneousActiveAssaults)
		TooManyRaidsRunning.Show()
		return
	endif
	
	
	int iConfirm = RaidMenu.Show(iWarriorCount as Float)
	
	if(iConfirm == 0)
		; Cancel
		return
	elseif(iConfirm == 1)
		DisplayAttackMenu(akOriginOutpost)
	elseif(iConfirm == 2)
		; Not enough attackers, just go back to raid menu
		DisplayRaidMenu(akOriginOutpost)
	endif
EndFunction


Function DisplayRecruitmentMenu(WorkshopScript akOriginOutpost)
	if( ! akOriginOutpost.HasKeyword(OutpostKeyword) || ! akOriginOutpost.OwnedByPlayer)
		OutpostRequiredWarning.Show()
		return
	endif
	
	; Get faction name and fill the alias
	ConfigureFactionNameAlias(akOriginOutpost)
	
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(akOriginOutpost.GetWorkshopID())
	SimSettlements:FactionControlData thisFactionControlData = thisDataStore.ControllingFactionOverrides
	SimSettlementsConqueror:FactionData thisFactionDataStore
	
	if(thisFactionControlData)
		thisFactionDataStore = FactionManager.GetFactionDataStore(thisFactionControlData)
		
		if( ! thisFactionControlData.MajorResources && ! thisFactionControlData.MinorResources)
			gRecruitmentMenu_ShowDonateResources.SetValue(0.0)
		else
			gRecruitmentMenu_ShowDonateResources.SetValue(1.0)
		endif
		
		Bool bSpecialRecruitmentAvailable = false
		if(thisFactionControlData.SpecialUnits != None && thisFactionControlData.SpecialUnits.Length > 0)
			int i = 0
			while(i < thisFactionControlData.SpecialUnits.Length && ! bSpecialRecruitmentAvailable)
				if(thisFactionControlData.SpecialUnits[i].bAllowDeskRecruitment && SoldierManager.CanRecruitSpecialUnit(thisFactionControlData.SpecialUnits[i], akOriginOutpost))
					bSpecialRecruitmentAvailable = true
				endif
				
				i += 1
			endWhile
		endif
		
		if(bSpecialRecruitmentAvailable)
			gRecruitmentMenu_ShowSpecialUnitRecruitment.SetValue(1.0)
		else
			gRecruitmentMenu_ShowSpecialUnitRecruitment.SetValue(0.0)
		endif
	else
		return
	endif
	
	int iMaxRecruitmentPossible = Math.Floor(thisFactionDataStore.iRecruitmentResources as Float/SoldierManager.GetRecruitmentResourceCost(thisFactionControlData) as Float)
	
	int iMaxPerDay = SoldierManager.GetMaxRecruitmentPerDay(thisFactionControlData)
	
	if(iMaxRecruitmentPossible >= iMaxPerDay)
		iMaxRecruitmentPossible = iMaxPerDay
	else
		; Check for queued special units
		if(thisFactionDataStore.QueuedUnits != None && thisFactionDataStore.QueuedUnits.Length > 0)
			int i = 0
			while(i < thisFactionDataStore.QueuedUnits.Length && iMaxRecruitmentPossible < iMaxPerDay)
				if(thisFactionDataStore.QueuedUnits[i].iCount > 0)
					if(iMaxRecruitmentPossible + thisFactionDataStore.QueuedUnits[i].iCount >= iMaxPerDay)
						iMaxRecruitmentPossible = iMaxPerDay
					else
						iMaxRecruitmentPossible += thisFactionDataStore.QueuedUnits[i].iCount
					endif
				endif
				
				i += 1
			endWhile
		endif
	endif
	
	Bool bShowResourcesWarning = false
	if(SoldierManager.Settings_SoldierNeedsRequirement.GetValueInt() == 1 && (thisFactionDataStore.iProduction_Equipment < thisFactionDataStore.iNeeds_Equipment || thisFactionDataStore.iProduction_Rations < thisFactionDataStore.iNeeds_Rations || thisFactionDataStore.iProduction_Wages < thisFactionDataStore.iNeeds_Wages))
		iMaxRecruitmentPossible = 0
		
		Warning_RecruitmentLackingResources.Show()
	endif
	
	int iConfirm = RecruitmentMenu.Show(thisFactionDataStore.iRecruitmentResources as Float, iMaxRecruitmentPossible as Float)
	
	if(iConfirm == 0)
		; Cancel
		return
	elseif(iConfirm == 1)
		; Recruit special units menu
		PresentSpecialUnitRecruitmentMenu(akOriginOutpost)
	elseif(iConfirm == 2)
		int iSelect = RecruitmentMenu_Caps.Show()
		
		if(iSelect == 2)
			DonateCaps(akOriginOutpost.GetWorkshopID(), 100)
		elseif(iSelect == 3)
			DonateCaps(akOriginOutpost.GetWorkshopID(), 250)
		elseif(iSelect == 4)
			DonateCaps(akOriginOutpost.GetWorkshopID(), 500)
		elseif(iSelect == 5)
			DonateCaps(akOriginOutpost.GetWorkshopID(), 750)
		else
			DisplayRecruitmentMenu(akOriginOutpost)
			return
		endif
	elseif(iConfirm == 3)
		if( ! DonationContainerRef)
			ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
			
			DonationContainerRef = kSpawnAt.PlaceAtMe(DonationContainerForm, abDeleteWhenAble = false)
		endif
		
		if(iAwaitingProcessingItemCount > 0)
			DonationsProcessingMessage.Show()
		else
			; Monitor container to sort donations
			DonatedItemList00 = new Form[0]
			DonatedItemList01 = new Form[0]
			DonatedItemList02 = new Form[0]
			DonatedItemList03 = new Form[0]
			DonatedItemList04 = new Form[0]
			DonatedItemList05 = new Form[0]
			DonatedItemList06 = new Form[0]
			DonatedItemList07 = new Form[0]
			
			DonatedAtOutpost = akOriginOutpost
			RegisterForMenuOpenCloseEvent("ContainerMenu")
			AddInventoryEventFilter(None)
			RegisterForRemoteEvent(DonationContainerRef, "OnItemAdded")
			DonationContainerRef.Activate(PlayerRef)
		endif
	elseif(iConfirm == 4)
		if(thisFactionControlData && thisFactionControlData.ResourceExplanationMessage)
			thisFactionControlData.ResourceExplanationMessage.Show()
		else
			ResourceExplanationMessage_Default.Show()
		endif
	endif
EndFunction


Function PresentSpecialUnitRecruitmentMenu(WorkshopScript akOriginOutpost)
	if( ! bSpecialUnitRecruitmentExplained)
		int i = 0
		while(i < SpecialUnitRecruitmentExplanations.Length)
			int iWait = SpecialUnitRecruitmentExplanations[i].Show()
			
			i += 1
		endWhile
		
		bSpecialUnitRecruitmentExplained = true
	endif
	
	SimSettlements:FactionControlData thisFactionControlData = GetFactionControlData(akOriginOutpost)
	
	if(thisFactionControlData.SpecialUnits == None || thisFactionControlData.SpecialUnits.Length == 0)
		return
	endif
	
	; Setup name holders and find unlocked units
	SpecialUnitNameHolderRefs = new ObjectReference[0]
	
	int i = 0
	int iStartingIndex = -1
	ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
	while(i < thisFactionControlData.SpecialUnits.Length)
		SpecialUnitNameHolderRefs.Add(kSpawnAt.PlaceAtMe(thisFactionControlData.SpecialUnits[i]))
		
		if(iStartingIndex < 0 && thisFactionControlData.SpecialUnits[i].bAllowDeskRecruitment && SoldierManager.CanRecruitSpecialUnit(thisFactionControlData.SpecialUnits[i], akOriginOutpost))
			iStartingIndex = i
		endif
	
		i += 1
	endWhile	
	
	if(iStartingIndex < 0)
		; None available - this should not have been available
		return
	endif
	
	iLoopingMenuResult = -1
	
	; Calculate available special units so player can make an informed decision
	CountWarriorsForCurrentOutpostFaction(akOriginOutpost, abDetailedCountsNeeded = true)
	
	; Display actual special unit recruitment menu loop
	HandleSpecialUnitRecruitmentMenu(akOriginOutpost, iStartingIndex)
	
	; There's a strong chance that nesting calls to HandleSpecialUnitRecruitmentMenu would result in exceeding the stack size limit, so we'll use a loop to watch for the player to finish an async menu
	while(iLoopingMenuResult < 0)
		Utility.Wait(1.0)
	endWhile
	
	if(iLoopingMenuResult == 1)
		DisplayRecruitmentMenu(akOriginOutpost)
	endif
EndFunction


Function HandleSpecialUnitRecruitmentMenu(WorkshopScript akOutpostRef, int aiUnitIndex)
	; Setup display name
	CurrentUnitNameAlias.ForceRefTo(SpecialUnitNameHolderRefs[aiUnitIndex])
	
	int iWorkshopID = akOutpostRef.GetWorkshopID()
	SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iWorkshopID)
	SimSettlements:FactionControlData thisControlData = GetFactionControlData(akOutpostRef)
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisControlData)
	SimSettlements:FactionUnitData thisUnitData = thisControlData.SpecialUnits[aiUnitIndex]
	
	; Setup number replacements
	int iUnitCost = SoldierManager.GetRecruitmentResourceCost(thisControlData)
	if(thisUnitData.iRecruitmentCost)
		iUnitCost = thisUnitData.iRecruitmentCost
	endif
	
	int iQueuedCount = 0
	if(thisFactionDataStore.QueuedUnits != None && thisFactionDataStore.QueuedUnits.Length > 0)
		int iQueuedIndex = thisFactionDataStore.QueuedUnits.FindStruct("UnitData", thisUnitData)
		
		if(iQueuedIndex >= 0)
			iQueuedCount = thisFactionDataStore.QueuedUnits[iQueuedIndex].iCount
		endif
	endif
	
	int iAvailableCount = iSpecialUnitsAvailable[aiUnitIndex] ; This was calculated in our call to CountWarriorsForCurrentOutpostFaction in the previous function
	
	; Determine which options to show
	if(thisFactionDataStore.iRecruitmentResources >= iUnitCost)
		gSpecialUnitRecruitment_ShowQueue.SetValue(1.0)
	else
		gSpecialUnitRecruitment_ShowQueue.SetValue(0.0)
	endif
	
	if(iQueuedCount > 0)
		gSpecialUnitRecruitment_ShowRemove.SetValue(1.0)
	else
		gSpecialUnitRecruitment_ShowRemove.SetValue(0.0)
	endif	
	
	if(thisUnitData.DescriptionMessage != None)
		bCurrentSpecialUnitHasDescription = true
	else
		bCurrentSpecialUnitHasDescription = false
	endif
	
	int iSelect = RecruitmentMenu_SpecialUnits.Show(iUnitCost as Float, iQueuedCount as Float, iAvailableCount as Float, thisFactionDataStore.iRecruitmentResources as Float)
	
	int iNextUnit = aiUnitIndex
	
	if(iSelect == 0)
		; Next
		iNextUnit = aiUnitIndex + 1
		if(iNextUnit >= thisControlData.SpecialUnits.Length) 
			iNextUnit = 0
		endif	

		int iFirstChecked = iNextUnit
		Bool bFullLoop = false
		while( ! bFullLoop && ( ! thisControlData.SpecialUnits[iNextUnit].bAllowDeskRecruitment || ! SoldierManager.CanRecruitSpecialUnit(thisControlData.SpecialUnits[iNextUnit], akOutpostRef)))
			iNextUnit += 1
			
			if(iNextUnit > thisControlData.SpecialUnits.Length) 
				iNextUnit = 0
			endif
			
			if(iNextUnit == iFirstChecked)
				bFullLoop = true
			endif
		endWhile
	elseif(iSelect == 1)
		; Previous
		iNextUnit = aiUnitIndex - 1
		if(iNextUnit < 0) 
			iNextUnit = thisControlData.SpecialUnits.Length - 1
		endif
		
		int iFirstChecked = iNextUnit
		Bool bFullLoop = false
		while( ! bFullLoop && ( ! thisControlData.SpecialUnits[iNextUnit].bAllowDeskRecruitment || ! SoldierManager.CanRecruitSpecialUnit(thisControlData.SpecialUnits[iNextUnit], akOutpostRef)))
			iNextUnit -= 1
			
			if(iNextUnit < 0) 
				iNextUnit = thisControlData.SpecialUnits.Length - 1
			endif
			
			if(iNextUnit == iFirstChecked)
				bFullLoop = true
			endif
		endWhile
	elseif(iSelect == 2)
		thisUnitData.DescriptionMessage.Show()
	elseif(iSelect == 3)
		SoldierManager.AdjustQueuedUnits(thisUnitData, 1)
		thisFactionDataStore.iRecruitmentResources -= iUnitCost
	elseif(iSelect == 4)
		; Do Nothing
	elseif(iSelect == 5)
		SoldierManager.AdjustQueuedUnits(thisUnitData, -1)
		thisFactionDataStore.iRecruitmentResources += iUnitCost
	elseif(iSelect == 6)
		iLoopingMenuResult = 1
		return ; Break Loop
	endif
		
	; Async menu to avoid exceeding stack limit
	Var[] kArgs = new Var[2]
	kArgs[0] = akOutpostRef
	kArgs[1] = iNextUnit
	CallFunctionNoWait("HandleSpecialUnitRecruitmentMenu", kArgs)
EndFunction


Function DisplayAttackMenu(WorkshopScript akOriginOutpost)
	if( ! akOriginOutpost.HasKeyword(OutpostKeyword) || ! akOriginOutpost.OwnedByPlayer)
		OutpostRequiredWarning.Show()
		return
	endif
	
	int iConfirm = AttackMenu.Show()
	Location TargetLocation = None
	int iCaptureType = -1
	
	if(iConfirm == 0)
		; Cancel, go back to raid menu
		DisplayRaidMenu(akOriginOutpost)
	elseif(iConfirm == 1)
		iCaptureType = iCaptureType_Outpost		
	elseif(iConfirm == 2)
		iCaptureType = iCaptureType_Vassal
	elseif(iConfirm == 3)
		iCaptureType = iCaptureType_Enslave
	endif
	
	if(iCaptureType >= 0)
		TargetLocation = PresentSettlementRaidMenu(akOriginOutpost, iCaptureType)
		
		if(TargetLocation)
			HandleRaidTargetSelected(akOriginOutpost, TargetLocation, iCaptureType)
		endif
	endif
EndFunction


Function HandleRaidTargetSelected(WorkshopScript akOriginOutpost, Location RaidTarget, Int aiCaptureType)
	int iAssaultIndex = StartAssault(akOriginOutpost, RaidTarget, aiCaptureType)
		
	if(iAssaultIndex >= 0)
		; Grab Personal Guard counts
		iLastKnownPersonalGuardCount = 0
		RefCollectionAlias PersonalGuards
		int iActiveSquadIndex = SquadManager.iActiveSquadIndex
		if(SquadManager.SquadFactionControlData[iActiveSquadIndex] == GetFactionControlData(akOriginOutpost))
			PersonalGuards = SquadManager.Squads[SquadManager.iActiveSquadIndex]
			iLastKnownPersonalGuardCount = PersonalGuards.GetCount()
		endIf
		
		iLastKnownPersonalGuardCount = PersonalGuards.GetCount()
		iLastKnownPersonalGuardCount_Rank1 = 0
		iLastKnownPersonalGuardCount_Rank2 = 0
		iLastKnownPersonalGuardCount_Rank3 = 0
		iLastKnownPersonalGuardCount_Rank4 = 0
		iLastKnownPersonalGuardCount_Rank5 = 0
		iLastKnownPersonalGuardCount_Special = 0

		int i = 0
		while(i < iLastKnownPersonalGuardCount && PersonalGuards != None)
			Actor thisActor = PersonalGuards.GetAt(i) as Actor
			
			if(thisActor.HasKeyword(SpecialUnitKeyword))
				iLastKnownPersonalGuardCount_Special += 1
			else
				int iLevel = thisActor.GetValue(SoldierLevel) as Int
				if(iLevel == 0)
					iLastKnownPersonalGuardCount_Rank1 += 1
				elseif(iLevel == 1)
					iLastKnownPersonalGuardCount_Rank2 += 1
				elseif(iLevel == 2)
					iLastKnownPersonalGuardCount_Rank3 += 1
				elseif(iLevel == 3)
					iLastKnownPersonalGuardCount_Rank4 += 1
				else
					iLastKnownPersonalGuardCount_Rank5 += 1
				endif
			endif
			
			i += 1
		endWhile
		
		if( ! PresentAttackerMenu(iAssaultIndex))
			CancelAssault(iAssaultIndex)
			ModTraceCustom(sConquerorLog, "[OutpostManager] PresentAttackerMenu returned false and canceling assault: " + iAssaultIndex + ", ActiveAssaults array: " + ActiveAssaults)
			ProblemStartingAssault.Show()
		endif
	else
		ModTraceCustom(sConquerorLog, "[OutpostManager] Failed to get an assault index! Unable to start assault.")
	endif
EndFunction


Function DisplayArmyManagementMenu(WorkshopScript akOriginOutpost)
	if( ! akOriginOutpost.OwnedByPlayer)
		SettlementUnowned.Show()
		return
	endif
EndFunction


Function DisplayOutpostManagementMenu(WorkshopScript akOriginOutpost)
	int iWorkshopID = akOriginOutpost.GetWorkshopID()
	
	SimSettlements:FactionControlData thisFactionControlData = GetFactionControlData(akOriginOutpost)
	SimSettlementsConqueror:FactionData thisFactionDataStore
	
	if(thisFactionControlData)
		thisFactionDataStore = FactionManager.GetFactionDataStore(thisFactionControlData)
	endif
	
	if( ! akOriginOutpost.OwnedByPlayer && (thisFactionDataStore == None || ! thisFactionDataStore.bIsPlayerControlledFactionGroup))
		SettlementUnowned.Show()
		return
	endif
	
	; Prepare manage menu
	if(thisFactionDataStore != None)
		if(akOriginOutpost.HasKeyword(VassalKeyword))
			gOutpostMenu_ShowConvertToSettlement.SetValue(0.0)
			gOutpostMenu_ShowDismantleOutpost.SetValue(0.0)
			gOutpostMenu_ShowChangeMainBase.SetValue(0.0)
			gOutpostMenu_ShowAbandonVassal.SetValue(1.0)
		elseif(akOriginOutpost == thisFactionDataStore.MainOutpost)
			gOutpostMenu_ShowAbandonVassal.SetValue(0.0)
			gOutpostMenu_ShowConvertToSettlement.SetValue(0.0)
			gOutpostMenu_ShowDismantleOutpost.SetValue(0.0)
			gOutpostMenu_ShowChangeMainBase.SetValue(1.0)
		else
			gOutpostMenu_ShowAbandonVassal.SetValue(0.0)
			gOutpostMenu_ShowConvertToSettlement.SetValue(1.0)
			gOutpostMenu_ShowDismantleOutpost.SetValue(1.0)
			gOutpostMenu_ShowChangeMainBase.SetValue(1.0)
		endif
		
		; Get faction name and fill the alias
		ConfigureFactionNameAlias(akOriginOutpost)
	endif	
	
	; Setup settlement name
	SettlementLocationNameAlias.ForceLocationTo(akOriginOutpost.myLocation)
	
	; Get leader
	Actor kLeaderRef = AutoBuildParent.GetDataStore(iWorkshopID).kLeader
	if(kLeaderRef)
		OutpostLeader.ForceRefTo(kLeaderRef)
	else
		OutpostLeader.ForceRefTo(NAPlaceholderName.GetRef())
	endif

		
	if( ! thisFactionControlData || ( ! akOriginOutpost.HasKeyword(OutpostKeyword) && ! akOriginOutpost.HasKeyword(VassalKeyword)))
		DisplayConvertToOutpostMenu(akOriginOutpost)
	else
		int iConfirm = OutpostManageMenu.Show()
		
		if(iConfirm == 0)
			; cancel
			return
		elseif(iConfirm == 1)
			SoldierManager.ConfigureSettlementSelectFilter(akOriginWorkshopRef = akOriginOutpost, abIncludeOutposts = true, abIncludeVassals = true, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = thisFactionControlData) 
	
			Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_AssignLeader, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = SoldierManager.OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = SoldierManager.ExcludeSettlementList)
						
			if(ChosenLocation)				
				CityPlanManager.ShowLeaderSelect(WorkshopParent.GetWorkshopFromLocation(ChosenLocation).GetWorkshopID(), aiLimitType = 2) ; 2 = Outpost only
			else
				; canceled
				DisplayOutpostManagementMenu(akOriginOutpost)
			endif
		elseif(iConfirm == 2)
			SoldierManager.ConfigureSettlementSelectFilter(akOriginWorkshopRef = akOriginOutpost, abIncludeOutposts = true, abIncludeVassals = true, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = thisFactionControlData, abExcludeLeaderless = true) 
	
			Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_DismissLeader, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = SoldierManager.OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = SoldierManager.ExcludeSettlementList)
						
			if(ChosenLocation)				
				CityPlanManager.RemoveLeader(WorkshopParent.GetWorkshopFromLocation(ChosenLocation).GetWorkshopID(), false, false)
			else
				; canceled
				DisplayOutpostManagementMenu(akOriginOutpost)
			endif
		elseif(iConfirm == 3)
			; View settlement reports
			SoldierManager.ConfigureSettlementSelectFilter(akOriginWorkshopRef = akOriginOutpost, abIncludeOutposts = true, abIncludeVassals = true, abIncludeSettlements = false, abExcludeOrigin = false, abExcludePlayerOwned = false, abPlayerControlledOnly = true, aControllingFaction = thisFactionControlData) 
	
			Location ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, astrConfirm = ConfirmOverride_ViewReport, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, akIncludeKeywordList = SoldierManager.OutpostOrVassalWorkshopKeywordFormlist, akExcludeKeywordList = SoldierManager.ExcludeSettlementList)

			SoldierManager.ClearSettlementSelectFilter()
			
			if(ChosenLocation)
				ResourceManager.ViewSettlementReport(WorkshopParent.GetWorkshopFromLocation(ChosenLocation))
			else
				; canceled
				DisplayOutpostManagementMenu(akOriginOutpost)
			endif
		elseif(iConfirm == 4)
			; Change main base
			Location ChosenLocation = PresentSettlementRaidMenu(akOriginOutpost, iCaptureType_MainBase)
			WorkshopScript kTargetOutpost = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
			
			if(kTargetOutpost)
				MakeMainOutpost(kTargetOutpost, thisFactionControlData)
			else
				CouldNotFindOutpostAtLocation.Show()
			endif
		elseif(iConfirm == 5)
			; Dismantle Outpost
			iConfirm = OutpostDismantleMenu.Show()
			
			if(iConfirm == 0)
				; cancel
				DisplayOutpostManagementMenu(akOriginOutpost)
								
				return
			elseif(iConfirm == 1)
				iConfirm = OutpostConfirmDismantle.Show()
				
				; Convert to settlement
				if(iConfirm == 1)
					if(akOriginOutpost.GetBaseValue(PopulationAV) > 0)
						iConfirm = SoldierManager.PresentTransferForcesMenu(akOriginOutpost, abTransferAll = true)
					endif
					
					if(iConfirm > 0)
						DismantleOutpost(akOriginOutpost, true, abClearPlayerControl = false)
					endif
				endif
			elseif(iConfirm == 2)
				; Abandon
				AbandonOutpost(akOriginOutpost)
			elseif(iConfirm == 3)
				; Tear down and abandon
				AbandonOutpost(akOriginOutpost, true)
			endif
		elseif(iConfirm == 6)
			; Abandon Vassal
			iConfirm = AbandonVassalMenu.Show()
			
			if(iConfirm == 0)
				; cancel
				DisplayOutpostManagementMenu(akOriginOutpost)
								
				return
			elseif(iConfirm == 1)
				; Abandon
				AbandonVassal(akOriginOutpost)
			endif
		endif
	endif
EndFunction

Function DisplayConvertToOutpostMenu(WorkshopScript akWorkshopRef)
	Int[] iFactionTypes = new Int[0]
	Int[] iFactionTypesIfResidentsInFaction = new Int[0]
	if(akWorkshopRef.GetValue(PopulationAV) > 0)
		; This settlement has a civilian population, don't allow conquerors to just take it (unless all of that population belong to that faction already)
		iFactionTypes.Add(iFactionType_Liberator)
		iFactionTypesIfResidentsInFaction.Add(iFactionType_Conqueror)
	endIf
	
	SimSettlements:FactionControlData ChosenFactionData = PresentFactionSelectMessage(akWorkshopRef, iFactionTypes, iFactionTypesIfResidentsInFaction)
	
	if(ChosenFactionData != None)
		int iConfirm = OutpostConfirmEstablish.Show()
		
		if(iConfirm == 1)			
			EstablishOutpost(ChosenFactionData, akWorkshopRef)
			
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(ChosenFactionData)
			if( ! thisFactionDataStore.MainOutpost)
				MakeMainOutpost(akWorkshopRef, ChosenFactionData)
			endif
			
			if(akWorkshopRef.ControllingFaction != ChosenFactionData.FactionForm)
				ControlManager.CaptureSettlement(akWorkshopRef, CreateWSFWControlData(ChosenFactionData), abSeverEnemySupplyLines = true, abRemoveEnemySettlers = false, abKillEnemySettlers = false, abCaptureTurrets = true, abCaptureContainers = true, abSettlersJoinFaction = false, abTogglePlayerOwnership = false, abPlayerIsEnemy = false)
			endif
		endif
	endif
EndFunction


Function AbandonOutpost(WorkshopScript akOutpostRef, Bool abTearDown = false)
	int iConfirm = OutpostConfirmDismantle.Show()
	
	if(iConfirm == 1)
		; Ask player where to send forces
		if(akOutpostRef.GetBaseValue(PopulationAV) > 0)
			iConfirm = SoldierManager.PresentTransferForcesMenu(akOutpostRef, abTransferAll = true)
		endif
		
		if(iConfirm > 0)
			if(abTearDown)
				CityPlanManager.ScrapPlayerBuiltOnly(akOutpostRef)
			endif
			
			; Clear ownership
			DismantleOutpost(akOutpostRef, true, true)
		endif
	endif
EndFunction


Function AbandonVassal(WorkshopScript akVassalRef)
	; Ask player where to send forces
	Int[] iTypes = new Int[1]
	iTypes[0] = iNPCType_Guard
	Actor[] kActors = GetWorkshopActors(akVassalRef, iTypes)
	if(kActors.Length > 0)
		int iConfirm = SoldierManager.PresentTransferForcesMenu(akVassalRef, abTransferAll = true)
		
		if(iConfirm == 0)
			return ; Didn't choose a spot to send forces
		endif
	endif
	
	; Clear faction ownership - leave player control in place
	DismantleVassal(akVassalRef)
EndFunction


Function TriggerAITakeover(WorkshopScript akWorkshopRef)
	SimSettlements:FactionControlData ControllingFaction = GetFactionControlData(akWorkshopRef)
	if(ControllingFaction)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(ControllingFaction)
		
		; Pick enemy faction 
		SimSettlements:FactionControlData EnemyFactionControl = PickEnemyFactionForAttack(ControllingFaction, akWorkshopRef)
		if(EnemyFactionControl)
			; Move all playable NPCs to HQ and Free all Captives
			Actor[] kResidents = GetWorkshopActors(akWorkshopRef)
			int i = 0
			while(i < kResidents.Length)
				if(kResidents[i].IsInFaction(PlayableFaction) || kResidents[i].IsInFaction(HasBeenCompanionFaction))
					SoldierManager.AddActorToOutpost(kResidents[i], thisFactionDataStore.MainOutpost)
				elseif(kResidents[i].IsInFaction(SoldierManager.CaptiveFaction) && kResidents[i].IsCreated())
					SoldierManager.RemoveActorFromOutpost(kResidents[i], akWorkshopRef)
					kResidents[i].KillSilent() ; Death ensures our various aliases and code will clean them up
				endif
				
				i += 1
			endWhile
			
			Bool bOutpost = akWorkshopRef.HasKeyword(OutpostKeyword)
			
			if(bOutpost)
				DismantleOutpost(akWorkshopRef, abClearFactionControl = true, abClearPlayerControl = true, abClearNPCRelated = false)
			else
				DismantleVassal(akWorkshopRef, abClearFactionControl = true, abClearPlayerControl = true, abClearNPCRelated = false)
			endif
			
			if(akWorkshopRef.myMapMarker)
				akWorkshopRef.myMapMarker.EnableFastTravel(false)
			endif
			
			akWorkshopRef.StartsHostile = true
			akWorkshopRef.EnableAutomaticPlayerOwnership = false
						
			ControlManager.CaptureSettlement(akWorkshopRef, CreateWSFWControlData(EnemyFactionControl), abSeverEnemySupplyLines = true, abRemoveEnemySettlers = false, abKillEnemySettlers = false, abCaptureTurrets = true, abCaptureContainers = false, abSettlersJoinFaction = false, abTogglePlayerOwnership = false, abPlayerIsEnemy = (EnemyFactionControl.iFactionType == iFactionType_Liberator))
								
			int iDefenders = Utility.RandomInt(9, 15)
			Actor[] kCreatedDefenders = CreateAIDefenders(akWorkshopRef, iDefenders, EnemyFactionControl)
			
			int iCDIndex = 0
			while(iCDIndex < kCreatedDefenders.Length)
				TakeoverAIAlias.ApplyToRef(kCreatedDefenders[iCDIndex])
				
				iCDIndex += 1
			endWhile
							
			Message MessageToShow = None
			SettlementLocationNameAlias.ForceLocationTo(akWorkshopRef.myLocation)
			if(EnemyFactionControl.iFactionType == iFactionType_Liberator)
				if(bOutpost)
					MessageToShow = OutpostLiberatedFromYou
				else
					MessageToShow = VassalLiberatedFromYou
				endif
			elseif(EnemyFactionControl.iFactionType == iFactionType_Conqueror)
				if(bOutpost)
					MessageToShow = OutpostConqueredFromYou
				else
					MessageToShow = VassalConqueredFromYou
				endif
			endif
			
			; Route message through WSFW
			WorkshopFramework:WSFW_API.ShowMessage(MessageToShow, aLocAlias = SettlementLocationNameAlias, akLocationToAlias = akWorkshopRef.myLocation)
		endif
	endif
EndFunction


Actor[] Function CreateAIDefenders(WorkshopScript akWorkshopRef, int aiCount, SimSettlements:FactionControlData aFactionControlData = None, Bool abAddToFactionControlFaction = false)
	Actor[] kCreatedDefenders = new Actor[0]
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	if(aFactionControlData == None)
		; Look up controlling faction
		SimSettlementsConqueror:OutpostData thisDataStore = GetOutpostDataStore(iWorkshopID)
		aFactionControlData = thisDataStore.ControllingFactionOverrides
		
		; If still none - return
		if(aFactionControlData == None)
			return kCreatedDefenders
		endif
	endif
	
	; Determine light and heavy defenders
	ActorBase LightDefender = aFactionControlData.LightAttackerForm
	ActorBase HeavyDefender = aFactionControlData.HeavyAttackerForm
	if(aFactionControlData.LightGuardForms.Length > 0)
		LightDefender = aFactionControlData.LightGuardForms[0] ; TODO - Test for City Plan and multiple guard records to place the higher level defenders
	endif
	
	if(aFactionControlData.HeavyGuardForms.Length > 0)
		HeavyDefender = aFactionControlData.HeavyGuardForms[0] ; TODO - Test for City Plan and multiple guard records to place the higher level defenders
	endif
	
	ObjectReference kSpawnAt = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	
	if( ! kSpawnAt)
		kSpawnAt = akWorkshopRef
	endif
	
	int i = 0
	while(i < aiCount)
		ActorBase SpawnMe = LightDefender
		if(HeavyDefender != None && Utility.RandomFloat() < 0.2) ; 20% are heavy - TODO: Make this flexible - perhaps based on player level
			SpawnMe = HeavyDefender
		endif
			
		Actor thisDefender = kSpawnAt.PlaceAtMe(SpawnMe, abDeleteWhenAble = false, abInitiallyDisabled = true) as Actor
		
		if(thisDefender)
			thisDefender.RemoveFromAllFactions()
			thisDefender.Enable()
			thisDefender.RemoveFromAllFactions() ; Be absolutely certain we cleared out all factions - occasionally some of our tests have resulted in them being back in their original factions somehow
			
			thisDefender.SetValue(Game.GetAggressionAV(), 1.0)
			thisDefender.SetLinkedRef(kSpawnAt, RELinkGuard)
			thisDefender.SetPersistLoc(akWorkshopRef.myLocation)
			thisDefender.SetLocRefType(akWorkshopRef.myLocation, NPCClasses[iNPCType_Guard].ClassRefType)
			thisDefender.ClearFromOldLocations()
			
			if(abAddToFactionControlFaction)
				thisDefender.AddToFaction(aFactionControlData.FactionForm)
			endif
			
			kCreatedDefenders.Add(thisDefender)
			
			RegisterForRemoteEvent(thisDefender, "OnDeath")
			RegisterForRemoteEvent(thisDefender, "OnLoad")
		endif
		
		i += 1
	endWhile
	
	return kCreatedDefenders
EndFunction


SimSettlements:FactionControlData[] Function GetAvailableFactions(Bool abPlayerControllableOnly = true, WorkshopScript akWorkshopRef = None, Int[] aiIncludeFactionTypes = None, Int[] aiFactionTypesIfResidentsInFaction = None)
	FindingAvailableFactionsMessage.Show()
	
	SimSettlements:FactionControlData CurrentData = None
	if(akWorkshopRef != None)
		CurrentData = GetFactionControlData(akWorkshopRef)
	endif
	
	int i = 0
	SimSettlements:FactionControlData[] AvailableFactions = new SimSettlements:FactionControlData[0]
	
	Formlist FactionsFormlist = FactionControlDataPool
	if(abPlayerControllableOnly)
		FactionsFormlist = PlayerFactionControlDataPool
	endif
	
	iLockedFactions = 0
	iPlayableFactions = PlayerFactionControlDataPool.GetSize()
	iLiberatorFactions = 0
	iConquerorFactions = 0
	
	i = 0
	while(i < FactionsFormlist.GetSize() && AvailableFactions.Length < 128)
		SimSettlements:FactionControlData asFactionData = FactionsFormlist.GetAt(i) as SimSettlements:FactionControlData
		
		if(asFactionData)
			if(asFactionData.iFactionType == iFactionType_Conqueror)
				iConquerorFactions += 1
			elseif(asFactionData.iFactionType == iFactionType_Liberator)
				iLiberatorFactions += 1
			endIf
			
			Bool bAllowed = true
			if( ! asFactionData.FactionSelectMessage)
				bAllowed = false
				
				ModTraceCustom(sConquerorLog, "[Outpost Manager] Faction Invalid: " + asFactionData + " lacks a FactionSelectMessage property, so the player can't actually select it.")
			endif
			
			if(CurrentData && asFactionData.FactionForm == CurrentData.FactionForm)
				bAllowed = false
				
				ModTraceCustom(sConquerorLog, "[Outpost Manager] Faction Invalid: " + asFactionData + " already controls this settlement.")
			endif
			
			int j = 0
			
			if(bAllowed)
				if(asFactionData.GlobalRequirements && asFactionData.GlobalRequirements.Length)
					j = 0
					while(j < asFactionData.GlobalRequirements.Length)
						if(asFactionData.GlobalRequirements[j].gGlobal.GetValue() != asFactionData.GlobalRequirements[j].fValue)
							bAllowed = false
							
							ModTraceCustom(sConquerorLog, "[Outpost Manager] Faction Invalid: " + asFactionData + " Global GlobalRequirements not met: " + asFactionData.GlobalRequirements[j].gGlobal + " must be " + asFactionData.GlobalRequirements[j].fValue)
							
							iLockedFactions += 1
						endif
						
						j += 1
					endWhile
				endif
			endif
			
			if(bAllowed)
				if(asFactionData.QuestRequirements && asFactionData.QuestRequirements.Length)
					j = 0
					while(j < asFactionData.QuestRequirements.Length && bAllowed)
						Quest thisQuest = asFactionData.QuestRequirements[j].QuestToCheck
						if( ! thisQuest && asFactionData.QuestRequirements[j].sPlugin != "")
							thisQuest = Game.GetFormFromFile(asFactionData.QuestRequirements[j].iFormID, asFactionData.QuestRequirements[j].sPlugin) as Quest
						endif
						
						if(thisQuest)								
							if( ! thisQuest.GetStageDone(asFactionData.QuestRequirements[j].iStage))
								bAllowed = false
								
								ModTraceCustom(sConquerorLog, "[Outpost Manager] Faction Invalid: " + asFactionData + " QuestRequirements not met: " + thisQuest + " must have stage " + asFactionData.QuestRequirements[j].iStage + " completed.")
								
								iLockedFactions += 1
							endif
						endif
						
						j += 1
					endWhile
				endif
			endif
			
			Bool bCheckForResidentMatch = (aiFactionTypesIfResidentsInFaction != None)
			
			if( ! bAllowed)
				; If at this point something else makes them ineligible we want to acknowledge it
				; IMPORTANT that this comes before the aiIncludeFactionTypes checking, as we want the aiFactionTypesIfResidentsInFaction to override aiIncludeFactionTypes
				
				bCheckForResidentMatch = false
			endif
			
			if(bAllowed && aiIncludeFactionTypes != None && aiIncludeFactionTypes.Length != 0 && aiIncludeFactionTypes.Find(asFactionData.iFactionType) < 0)
				bAllowed = false
				
				if( ! bCheckForResidentMatch)
					ModTraceCustom(sConquerorLog, "[Outpost Manager] Faction Invalid: " + asFactionData + " is not of the correct type. For example, if people already live in this settlement, than it cannot be directly converted to a Conqueror type.")
				endif
			endif
			
			if(bCheckForResidentMatch)
				; Even if failed the aiIncludeFactionTypes, but bAllowed was still true prior to that step, this will be true so we can override the aiIncludeFactionTypes setting
				Bool bAllMatch = true
				
				; Check settlers
				Actor[] kResidents = SoldierManager.GetWorkshopActors(akWorkshopRef)
				
				int k = 0
				while(k < kResidents.Length && bAllMatch)
					if( ! kResidents[k].IsInFaction(asFactionData.FactionForm))
						bAllMatch = false
					endIf
					
					k += 1
				endWhile
				
				if(bAllMatch)
					bAllowed = true ; Reverse the decision from aiIncludeFactionTypes
				else
					ModTraceCustom(sConquerorLog, "[Outpost Manager] Faction Invalid: " + asFactionData + " is not of the correct type. For example, if people already live in this settlement, than it cannot be directly converted to a Conqueror type (unless all NPCs living there are in that faction).")
				endif				
			endif
			
			if(bAllowed)
				AvailableFactions.Add(asFactionData)
			endif
		endif
		
		i += 1
	endWhile
	
	return AvailableFactions
EndFunction


SimSettlements:FactionControlData Function PresentFactionSelectMessage(WorkshopScript akWorkshopRef, Int[] aiIncludeFactionTypes = None, Int[] aiFactionTypesIfResidentsInFaction = None, Int aiStart = 0)
	SimSettlements:FactionControlData[] AvailableFactions = GetAvailableFactions(true, akWorkshopRef, aiIncludeFactionTypes, aiFactionTypesIfResidentsInFaction)
	
	int iDefaultPlayable = 0
	int i = 0
	while(i < DefaultFactionControlForms.Length)
		if(DefaultFactionControlForms[i].bPlayable)
			iDefaultPlayable += 1
		endif
		
		i += 1
	endWhile
	
	if( ! AvailableFactions || AvailableFactions.Length == 0)
		if(iPlayableFactions > iLockedFactions && iConquerorFactions > 0 && akWorkshopRef.GetValue(PopulationAV) > 0)
			ConquerorsMustConquerExplanation.Show()
		elseif(iPlayableFactions > iDefaultPlayable)
			FactionPacksLockedMessage.Show(iPlayableFactions as Float, iLockedFactions as Float)
		else
			NoFactionsAvailableMessage.Show()
		endif		
		
		return None
	endif
	
	i = aiStart
	
	while(AvailableFactions.Length > 0)
		if( ! AvailableFactions[i].FactionSelectMessage)
			return None
		endif
		
		int iSelect = AvailableFactions[i].FactionSelectMessage.Show()
		
		if(iSelect == 0)
			i += 1
		elseif(iSelect == 1)
			i -= 1			
		elseif(iSelect == 2)
			return AvailableFactions[i]
		elseif(iSelect == 3)
			return None
		endif
		
		if(i < 0)
			i = AvailableFactions.Length - 1
		elseif(i >= AvailableFactions.Length)
			i = 0
		endif
	endWhile
	
	; No factions available
	return None
EndFunction



Function ProcessDonations()	
	if( ! DonationProcessingContainerRef)
		ObjectReference kSpawnAt = SafeSpawnPointAlias.GetRef()
		DonationProcessingContainerRef = kSpawnAt.PlaceAtMe(DonationContainerForm)
		AddInventoryEventFilter(None)
		RegisterForRemoteEvent(DonationProcessingContainerRef, "OnItemAdded")
	endif
		
	if(DonationProcessingContainerRef)		
		iAwaitingProcessingItemCount = DonationContainerRef.GetItemCount()
		
		UnRegisterForRemoteEvent(DonationContainerRef, "OnItemRemoved")
				
		ProcessDonatedItemList(DonatedItemList00)
		ProcessDonatedItemList(DonatedItemList01)
		ProcessDonatedItemList(DonatedItemList02)
		ProcessDonatedItemList(DonatedItemList03)
		ProcessDonatedItemList(DonatedItemList04)
		ProcessDonatedItemList(DonatedItemList05)
		ProcessDonatedItemList(DonatedItemList06)
		ProcessDonatedItemList(DonatedItemList07)
	EndIf
	
	StartTimer(3.0, iTimerID_PostProcessDonation)
EndFunction


Function ProcessDonatedItemList(Form[] aItemList)
	Float fDelay = 0.03
	
	while(aItemList.Length > 0)
		Form BaseItem = aItemList[0]
		Int iBaseItemCount = DonationContainerRef.GetItemCount(BaseItem)
		
		If(iBaseItemCount > 0)
			; Move items to temp container for processing
			DonationContainerRef.RemoveItem(BaseItem, iBaseItemCount, True, DonationProcessingContainerRef)
		EndIf
		
		aItemList.Remove(0)
		Utility.Wait(fDelay)
	EndWhile
EndFunction


Bool Function SortDonatedItem(Form aItemType)
	if( ! SortToList(DonatedItemList00, aItemType))
		if( ! SortToList(DonatedItemList01, aItemType))
			if( ! SortToList(DonatedItemList02, aItemType))
				if( ! SortToList(DonatedItemList03, aItemType))
					if( ! SortToList(DonatedItemList04, aItemType))	
						if( ! SortToList(DonatedItemList05, aItemType))
							if( ! SortToList(DonatedItemList06, aItemType))
								if( ! SortToList(DonatedItemList07, aItemType))
									Debug.Trace("Ran out of space to sort items.")
									return false
								endif
							endif
						endif
					endif
				endif
			endif
		endif
	endif
	
	return true
EndFunction


Bool Function SortToList(Form[] aItemList, Form aItemType)
	if(aItemList.Find(aItemType) >= 0)
		return true
	elseif(aItemList.Length < 128)
		aItemList.Add(aItemType)
		return true
	endif
	
	return false
EndFunction


Bool Function ProcessDonatedItem(WorkshopScript akOutpostRef, Form akBaseItem, Int aiItemCount)
	if( ! akOutpostRef || ! akOutpostRef.HasKeyword(OutpostKeyword) || ! akOutpostRef.OwnedByPlayer)
		ModTraceCustom(sConquerorLog, "[OutpostManager] Could not find Outpost - unable to process donation.")
		return false
	endif
	
	SimSettlements:FactionControlData thisFactionControlData = GetFactionControlData(akOutpostRef)
	
	if( ! thisFactionControlData || (thisFactionControlData.MajorResources == None && thisFactionControlData.MinorResources == None))
		ModTraceCustom(sConquerorLog, "[OutpostManager] Outpost not under control by a faction or resources not configured for donation.")
		return false
	endif
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisFactionControlData)
	
	if(thisFactionControlData.MajorResources && thisFactionControlData.MajorResources.Find(akBaseItem) >= 0)
		thisFactionDataStore.iRecruitmentResources += iRecruitmentResourceBase_Major * aiItemCount
	elseif(thisFactionControlData.MinorResources && thisFactionControlData.MinorResources.Find(akBaseItem) >= 0)
		thisFactionDataStore.iRecruitmentResources += iRecruitmentResourceBase_Minor * aiItemCount
	else
		; Check for types
		bool bFound = false
		
		if(thisFactionControlData.MajorResources)
			int i = 0
			while(i < thisFactionControlData.MajorResources.GetSize() && ! bFound)
				Keyword asKeyword = thisFactionControlData.MajorResources.GetAt(i) as Keyword
				
				if(asKeyword != None && akBaseItem.HasKeyword(asKeyword))
					thisFactionDataStore.iRecruitmentResources += iRecruitmentResourceBase_Major * aiItemCount
					bFound = true
				endif
				
				i += 1
			endWhile
		endif
		
		if( ! bFound && thisFactionControlData.MinorResources)
			int i = 0
			while(i < thisFactionControlData.MinorResources.GetSize() && ! bFound)
				Keyword asKeyword = thisFactionControlData.MinorResources.GetAt(i) as Keyword
				
				if(asKeyword != None && akBaseItem.HasKeyword(asKeyword))
					thisFactionDataStore.iRecruitmentResources += iRecruitmentResourceBase_Minor * aiItemCount
					bFound = true
				endif
				
				i += 1
			endWhile
		endif
		
		
		if( ! bFound)
			; Return to player
			PlayerRef.AddItem(akBaseItem, aiItemCount)
			return false
		endif
	endif
	
	return true
EndFunction


Function ConfigurePlotTurrets(Int aiAssaultIndex, Bool abMakeDefenders = true)
	WorkshopScript thisWorkshop = ActiveAssaults[aiAssaultIndex].kTargetWorkshopRef
	WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(ActiveAssaults[aiAssaultIndex].iReserveID) as WorkshopFramework:AssaultSettlement
	
	if(asAssault)
		ObjectReference[] LinkedRefs = thisWorkshop.GetLinkedRefChildren(WorkshopItemKeyword)
		
		int i = 0
		while(i < LinkedRefs.Length)
			SimSettlements:SimPlot asPlot = LinkedRefs[i] as SimSettlements:SimPlot
			
			if(asPlot)
				ObjectReference[] kSpawnedItems = asPlot.GetSpawnedItems()
				
				int j = 0
				while(j < kSpawnedItems.Length)
					if(kSpawnedItems[j].HasKeyword(ActorTypeTurret))
						Actor thisActor = kSpawnedItems[j] as Actor
						
						if(abMakeDefenders)
							asAssault.DefenderFactionAlias.AddRef(kSpawnedItems[j])
							
							thisActor.RemoveFromFaction(WorkshopNPCFaction)
							
							; Workshop turrets are in PlayerFaction
							thisActor.RemoveFromFaction(PlayerFaction)
							
							; They shouldn't be in the friend faction - but just in case
							thisActor.RemoveFromFaction(PlayerFriendFaction) 
							
							; The player can refresh the plot to restore turrets
							thisActor.SetEssential(false)
						else
							thisActor.AddToFaction(WorkshopNPCFaction)
							thisActor.AddToFaction(PlayerFaction)
							asAssault.DefenderFactionAlias.RemoveRef(kSpawnedItems[j])
						endif
					endif
					
					j += 1
				endWhile
			endif			
			
			i += 1
		endWhile
	endif
EndFunction


Float Function CalculateForceValue(RefCollectionAlias aRefCollection)
	Float fForce = 0.0
	
	Int iRankLevelEquivalent = SoldierManager.iRankLevelEquivalent
	
	int i = 0
	while(i < aRefCollection.GetCount())
		Actor thisActor = aRefCollection.GetAt(i) as Actor
		
		Int iGameLevel = thisActor.GetLevel()
		Float fSoldierRank = thisActor.GetValue(SoldierLevel)
			
		if(fSoldierRank > 0)
			iGameLevel += Math.Floor(fSoldierRank * iRankLevelEquivalent)
		endif
		
		fForce += iGameLevel as Float
		
		i += 1
	endWhile
	
	;Debug.MessageBox("Force of " + aRefCollection.GetCount() + " units: " + fForce)
	
	return fForce
EndFunction


Float fAttackScoringSlope01 = -1.0 Const
Float fAttackScoringSlope02 = -0.09 Const ; The closer this number gets to -1, the more impact Winner-side deaths have on the final score

Int Function CalculateAttackScore(Int aiWinnerCount, Int aiLoserCount, Int aiWinnerDeaths, Float afWinnerForceScore, Float afLoserForceScore)
	Float fExchangeRate = afWinnerForceScore/afLoserForceScore ; Our calculated level scores are used to measure how strong each side is and the exchange rate ensures we're measuring losses apples to apples (ie. death counts against more powerful foes are less impactful, and death counts against less powerful foes are more impactful)
	
	Float fWinnerForce = (aiWinnerCount as Float)*fExchangeRate
	Float fLoserForce = aiLoserCount as Float
	Float fForceDifference = (fWinnerForce-fLoserForce)/fWinnerForce
	
	; NOTES from Cpt. COOTS:
	; So what I've done is compute the relative difference in force if fForceDifference is negative then the winners are underpowered, if positive then overpowered. 
	;Some key fForceDifference Values:
	;0  - Even strength
	;1  - winners are 100% stronger than losers
	;-1 - losers are 100% stronger than winners
	;The strength difference is both a function of the count of each side and their levels (as expressed in the fExchangeRate).
	;fForceDifference can REALLY take on any value but when we start to get to those corner cases the player is either obviously getting stomped or steam rolling.
	
	Float fWinnerLostForce = aiWinnerDeaths/aiWinnerCount
	;fWinnerLostForce is always between 0 and 1
	
	Int i = MaxCasualtyPercentagePerRating.Length
	
	while(i >= 0)
		int index = i-1
		
		if(fForceDifference <= 0)
			if(fWinnerLostForce < ((fAttackScoringSlope01*fForceDifference)+MaxCasualtyPercentagePerRating[index]))
				return i
			endIf
		else
			if(fWinnerLostForce < ((fAttackScoringSlope02*fForceDifference)+MaxCasualtyPercentagePerRating[index]))
				return i
			endIf
		endIf
		
		i -= 1
	EndWhile
	
	;Pyrrhic Victory
	return 0
EndFunction


Function TrackTurrets(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return
	endif
	
	ObjectReference[] SafetyObjects = akWorkshopRef.GetWorkshopResourceObjects(SafetyAV)
	
	ScoutedTurrets.RemoveAll()
	
	int i = 0
	while(i < SafetyObjects.Length)
		if(SafetyObjects[i] as WorkshopObjectActorScript)
			ScoutedTurrets.AddRef(SafetyObjects[i])
		endif
		
		i += 1
	endWhile
	
	SetObjectiveDisplayed(iObjective_ScoutedTurrets)
EndFunction


; Fix for an aggression problem prior to patch 4.1.1
Function FixAllCaptives()
	int i = 0
	Int[] NPCTypes = new Int[1]
	NPCTypes[0] = iNPCType_Captive
	
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	while(i < Workshops.length)	
		Actor[] Captives = GetWorkshopActors(Workshops[i], NPCTypes)
		
		int j = 0
		while(j < Captives.Length)
			FixCaptive(Captives[j])
			
			j += 1
		endWhile
		
		i += 1
	endWhile
EndFunction

; Reapplies alias to ensure appropriate magic effect is applied
Function FixCaptive(Actor akActor)
	akActor.EnableAI(false)
	akActor.StopCombat()
	
	if(akActor.GetLeveledActorBase().IsUnique())
		CaptiveNoNameAlias.RemoveFromRef(akActor)
		Utility.Wait(0.1)
		CaptiveNoNameAlias.ApplyToRef(akActor)
	else
		CaptiveNameAlias.RemoveFromRef(akActor)
		Utility.Wait(0.1)
		CaptiveNameAlias.ApplyToRef(akActor)
	endIf
	
	akActor.EnableAI(true)
	akActor.StopCombat()
	akActor.EvaluatePackage()
EndFunction


Function METest(Actor akActor)
	akActor.EnableAI(false)
	CaptiveNameAlias.RemoveFromRef(akActor)
EndFunction


Function MonitorForPreconquerClear(WorkshopScript akWorkshopRef)
	RegisterForRemoteEvent(akWorkshopRef, "OnActivate")
EndFunction


Function CheckForPreconquerClear(WorkshopScript akWorkshopRef)
	if(akWorkshopRef.OwnedByPlayer || akWorkshopRef.HasKeyword(WorkshopType02Vassal))
		; Check if already controlled
		UnregisterForRemoteEvent(akWorkshopRef, "OnActivate")
		return
	endif
	
	int[] iNPCTypes = new Int[1]
	iNPCTypes[0] = iNPCType_Guard
	
	Actor[] kGuards = GetWorkshopActors(akWorkshopRef, iNPCTypes)
	int i = 0
	
	Bool bAllDead = true
	while(i < kGuards.Length)
		if( ! kGuards[i].IsDead() && ! kGuards[i].IsDisabled())
			bAllDead = false
		endif
		
		i += 1
	endWhile
	
	if(bAllDead)
		UnbindAllSettlers(akWorkshopRef, abRemainCaptives = false)
		akWorkshopRef.SetOwnedByPlayer(true)
		akWorkshopRef.StartWorkshop()
	endif
EndFunction
	
;/ TODONOW: Disabling for now - but this all works! 
; Note - 11/28/19 - Removed the WorkshopKeyword from our dummy workshop container so it would stop being added to the workshops array by default - this might break this functionality. If so, find another way to exclude a workshop from being auto-registered with Workshops array

(Note that it only would work for one faction - so we need to arrange for the player to choose a primary faction)
We want to do this now since we can't setup startup aliases later
Need to set this up somewhere else for the gang name's if we want that to appear as the marker
ObjectReference Property MainBaseCenterMarker Auto Const Mandatory
ObjectReference Property MainBaseWorkshopRef Auto Const Mandatory
LocationRefType Property WorkshopRefType Auto Const Mandatory
LocationRefType Property MapMarkerRefType Auto Const Mandatory
ActorValue Property HappinessAV Auto Const Mandatory
;ObjectReference kPreviousCenter
Function TestMapMarker(Bool abReverse = false)
	if(MainOutpost)
		Location BaseLocation = MapMarkerHoldingPoint.GetCurrentLocation()
		
		; TODO: Only do this for Conqueror factions BaseLocation.SetKeywordData(WorkshopType02, 1.0)
		(MainBaseWorkshopRef as WorkshopScript).SetOwnedByPlayer(true)
		if(abReverse)
			MainOutpost.myMapMarker.MoveTo(MainBaseMapMarker)
			;MainOutpost.SetLocRefType(MainOutpost.myLocation, WorkshopRefType)
			MainOutpost.myMapMarker.SetLocRefType(MainOutpost.myLocation, MapMarkerRefType)
			MainOutpost.myMapMarker.AddToMap(true)
			;MainOutpost.SetLinkedRef(kPreviousCenter, WorkshopLinkCenter)
			; Move old map marker
			MainBaseMapMarker.MoveTo(MapMarkerHoldingPoint)
		else
			Float fPopulation = MainOutpost.GetBaseValue(PopulationAV)
			MainBaseWorkshopRef.SetValue(PopulationAV, fPopulation) ; Make the map marker show the correct value
			Float fHappiness = MainOutpost.GetValue(HappinessAV)
			MainBaseWorkshopRef.SetValue(HappinessAV, fHappiness) ; Make the map marker show the correct value
			; TODO: Copy other values from workshop ref so the Data > Workshops tab in the pipboy is correct
			; TODO: Setup update loop to update the data every few minutes so the pipboy/map data is accurate
			MainBaseWorkshopRef.AddKeyword(WorkshopType02) ; Make the potential vassal map function work
			MainBaseMapMarker.MoveTo(MainOutpost.myMapMarker)
			;MainOutpost.SetLocRefType(BaseLocation, WorkshopRefType)
			MainBaseMapMarker.SetLocRefType(MainOutpost.myLocation, MapMarkerRefType)
			MainBaseMapMarker.AddToMap(true)
			;kPreviousCenter = MainOutpost.GetLinkedRef(WorkshopLinkCenter)
			;MainOutpost.SetLinkedRef(MainBaseCenterMarker, WorkshopLinkCenter)
			; Move old map marker
			MainOutpost.myMapMarker.MoveTo(MapMarkerHoldingPoint)
		endIf
		
		ObjectReference kHeadingRef = MainBaseMapMarker.GetLinkedRef()
		kHeadingRef.MoveTo(MainBaseMapMarker)		
		MainBaseCenterMarker.MoveTo(MainBaseMapMarker)
	endif
EndFunction
/;



;
; Test Functions
;



FormList Property AllFactionsList Auto Const
Function TraceFactions(Actor akActor)
	
	ModTraceCustom(sConquerorLog, "Finding factions for actor " + akActor)
	int i = 0
	while(i < AllFactionsList.GetSize())
		Faction thisFaction = AllFactionsList.GetAt(i) as Faction
		if(akActor.IsInFaction(thisFaction))
			ModTraceCustom(sConquerorLog, akActor + " is in faction: " + thisFaction)
		endif
		
		i += 1
	endWhile
	ModTraceCustom(sConquerorLog, "Finished faction check for actor " + akActor)
EndFunction


Function CheckFactionReaction(Actor akActor1, Actor akActor2)
	int iReaction = akActor1.GetFactionReaction(akActor2)
	String sReaction = "N/A"
	
	if(iReaction == 0)
		sReaction = "Neutral"
	elseif(iReaction == 1)
		sReaction = "Enemy"
	elseif(iReaction == 2)
		sReaction = "Ally"
	elseif(iReaction == 3)
		sReaction = "Friend"
	endif
	
	Debug.MessageBox(sReaction)
EndFunction


Function TracePackage(Actor akActorRef)
	ModTraceCustom(sConquerorLog, "Actor " + akActorRef + " package: " + akActorRef.GetCurrentPackage() + ". In scene?: " + akActorRef.IsInScene())
EndFunction


Function TestVar(String asStringVar)
	Float asFloat = PlayerRef.GetAnimationVariableFloat(asStringVar)
	Int asInt = PlayerRef.GetAnimationVariableInt(asStringVar)
	Bool asBool = PlayerRef.GetAnimationVariableBool(asStringVar)
	
	String sBool = true
	if( ! asBool)
		sBool = false
	endif
	
	Debug.MessageBox(asStringVar + ": Float: " + asFloat + ", Int: " + asInt + ", Bool: " + sBool)
EndFunction


Function TestGuards(WorkshopScript akWorkshopRef = None, Bool abCreate = true)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		Debug.MessageBox("Could not find settlement at your current location.")
		return
	endif
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	RecruitmentManager.ClearGuards(iWorkshopID)
	
	if(abCreate)
		RecruitmentManager.CreateGuards(iWorkshopID, None)
	endif
EndFunction


Function TestRaid(WorkshopScript akWorkshopRef = None, SimSettlements:FactionControlData aSpecificAttacker = None)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		Debug.MessageBox("Could not find settlement at your current location.")
		return
	endif
	
	int iRaidIndex = ActiveRaids.FindStruct("kTargetWorkshopRef", akWorkshopRef)
	if(iRaidIndex < 0)
		QueueRaid(akWorkshopRef)
		
		iRaidIndex = ActiveRaids.FindStruct("kTargetWorkshopRef", akWorkshopRef)
	endIf
	
	if(iRaidIndex >= 0)
		if(aSpecificAttacker != None)
			ActiveRaids[iRaidIndex].AttackingFactionData = aSpecificAttacker
		endif
		
		TriggerRaid(iRaidIndex)
	endif
EndFunction


Function TestVisitors(WorkshopScript akWorkshopRef = None, Int aiCount = 0, Bool abForceUniques = false, Bool abCreate = true)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		Debug.MessageBox("Could not find settlement at your current location.")
		return
	endif
	
	; Hold previous values
	Float fOverrideUniqueVisitorChance = RecruitmentManager.fOverrideUniqueVisitorChance
	Int iOverrideVisitorCount = RecruitmentManager.iOverrideVisitorCount
	
	if(abForceUniques)		
		RecruitmentManager.fOverrideUniqueVisitorChance = 1.0
	endif
	
	if(aiCount > 0)
		RecruitmentManager.iOverrideVisitorCount = aiCount
	endif
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	RecruitmentManager.ClearVisitors(iWorkshopID)
	
	; Create actual visitors
	if(abCreate)
		RecruitmentManager.CreateVisitors(iWorkshopID)
	endif
	
	
	; Restore previous values
	if(abForceUniques)		
		RecruitmentManager.fOverrideUniqueVisitorChance = fOverrideUniqueVisitorChance
	endif
	
	if(aiCount > 0)
		RecruitmentManager.iOverrideVisitorCount = iOverrideVisitorCount
	endif
EndFunction