; ---------------------------------------------
; SimSettlementsConqueror:RaidGangManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:RaidGangManager extends Quest Conditional

import WorkshopFramework:Library:DataStructures
import SimSettlementsConqueror:DataStructures
import WorkshopFramework:Library:UtilityFunctions

CustomEvent NonWorkshopNPCEnslaved

; -------------------------------------------
; Consts
; -------------------------------------------


String sPlugin_NukaWorld = "DLCNukaWorld.esm" Const
Int iFormID_NukaWorldRedRocket = 0x0000BCE7 Const
Int iFormID_NukaKickedOut = 0x000CCC1 Const

int iRaidAI_Default = 0 Const
int iRaidAI_Sandbox = 1 Const

int iMaxSimultaneousQueuedRaids = 3 Const

int iTimerID_Recruitment = 100 Const
int iTimerID_Attacks = 101 Const ; Moved to OutpostManager
int iTimerID_CommentOnLastAttack = 102 Const
int iTimerID_RetryInstallModChanges = 103 Const
int iTimerID_CheckCollectMaterials = 104 Const
int iTimerID_StartMMC08 = 105 Const
int iTimerID_StartMMC09 = 106 Const
Int iTimerID_WillieShotReady = 107 Const

float fTimerLength_CommentOnLastAttack = 24.0 Const
float fTimerLength_Recruitment = 24.0 Const
float fTimerLength_WillieShotReady = 15.0 Const

float fLastTimerStart_Recruitment = 0.0


Float Property fOpheliaPiggybackSignalFrequency = 109.6 Auto Const

int iRecruitmentValue_Chem = 20 Const ; Don't give full value, as it takes away the relevance of barter skills. By keeping this lower, we allow players who invest in Charisma and barter perks to get better value by first selling the chems to merchants and just donating caps instead
int iRecruitmentValue_Alcohol = 5 Const
Float fMaxTimeBetweenMainBaseAttacks = 7.0 Const ; TODO: Setup modifiers
int iRecruitmentCostBase = 100 Const ; Base cost for a new gang member

int Property iMaxGangSize_PreSettlements = 20 autoReadOnly

int Property iCaptureType_Outpost = 1 autoReadOnly
int Property iCaptureType_Vassal = 2 autoReadOnly
int Property iCaptureType_Enslave = 3 autoReadOnly
int Property iCaptureType_MainBase = 4 autoReadOnly

int Property iRaidResult_Victory = 1 autoReadOnly
int Property iRaidResult_Loss = 2 autoReadOnly
int Property iRaidResult_NoShow = 3 autoReadOnly

int Property iPlanType_Kennel = 0 autoReadOnly
int Property iPlanType_FeldHospital = 1 autoReadOnly


; Stages
int Property iStage_Initial = 0 autoReadOnly
int Property iStage_PlayerInRange = 10 autoReadOnly
int Property iStage_JammerYelledToPlayer = 15 autoReadOnly
int Property iStage_PlayerInRangeToSpeak = 20 autoReadOnly
int Property iStage_PlayerHasJammersRequest = 25 autoReadOnly
int Property iStage_PlayerHasKilledMuseumRaiders = 30 autoReadOnly
int Property iStage_PlayerHasKilledMuseumCivilians = 31 autoReadOnly
int Property iStage_PlayerReturnsToJammer = 35 autoReadOnly
int Property iStage_PlayerKnowsJammersName = 36 autoReadOnly
int Property iStage_PlayerHasWaldenPondObjective = 40 autoReadOnly
int Property iStage_StartDrumlinDinerQuest = 37 autoReadOnly
int Property iStage_CompletedDrumlinDinerQuest = 38 autoReadOnly
int Property iStage_FailedDrumlinDinerQuest = 39 autoReadOnly
int Property iStage_WaldenPondCleared = 45 autoReadOnly
int Property iStage_WaldenPondTurnedIn = 50 autoReadOnly
int Property iStage_PlayerHasSuperDuperObjective = 55 autoReadOnly
int Property iStage_StashAcquired = 60 autoReadOnly
int Property iStage_StashTurnedIn = 65 autoReadOnly
int Property iStage_PlayerKnowsJammersPlan = 70 autoReadOnly
int Property iStage_PlayerAgreesToKillleaders = 75 autoReadOnly
int Property iStage_PlayerKilledJared = 80 autoReadOnly
int Property iStage_FirstGangMembersRecruited = 81 autoReadOnly
int Property iStage_JammerGivesWillieQuest = 83 autoReadOnly
int Property iStage_PlayerTurnedInJaredKill = 85 autoReadOnly
int Property iStage_PlayerMissionToKillTowerTom = 90 autoReadOnly
int Property iStage_PlayerKilledTowerTom = 95 autoReadOnly
int Property iStage_ThirdGangMembersRecruited = 96 autoReadOnly
int Property iStage_PlayerTurnedInTowerTomKill = 100 autoReadOnly
int Property iStage_PlayerMissionToKillRedTourette = 105 autoReadOnly
int Property iStage_PlayerKilledRedTourette = 110 autoReadOnly
int Property iStage_SecondGangMembersRecruited = 111 autoReadOnly
int Property iStage_PlayerTurnedInRedTouretteKill = 115 autoReadOnly
int Property iStage_PlayerChoseFirstTargetSettlement = 120 autoReadOnly
int Property iStage_PlayersFirstFailedAssault = 125 autoReadOnly
int Property iStage_PlayerConqueredFirstSettlement = 130 autoReadOnly
int Property iStage_PlayerTurnedInFirstConquest = 135 autoReadOnly
int Property iStage_PlayerTaughtAboutWarPlannersDesk = 136 autoReadOnly
int Property iStage_PlayerBuiltWarPlannersDesk = 137 autoReadOnly
int Property iStage_PlayerChoseFirstVassalSettlement = 140 autoReadOnly
int Property iStage_PlayerSetupFirstVassalSettlement = 150 autoReadOnly
int Property iStage_FirstAttackTriggered_Mercenaries = 151 autoReadOnly
int Property iStage_FirstAttackDefeated_Mercenaries = 152 autoReadOnly
int Property iStage_PlayerTurnedInFirstVassal = 155 autoReadOnly
int Property iStage_UnlockRaiderFarms = 156 autoReadOnly
int Property iStage_UnlockSlaveCollars = 157 autoReadOnly
Int Property iStage_ExplainSlaveCollars = 158 autoReadOnly
Int Property iStage_UnlockScouting = 159 autoReadOnly
Int Property iStage_UnlockExecutioner = 160 autoReadOnly
Int Property iStage_UnlockWallBusters = 161 autoReadOnly
Int Property iStage_UnlockHESlaveCollars = 162 autoReadOnly
Int Property iStage_UnlockRanks = 163 autoReadOnly
Int Property iStage_UnlockShakedown = 164 autoReadOnly
Int Property iStage_UnlockFieldSurgeon = 165 autoReadOnly
Int Property iStage_UnlockKingpin = 166 autoReadOnly
Int Property iStage_UnlockWarBears = 167 autoReadOnly
Int Property iStage_UnlockEyeInTheSky = 168 autoReadOnly

Int Property iStage_ExplainTeardown = 170 autoReadOnly
Int Property iStage_ExplainRanks = 171 autoReadOnly
Int Property iStage_SlaveCollarScenePlayed = 175 autoReadOnly
int Property iStage_ExplainEnslavement = 180 autoReadOnly

Int Property iStage_FirstMinutemenAttackDefeated = 200 autoReadOnly
Int Property iStage_FirstRailroadAttackDefeated = 205 autoReadOnly
Int Property iStage_FirstBOSAttackDefeated = 210 autoReadOnly
Int Property iStage_FirstInstituteAttackDefeated = 215 autoReadOnly

Int Property iStage_OpheliaQuestTrigger = 300 autoReadOnly
Int Property iStage_OpheliaAtHQ = 310 autoReadOnly
Int Property iStage_OpheliaSlaveComplaint = 312 autoReadOnly
Int Property iStage_OpheliaIntroStarted = 315 autoReadOnly
Int Property iStage_OpheliaIntroCompleted = 316 autoReadOnly
Int Property iStage_StartWallBuster = 320 autoReadOnly
Int Property iStage_BackroadButcheryIntroScene = 329 autoReadOnly
Int Property iStage_StartBackroadButchery = 330 autoReadOnly

int Property iStage_PlayerEarnedGangName = 500 autoReadOnly
int Property iStage_PlayerCapturedMostSettlements = 1000 autoReadOnly
int Property iStage_FinalAttackSequence = 1100 autoReadOnly
int Property iStage_FinalAttack_InitialLureDefeated = 1105 autoReadOnly
int Property iStage_FinalAttack_BeginWaves = 1110 autoReadOnly
int Property iStage_FlagEarned = 1500 autoReadOnly
int Property iStage_FlagPresented = 1501 autoReadOnly

int Property iStage_JammerHostile = 666 autoReadOnly
int Property iStage_JammerDead = 667 autoReadOnly



; Objectives
int Property iObjective_TalkToJammer = 10 autoReadOnly
int Property iObjective_EliminateRaiders = 20 autoReadOnly
int Property iObjective_KillMuseumCivilians = 21 autoReadOnly
int Property iObjective_ReturnToUnnamedRaider = 30 autoReadOnly
int Property iObjective_HelpJammer = 40 autoReadOnly ; Standby Objective
int Property iObjective_KillJared = 50 autoReadOnly
int Property iObjective_KillTowerTom = 60 autoReadOnly
int Property iObjective_KillRedTourette = 70 autoReadOnly
int Property iObjective_ReturnToJammer = 80 autoReadOnly
int Property iObjective_BuildWarPlannersDesk = 90 autoReadOnly

; Remote Objectives
int Property iObjectiveRemote_WaldenPondGang = 10 autoReadOnly
int Property iObjectiveRemote_WaldenPondReportBack = 20 autoReadOnly
int Property iObjectiveRemote_SuperDuperStash = 10 autoReadOnly
int Property iObjectiveRemote_SuperDuperReportBack = 20 autoReadOnly
int Property iObjectiveRemote_KillJared = 10 autoReadOnly
int Property iObjectiveRemote_KillJaredReportBack = 20 autoReadOnly
int Property iObjectiveRemote_KillRed = 10 autoReadOnly
int Property iObjectiveRemote_KillRedReportBack = 20 autoReadOnly
int Property iObjectiveRemote_KillTom = 10 autoReadOnly
int Property iObjectiveRemote_KillTomReportBack = 20 autoReadOnly

int iObjectiveRemote_CollectResources_WallBuster_Mentats = 10 Const
int iObjectiveRemote_CollectResources_WallBuster_Shells = 20 Const
int iObjectiveRemote_CollectResources_HECollar_NuclearMaterial = 10 Const
int iObjectiveRemote_CollectResources_HECollar_Copper = 20 Const
int iObjectiveRemote_CollectResources_HECollar_Circuitry = 30 Const
int iObjectiveRemote_CollectResources_Turnin = 100 Const

; Remote Stages
int Property iStageRemote_PrestonGangHeadedToSanctuary = 50 autoReadOnly
int Property iStageRemote_RaidersDead = 85 autoReadOnly
int Property iStageRemote_SpokeWithPresonInMuseum = 90 autoReadOnly
int Property iStageRemote_DeathclawDead = 123 autoReadOnly
int Property iStageRemote_Min00DeathclawDead = 80 autoReadOnly
int Property iStageRemote_StashAcquired = 20 autoReadOnly
int Property iStageRemote_AttackFinished = 1000 autoReadOnly
int Property iStageRemote_V81DoorOpen = 55 autoReadOnly

Struct FactionUnit
	Faction FactionForm
	Int iFormID_Faction
	String sPlugin_Faction
	ActorBase UnitForm
	Int iFormID_Unit
	String sPlugin_Unit
EndStruct



; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	Quest[] Property DialogueEventQuests Auto Const Mandatory
	Quest[] Property RaiderQuestlineQuests Auto Const Mandatory
	{ all main and side quests that should be shutdown if player has framework version }
	
	SimSettlementsConqueror:Quests:FindLocationMarkers[] Property FindLocationMarkerQuests Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare[] Property ReinforcementQuests Auto Const Mandatory

	Quest Property Min01 Auto Const Mandatory ; 4.0.4
	Quest Property MQ102 Auto Const Mandatory
	Quest Property DN092 Auto Const Mandatory
	Quest Property MinutemenCentralQuest Auto Const Mandatory
	Quest Property Min00 Auto Const Mandatory
	Quest Property FinalAttackQuest Auto Const Mandatory
	
	Quest Property LeechMasterQuest Auto Const Mandatory
	Quest Property V81Intro Auto Const Mandatory
	
	Location Property WaldenPondLocation Auto Const Mandatory
	Location Property MuseumLocation Auto Const Mandatory
	
	Quest Property JammerQuest_ThoreauCleaning Auto Const Mandatory
	Quest Property JammerQuest_ShowMeTheGoods Auto Const Mandatory
	Quest Property JammerQuest_KillJared Auto Const Mandatory
	Quest Property JammerQuest_KillRedTourette Auto Const Mandatory
	Quest Property JammerQuest_KillTowerTom Auto Const Mandatory
	
	Quest Property DialogueQuest_Jammer Auto Const Mandatory
	Quest Property DialogueEvent_JammerWageShortage Auto Const Mandatory
	Quest Property DialogueEvent_JammerEquipmentShortage Auto Const Mandatory
	
	SimSettlementsConqueror:RaiderLeaders Property RaiderLeadersQuest Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:DrugsForDrumlin Property JammerQuest_DrumlinDiner Auto Const Mandatory
	SimSettlementsConqueror:Quests:BetterLivingThroughCooking Property JammerQuest_BetterLivingThroughCooking Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:AWeaponForWillie Property WillieQuest_AWeaponForWillie Auto Const Mandatory
	Quest Property WillieQuest_HallOfTheToiletKing Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:MeetOpheliaQuest Property MeetOpheliaQuest Auto Const Mandatory
	SimSettlementsConqueror:Quests:WallBusting Property OpheliaQuest_WallBuster Auto Const Mandatory
	SimSettlementsConqueror:Quests:HeadlessGunman Property OpheliaQuest_HeadlessGunman Auto Const Mandatory
	SimSettlementsConqueror:Quests:BackroadButchery Property OpheliaQuest_BackroadButchery Auto Const Mandatory
	SimSettlementsConqueror:Quests:UnwelcomeGuests Property MMCQuest_UnwelcomeGuests Auto Const Mandatory
	SimSettlementsConqueror:Quests:RaucousReconnoitering Property MMCQuest_RaucousReconnoitering Auto Const Mandatory
	SimSettlementsConqueror:Quests:EaterOfThePack Property MMCQuest_EaterOfThePack Auto Const Mandatory
	SimSettlementsConqueror:Quests:MutantsBestFriend Property MMCQuest_MutantsBestFriend Auto Const Mandatory
	SimSettlementsConqueror:Quests:MechanizedMakeover Property MMCQuest_MechanizedMakeover Auto Const Mandatory
	SimSettlementsConqueror:Quests:NoQuarterForTheWicked Property MMCQuest_NoQuarterForTheWicked Auto Const Mandatory
	SimSettlementsConqueror:Quests:PoundingThePavement Property MMCQuest_PoundingThePavement Auto Const Mandatory
	SimSettlementsConqueror:Quests:BurdenToBear Property MMCQuest_BurdenToBear Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:MMC10_Testing123 Property MMC10_Testing123 Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC11_SolicitingSaugus Property MMC11_SolicitingSaugus Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC12_IntoTheDepths Property MMC12_IntoTheDepths Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC13_RiteofSuccession Property MMC13_RiteofSuccession Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC14_DeadForADucat Property MMC14_DeadForADucat Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:MMC15_BottleneckBlues Property MMC15_BottleneckBlues Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC16_PandorasGambit Property MMC16_PandorasGambit Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC17_WheelsWithinWheels Property MMC17_WheelsWithinWheels Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC18_RoomForImprovement Property MMC18_RoomForImprovement Auto Const Mandatory
	
	Quest Property OpheliaQuest_Collect_WallBuster Auto Const Mandatory
	Quest Property OpheliaQuest_Collect_HECollar Auto Const Mandatory
	Quest Property TacticalWallBustersQuest Auto Const Mandatory
					
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	WorkshopFramework:WorkshopControlManager Property ControlManager Auto Const Mandatory
	WorkshopFramework:AssaultManager Property AssaultManager Auto Const Mandatory
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	SimSettlements:SimParentScript Property SimParent Auto Const Mandatory
	KGHelpers:OptionsManagerScript Property OptionsManager Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
	SimSettlements:WorkshopFrameworkIntegration:FactionControlManager Property FactionControlManager Auto Const Mandatory
	SimSettlements:RecruitmentManager Property RecruitmentManager Auto Const Mandatory ; 4.0.1
	WorkshopScript Property RedRocketTruckStop Auto Const Mandatory
	SimSettlements:CityPlanManager Property CityPlanManager Auto Const Mandatory
	
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	SimSettlementsConqueror:FactionManager Property FactionManager Auto Const Mandatory
	SimSettlementsConqueror:ResourceManager Property ResourceManager Auto Const Mandatory
	SimSettlementsConqueror:SquadManager Property SquadManager Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:Dakka_02_MoreBodies Property DakkaQuest02 Auto Const Mandatory
	{ Need this for patch 4.1.3 to fix a bug }
	SimSettlementsConqueror:Quests:Dakka_03_Quarry Property DakkaQuest03 Auto Const Mandatory
	{ Need this for patch 4.1.3 to fix a bug }
	
	Quest Property DialogueAboutSlaveCollarsQuest Auto Const Mandatory
	Quest Property DialogueEvent_JammerOpheliaAboutCorvega Auto Const Mandatory
	Keyword Property EventKeyword_JammerOpheliaAboutCorvega Auto Const Mandatory
	Quest Property DialogueEvent_OpheliaKillsAbuser Auto Const Mandatory
	Keyword Property EventKeyword_OpheliaKillsAbuser Auto Const Mandatory
	Quest Property DialogueEvent_JammerConsolesOphelia Auto Const Mandatory
	Keyword Property EventKeyword_JammerConsolesOphelia Auto Const Mandatory
	Quest Property DialogueEvent_JammerRepairsTurret Auto Const Mandatory
	Keyword Property EventKeyword_JammerRepairsTurret Auto Const Mandatory
	Quest Property DialogueEvent_Kennel Auto Const Mandatory
	Keyword Property EventKeyword_Kennel Auto Const Mandatory
	Quest Property DialogueEvent_PostMechanizedMakeover01 Auto Const Mandatory
	Keyword Property EventKeyword_PostMechanizedMakeover01 Auto Const Mandatory
	Quest Property DialogueEvent_PostMechanizedMakeover02 Auto Const Mandatory
	Keyword Property EventKeyword_PostMechanizedMakeover02 Auto Const Mandatory
	Quest Property DialogueEvent_PostMechanizedMakeover03 Auto Const Mandatory
	Keyword Property EventKeyword_PostMechanizedMakeover03 Auto Const Mandatory
	Quest Property DialogueEvent_MaulMeetsMsNanny Auto Const Mandatory
	Keyword Property EventKeyword_MaulMeetsMsNanny Auto Const Mandatory
	Quest Property DialogueEvent_JammerAndTheYaoGuai Auto Const Mandatory
	Keyword Property EventKeyword_JammerAndTheYaoGuai Auto Const Mandatory
	Keyword Property EventKeyword_FindLocationMarkers Auto Const Mandatory
	
	Keyword Property EventKeyword_JammerEquipmentShortage Auto Const Mandatory	
	Keyword Property EventKeyword_JammerWageShortage Auto Const Mandatory
EndGroup

Group Reactions
	Quest Property UFOCrashQuest Auto Const Mandatory
	Scene Property UFOCrashReactionScene Auto Const Mandatory
EndGroup

Group ActorValues
	ActorValue Property HasSlaves Auto Const Mandatory
	ActorValue Property PopulationAV Auto Const Mandatory
	ActorValue Property RaidStartingPopulationAV Auto Const Mandatory
	ActorValue Property BedAV Auto Const Mandatory
	ActorValue Property SafetyAV Auto Const Mandatory
	ActorValue Property HoldUpAV Auto Const Mandatory
	ActorValue Property WorkshopRatingLastAttackFaction Auto Const Mandatory
	ActorValue Property WorkshopRatingLastAttackDaysSince Auto Const Mandatory
	ActorValue Property WorkshopRatingDamageMax Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property MainOutpostAlias Auto Const Mandatory
	ReferenceAlias Property RoofStartingPoint Auto Const Mandatory
	ReferenceAlias Property JammerAlias Auto Const Mandatory
	ReferenceAlias Property OpheliaAlias Auto Const Mandatory
	ReferenceAlias Property MaulAlias Auto Const Mandatory
	ReferenceAlias Property PandoraAlias Auto Const Mandatory
	ReferenceAlias Property MsNannyAlias Auto Const Mandatory
	
	ReferenceAlias Property WillieOneEyeAlias Auto Const Mandatory
	
	ReferenceAlias Property MsNannyDialogueQuestAlias Auto Const Mandatory
	{ MsNanny Alias on kgConq_Dialogue_MsNanny }
	
	ReferenceAlias Property HideJammersNameAlias Auto Const Mandatory
	ReferenceAlias Property JammerAsTeammateAlias Auto Const Mandatory
	ReferenceAlias Property OpheliaAsTeammateAlias Auto Const Mandatory
	ReferenceAlias Property MaulAsTeammateAlias Auto Const Mandatory
	ReferenceAlias Property PandoraAsTeammateAlias Auto Const Mandatory
	
	ReferenceAlias Property JammerHangout Auto Const Mandatory
	ReferenceAlias Property SafeSpawnPoint Auto Const Mandatory
	ReferenceAlias Property GangNameHolder Auto Const Mandatory
	RefCollectionAlias Property ForceTravelHome Auto Const Mandatory
	RefCollectionAlias Property ForceToFlee Auto Const Mandatory ; 4.0.1
	ReferenceAlias Property StashAlias Auto Const Mandatory
	
	ReferenceAlias Property JaredAlias Auto Const Mandatory
	{ Reminder: Base form = DN024_LvlRaiderBoss }
	ReferenceAlias Property RedTouretteAlias Auto Const Mandatory
	{ Reminder: Base form = DN040LvlRaiderBoss }
	ReferenceAlias Property TowerTomAlias Auto Const Mandatory
	{ Reminder: Base form = DN006_LvlRaiderBoss }
	
	LocationAlias Property CorvegaAlias Auto Const Mandatory
	LocationAlias Property FederalRationStockpileAlias Auto Const Mandatory
	LocationAlias Property BeantownBreweryAlias Auto Const Mandatory
	
	ReferenceAlias[] Property PrestonGangAliases Auto Const Mandatory
	ReferenceAlias Property PrestonAlias Auto Const Mandatory
	LocationAlias Property StagingAreaAlias Auto Const Mandatory
	{ Area before the player starts attacking settlements }
	ReferenceAlias Property SpawnPointAlias Auto Const Mandatory
	{ Point to spawn our raider gang before we have a settlement }
	
	
	LocationAlias Property TargetRaidLocation Auto Const Mandatory
	
	RefCollectionAlias Property RaidingParty Auto Const Mandatory
	{ Collection of raiders sent on the latest raid }
	
	RefCollectionAlias Property PreOutpostGang Auto Const Mandatory
	
	
	ReferenceAlias Property StampEnslaved Auto Const Mandatory
	ReferenceAlias Property StampEnslavedNoName Auto Const Mandatory
	
	ReferenceAlias Property GangMemberFaction Auto Const Mandatory
	{ Apply Faction onto the gang members }
	
	ReferenceAlias Property GangMemberName_Recruit Auto Const Mandatory
	{ Apply Name onto the gang members }
	
	ReferenceAlias Property FleePackageAlias Auto Const Mandatory
	ReferenceAlias Property VirtualCollaredAnimalStamp Auto Const Mandatory
	ReferenceAlias Property OpheliaDialogueTravelToAlias Auto Const Mandatory
EndGroup

Group Assets
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
	Outfit Property EnslavedOutfit Auto Const Mandatory
	Armor Property SlaveCollar Auto COnst Mandatory
	MiscObject Property AnimalCollar Auto COnst Mandatory
	Sound Property EnslaveSound Auto Const Mandatory
	ActorBase Property DanseForm Auto Const Mandatory
	Sound Property DetonatorPushSFX Auto Const Mandatory
	Sound Property DetonatorFireSFX Auto Const Mandatory
	
	Form[] Property GangFlagRewards Auto Const Mandatory
	{ Actual featured items handed to the player to show them the design. Should be indexed to match GangFlags }
	SimSettlements:DynamicFlag[] Property GangFlags Auto Const Mandatory
	{ Should be indexed to match GangNames array in the Messages group }
	Form[] Property GangNameObjects Auto Const Mandatory
	{ Should be indexed to match GangNames array in the Messages group }
	
	MiscObject Property Caps001 Auto Const Mandatory
	
	Perk Property SlaverPerk Auto Const Mandatory
	Perk Property ExecutionerPerk Auto Const Mandatory
	Perk Property KingpinPerk Auto Const Mandatory
	Perk Property QuestRelatedPerk Auto Const Mandatory
	{ Perk for various quest related activities }
	
	Perk Property InPowerArmorPerk Auto Const Mandatory
	
	Sound Property RaiderUnlockSound Auto Const Mandatory
	Keyword Property PlayerShout Auto Const Mandatory
	Scene Property PrestonTalkScene Auto Const Mandatory
	
	SimSettlements:LeaderCard Property JammerLeaderCard Auto Const Mandatory
	
	Worldspace Property PrewarSanctuary Auto Const Mandatory
	Idle Property PanicIdle AUto COnst
	
	
	WorkshopScript Property OutpostZimonjaWorkshop Auto Const Mandatory
	WorkshopScript Property TenpinesBluffWorkshop Auto Const Mandatory
	
	;
	; Ophelia Collect Quests
	;
	Form Property HECollarForm Auto Const Mandatory
	Formlist Property HECollarMats Auto Const Mandatory
	Component Property c_NuclearMaterial Auto Const Mandatory
	Component Property c_Copper Auto Const Mandatory
	Component Property c_Circuitry Auto Const Mandatory
	Int Property iHECollarMats_Nuclear = 3 Auto Const
	Int Property iHECollarMats_Copper = 2 Auto Const
	Int Property iHECollarMats_Circuitry = 1 Auto Const
	Form Property WallBusterForm Auto Const Mandatory
	Form Property TacticalBusterForm Auto Const Mandatory
	Formlist Property WallBusterMats Auto Const Mandatory
	Form Property Mentats Auto Const Mandatory
	Form Property ShotgunShell Auto Const Mandatory
	Int Property iWallBusterMats_Mentats = 1 Auto Const
	Int Property iWallBusterMats_ShotgunShell = 10 Auto Const
	
	Weapon Property JammersPistol Auto Const Mandatory
	Weapon Property OpheliasShotgun Auto Const Mandatory
	Outfit Property RaiderOutfit_Helmetless Auto Const Mandatory
	
	Form Property ResidentialIntPlotForm Auto Const Mandatory
	Form Property Recreational2x2PlotForm Auto Const Mandatory
	Form Property Martial2x2PlotForm Auto Const Mandatory
	
	Form Property FieldHospitalBuildingPlan Auto Const Mandatory
	
	SpecialUnitMap[] Property AnimalUnitMaps Auto Const Mandatory
	
	VoiceType[] Property MaleRaiderVoiceTypes Auto Const Mandatory
	VoiceType[] Property FemaleRaiderVoiceTypes Auto Const Mandatory
	
	Sound Property Willie50Cal Auto Const Mandatory
	Sound Property Willie50CalAtPlayer Auto Const Mandatory
	Perk Property EyeInTheSkyPerk Auto Const Mandatory
	
	Form Property JammerBuildingPlan Auto Const Mandatory
	Form Property OpheliaBuildingPlan Auto Const Mandatory
	Formlist Property ResidentialIntPlans Auto Const Mandatory
	Formlist Property DefaultResidentialIntPlans Auto Const Mandatory
EndGroup

Group ControlData
	FactionControl Property WSFW_RaiderGangControlData Auto Const Mandatory
	{ Data WSFW needs to handle faction control }
	SimSettlements:FactionControlData Property SS_RaiderGangControlData Auto Const Mandatory
	{ Data SS needs to handle faction control }
	
	SimSettlements:FactionControlData Property MinutemenFactionData Auto Const Mandatory
	SimSettlements:FactionControlData Property GunnersFactionData Auto Const Mandatory
EndGroup

Struct WornKeyword
	Keyword CheckKeyword
	Bool bHasKeyword = true
	Bool bAllRequired = false
EndStruct

Struct PairedKillIdle
	Idle PairedKill
	Bool bStabWeaponRequired = false
	Bool bBayonetteRequired = false
EndStruct

Group ExecutionerPerk
	Idle Property MeleeGunAttackIdle Auto Const Mandatory
	Idle Property MeleeAttackIdle Auto Const Mandatory
	Idle Property NeckBreakIdle Auto Const Mandatory
	Idle[] Property Execute_Pistol Auto Const Mandatory
	Idle[] Property Execute_Rifle Auto Const Mandatory
	Idle[] Property Execute_1HMShort Auto Const Mandatory
	Idle[] Property Execute_2HM Auto Const Mandatory
	Idle[] Property Execute_Ripper Auto Const Mandatory
	Idle[] Property Execute_DeathclawGauntlet Auto Const Mandatory
	Idle[] Property Execute_Powerfist Auto Const Mandatory
	Idle[] Property Execute_1HM Auto Const Mandatory
	Idle[] Property Execute_H2H Auto Const Mandatory
	
	PairedKillIdle[] Property ExecuteIdleRequirements Auto Const Mandatory
	
	WornKeyword[] Property WornKeywords_Pistol Auto Const Mandatory
	WornKeyword[] Property WornKeywords_Rifle Auto Const Mandatory
	WornKeyword[] Property WornKeywords_1HMShort Auto Const Mandatory
	WornKeyword[] Property WornKeywords_2HM Auto Const Mandatory
	WornKeyword[] Property WornKeywords_Ripper Auto Const Mandatory
	WornKeyword[] Property WornKeywords_DeathclawGauntlet Auto Const Mandatory
	WornKeyword[] Property WornKeywords_PowerFist Auto Const Mandatory
	WornKeyword[] Property WornKeywords_1HM Auto Const Mandatory
	WornKeyword[] Property WornKeywords_H2H Auto Const Mandatory
	
	Keyword Property AnimsStabWeapon Auto Const Mandatory
	Keyword Property AnimsBayonet Auto Const Mandatory
EndGroup


Group Factions
	Faction Property PlayerFaction Auto Const Mandatory
	Faction Property PlayerFriendFaction Auto Const Mandatory
	Faction Property PotentialCompanionFaction Auto Const Mandatory
	Faction Property HasBeenCompanionFaction Auto Const Mandatory
	Faction Property PlayerGangFaction Auto Const Mandatory
	Faction Property ConcordAreaFaction Auto Const Mandatory
	Faction Property BOSFaction Auto Const Mandatory
	Faction Property GunnersFaction Auto Const Mandatory
	Faction Property MinutemenFaction Auto Const Mandatory
	Faction Property RailroadFaction Auto Const Mandatory
	Faction Property InstituteFaction Auto Const Mandatory
	Faction Property WorkshopNPCFaction Auto Const Mandatory
	Faction Property WorkshopNoPackages Auto Const Mandatory
	Faction Property REIgnoreForCleanup Auto Const Mandatory
	FactionUnit[] Property FactionAttackers Auto Const Mandatory
	{ 4.0.2 - Obsolete, leaving only for backwards compatibility} 
	
	ActorBase Property SettlerFarmer Auto Const Mandatory
	ActorBase Property SettlerGuard Auto Const Mandatory	
	
	ActorBase Property MaleGangMemberBase Auto Const Mandatory
	ActorBase Property FemaleGangMemberBase Auto Const Mandatory
	
	ActorBase Property MinutemenRadioManForm Auto Const Mandatory
	ActorBase Property MinutemenSharpshooterForm Auto Const Mandatory
EndGroup


Group Formlists
	Formlist Property ExcludeRaidTargetList Auto Const Mandatory
	{ Formlist of Keywords to test workshops for to ensure they aren't offered as targets }
	Formlist Property TakeAwayFromEnslavedList Auto Const Mandatory
	{ Formlist of keywords to take away from enslaved }
	Formlist Property WorkshopSettlementMenuExcludeList Auto Const Mandatory
	{ Same as on WorkshopParent }
	Formlist Property OutpostWorkshopKeywordFormlist Auto Const Mandatory
	{ List with our special keyword }
	Formlist Property MakePlayerGangTheEnemy Auto Const Mandatory
	{ Formlist used during FactionControl attacks to ensure the player's gang is a permanent enemy to any settlement that claims a settlement from them during an attack }
	
	Formlist Property Agricultural3x3BuildingPlans Auto Const Mandatory
	Formlist Property DefaultAgricultural3x3BuildingPlans Auto Const Mandatory
	Formlist Property RaiderFarmBuildingPlans Auto Const Mandatory
EndGroup


Group Globals
	GlobalVariable Property gRaidLocationChosen Auto Const Mandatory
	GlobalVariable Property gNukaRedRocketGang Auto Const
	GlobalVariable Property BoSPrydwenArrived Auto Const Mandatory
	GlobalVariable Property PlayerBeenToInstitute Auto Const Mandatory
	GlobalVariable Property gJammerDead Auto Const Mandatory
	GlobalVariable Property gFrameworkVersion Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Keyword Property WorkshopKeyword Auto Const Mandatory
	Keyword Property WorkshopType02 Auto Const Mandatory
	Keyword Property WorkshopType02AlwaysExclude Auto Const Mandatory
	Keyword Property WorkshopType02Vassal Auto Const Mandatory
	Keyword Property WorkshopLinkCenter Auto Const Mandatory
	Keyword Property WorkshopLinkHome Auto Const Mandatory
	Keyword Property WorkshopLinkSpawn Auto Const Mandatory
	Keyword Property WorkshopLinkGuard Auto Const Mandatory
	
	Keyword Property FieldHospitalType Auto Const Mandatory
	
	Keyword Property OutpostKeyword Auto Const Mandatory
	{ Special keyword Sim Settlements uses to identify a settlement as using its raider mechanics, and not Nukaworld's. Used for things like showing the menu for transferring enslaved NPCs. }
	Keyword Property VassalKeyword Auto Const Mandatory
	{ Special keyword Sim Settlements uses to identify a settlement as using its raider mechanics, and not Nukaworld's. }
	
	Keyword Property CompanionAffinityEvent_Violent Auto Const Mandatory
	Keyword Property CaptiveKeyword Auto Const Mandatory
	Keyword Property EnslavedKeyword Auto Const Mandatory
	Keyword Property CollaredAnimalKeyword Auto Const Mandatory
	{ Stamped on with our virtual collared animal stamp to ensure that the actors we capture out in the world and convert to virtual units are returned to where they came. }
	Keyword Property WeaponTypeKeyword Auto Const Mandatory
	Keyword Property AmmoTypeKeyword Auto Const Mandatory	
	
	Keyword Property WarPlannersDeskKeyword Auto Const Mandatory
	
	Keyword Property WorkshopAssignHome Auto Const Mandatory	
	Keyword Property WorkshopAssignHomePermanentActor Auto Const Mandatory		
	Keyword Property ExcludeRaidTargetKeyword Auto Const Mandatory
	Keyword Property ObjectType_Alcohol Auto Const Mandatory
	Keyword Property ObjectType_Chem Auto Const Mandatory
	Keyword Property ObjectType_SlaveCollar Auto Const Mandatory
	Keyword Property PlayerKnowsSettlement Auto Const Mandatory
	{ Keyword to be applied to settlements they've been close to, so we can approximate "scouting" }
	
	Keyword Property PreventCollarTrigger Auto Const Mandatory
	Keyword Property AnimalFeedingKeyword Auto Const Mandatory
	Keyword Property LocTypeDungeon Auto Const Mandatory
	
	Keyword[] Property DMPLinkKeywords Auto Const Mandatory
	{ Used by various quests to hijack spawn points }
EndGroup


Group LeveledLists
	LeveledActor Property RaiderVisitorTemplate Auto Const Mandatory
	LeveledActor Property RaiderVisitorFaceTemplate Auto Const Mandatory
	LeveledActor Property RaiderVisitorEquipmentTemplate Auto Const Mandatory
EndGroup

Group Messages
	Message Property Warning_FrameworkVersion_DisablingRaiderQuestline Auto Const Mandatory
	Message Property SettlementConfirmLabel Auto Const Mandatory
	Message Property NewHQConfirmLabel Auto Const Mandatory
	Message Property OutOfSlaveCollars Auto Const Mandatory
	Message Property EnslavementExplanation01 Auto Const Mandatory
	Message Property EnslavementExplanation02 Auto Const Mandatory
	Message Property TearDownExplanation01 Auto Const Mandatory
	Message Property RecruitmentExplanation01 Auto Const Mandatory
	Message Property RecruitmentExplanation02 Auto Const Mandatory
	Message Property SlaveCollarExplanation01 Auto Const Mandatory
	Message Property SlaveCollarExplanation02 Auto Const Mandatory
	Message Property ConvertOutpostsToGangFlag Auto Const Mandatory
	Message Property GangNameSelect Auto Const Mandatory
	Message[] Property GangNames Auto Const Mandatory
	{ Should match order of names in GangNameSelect }
	Message Property AttackerCountMenu Auto Const Mandatory
	Message Property ScoutedSettlement Auto Const Mandatory
	Message Property SlaveCantBeAssigned Auto Const Mandatory
	Message Property OutOfAnimalCollars Auto Const Mandatory
	Message Property CapturedAnimalSuccess Auto Const Mandatory
	Message Property WallBusterMenu Auto Const Mandatory
	Message Property EyeInTheSkyTriggerMessage Auto Const Mandatory
EndGroup

Group QuestItems
	Form Property JammersStash Auto Const Mandatory
EndGroup

Group Rewards
	Form Property Reward_WaldenPond Auto Const Mandatory
	Form Property Reward_ShowMeTheGoods Auto Const Mandatory
	Form Property Reward_KillRaiderLeader Auto Const Mandatory
EndGroup

Group Scenes
	Scene Property Scene_BeckonPlayer Auto Const
	Scene Property Scene_FirstQuestGreet Auto Const
	Scene Property OpheliaIntroScene Auto Const Mandatory
	Scene Property BackroadButcheryIntroScene Auto Const Mandatory
	Scene Property JammerMainLoopScene Auto Const Mandatory
	Faction Property RaiderFaction Auto Const
EndGroup

Group Unlocks
	Message Property UnlockMessage_RaiderFarms Auto Const Mandatory
	Message Property UnlockMessage_SlaveCollars Auto Const Mandatory
	Message Property UnlockMessage_Scouting Auto Const Mandatory
	Message Property UnlockMessage_Executioner Auto Const Mandatory
	Message Property UnlockMessage_WarPlannersDesk Auto Const Mandatory
	Message Property UnlockMessage_FieldSurgeon Auto Const Mandatory
	Message Property ExecutionerWarning Auto COnst Mandatory
	
	Message Property UnlockMessage_Outposts Auto Const Mandatory
	Message Property UnlockMessage_Vassals Auto Const Mandatory
	
	Message Property UnlockMessage_WallBusters Auto Const Mandatory
	Message Property UnlockMessage_HESlaveCollars Auto Const Mandatory
	Message Property UnlockMessage_Ranks Auto Const Mandatory
	Message Property UnlockMessage_Kingpin Auto Const Mandatory
	Message Property UnlockMessage_EyeInTheSky Auto Const Mandatory
	Message Property UnlockMessage_WarBears Auto Const Mandatory
	
	GlobalVariable Property Unlock_SlaveCollars Auto Const Mandatory
	GlobalVariable Property Unlock_WarBears Auto Const Mandatory
	GlobalVariable Property Unlock_RaiderFarms Auto Const Mandatory
	GlobalVariable Property Unlock_Scouting Auto Const Mandatory
	GlobalVariable Property Unlock_JammerLeader Auto Const Mandatory
	GlobalVariable Property Unlock_WallBustersRecipe Auto Const Mandatory
	{ 4.0.3 - Not implemented yet, want player to go through Ophelia for now }
	GlobalVariable Property Unlock_TacticalBustersRecipe Auto Const Mandatory
	{ 4.0.7 - Not implemented yet, want player to go through Ophelia for now }
	GlobalVariable Property Unlock_HESlaveCollarsRecipe Auto Const Mandatory
	{ 4.0.3 - Not implemented yet, want player to go through Ophelia for now }
EndGroup

Group SceneTesting	
	ReferenceAlias Property RedShirtAlias Auto Const Mandatory
	Quest Property RedShirtQuest Auto Const Mandatory
	Scene Property RedShirtScene Auto Const Mandatory
	VoiceType Property RedShirtVT Auto Const Mandatory
EndGroup

; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

Int Property InstalledVersion = 0 Auto Hidden ; Version control

Int Property iLastRaidType = 0 Auto Hidden Conditional
Int Property iLastRaidResult = 0 Auto Hidden Conditional
Int Property iWarriorCount = 0 Auto Hidden Conditional
Int Property iRankSelectionResponse = 0 Auto Hidden Conditional ; 4.0.5 - Used to determine Jammer's comment about the selected troops

Float Property fLastRaidCompleteGameTime = 0.0 Auto Hidden
Float Property fLastRaidCommentTimeout = 0.0 Auto Hidden Conditional


Int Property iMostSettlementsNumber = 25 Auto Hidden Conditional ; 25 = all vanilla settlements, minus a few to give the player some wiggle room

Int Property iGangNameID = -1 Auto Hidden Conditional
;/ 
 0 = BeantownButchers
 1 = Bonethrashers
 2 = Boomsticks
 3 = Concord Crashers
 4 = Deathbringers
 5 = Fatmen
 6 = Pushers
 7 = Radhounds
 8 = Takers
 9 = Walden Warlords
/;

Int Property iPreSettlementGangSize = 0 Auto Hidden Conditional

Bool Property bIsNukaWorldInstalled = false Auto Hidden Conditional
Bool Property bAreNukaGangsDead = false Auto Hidden Conditional

Bool Property bWillieShotReady = true Auto Hidden Conditional

WorkshopScript[] Property OutpostWorkshops Auto Hidden ; 4.1.0 - OBSOLETE
WorkshopScript[] Property VassalWorkshops Auto Hidden ; 4.1.0 - OBSOLETE

Int Property iMinAddedDefenders = 5 Auto Const
Int Property iMaxAddedDefenders = 15 Auto Const

Bool Property bMatsCollected_HECollar = false Auto Hidden Conditional
Bool Property bMatsCollected_WallBuster = false Auto Hidden Conditional

Bool Property bAssaultStarting = false Auto Hidden Conditional
Bool Property bAssaultCanceled = false Auto Hidden Conditional
Bool Property bAssaultFailedToStart = false Auto Hidden Conditional
Int Property iDialogueRequestedCaptureType = 0 Auto Hidden Conditional
Bool Property bRequestedEnslavement = false Auto Hidden Conditional
Bool Property bTargetCheckCompleted = false Auto Hidden Conditional
Bool Property bVassalTargetsAvailable = false Auto Hidden Conditional
Bool Property bOutpostTargetsAvailable = false Auto Hidden Conditional
Bool Property bEverythingOwned = false Auto Hidden Conditional
Bool Property bTargetOutpostIsVassal = false Auto Hidden Conditional
Bool Property bTargetOutpostIsPlayerOwned = false Auto Hidden Conditional
Bool Property bRaidingPartyReadyToComeHome = false Auto Hidden Conditional
Bool Property bRaidingPartyConfigured = false Auto Hidden Conditional
Bool Property bLastRaidResultAcknowledged = false Auto Hidden Conditional

Bool Property bIsJammerTeammate = false Auto Hidden Conditional ; 4.0.3
Bool Property bIsOpheliaTeammate = false Auto Hidden Conditional ; 4.0.5
Bool Property bIsMaulTeammate = false Auto Hidden Conditional ; 4.0.7
Bool Property bIsPandoraTeammate = false Auto Hidden Conditional ; 4.1.6

Bool Property bShortage_Wages = false Auto Hidden Conditional ; 4.1.6
Bool Property bShortage_Rations = false Auto Hidden Conditional ; 4.1.6
Bool Property bShortage_Equipment = false Auto Hidden Conditional ; 4.1.6

Bool Property bShortage_RecruitmentResources = false Auto Hidden Conditional
Bool Property bShortage_Warriors = false Auto Hidden Conditional

Bool Property bAcknowledgementNeededForLastDefense = false Auto Hidden Conditional ; TODO: Use a timer after setting this to clear it, so that there isn't too much time passing
Int Property iLastDefenseCasualties = 0 Auto Hidden Conditional
Bool Property bLostEveryoneDuringDefense = false Auto Hidden Conditional


Bool Property bLastCapDonationSuccess = false Auto Hidden Conditional

Float Property fLastAttackOnMainBase = 0.0 Auto Hidden Conditional
Int Property iRecruitmentResources = 0 Auto Hidden Conditional
Int Property iMaxRecruitmentPerDay = 5 Auto Hidden Conditional ; In the future, introduce mechanics to alter this - perhaps use infamy and local control
WorkshopScript Property MainOutpost Auto Hidden
Bool Property bAttackOnMainBaseInProgress = false Auto Hidden Conditional

Float Property fLastScriptedEventStarted = 0.0 Auto Hidden Conditional
Float Property fLastScriptedEventCompleted = 0.0 Auto Hidden Conditional

; -------------------------------------------
; Vars
; -------------------------------------------

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls

Int iActiveAssaultReserveID = -1
Int iOutpostManagerAssaultIndex = -1 ; 4.0.2
Int iForcedMainOutpostRaidIndex = -1

Bool bRecentStageChange = false

Bool[] bWasEssential

Bool bRecruitmentExplanationShown = false
Int iLastRegisteredSettlementForScouting = -1

Bool bCheckForProgressEventsBlock = false
Bool Property CheckForProgressEventsBlock Hidden
	Bool Function Get()
		return bCheckForProgressEventsBlock
	endFunction
	
	Function Set(Bool abValue)
		bCheckForProgressEventsBlock = abValue
	endFunction
EndProperty

Bool bKennelInMainBase = false
Bool bFieldHospitalInMainBase = false

; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	QuestEventFallbackCode()
	
	PlayerRef.AddPerk(QuestRelatedPerk)	
	
	Startup()
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
	if(gFrameworkVersion.GetValueInt() == 1)
		Stop()
		return
	endif
	
	Bool bSimple = false
	if(Settings_SimpleObjectives.GetValue() == 1)
		bSimple = true
	endif
	
	iLastStageSet = auiStageID
	bRecentStageChange = true
	UpdateAliases()
	ConfigureObjectives()
	HandleStageChanges(auiStageID, auiItemID)
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_RetryInstallModChanges)
		InstallModChanges()
	elseif(aiTimerID == iTimerID_CheckCollectMaterials)
		CheckCollectMaterials()
	elseif(aiTimerID == iTimerID_WillieShotReady)
		bWillieShotReady = true
	endif
EndEvent


; TODO - Need to fail Jammer's questline if the mainoutpost is given to another faction

Event OnTimerGameTime(Int aiTimerID)
	if(aiTimerID == iTimerID_Recruitment)
		if(MainOutpost == None) ; 4.0.2 - Else OutpostManager handles
			SpendRecruitmentResources()
			
			StartRecruitmentTimer()
		endif
	elseif(aiTimerID == iTimerID_CommentOnLastAttack)
		; Prevent Jammer from commenting on something that happened too long ago
		bAcknowledgementNeededForLastDefense = false
	elseif(aiTimerID == iTimerID_StartMMC08)
		if(DialogueEventInProgress()) ; Try again in a bit
			StartTimerGameTime(12.0, iTimerID_StartMMC08)
		else
			MMCQuest_PoundingThePavement.Start()
			RegisterForRemoteEvent(MMCQuest_PoundingThePavement, "OnStageSet")
		endif
	elseif(aiTimerID == iTimerID_StartMMC09)
		if(DialogueEventInProgress()) ; Try again in a bit
			StartTimerGameTime(12.0, iTimerID_StartMMC09)
		else
			MMCQuest_BurdenToBear.Start()
		endif
	endif
EndEvent

int iCollarCount = 0
Event OnMenuOpenCloseEvent(string asMenuName, bool abOpening)
	if(asMenuName == "ContainerMenu" && ! abOpening)
		UnregisterForMenuOpenCloseEvent("ContainerMenu")
		
		
		; On menu close, erase all chem/alcohol items and convert them into recruitment points
		Actor Jammer = JammerAlias.GetActorReference()
		
		if(Jammer)
			int iChems = Jammer.GetItemCount(ObjectType_Chem)
			Jammer.RemoveItem(ObjectType_Chem, -1)
			
			int iAlcohol = Jammer.GetItemCount(ObjectType_Alcohol)
			Jammer.RemoveItem(ObjectType_Alcohol, -1)
			
			if(MainOutpost == None)
				iRecruitmentResources += (iChems * iRecruitmentValue_Chem) + (iAlcohol * iRecruitmentValue_Alcohol)	
			else
				SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
				
				if(thisFactionDataStore)
					thisFactionDataStore.iRecruitmentResources += (iChems * iRecruitmentValue_Chem) + (iAlcohol * iRecruitmentValue_Alcohol)
				endif
			endif
		endif
	elseif(asMenuName == "CookingMenu")
		if( ! GetStageDone(iStage_ExplainSlaveCollars))
			if(abOpening)
				iCollarCount = PlayerRef.GetItemCount(ObjectType_SlaveCollar)
			else
				if(PlayerRef.GetItemCount(ObjectType_SlaveCollar) > iCollarCount)
					; Player crafted their first slave collar
					UnregisterForMenuOpenCloseEvent("CookingMenu")
					SetStage(iStage_ExplainSlaveCollars)
				endif
			endif
		endif
	endif
EndEvent


Event OnDistanceGreaterThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == PlayerRef || akObj2 == PlayerRef)
		if(GetStageDone(iStage_PlayerInRangeToSpeak) && ! GetStageDone(iStage_PlayerHasJammersRequest))
			; Player walked away from Jammer, prevent them from being left friendly with raiders
			PlayerRef.RemoveFromFaction(RaiderFaction)
		endif
		
		UnregisterForDistanceEvents(akObj1, akObj2)
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 != PlayerRef && akObj2 != PlayerRef)
		; 4.0.1 - Ensure NPCs go home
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


Event OnPlayerSleepStop(bool abInterrupted, ObjectReference akBed)
	if( ! abInterrupted)
		CheckForProgressEvents()
	endif
EndEvent


Event OnPlayerWaitStop(bool abInterrupted)
	if( ! abInterrupted)
		CheckForProgressEvents()
	endif
EndEvent


Event Actor.OnPlayerLoadGame(Actor akSenderRef)
	Startup()
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akSender == PlayerRef)
		StartTimer(2.0, iTimerID_CheckCollectMaterials)
	endif
EndEvent


Event Actor.OnCommandModeGiveCommand(Actor akSenderRef, int aeCommandType, ObjectReference akTarget)
	WorkshopObjectScript workObject = akTarget as WorkshopObjectScript
	if(workObject)
		if( ! akSenderRef as WorkshopNPCScript)
			; Enslaved NPC ordered to use a work object - handle assignment
			AssignNonWorkshopNPC(akSenderRef, workObject)
		endif
	endif
endEvent


Event Scene.OnEnd(Scene akSender)
	if(akSender == JammerMainLoopScene)
		if(GetStageDone(iStage_PlayerTurnedInFirstVassal) && ! GetStageDone(iStage_UnlockRaiderFarms))
			SetStage(iStage_UnlockRaiderFarms)
			UnregisterForRemoteEvent(akSender, "OnEnd")
		endif
	endif
EndEvent


Event Quest.OnStageSet(Quest akSenderRef, Int auiStageID, int auiItemID)
	if(akSenderRef == MQ102)
		if(auiStageID == iStageRemote_RaidersDead || auiStageID == iStageRemote_SpokeWithPresonInMuseum)
			SetStage(iStage_PlayerHasKilledMuseumRaiders)
		elseif(auiStageID == iStageRemote_DeathclawDead)
			if(PrestonAlias.GetActorReference().IsDead())
				Min00.SetObjectiveFailed(140)
				MQ102.SetObjectiveFailed(140) ; 4.0.1 - Both quests have that objective - uncertain which is being used or if both are
				Min00.SetObjectiveDisplayed(140, false)
				MQ102.SetObjectiveDisplayed(140, false)
			endif
		endif
	elseif(akSenderRef == Min00) ; 4.0.1 - Both quests have that objective - uncertain which is being used or if both are
		if(auiStageID == iStageRemote_Min00DeathclawDead)
			if(PrestonAlias.GetActorReference().IsDead())
				Min00.SetObjectiveFailed(140)
				MQ102.SetObjectiveFailed(140) 
				Min00.SetObjectiveDisplayed(140, false)
				MQ102.SetObjectiveDisplayed(140, false)
			endif
		endif
	elseif(akSenderRef == WillieQuest_HallOfTheToiletKing)
		if(auiStageID == 70)
			SetStage(iStage_UnlockEyeInTheSky)
		endif
	elseif(akSenderRef == UFOCrashQuest)
		if(auiStageID == 5)
			if(JammerAlias.GetRef().Is3dLoaded())
				Utility.Wait(4.0)
				UFOCrashReactionScene.Start()
			endif
		endif
	elseif(akSenderRef == JammerQuest_ShowMeTheGoods)
		if(auiStageID == iStageRemote_StashAcquired)
			SetStage(iStage_StashAcquired)
			UnregisterForRemoteEvent(akSenderRef, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueAboutSlaveCollarsQuest)
		if(auiStageID == 20)
			SetStage(iStage_SlaveCollarScenePlayed)
			
			if( ! GetStageDone(iStage_UnlockSlaveCollars))
				SetStage(iStage_UnlockSlaveCollars)
			endif
			
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			DialogueAboutSlaveCollarsQuest.Stop()
			UnregisterForRemoteEvent(akSenderRef, "OnStageSet")
		endif
	elseif(akSenderRef == OpheliaQuest_HeadlessGunman)
		if(auiStageID == OpheliaQuest_HeadlessGunman.iStage_CompleteQuest)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(OpheliaQuest_HeadlessGunman, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_JammerOpheliaAboutCorvega)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(DialogueEvent_JammerOpheliaAboutCorvega, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_OpheliaKillsAbuser)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(DialogueEvent_OpheliaKillsAbuser, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_JammerConsolesOphelia)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(DialogueEvent_JammerConsolesOphelia, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_JammerRepairsTurret)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(DialogueEvent_JammerRepairsTurret, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_Kennel || akSenderRef == DialogueEvent_PostMechanizedMakeover01 || akSenderRef == DialogueEvent_PostMechanizedMakeover02 || akSenderRef == DialogueEvent_PostMechanizedMakeover03)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(akSenderRef, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_MaulMeetsMsNanny)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(DialogueEvent_MaulMeetsMsNanny, "OnStageSet")
		endif
	elseif(akSenderRef == MMCQuest_NoQuarterForTheWicked)
		if(auiStageID == MMCQuest_NoQuarterForTheWicked.iStage_QuestComplete)
			StartTimerGameTime(48.0, iTimerID_StartMMC08)
			UnregisterForRemoteEvent(akSenderRef, "OnStageSet")
		endif
	elseif(akSenderRef == MMCQuest_PoundingThePavement)
		if(auiStageID == MMCQuest_PoundingThePavement.iStage_FirstObjectiveReceived)
			StartTimerGameTime(36.0, iTimerID_StartMMC09)
			UnregisterForRemoteEvent(akSenderRef, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueEvent_JammerAndTheYaoGuai)
		if(auiStageID == 10)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			UnregisterForRemoteEvent(DialogueEvent_JammerAndTheYaoGuai, "OnStageSet")
		endif
	elseif(akSenderRef == DialogueQuest_Jammer)
		if(auiStageID == 20)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			RaiderUnlockSound.Play(PlayerRef)
			ResourceManager.RationsExplanation.Show()
		endif
	elseif(akSenderRef == DialogueEvent_JammerWageShortage)
		if(auiStageID == 20)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			RaiderUnlockSound.Play(PlayerRef)
			ResourceManager.WagesExplanation.Show()
		endif
	elseif(akSenderRef == DialogueEvent_JammerEquipmentShortage)
		if(auiStageID == 20)
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			RaiderUnlockSound.Play(PlayerRef)
			ResourceManager.EquipmentExplanation.Show()
			
			; Restore Jammer's pistol as he will temporarily have a pipe pistol for the scene
			JammerAlias.GetActorRef().EquipItem(JammersPistol)
		endif
	elseif(akSenderRef == FinalAttackQuest)
		if(auiStageID == iStageRemote_AttackFinished)
			SetStage(iStage_FlagEarned)
		endif
	endif
EndEvent


Event Location.OnLocationCleared(Location akSenderRef)
	if(akSenderRef == WaldenPondLocation && JammerQuest_ThoreauCleaning.IsRunning())
		SetStage(iStage_WaldenPondCleared)
		UnregisterForRemoteEvent(akSenderRef, "OnLocationCleared")
	elseif(akSenderRef == MuseumLocation && ! GetStageDone(iStage_PlayerHasKilledMuseumRaiders))
		SetStage(iStage_PlayerHasKilledMuseumRaiders)
		UnregisterForRemoteEvent(akSenderRef, "OnLocationCleared")
	endif
EndEvent


Event ObjectReference.OnCellDetach(ObjectReference akSenderRef)
	UnregisterForRemoteEvent(akSenderRef, "OnCellDetach")
	
	; 4.0.2 - Leaving in place in case player had made left a raid unfinished before installing this patch
	if(bRaidingPartyReadyToComeHome)
		ReturnRaidingPartyHome()
	endif
EndEvent


Event WorkshopFramework:MainQuest.PlayerEnteredSettlement(WorkshopFramework:MainQuest akSenderRef, Var[] akArgs)
	;/
	kArgs[0] = currentWorkshop
	kArgs[1] = lastWorkshop
	kArgs[2] = bLastSettlementUnloaded ; If lastWorkshop == currentWorkshop && bLastSettlementUnloaded - it means the player traveled far enough to unload the last settlement, but never visited a new one in between
	/;
	WorkshopScript enteredSettlement = akArgs[0] as WorkshopScript
	if(enteredSettlement == MainOutpost)
		HandlePlayerArrivedAtHQ()
	endif
EndEvent



Event SimSettlementsConqueror:OutpostManager.MainOutpostChanged(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = akWorkshopRef
	akArgs[1] = aFactionControl
	/;
	
	SimSettlements:FactionControlData thisFactionData = akArgs[1] as SimSettlements:FactionControlData
	if(thisFactionData && thisFactionData.FactionForm == PlayerGangFaction)
		MakeMainOutpost(akArgs[0] as WorkshopScript)
	endif
EndEvent


Event SimSettlementsConqueror:OutpostManager.OutpostEstablished(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = akWorkshopRef
	akArgs[1] = aFactionControl
	/;
	SimSettlements:FactionControlData thisFactionData = akArgs[1] as SimSettlements:FactionControlData
	if(thisFactionData && thisFactionData.FactionForm == PlayerGangFaction)
		WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
		
		if( ! GetStageDone(iStage_PlayerConqueredFirstSettlement))
			; Move Jammer and the rest of the gang to the attack front
			ObjectReference kMoveTo = thisWorkshop.GetLinkedRef(WorkshopLinkSpawn)
			Actor Jammer = JammerAlias.GetActorReference()
			
			if( ! kMoveTo)
				kMoveTo = thisWorkshop.GetLinkedRef(WorkshopLinkCenter)
				
				if( ! kMoveTo)
					kMoveTo = thisWorkshop
				endif
			endif
			
			Jammer.MoveTo(kMoveTo)
				
			int i = 0
			while(i < PreOutpostGang.GetCount())
				WorkShopNPCScript thisMember = PreOutpostGang.GetAt(i) as WorkShopNPCScript
				if(thisMember && RaidingParty.Find(thisMember) < 0 && ! thisMember.IsWithinBuildableArea(thisWorkshop))
					thisMember.MoveTo(kMoveTo)
				endif
				
				i += 1
			endWhile
			
			; Finally add them all to the workshop
			OutpostManager.MakeMainOutpost(thisWorkshop, SS_RaiderGangControlData)
						
			; 4.0.1 - Moving this until after MakeMainOutpost is called - otherwise the make leader call can screw up Jammer's path
			SetStage(iStage_PlayerConqueredFirstSettlement)
		else
			if(CountGangControlledWorkshops(abOutpostsOnly = true) && ! GetStageDone(iStage_PlayerEarnedGangName))
				; Player captured another Outpost
				SetStage(iStage_PlayerEarnedGangName)
			endif
		endif
		
		CheckForProgressEvents()
	endif
EndEvent

Event SimSettlementsConqueror:OutpostManager.OutpostDismantled(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = akWorkshopRef
	akArgs[1] = LastControlledBy
	akArgs[2] = abClearFactionControl
	akArgs[3] = abClearPlayerControl
	/;
	
	
EndEvent

Event SimSettlementsConqueror:OutpostManager.VassalEstablished(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = akWorkshopRef
	akArgs[1] = aFactionControl
	/;
	
	SimSettlements:FactionControlData thisFactionData = akArgs[1] as SimSettlements:FactionControlData
	if(thisFactionData && thisFactionData.FactionForm == PlayerGangFaction)
		if( ! GetStageDone(iStage_PlayerSetupFirstVassalSettlement))
			SetStage(iStage_PlayerSetupFirstVassalSettlement)
		endif
		
		CheckForProgressEvents()
	endif
EndEvent

Event SimSettlementsConqueror:OutpostManager.VassalDismantled(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = akWorkshopRef
	akArgs[1] = LastControlledBy
	akArgs[2] = abClearFactionControl
	akArgs[3] = abClearPlayerControl
	/;
	
	SimSettlements:FactionControlData thisFactionData = akArgs[1] as SimSettlements:FactionControlData
	if(thisFactionData && thisFactionData.FactionForm == PlayerGangFaction)
	endif
EndEvent


Event SimSettlementsConqueror:OutpostManager.RaidQueued(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iRaidIndex = akArgs[0] as Int
	
	if(iRaidIndex == iForcedMainOutpostRaidIndex)
		; Do nothing - we forced this to happen instantly with our config
	else
		SimSettlements:FactionControlData thisFactionData = OutpostManager.ActiveRaids[iRaidIndex].DefendingFactionData
		
		if(thisFactionData && thisFactionData.FactionForm == PlayerGangFaction)
			; This is an attack on one of our outposts - override the attacking faction to match our story progression
			Faction AttackFaction = GunnersFactionData.FactionForm
			ActorBase AttackingUnit = GunnersFactionData.LightAttackerForm
				
			if(UseMinutemenAsEnemy())
				AttackFaction = MinutemenFactionData.FactionForm
				AttackingUnit = MinutemenFactionData.LightAttackerForm
			endif
			
			AssaultManager.SetupAttackers(OutpostManager.ActiveRaids[iRaidIndex].iReserveID, AttackFaction, AttackingUnit, 7 + CountGangControlledWorkshops())
		endif
	endIf
EndEvent

Event SimSettlementsConqueror:OutpostManager.RaidStarted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iRaidIndex = akArgs[0] as Int
	
	if(iRaidIndex == iForcedMainOutpostRaidIndex)
		bAttackOnMainBaseInProgress = true
	endif
	
	if(OutpostManager.ActiveRaids[iRaidIndex].AttackingFactionData && OutpostManager.ActiveRaids[iRaidIndex].AttackingFactionData.FactionForm == MinutemenFaction)
		MinutemenFaction.SetEnemy(PlayerFaction, false, false)
		
		if(MMCQuest_NoQuarterForTheWicked.IsCompleted())
			; Inject RadioMan - TODO: Be sure after defeating MM, this is no longer the case
			int iReserveID = OutpostManager.ActiveRaids[iRaidIndex].iReserveID
			
			if(iReserveID >= 0)
				WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
				
				if(asAssault)
					ObjectReference kSpawnAt = asAssault.AttackFromAlias.GetRef()
					
					if(kSpawnAt)
						Actor kRadioManRef = kSpawnAt.PlaceActorAtMe(MinutemenRadioManForm, 3)
						
						asAssault.SpawnedAttackersAlias.AddRef(kRadioManRef)
						asAssault.Attackers.AddRef(kRadioManRef)
						asAssault.AttackerFactionAlias.AddRef(kRadioManRef)
						asAssault.KillToComplete.AddRef(kRadioManRef)
						
						kRadioManRef.EvaluatePackage()
					endif
				endif
			endif
		endif
		
		if(MMC13_RiteofSuccession.IsCompleted())
			; Inject Sharpshooter - TODO: Be sure after defeating MM, this is no longer the case
			int iReserveID = OutpostManager.ActiveRaids[iRaidIndex].iReserveID
			
			if(iReserveID >= 0)
				WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iReserveID) as WorkshopFramework:AssaultSettlement
				
				if(asAssault)
					int iAddSharpshooters = Utility.RandomInt(1, 3)
					
					int i = 0
					while(i < iAddSharpshooters)
						ObjectReference kSpawnAt = asAssault.AttackFromAlias.GetRef()
						
						if(kSpawnAt)
							Actor kSharpshooterRef = kSpawnAt.PlaceActorAtMe(MinutemenSharpshooterForm, 3)
							
							asAssault.SpawnedAttackersAlias.AddRef(kSharpshooterRef)
							asAssault.Attackers.AddRef(kSharpshooterRef)
							asAssault.AttackerFactionAlias.AddRef(kSharpshooterRef)
							asAssault.KillToComplete.AddRef(kSharpshooterRef)
							
							kSharpshooterRef.EvaluatePackage()
						endif
						
						i += 1
					endWhile
				endif
			endif
		endif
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
	
	; Defense Quest
	int iReserveID = akArgs[9] as Int	
	int iRaidIndex = akArgs[10] as Int
	int iStartingDefenders = akArgs[8] as Int
	Faction AttackingFaction = akArgs[2] as Faction
	Faction DefendingFaction = akArgs[3] as Faction
	Bool bPlayerSideWon = akArgs[1] as Bool
	WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
	int iRemaining = thisWorkshop.GetBaseValue(PopulationAV) as Int
	
	if(OutpostManager.ActiveRaids[iRaidIndex].AttackingFactionData && OutpostManager.ActiveRaids[iRaidIndex].AttackingFactionData.FactionForm == MinutemenFaction)
		if( ! GetStageDone(iStage_PlayerHasKilledMuseumCivilians))
			; Player never killed Preston restore ally status to minutemen
			MinutemenFaction.SetAlly(PlayerFaction, false, false)
		endif
		
		; Setup dialogue for raiders to reflect the attack
		; TODO: 1000.0 is the value set with kgConq_SAE_Minutemen, this is the start of emulating a system BGS has where each faction with a raid has a different global mapped and the dialogue lines look that WorkshopRatingLastAttackFaction match that global to enable the lines.
		
		ModifyActorValue(thisWorkshop, WorkshopRatingLastAttackFaction, 1000.0)
	endif
	
	; TODO: Move the minutemen call above for ModifyActorValue to a separate function so we can look up the faction and mark it accordingly. We should also move all of this stuff to Outpost manager in case other mods want to custom voice their NPCs and respond to this
	
	ModifyActorValue(thisWorkshop, WorkshopRatingDamageMax, Math.Floor(iStartingDefenders - iRemaining/iStartingDefenders)*100)
	ModifyActorValue(thisWorkshop, WorkshopRatingLastAttackDaysSince, 0) 

		
	if(thisWorkshop == MainOutpost && DefendingFaction == PlayerGangFaction)
		bAttackOnMainBaseInProgress = false
		
		UpdateWarriorCount()
		
		if(bPlayerSideWon)
			if(AttackingFaction == GunnersFaction)
				if(GetStageDone(iStage_FirstAttackTriggered_Mercenaries) && ! GetStageDone(iStage_FirstAttackDefeated_Mercenaries))
					SetStage(iStage_FirstAttackDefeated_Mercenaries)
				endif
			elseif(AttackingFaction == BOSFaction)
				if( ! GetStageDone(iStage_FirstBOSAttackDefeated))
					SetStage(iStage_FirstBOSAttackDefeated)
				endif
			elseif(AttackingFaction == RailroadFaction)
				if( ! GetStageDone(iStage_FirstRailroadAttackDefeated))
					SetStage(iStage_FirstRailroadAttackDefeated)
				endif
			elseif(AttackingFaction == MinutemenFaction)
				if(GetStageDone(iStage_FinalAttackSequence) && ! GetStageDone(iStage_FinalAttack_InitialLureDefeated))
					SetStage(iStage_FinalAttack_InitialLureDefeated)
				elseif( ! GetStageDone(iStage_FirstMinutemenAttackDefeated))
					SetStage(iStage_FirstMinutemenAttackDefeated)
				endif
			elseif(AttackingFaction == InstituteFaction)
				if( ! GetStageDone(iStage_FirstInstituteAttackDefeated))
					SetStage(iStage_FirstInstituteAttackDefeated)
				endif
			endif
			
			; Setup vars for Jammer dialogue
			iLastDefenseCasualties = iStartingDefenders as Int - iRemaining			
			
			if(iLastDefenseCasualties > 3)
				bAcknowledgementNeededForLastDefense = true
				
				if(iRemaining == 1) ; Just Jammer survived
					bLostEveryoneDuringDefense = true
				else
					bLostEveryoneDuringDefense = false
				endif
				
				StartTimer(fTimerLength_CommentOnLastAttack, iTimerID_CommentOnLastAttack)
			else
				bAcknowledgementNeededForLastDefense = false
			endif
			
			CheckForProgressEvents()
		else
			; TODO: If lost control
			; Setup vars for Jammer dialogue
			; Free slaves
		endif
	endif
EndEvent

Event SimSettlementsConqueror:OutpostManager.AssaultPlanned(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = iReserveID
	akArgs[1] = iActiveAssaultIndex
	/;
	
	int iReserveID = akArgs[0] as Int
	int iActiveAssaultIndex = akArgs[1] as Int
	
	if((iReserveID > -1 && iReserveID == iActiveAssaultReserveID) || (iActiveAssaultIndex > -1 && iActiveAssaultIndex == iOutpostManagerAssaultIndex))
		; Jammer triggered 
		bAssaultStarting = true
		bAssaultCanceled = false
		bRaidingPartyReadyToComeHome = false
		bRaidingPartyConfigured = false
	endif
	
	if(OutpostManager.ActiveAssaults[iActiveAssaultIndex].AttackingFactionData.FactionForm == PlayerGangFaction)
		; Override defenders
		int iDefenderCount = iMinAddedDefenders
		iDefenderCount += CountGangControlledWorkshops()
		if(iDefenderCount > iMaxAddedDefenders)
			iDefenderCount = iMaxAddedDefenders
		endif
		
		Faction DefendingFaction = GunnersFactionData.FactionForm
		ActorBase DefendingUnit = None
		if(GetStageDone(iStage_FirstMinutemenAttackDefeated) && UseMinutemenAsEnemy())
			DefendingFaction = MinutemenFactionData.FactionForm
			DefendingUnit = MinutemenFactionData.LightAttackerForm
		else
			DefendingUnit = GunnersFactionData.LightAttackerForm
		endif
		
		if( ! GetStageDone(iStage_PlayerConqueredFirstSettlement))
			iDefenderCount = 2
			DefendingUnit = SettlerFarmer
			DefendingFaction = None
		elseif( ! GetStageDone(iStage_PlayerSetupFirstVassalSettlement))
			iDefenderCount = 3
			DefendingUnit = SettlerGuard
			DefendingFaction = None
		endif
		
		AssaultManager.SetupDefenders(iReserveID, DefendingFaction, DefendingUnit, iDefenderCount)
	endif
EndEvent

Event SimSettlementsConqueror:OutpostManager.AssaultStarted(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	int iActiveAssaultIndex = akArgs[0] as Int
	if(iActiveAssaultIndex > -1 && iActiveAssaultIndex == iOutpostManagerAssaultIndex)
		; Jammer started assault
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
	int iActiveAssaultIndex = akArgs[5] as Int
	SimSettlements:FactionControlData FactionControl = akArgs[3] as SimSettlements:FactionControlData
	
	if(FactionControl && FactionControl.FactionForm == PlayerGangFaction && ((iReserveID > -1 && iReserveID == iActiveAssaultReserveID) || (iActiveAssaultIndex > -1 && iActiveAssaultIndex == iOutpostManagerAssaultIndex)))
		; This is the raid Jammer initiated, update dialogue conditionals
		bRaidingPartyConfigured = false
		bAssaultStarting = false
		bAssaultCanceled = false
		
		if( ! bAssaultFailedToStart && OutpostManager.iBuildRaidingPartyResult != 0)
			iLastRaidResult = iRaidResult_NoShow
		endif
			
		iLastRaidType = iCaptureType_Outpost
		
		if(iActiveAssaultIndex >= 0)
			iLastRaidType = OutpostManager.ActiveAssaults[iActiveAssaultIndex].iCaptureType
		endif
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
	int iAssaultIndex = akArgs[11] as Int
	int iCaptureType = akArgs[8] as Int
	WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
	if(akArgs[3] as Faction == PlayerGangFaction)
		; Player assault
		
		UpdateWarriorCount()
		
		bRaidingPartyConfigured = false
		bAssaultStarting = false
		bAssaultCanceled = false
		
		Bool bJammersRaid = false
		if((iAssaultIndex > -1 && iAssaultIndex == iOutpostManagerAssaultIndex) || (iReserveID > -1 && iReserveID == iActiveAssaultReserveID))
			; Update appropriate conditional vars as this was the raid triggered through Jammer
			bJammersRaid = true
			
			iLastRaidType = iCaptureType
			fLastRaidCompleteGameTime = Utility.GetCurrentGameTime()
			fLastRaidCommentTimeout = fLastRaidCompleteGameTime + 1.0 ; Comment for 1 day
			bLastRaidResultAcknowledged = false
		endif
		
		; Clear these, as the indexes will be re-used
		iOutpostManagerAssaultIndex = -1
		iActiveAssaultReserveID = -1
		
		Bool bPlayerSideWon = akArgs[1] as Bool		
		
		if(bPlayerSideWon == true)
			if(bJammersRaid)
				iLastRaidResult = iRaidResult_Victory
			endif
			
			if(iCaptureType == iCaptureType_Enslave)
				if( ! GetStageDone(iStage_UnlockSlaveCollars))
					SetStage(iStage_UnlockSlaveCollars)
				endif
				
				ObjectReference[] Settlers = thisWorkshop.GetWorkshopResourceObjects(PopulationAV)
				
				int i = 0
				while(i < Settlers.Length)
					if((Settlers[i] as Actor) && ! (Settlers[i] as WorkshopObjectActorScript) && ! (Settlers[i] as Actor).IsInFaction(PotentialCompanionFaction) && ! (Settlers[i] as Actor).IsInFaction(HasBeenCompanionFaction) && ! (Settlers[i] as Actor).IsInFaction(PlayerGangFaction))
						EnslaveNPC(Settlers[i] as Actor)
					endIf
					
					i += 1
				endWhile
				
				if(Settlers.Length > 0)
					thisWorkshop.SetValue(HasSlaves, 1.0)
				endif
			endif
			
			if( ! GetStageDone(iStage_PlayerCapturedMostSettlements) && CountGangControlledWorkshops() >= iMostSettlementsNumber)
				SetStage(iStage_PlayerCapturedMostSettlements)
			endif			
		else
			if(bJammersRaid)
				iLastRaidResult = iRaidResult_Loss
			endif
		endif	
	endif
EndEvent


Event SimSettlementsConqueror:OutpostManager.AssaultPlanRanksSelected(SimSettlementsConqueror:OutpostManager akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = iAssaultIndex
	/;
	DetermineRankSelectionResponse()
EndEvent


Event WorkshopFramework:AssaultManager.AssaultStarted(WorkshopFramework:AssaultManager akSender, Var[] akArgs)
	;/
	akArgs[1] = iReserveID
	akArgs[2] = akWorkshopRef
	akArgs[3] = aiAssaultType
	akArgs[4] = akAttackingFaction
	akArgs[5] = akDefendingFaction
	/;
	if((akArgs[1] as Int) == iActiveAssaultReserveID)
		int iType = akArgs[3] as Int
		WorkshopScript thisWorkshop = akArgs[2] as WorkshopScript
				
		; Make all visitors run away
		ForceToFlee.AddRefCollection(RecruitmentManager.ActiveGenericVisitors)
		ForceToFlee.AddRefCollection(RecruitmentManager.ActiveUniqueVisitors)
			
		if(iType == AssaultManager.iType_Defend)
			; Record the number of people we started the raid with
			thisWorkshop.SetValue(RaidStartingPopulationAV, thisWorkshop.GetBaseValue(PopulationAV))
			
			; Remove all attackers from the WorkshopNPCFaction so they will be aggressive against our raiders
			WorkshopFramework:AssaultSettlement asAssault = AssaultManager.FindAssaultQuest(iActiveAssaultReserveID) as WorkshopFramework:AssaultSettlement
			
			if(asAssault)
				asAssault.SpawnedAttackersAlias.RemoveFromFaction(WorkshopNPCFaction)
			endif
			
			; TODO: Make sure that captives don't join the battles and that they aren't attacked
		endif
	endif
EndEvent


Event WorkshopFramework:AssaultManager.AssaultStopped(WorkshopFramework:AssaultManager akSender, Var[] akArgs)
	if((akArgs[1] as Int) == iActiveAssaultReserveID)
		bAssaultStarting = false
		bAssaultCanceled = false
		iLastRaidResult = iRaidResult_NoShow
		iLastRaidType = iDialogueRequestedCaptureType
		
		UpdateWarriorCount()
	endif
EndEvent


Bool bJammerMustBeAtMainOutpost = true Const ; TODO: Once we have the menu based attack system in place, the player will be able to change this, for now it's got to be true

Event ObjectReference.OnWorkshopNPCTransfer(ObjectReference akActorRef, Location akNewWorkshopLocation, Keyword akActionKW)
	Actor JammerRef = JammerAlias.GetActorReference()
	if(akActorRef == JammerRef && bJammerMustBeAtMainOutpost)
		WorkshopScript thisWorkshop = WorkshopParent.GetWorkshopFromLocation(akNewWorkshopLocation)
		
		if(thisWorkshop && thisWorkshop != MainOutpost)
			if(MainOutpost == None && ! thisWorkshop.HasKeyword(OutpostKeyword))
				; Player hasn't captured this, prevent this transfer
				WorkshopParent.RemoveActorFromWorkshopPUBLIC(JammerRef as WorkshopNPCScript)
				ObjectReference kConcordMarker = JammerHangout.GetRef()
				
				JammerRef.MoveTo(kConcordMarker)
			else
				MakeMainOutpost(thisWorkshop)
			endif
		endif
	endif
EndEvent


Event SimSettlements:CityPlanManager.LeaderAssigned(SimSettlements:CityPlanManager akSender, Var[] akArgs)
	WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
	
	if(thisWorkshop && thisWorkshop == MainOutpost)
		Actor kLeader = akArgs[1] as Actor
		
		; Make sure Jammer is always the leader of our MainOutpost
		if(kLeader && kLeader != JammerAlias.GetActorRef())
			; Make Jammer the leader			
			CityPlanManager.HandleLeaderAssignment(JammerLeaderCard, MainOutpost.GetWorkshopID())
		endif
	endif
EndEvent


Event SimSettlements:CityPlanManager.LeaderDismissed(SimSettlements:CityPlanManager akSender, Var[] akArgs)
	WorkshopScript thisWorkshop = akArgs[0] as WorkshopScript
	
	if(thisWorkshop && thisWorkshop == MainOutpost)
		Actor kLeader = akArgs[1] as Actor
		
		; Make sure Jammer is always the leader of our MainOutpost
		if(kLeader && kLeader == JammerAlias.GetActorRef()) ; Jammer was dismissed
			; Make Jammer the leader			
			CityPlanManager.HandleLeaderAssignment(JammerLeaderCard, MainOutpost.GetWorkshopID())
		endif
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akObjectRef)
	if(akObjectRef.HasKeyword(CollaredAnimalKeyword))
		akObjectRef.SetLinkedRef(None, WorkshopLinkHome)
		
		if(akObjectRef.IsCreated())
			akObjectRef.Disable(false)
		else
			akObjectRef.MoveToMyEditorLocation()
		endif
		
		VirtualCollaredAnimalStamp.RemoveFromRef(akObjectRef)
		(akObjectRef as Actor).KillSilent()		
	endif
endEvent


Event WorkshopParentScript.WorkshopObjectBuilt(WorkshopParentScript akSender, Var[] akArgs)
	;/
	akargs[0] = newWorkshopObject
	akargs[1] = workshopRef
	/;

	WorkshopObjectScript kBuiltRef = akArgs[0] as WorkshopObjectScript
	WorkshopScript kWorkshopRef = akArgs[1] as WorkshopScript
	
	if(kWorkshopRef == MainOutpost)
		if(kBuiltRef.HasKeyword(WarPlannersDeskKeyword))
			SetStage(iStage_PlayerBuiltWarPlannersDesk)
			
			WorkshopNPCScript kJammerRef = JammerAlias.GetRef() as WorkshopNPCScript
			
			kBuiltRef.AssignActor(kJammerRef)
			kJammerRef.SetWorker(true)
			kJammerRef.EvaluatePackage()
		elseif(kBuiltRef.GetBaseObject() == Recreational2x2PlotForm)
			CorrectGangLeaderAssignments()
		endif
	endif
EndEvent


; -------------------------------------------
; Maintenance Functions
; -------------------------------------------

Function Startup() ; 4.0.2 - Cleared
	if(InstalledVersion < CurrentVersion.GetValueInt())
		if(InstalledVersion > 0)
			InstallModChanges()
		else
			InstalledVersion = CurrentVersion.GetValueInt()
		endif
	endif
	
	if(gFrameworkVersion.GetValueInt() == 1)
		if(GetStageDone(iStage_PlayerReturnsToJammer) || GetStageDone(iStage_PlayerHasJammersRequest))
			; Player switched to Framework version - warn them
			Warning_FrameworkVersion_DisablingRaiderQuestline.Show()
		endif
		
		DisableRaiderQuestline()
		Stop() ; Stop this quest
		
		return
	endif
	
	QuestEventFallbackCode()	
	HijackVanillaResources()
	
	; Check for broken timers
	Float fCurrentGameTime = Utility.GetCurrentGameTime()
	if(MainOutpost == None && fLastTimerStart_Recruitment < fCurrentGameTime - (fLastTimerStart_Recruitment/24.0))
		StartRecruitmentTimer()
	endif
	
	; Rerun these timers just in case so MQ doesn't ever get stuck
	if(MMCQuest_NoQuarterForTheWicked.GetStageDone(MMCQuest_NoQuarterForTheWicked.iStage_QuestComplete) && ! MMCQuest_PoundingThePavement.IsRunning() && ! MMCQuest_PoundingThePavement.IsCompleted())
		StartTimer(12.0, iTimerID_StartMMC08)
	endif

	if(MMCQuest_PoundingThePavement.GetStageDone(MMCQuest_PoundingThePavement.iStage_FirstObjectiveReceived) && ! MMCQuest_BurdenToBear.IsRunning() && ! MMCQuest_BurdenToBear.IsCompleted())
		StartTimerGameTime(12.0, iTimerID_StartMMC09)
	endif
	
	bCheckForProgressEventsBlock = false ; Make sure this didn't get stuck
EndFunction


Function DisableRaiderQuestline()
	ObjectReference kMoveTo = SafeSpawnPoint.GetRef()
	
	; Stop all raider quests
	int i = 0
	while(i < RaiderQuestlineQuests.Length)
		if(RaiderQuestlineQuests[i].IsRunning())
			RaiderQuestlineQuests[i].FailAllObjectives()
		endif
		
		RaiderQuestlineQuests[i].Stop()
		
		i += 1
	endWhile
	
	; Move all NPCs that might be in HQ to a holding cell	
	WorkshopNPCScript JammerRef = JammerAlias.GetActorRef() as WorkshopNPCScript
	WorkshopParent.RemoveActorFromWorkshopPUBLIC(JammerRef)
	JammerRef.MoveTo(kMoveTo)
	
	WorkshopNPCScript MaulRef = MaulAlias.GetActorRef() as WorkshopNPCScript
	WorkshopParent.RemoveActorFromWorkshopPUBLIC(MaulRef)
	MaulRef.MoveTo(kMoveTo)
	
	WorkshopNPCScript OpheliaRef = OpheliaAlias.GetActorRef() as WorkshopNPCScript
	WorkshopParent.RemoveActorFromWorkshopPUBLIC(OpheliaRef)
	OpheliaRef.MoveTo(kMoveTo)
	
	WorkshopNPCScript MsNannyRef = MsNannyAlias.GetActorRef() as WorkshopNPCScript
	WorkshopParent.RemoveActorFromWorkshopPUBLIC(MsNannyRef)
	MsNannyRef.MoveTo(kMoveTo)
	
	WorkshopNPCScript PandoraRef = PandoraAlias.GetActorRef() as WorkshopNPCScript
	WorkshopParent.RemoveActorFromWorkshopPUBLIC(PandoraRef)
	PandoraRef.MoveTo(kMoveTo)
	
	if(DialogueEvent_PostMechanizedMakeover01.IsRunning())
		MsNannyRef = (DialogueEvent_PostMechanizedMakeover01 as SimSettlementsConqueror:Quests:PostMechanizedMakeoverEvent01).MsNannyUpgrade.GetActorRef() as WorkshopNPCScript
		
		WorkshopParent.RemoveActorFromWorkshopPUBLIC(MsNannyRef)
		MsNannyRef.MoveTo(kMoveTo)
	endif
	
	if(DialogueEvent_PostMechanizedMakeover02.IsRunning())
		MsNannyRef = (DialogueEvent_PostMechanizedMakeover02 as SimSettlementsConqueror:Quests:PostMechanizedMakeoverEvent02).MsNannySaw.GetActorRef() as WorkshopNPCScript
		
		WorkshopParent.RemoveActorFromWorkshopPUBLIC(MsNannyRef)
		MsNannyRef.MoveTo(kMoveTo)
	endif
	
	if(DialogueEvent_PostMechanizedMakeover03.IsRunning())
		MsNannyRef = (DialogueEvent_PostMechanizedMakeover03 as SimSettlementsConqueror:Quests:PostMechanizedMakeoverEvent03).MsNannySaw.GetActorRef() as WorkshopNPCScript
		
		WorkshopParent.RemoveActorFromWorkshopPUBLIC(MsNannyRef)
		MsNannyRef.MoveTo(kMoveTo)
	endif
	
	i = 0
	while(i < DialogueEventQuests.Length)
		DialogueEventQuests[i].Stop()
		
		i += 1
	endWhile
EndFunction


Function RegisterForOutpostManagerEvents() ; 4.0.2 - Cleared
	RegisterForCustomEvent(OutpostManager, "MainOutpostChanged")
	RegisterForCustomEvent(OutpostManager, "OutpostEstablished")
	RegisterForCustomEvent(OutpostManager, "OutpostDismantled")
	RegisterForCustomEvent(OutpostManager, "VassalEstablished")
	RegisterForCustomEvent(OutpostManager, "VassalDismantled")
	RegisterForCustomEvent(OutpostManager, "RaidQueued")
	RegisterForCustomEvent(OutpostManager, "RaidStarted")
	RegisterForCustomEvent(OutpostManager, "RaidCompleted")
	RegisterForCustomEvent(OutpostManager, "AssaultPlanned")
	RegisterForCustomEvent(OutpostManager, "AssaultStarted")
	RegisterForCustomEvent(OutpostManager, "AssaultAbandoned")
	RegisterForCustomEvent(OutpostManager, "AssaultCompleted")
	RegisterForCustomEvent(OutpostManager, "AssaultPlanRanksSelected")
EndFunction


Function QuestEventFallbackCode()
	RegisterForRemoteEvent(PlayerRef, "OnPlayerLoadGame")
	RegisterForCustomEvent(WorkshopParent, "WorkshopObjectBuilt")
	RegisterForCustomEvent(WSFWMain, "PlayerEnteredSettlement")
	RegisterForCustomEvent(CityPlanManager, "LeaderAssigned")
	RegisterForCustomEvent(CityPlanManager, "LeaderDismissed")
	
	RegisterForPlayerWait()
	RegisterForPlayerSleep()
	
	RegisterForRemoteEvent(UFOCrashQuest, "OnStageSet")
	RegisterForRemoteEvent(DialogueQuest_Jammer, "OnStageSet")
	RegisterForRemoteEvent(WillieQuest_HallOfTheToiletKing, "OnStageSet")
	
	RegisterForCustomEvent(AssaultManager, "AssaultStarted")
	RegisterForCustomEvent(AssaultManager, "AssaultStopped")
	RegisterForCustomEvent(CityPlanManager, "LeaderAssigned")
	RegisterForCustomEvent(CityPlanManager, "LeaderDismissed")
	
	RegisterForOutpostManagerEvents()
		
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
			InterfaceScript.SetPropertyValue("sCastSelfAs", "SimSettlementsConqueror:RaidGangManager")
			InterfaceScript.SetPropertyValue("sCustomEventFunction", "HandleNukaWorldWorkshopEvent")
			Var[] kArgs = new Var[0]
			
			InterfaceScript.CallFunction("RegisterForNukaWorldRaidEvents", kArgs)
		endif
	endif
	
	if(GetStageDone(iStage_PlayerConqueredFirstSettlement))
		RegisterForRemoteEvent(JammerAlias.GetActorReference(), "OnWorkshopNPCTransfer")
	endif

	if( ! GetStageDone(iStage_PlayerHasKilledMuseumRaiders))
		RegisterForRemoteEvent(Min00, "OnStageSet") ; 4.0.1
		RegisterForRemoteEvent(MQ102, "OnStageSet")
		RegisterForRemoteEvent(MuseumLocation, "OnLocationCleared")
	endif
	
	if(GetStageDone(iStage_PlayerHasWaldenPondObjective) && ! GetStageDone(iStage_WaldenPondCleared))
		RegisterForRemoteEvent(WaldenPondLocation, "OnLocationCleared")
	endif

	if(GetStageDone(iStage_PlayerHasSuperDuperObjective) && ! GetStageDone(iStage_StashTurnedIn))
		RegisterForRemoteEvent(JammerQuest_ShowMeTheGoods, "OnStageSet")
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
	elseif(sEventName == "DLC04WorkshopVassalSettlementEvent")
		
	endif
EndFunction


Function StartRecruitmentTimer()
	fLastTimerStart_Recruitment = Utility.GetCurrentGameTime()
	StartTimerGameTime(fTimerLength_Recruitment, iTimerID_Recruitment)
EndFunction


Function HijackVanillaResources()
	; Programatically changing a number of vanilla resources to avoid hard edits to them
	
	; [[[ CHARACTERS ]]]
	; Disabling certain vanilla characters and replacing them with generic NPCs, that way when we introduce our versions, the player won't have already killed their vanilla equivalent and we can avoid editing vanilla things
	
	; Ack-Ack
	RaiderBossResetScript kAckAckResetRef = Game.GetFormFromFile(0x00205BD3, "Fallout4.esm") as RaiderBossResetScript
	
	if(kAckAckResetRef)
		if( ! kAckAckResetRef.EnableMarker.isDisabled())
			kAckAckResetRef.EnableMarker.Disable() ; Enable the replacement boss 
		endif
	endif
	
	; Bedlam
	RaiderBossResetScript kBedlamResetRef = Game.GetFormFromFile(0x00140872, "Fallout4.esm") as RaiderBossResetScript
	
	if(kBedlamResetRef)
		if( ! kBedlamResetRef.EnableMarker.isDisabled())
			kBedlamResetRef.EnableMarker.Disable() ; Enable the replacement boss 
		endif
	endif	
EndFunction


Function InstallModChanges() ; 4.0.2 - Cleared
	if(InstalledVersion < 38) ; 4.2.9
		if(GetStageDone(iStage_PlayerConqueredFirstSettlement))
			; Unlock Jammer's building plan silently
			DefaultResidentialIntPlans.AddForm(JammerBuildingPlan)
			ResidentialIntPlans.AddForm(JammerBuildingPlan)
		endIf
		
		if(GetStageDone(iStage_OpheliaAtHQ))
			; Unlock Ophelia's building plan silently
			DefaultResidentialIntPlans.AddForm(OpheliaBuildingPlan)
			ResidentialIntPlans.AddForm(OpheliaBuildingPlan)
		endif
	endIf
	
	if(InstalledVersion < 29) ; 4.2.1
		Actor kWillieRef = Game.GetFormFromFile(0x000055D2, "SimSettlements_XPAC_Conqueror.esp") as Actor
		WillieOneEyeAlias.ForceRefTo(kWillieRef)
		
		if(WillieQuest_HallOfTheToiletKing.IsCompleted())
			SetStage(iStage_UnlockEyeInTheSky)
		else
			RegisterForRemoteEvent(WillieQuest_HallOfTheToiletKing, "OnStageSet")
		endif
	endif
	
	if(InstalledVersion < 27) ; 4.1.7
		if(MeetOpheliaQuest.IsRunning() && ! GetStageDone(MeetOpheliaQuest.iStage_BlueshirtDialogueStart))
			MeetOpheliaQuest.SetStage(MeetOpheliaQuest.iStage_Patch417Fix_TeleportScoutTimerStart)
		endif
	endif
	
	if(InstalledVersion < 26) ; 4.1.6
		if(GetStageDone(iStage_PlayerTurnedInFirstConquest))
			ResourceManager.bExplanationShown_Wages = true
			ResourceManager.bExplanationShown_Rations = true
			ResourceManager.bExplanationShown_Equipment = true
		endif
		
		RegisterForRemoteEvent(DialogueQuest_Jammer, "OnStageSet")
		
		Actor kMsNanny = Game.GetFormFromFile(0x00008158, "SimSettlements_XPAC_Conqueror.esp") as Actor
		if(DialogueEvent_PostMechanizedMakeover03.GetStageDone(10) && (MsNannyAlias.GetRef() == None || kMsNanny.IsUnconscious()))
			kMsNanny.SetUnconscious(false)
			kMsNanny.MoveTo(MainOutpost)
			OutpostManager.AddActorToOutpost(kMsNanny, MainOutpost)
			CorrectGangLeaderAssignments() ; Assign MsNanny to a field hospital if possible
			SetStage(iStage_UnlockFieldSurgeon)
			MsNannyAlias.ForceRefTo(kMsNanny)
			MsNannyDialogueQuestAlias.ForceRefTo(kMsNanny)
		endif		
	endIf
	
	if(InstalledVersion < 23) ; 4.1.3
		if(DakkaQuest02.IsRunning() && ! DakkaQuest02.GetStageDone(50))
			DakkaQuest02.HandleStageChanges(30,0) ; Re-register for hit events
		endif
		
		if(DakkaQuest03.GetStageDone(DakkaQuest03.iStage_RaidersDead))
			DakkaQuest03.Patch413Fix()
		endif
	endif
	
	if(InstalledVersion < 22) ; 4.1.2
		fLastScriptedEventStarted = fLastScriptedEventCompleted
		
		if(MMCQuest_RaucousReconnoitering.IsCompleted())
			MMCQuest_RaucousReconnoitering.Stop()
		endIf
		
		if(DialogueEvent_JammerOpheliaAboutCorvega.GetStageDone(1))
			; Previously, we failed to configure this quest to complete itself after running
			DialogueEvent_JammerOpheliaAboutCorvega.CompleteQuest()
		endif
	endIf
	
	if(InstalledVersion < 19) ; 4.1.0a
		; Blast From the Past still there - attempting second fix
		if(MeetOpheliaQuest.IsRunning() && MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_ShawEnemiesDead) && ! MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_OpheliaIntroComplete))
			ObjectReference kMoveTo = MeetOpheliaQuest.JammerIntroSceneStandAt.GetRef()
			JammerAlias.GetRef().MoveTo(kMoveTo)
			MeetOpheliaQuest.HandleStageChanges(MeetOpheliaQuest.iStage_ShawEnemiesDead, 0)
		endif
	endif
	
	if(InstalledVersion < 18) ; 4.1.0
		MaulAlias.GetActorReference().SetNoBleedoutRecovery(false) ; Something set him to not recover in my let's play - presumably it was our attack system, though uncertain how
		
		; Fix a bug that may have occurred during Blast From the Past
		if(MeetOpheliaQuest.IsRunning() && MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_ShawEnemiesDead) && ! MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_OpheliaIntroComplete))
			ObjectReference kMoveTo = MeetOpheliaQuest.JammerIntroSceneStandAt.GetRef()
			JammerAlias.GetRef().MoveTo(kMoveTo)
			MeetOpheliaQuest.HandleStageChanges(MeetOpheliaQuest.iStage_ShawEnemiesDead, 0)
		endif
		
		; Fix a bug that may have occurred with BurdenToBear
		if(MMCQuest_BurdenToBear.IsRunning() && ! MMCQuest_BurdenToBear.GetStageDone(MMCQuest_BurdenToBear.iStage_MetOphelia) && MMCQuest_BurdenToBear.GetStageDone(MMCQuest_BurdenToBear.iStage_FirstObjective))
			MMCQuest_BurdenToBear.OpheliaInvestigateScene.Start()
		endif
		
		while( ! FactionManager.bInitialSetupComplete)
			Utility.Wait(5.0) ; Give FactionManager time to start up and build the data stores
		endWhile
		
		ConfigureFactionName()
	endif
	
	if(InstalledVersion < 17) ; 4.0.10
		if(MMCQuest_PoundingThePavement.GetStageDone(MMCQuest_PoundingThePavement.iStage_FirstObjectiveReceived) && ! MMCQuest_PoundingThePavement.IsCompleted() && ! MMCQuest_BurdenToBear.IsRunning() && ! MMCQuest_BurdenToBear.IsCompleted())
			MaulAlias.GetRef().MoveTo(MMCQuest_PoundingThePavement.HoldingCellMarker.GetRef())
			MaulAlias.GetActorReference().AddToFaction(WorkshopNoPackages)
		endif
				
		if(MMCQuest_EaterOfThePack.IsRunning() || MMCQuest_EaterOfThePack.IsCompleted())
			MaulAlias.GetRef().Enable() ; Make sure Maul is enabled - we had to check Initially Disabled for the 4.0.10 patch which may have caused some oddity with his state
		endif
		
		; Make sure Maul is correctly in the player gang faction
		if(MMCQuest_EaterOfThePack.GetStageDone(MMCQuest_EaterOfThePack.iStage_MaulIntroComplete))
			MaulAlias.GetActorReference().SetFactionRank(PlayerGangFaction, 0)
		endif
	endif
	
	if(InstalledVersion < 16) ; 4.0.9
		if(JammerAlias.GetActorReference().GetItemCount(JammersPistol) < 1)
			JammerAlias.GetActorReference().AddItem(JammersPistol)
		endif
		
		if(OpheliaAlias.GetActorReference() && OpheliaAlias.GetActorReference().GetItemCount(OpheliasShotgun) < 1)
			OpheliaAlias.GetActorReference().AddItem(OpheliasShotgun)
		endif
		
		MMCQuest_RaucousReconnoitering.MMHQManager.Patch409Fix()
		
		Faction DLC04WorkshopRaiderDialogueFaction = None
		if(Game.IsPluginInstalled("DLCNukaWorld.esm"))
			DLC04WorkshopRaiderDialogueFaction = Game.GetFormFromFile(0x00007CE9, "DLCNukaWorld.esm") as Faction
		endif

		; Update voices
		int i = 0
		WorkshopScript[] Workshops = WorkshopParent.Workshops
		
		while(i < Workshops.Length)
			Actor[] OutpostActors = SoldierManager.GetWorkshopActors(Workshops[i], None)
			
			int j = 0
			while(j < OutpostActors.Length)
				ActorBase ActorForm = OutpostActors[j].GetActorBase()
				if(ActorForm == SS_RaiderGangControlData.RecruitForm)
					if(OutpostActors[j].GetLeveledActorBase().GetSex() == 1)
						OutpostActors[j].SetOverrideVoiceType(FemaleRaiderVoiceTypes[Utility.RandomInt(0, FemaleRaiderVoiceTypes.Length - 1)])
					else
						OutpostActors[j].SetOverrideVoiceType(MaleRaiderVoiceTypes[Utility.RandomInt(0, MaleRaiderVoiceTypes.Length - 1)])
					endif
					
					if(DLC04WorkshopRaiderDialogueFaction != None)
						OutpostActors[j].RemoveFromFaction(DLC04WorkshopRaiderDialogueFaction)
					endif
				endif
				
				j += 1
			endWhile
			
			i += 1
		endWhile
	endIf
	
	if(InstalledVersion < 15) ; 4.0.8
		bCheckForProgressEventsBlock = false ; This could get stuck in our previous code due to calling return within the function
		
		if(MMCQuest_RaucousReconnoitering.IsCompleted())
			MMCQuest_MechanizedMakeover.Start()
			
			if(MMCQuest_RaucousReconnoitering.MsNannyQuest.GetStageDone(30))
				MMCQuest_MechanizedMakeover.SetStage(MMCQuest_MechanizedMakeover.iStage_MsNannyRescued)
			endif
		endif
		
		; Make sure Maul and Ophelia are correctly added to HQ
		if(GetStageDone(iStage_OpheliaAtHQ))
			SoldierManager.AddActorToOutpost(OpheliaAlias.GetActorReference(), MainOutpost)
			OpheliaAlias.GetActorReference().EvaluatePackage()
		endif
		
		if(MMCQuest_EaterOfThePack.IsCompleted())
			SoldierManager.AddActorToOutpost(MaulAlias.GetActorReference(), MainOutpost)
			MaulAlias.GetActorReference().EvaluatePackage()
		endif
	endif
	
	if(InstalledVersion < 14) ; 4.0.7
		; Added custom non-droppable weapons so we can ensure they will have them for AI packages
		JammerAlias.GetActorReference().AddItem(JammersPistol)
		if(OpheliaAlias.GetActorReference())
			OpheliaAlias.GetActorReference().AddItem(OpheliasShotgun)
		endif
		
		if(OpheliaQuest_HeadlessGunman.IsRunning() && OpheliaQuest_HeadlessGunman.IsCompleted())
			OpheliaQuest_HeadlessGunman.Stop()
		endif
		
		if(GetStageDone(iStage_UnlockRaiderFarms))
			int i = 0
			while(i < RaiderFarmBuildingPlans.GetSize())
				DefaultAgricultural3x3BuildingPlans.AddForm(RaiderFarmBuildingPlans.GetAt(i))
				
				i += 1
			endWhile
			
			SimParent.ChangePlotTypeAvailability("AgriculturalSize3x3", true)
		endif
	endif
	
	if(InstalledVersion < 13) ; 4.0.6
		; Ensure Ophelia is at main outpost
		if(GetStageDone(iStage_OpheliaAtHQ))
			SoldierManager.AddActorToOutpost(OpheliaAlias.GetActorReference(), MainOutpost)
		endif
		
		; Clear objectives if Preston is dead
		if(PrestonAlias.GetActorReference().IsDead() || GetStageDone(iStage_PlayerHasKilledMuseumCivilians))
			Min00.SetObjectiveDisplayed(140, false)
			MQ102.SetObjectiveDisplayed(140, false)
		endif
		
		if(GetStageDone(iStage_JammerDead))
			FailAllJammerQuests()
		endif
		
		
		; Check for various stuck quests
		if((MuseumLocation.IsCleared() || MQ102.GetStageDone(iStageRemote_RaidersDead)) && ! GetStageDone(iStage_PlayerHasKilledMuseumRaiders))
			SetStage(iStage_PlayerHasKilledMuseumRaiders)
		endif
		
		if(WaldenPondLocation.IsCleared() && JammerQuest_ThoreauCleaning.IsRunning() && GetStageDone(iStage_PlayerHasWaldenPondObjective))
			SetStage(iStage_WaldenPondCleared)
		endif
		
		if(OpheliaQuest_HeadlessGunman.IsCompleted()) ; For some folks, this never successfully updated
			OpheliaQuest_HeadlessGunman.UnregisterForAllEvents()
			OpheliaQuest_HeadlessGunman.Stop()
		endif
	endif

	if(InstalledVersion < 12) ; 4.0.5
		; Need to manually stop these older quests as we failed to do that prior
		if(JammerQuest_ThoreauCleaning.IsCompleted() && JammerQuest_ThoreauCleaning.IsRunning())
			JammerQuest_ThoreauCleaning.Stop()
		endif
		
		if(JammerQuest_ShowMeTheGoods.IsCompleted() && JammerQuest_ShowMeTheGoods.IsRunning())
			JammerQuest_ShowMeTheGoods.Stop()
		endif		
		
		PlayerRef.AddPerk(QuestRelatedPerk)
	endif
	
	if(InstalledVersion < 11) ; 4.0.4
		Int[] GrabTypes = new Int[1]
		GrabTypes[0] = SoldierManager.iNPCType_Warrior
		
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
		int i = 0
		WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
		while(i < FactionOutposts.Length)
			if(FactionOutposts[i].SettlementOwnershipFaction != None)
				Actor[] WarriorRefs = SoldierManager.GetWorkshopActors(FactionOutposts[i], GrabTypes)
				
				int j = 0
				while(j < WarriorRefs.Length)
					WarriorRefs[j].RemoveFromFaction(FactionOutposts[i].SettlementOwnershipFaction)
					
					j += 1
				endWhile
			endif
			
			i += 1
		endWhile		
	endIf
	
	if(InstalledVersion < 10) ; 4.0.3b
		if(MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_PlayerAgreedToSearchForOphelia) && ! MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_ShawEnemiesDead))
			if(MeetOpheliaQuest.Ophelia.GetRef().Is3dLoaded() && PlayerRef.GetCurrentLocation() == MeetOpheliaQuest.ShawHighSchool.GetLocation())
				if(MeetOpheliaQuest.ShawHighSchool.GetLocation().IsCleared())
					SetStage(MeetOpheliaQuest.iStage_ShawEnemiesDead)
				else
					MeetOpheliaQuest.CheckIfShawCleared()
				endif
			else
				; Make sure the quest is registered for the onload event of Ophelia
				MeetOpheliaQuest.RegisterForRemoteEvent(MeetOpheliaQuest.Ophelia.GetRef(), "OnLoad")
			endif
		endif
	endif
	
	if(InstalledVersion < 9) ; 4.0.3
		; Allow player to attack raiders
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
		int i = 0
		WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
		while(i < FactionOutposts.Length)
			Actor[] WorkshopActors = SoldierManager.GetWorkshopActors(FactionOutposts[i])
			
			int j = 0
			while(j < WorkshopActors.Length)
				Actor thisActor = WorkshopActors[j]
				
				if(thisActor.IsInFaction(PlayerGangFaction))
					thisActor.IgnoreFriendlyHits(true)
					thisActor.RemoveFromFaction(WorkshopNPCFaction)
				endif
				
				j += 1
			endWhile
			
			i += 1
		endWhile
	endif
	
	if(InstalledVersion < 8) ; 4.0.2
		if( ! PlayerRef.GetWorldSpace() == PrewarSanctuary)
			Game.SetCharGenHUDMode(0) ; Clear the char gen hud that might have occurred if the player installed conqueror and used the prebuild CPs on a save that was already past the starting sequence
		endif
		
		if(GetStageDone(iStage_JammerDead))
			gJammerDead.SetValue(1.0)
		endif
		
		RegisterForCustomEvent(WorkshopParent, "WorkshopObjectBuilt")
				
		; Transition to new OutpostManager system
		if( ! OutpostManager.bInitilizationComplete)
			StartTimer(3.0, iTimerID_RetryInstallModChanges)
			
			return
		endif
		
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
		WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
		WorkshopScript[] FactionVassals = thisFactionDataStore.Vassals
		if(FactionOutposts.Length > 0 || MainOutpost != None)
			if( ! MainOutpost)
				MainOutpost = FactionOutposts[0]
			endif
			
			; Copy our Outposts and Vassals to OutpostManager
			int i = 0
			while(i < FactionOutposts.Length)
				OutpostManager.EstablishOutpost(SS_RaiderGangControlData, FactionOutposts[i])
				
				i += 1
			endWhile
			
			i = 0
			while(i < FactionVassals.Length)
				OutpostManager.EstablishVassal(SS_RaiderGangControlData, FactionVassals[i])
				i += 1
			endWhile
			
			OutpostManager.MakeMainOutpost(MainOutpost, SS_RaiderGangControlData)
			
			
			; Copy all necessary vars to OutpostManager
			if(bAssaultStarting)
				; Move party over to the outpost manager
				OutpostManager.RaidingParties[0].AddRefCollection(RaidingParty)
				RaidingParty.RemoveAll()
				; Record our raid as an active assault
				iOutpostManagerAssaultIndex = OutpostManager.RecordActiveAssault(iActiveAssaultReserveID, iDialogueRequestedCaptureType, WorkshopParent.GetWorkshopFromLocation(TargetRaidLocation.GetLocation()), MainOutpost, SS_RaiderGangControlData, None, RaidingParty)				
				
				if(iOutpostManagerAssaultIndex >= 0)
					OutpostManager.ActiveAssaults[iOutpostManagerAssaultIndex].bRaidConfigured = bRaidingPartyConfigured
					OutpostManager.ActiveAssaults[iOutpostManagerAssaultIndex].bRaidConfigured = bRaidingPartyConfigured
					OutpostManager.ActiveAssaults[iOutpostManagerAssaultIndex].bRaidingPartyWaitingToReturnHome = bRaidingPartyReadyToComeHome
				endif
			endif
		endif
	endif

	if(InstalledVersion < 6) ; 4.0.1
		if( ! IsRunning())
			Start()
		endif
		
		; Make sure jammer's leader card is unlocked
		if(GetStageDone(iStage_PlayerConqueredFirstSettlement))
			Unlock_JammerLeader.SetValue(1.0)
		endif
		
		if( ! MainOutpost && GetStageDone(iStage_PlayerChoseFirstTargetSettlement))
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
			
			if(thisFactionDataStore.Outposts.Length > 0)
				MakeMainOutpost(thisFactionDataStore.Outposts[0])
			else
				WorkshopScript[] Workshops = WorkshopParent.Workshops
				
				int i = 0
				Bool bMainOutpostSet = false
				while(i < Workshops.Length && ! bMainOutpostSet)
					if(Workshops[i].HasKeyword(OutpostKeyword))
						MakeMainOutpost(Workshops[i])
						bMainOutpostSet = true
					endif
										
					i += 1
				endWhile
			endif
		endif
		
		; Clear out dead bodies from RaidingParty
		int i = RaidingParty.GetCount()
		while(i > 0)
			int iIndex = i - 1
			Actor thisActor = RaidingParty.GetAt(iIndex) as Actor
			
			if(thisActor && thisActor.IsDead())
				RaidingParty.RemoveRef(thisActor)
			endif
			
			i -= 1 
		endWhile
		
		; Clear out PreOutpostGang alias if past that stage, and ensure they are assigned to outpost
		if(MainOutpost && PreOutpostGang.GetCount() > 0)
			i = 0
			int iOutpostWorkshopID = MainOutpost.GetWorkshopID()
			while(i < PreOutpostGang.GetCount())
				Actor thisActor = PreOutpostGang.GetAt(i) as Actor
				
				if((thisActor as WorkshopNPCScript).GetWorkshopID() != iOutpostWorkshopID)
					ForceTravelHome.AddRef(thisActor)
					
					RegisterForDistanceLessThanEvent(thisActor, MainOutpost, 1500.0)
				endif
		
				i += 1
			endWhile
			
			WorkshopParent.AddCollectionToWorkshopPUBLIC(PreOutpostGang, MainOutpost)
			PreOutpostGang.RemoveAll()
		endif	

		; Make sure warrior count is accurate
		UpdateWarriorCount()
	endif
	
	if(InstalledVersion < 5) ; 4.0.0a
		 ; Fix objective for Preston
		if(PrestonAlias.GetActorReference().IsDead())
			if((Min00.IsObjectiveDisplayed(140) || MQ102.IsObjectiveDisplayed(140)))
				Min00.SetObjectiveFailed(140)
				MQ102.SetObjectiveFailed(140)
			else
				RegisterForRemoteEvent(Min00, "OnStageSet")
				RegisterForRemoteEvent(MQ102, "OnStageSet")
			endif			
		endif
		
		; Make sure Jammer is at HQ
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
		if( ! MainOutpost && thisFactionDataStore.Outposts.Length > 0)
			if(thisFactionDataStore.MainOutpost)
				MainOutpost = thisFactionDataStore.MainOutpost
			else
				MainOutpost = thisFactionDataStore.Outposts[0]
			endif
		endif
		
		Actor Jammer = JammerAlias.GetActorReference()
		
		if(Jammer && MainOutpost && Jammer.GetCurrentLocation() != MainOutpost.myLocation)
			Jammer.MoveTo(MainOutpost)
		endif
		
		; Restore quest to where it belongs
		if(GetStageDone(iStage_FirstAttackTriggered_Mercenaries) && ! GetStageDone(iStage_FirstAttackDefeated_Mercenaries))
			ForceTriggerAttackOnMainOutpost(GunnersFactionData)
		endif
		
		; Fix Objectives
		if(GetStageDone(iStage_PlayerAgreesToKillleaders))
			if(GetStageDone(iStage_PlayerKilledJared) && IsObjectiveDisplayed(iObjective_KillJared))
				SetObjectiveCompleted(iObjective_KillJared)
			endif
			
			if(GetStageDone(iStage_PlayerKilledRedTourette) && IsObjectiveDisplayed(iObjective_KillRedTourette))
				SetObjectiveCompleted(iObjective_KillRedTourette)
			endif
			
			if(GetStageDone(iStage_PlayerKilledTowerTom) && IsObjectiveDisplayed(iObjective_KillTowerTom))
				SetObjectiveCompleted(iObjective_KillTowerTom)
			endif
		endif
	endif
	
	; Once complete, flag our version as up to date
	InstalledVersion = CurrentVersion.GetValueInt()
EndFunction


; -------------------------------------------
; Quest Functions
; -------------------------------------------

Function TestStoryEvent(Keyword aEventKeyword, Location akLoc = None, ObjectReference akRef1 = None, ObjectReference akRef2 = None, int aiValue1 = 0, int aiValue2 = 0)
	if(akLoc == None)
		akLoc = MainOutpost.GetCurrentLocation()
	endif
	
	aEventKeyword.SendStoryEvent(akLoc, akRef1, akRef2, aiValue1, aiValue2)
EndFunction


Function TestActorForScenes(Actor akActorRef)
	if(akActorRef.IsInScene())
		Debug.MessageBox("Actor is currently in a scene.")
	else
		Debug.MessageBox("Actor isn't in a scene.")
	endif
EndFunction

Function TestSceneAndAction(Scene akScene, Int aiActionId = 0)
	if( ! akScene.IsPlaying())
		akScene.ForceStart()
	else
		String thisMessage = "Scene is playing."
		
		if(aiActionId > 0)
			thisMessage += " Action " + aiActionId
			
			if(akScene.IsActionComplete(aiActionId))
				thisMessage += " is complete."
			else
				thisMessage += " has not completed."
			endif
		endif
		
		Debug.Notification(thisMessage)
	endif
EndFunction

Bool Function MainQuestBranchInProgress()
	if( ! GetStageDone(iStage_PlayerTurnedInFirstVassal) || (MeetOpheliaQuest.IsRunning() && ! MeetOpheliaQuest.IsCompleted()) || \
	(OpheliaQuest_WallBuster.IsRunning() && ! OpheliaQuest_WallBuster.IsCompleted()) || \ 
	(OpheliaQuest_HeadlessGunman.IsRunning() && ! OpheliaQuest_HeadlessGunman.IsCompleted()) || \ 
	(OpheliaQuest_BackroadButchery.IsRunning() && ! OpheliaQuest_BackroadButchery.IsCompleted()) || \ 
	(MMCQuest_UnwelcomeGuests.IsRunning() && ! MMCQuest_UnwelcomeGuests.IsCompleted()) || \ 
	(MMCQuest_EaterOfThePack.IsRunning() && ! MMCQuest_EaterOfThePack.IsCompleted()) || \ 
	(MMCQuest_RaucousReconnoitering.IsRunning() && ! MMCQuest_RaucousReconnoitering.IsCompleted()) || \ 
	(MMCQuest_MechanizedMakeover.IsRunning() && ! MMCQuest_MechanizedMakeover.IsCompleted()) || \ 
	(MMCQuest_NoQuarterForTheWicked.IsRunning() && ! MMCQuest_NoQuarterForTheWicked.IsCompleted()) || \ 
	(MMCQuest_PoundingThePavement.IsRunning() && ! MMCQuest_PoundingThePavement.IsCompleted()) || \ 
	MMCQuest_BurdenToBear.IsRunning() || \
	(MMC10_Testing123.IsRunning() && ! MMC10_Testing123.IsCompleted()) || \
	(MMC11_SolicitingSaugus.IsRunning() && ! MMC11_SolicitingSaugus.IsCompleted()) || \
	(MMC12_IntoTheDepths.IsRunning() && ! MMC12_IntoTheDepths.IsCompleted()) || \
	MMC13_RiteofSuccession.IsRunning() || \
	MMC14_DeadForADucat.IsRunning() || \
	MMC15_BottleneckBlues.IsRunning() || \
	MMC16_PandorasGambit.IsRunning() || \
	(MMC16_PandorasGambit.IsCompleted() && ! MMC18_RoomForImprovement.IsCompleted()) || \
	MMC17_WheelsWithinWheels.IsRunning() || \
	MMC18_RoomForImprovement.IsRunning())
		; Any without IsCompleted checks are still running until the player returns to HQ - in which case we need to give them an opportunity to start up any additional quests or scenes themselves before allowing this to return false and thus potentially auto-trigger a scene
		
		; Note the line "(MMC16_PandorasGambit.IsCompleted() && ! MMC18_RoomForImprovement.IsCompleted()) || \" is to ensure that no other quests or scenes fire between when Pandora enters the picture until after you complete her HQ quest
		
		return true
	endif
	
	return false
EndFunction


Bool Function DialogueEventInProgress()
	if((DialogueAboutSlaveCollarsQuest.IsRunning() && ! DialogueAboutSlaveCollarsQuest.IsCompleted()) || (DialogueEvent_JammerEquipmentShortage.IsRunning() && ! DialogueEvent_JammerEquipmentShortage.IsCompleted()) || \
	(DialogueEvent_JammerWageShortage.IsRunning() && ! DialogueEvent_JammerWageShortage.IsCompleted()) || \ 
	(DialogueEvent_JammerAndTheYaoGuai.IsRunning() && ! DialogueEvent_JammerAndTheYaoGuai.IsCompleted()) || \
	(DialogueEvent_JammerConsolesOphelia.IsRunning() && ! DialogueEvent_JammerConsolesOphelia.IsCompleted()) || \ 
	(DialogueEvent_JammerOpheliaAboutCorvega.IsRunning() && ! DialogueEvent_JammerOpheliaAboutCorvega.IsCompleted()) || \ 
	(DialogueEvent_JammerRepairsTurret.IsRunning() && ! DialogueEvent_JammerRepairsTurret.IsCompleted()) || \ 
	(DialogueEvent_Kennel.IsRunning() && ! DialogueEvent_Kennel.IsCompleted()) || \ 
	(DialogueEvent_MaulMeetsMsNanny.IsRunning() && ! DialogueEvent_MaulMeetsMsNanny.IsCompleted()) || \ 
	(DialogueEvent_OpheliaKillsAbuser.IsRunning() && ! DialogueEvent_OpheliaKillsAbuser.IsCompleted()) || \ 
	(DialogueEvent_PostMechanizedMakeover01.IsRunning() && ! DialogueEvent_PostMechanizedMakeover01.IsCompleted()) || \ 
	(DialogueEvent_PostMechanizedMakeover02.IsRunning() && ! DialogueEvent_PostMechanizedMakeover02.IsCompleted()) || \ 
	(DialogueEvent_PostMechanizedMakeover03.IsRunning() && ! DialogueEvent_PostMechanizedMakeover03.IsCompleted()))
		if(fLastScriptedEventStarted < Utility.GetCurrentGameTime() - 3)
			; Previous event is likely stuck - let's kill it
			int i = 0
			while(i < DialogueEventQuests.Length)
				DialogueEventQuests[i].Stop()
				
				i += 1
			endWhile
			
			return false
		else
			return true
		endIf
	endif
	
	return false
EndFunction


Function CorrectGangLeaderAssignments()
	; Ensure Jammer and co are assigned to the correct things
	int iMainOutpostWorkshopID = MainOutpost.GetWorkshopID()
	
	Actor kJammerRef = JammerAlias.GetActorReference()
	Actor kOpheliaRef = OpheliaAlias.GetActorReference()
	ObjectReference[] kWarPlannersDesks = MainOutpost.FindAllReferencesWithKeyword(WarPlannersDeskKeyword, 20000.0)
	
	int i = 0
	bool bDeskFound = false
	while(i < kWarPlannersDesks.Length && ! bDeskFound)
		WorkshopObjectScript thisDesk = kWarPlannersDesks[i] as WorkshopObjectScript
		
		if(thisDesk.workshopID == iMainOutpostWorkshopID)
			thisDesk.AssignActor(kJammerRef as WorkshopNPCScript)
			bDeskFound = true
		endif
		
		i += 1
	endWhile
	
	; Jammer and Ophelia building plans
	ObjectReference[] kResIntPlots = MainOutpost.FindAllReferencesOfType(ResidentialIntPlotForm, 20000.0)
	i = 0
	while(i < kResIntPlots.Length)
		SimSettlements:SimPlot kPlotRef = kResIntPlots[i] as SimSettlements:SimPlot
		
		if(kPlotRef.GetOwner() == kJammerRef && kPlotRef.CurrentLevel <= 1 && kPlotRef.AssignedBuildingPlan != JammerBuildingPlan)
			kPlotRef.AssignBuildingPlan(JammerBuildingPlan as SimSettlements:SimBuildingPlan)
		elseif(kPlotRef.GetOwner() == kOpheliaRef && kPlotRef.CurrentLevel <= 1 && kPlotRef.AssignedBuildingPlan != OpheliaBuildingPlan)
			kPlotRef.AssignBuildingPlan(OpheliaBuildingPlan as SimSettlements:SimBuildingPlan)
		endif
		
		i += 1
	endWhile
	
	
	
	; Maul
	if(MMCQuest_MutantsBestFriend.IsCompleted())
		WorkshopNPCScript kMaulRef = MaulAlias.GetActorReference() as WorkshopNPCScript
		bKennelInMainBase = false
		
		ObjectReference[] kRecPlots = MainOutpost.FindAllReferencesOfType(Recreational2x2PlotForm, 20000.0)
		i = 0
		while(i < kRecPlots.Length)
			SimSettlements:SimPlot kPlotRef = kRecPlots[i] as SimSettlements:SimPlot
			
			if(kPlotRef.workshopID == iMainOutpostWorkshopID && (kPlotRef.AssignedBuildingPlan == MMCQuest_MutantsBestFriend.KennelBuildingPlan || kPlotRef.CurrentStage == 0))
				bKennelInMainBase = true
				kMaulRef.bWork24Hours = true
				kMaulRef.bIsGuard = false
				
				Bool bForceBuildingPlan = false
				if(kPlotRef.CurrentStage == 0)
					bForceBuildingPlan = true
				endif
				
				if(kPlotRef.GetOwner() == None)
					bForceBuildingPlan = true
					kPlotRef.AssignActor(kMaulRef)
				else
					kMaulRef.SetLinkedRef(kPlotRef, WorkshopLinkGuard)
				endif
				
				if(bForceBuildingPlan) ; Doing this last so his skin ends up applied
					kPlotRef.AssignBuildingPlan(MMCQuest_MutantsBestFriend.KennelBuildingPlan as SimSettlements:SimBuildingPlan)
				endif
			else
				
			endif
			
			i += 1
		endWhile
	endif
	
	; Ms Nanny
	if(DialogueEvent_PostMechanizedMakeover03.IsCompleted())
		WorkshopNPCScript kMsNannyRef = MsNannyAlias.GetActorReference() as WorkshopNPCScript
		bFieldHospitalInMainBase = false
		
		ObjectReference[] kMartiakPlots = MainOutpost.FindAllReferencesOfType(Martial2x2PlotForm, 20000.0)
		i = 0
		while(i < kMartiakPlots.Length)
			SimSettlements:SimPlot kPlotRef = kMartiakPlots[i] as SimSettlements:SimPlot
			
			if(kPlotRef.workshopID == iMainOutpostWorkshopID && (kPlotRef.PlotTypeKeyword == FieldHospitalType || kPlotRef.CurrentStage == 0))
				bFieldHospitalInMainBase = true
				kMsNannyRef.bWork24Hours = true
				kMsNannyRef.bIsGuard = true
				
				Bool bForceBuildingPlan = false
				if(kPlotRef.CurrentStage == 0)
					bForceBuildingPlan = true
				endif
				
				if(kPlotRef.GetOwner() == None)
					bForceBuildingPlan = true
					kPlotRef.AssignActor(kMsNannyRef)
				else
					kMsNannyRef.SetLinkedRef(kPlotRef, WorkshopLinkGuard)
				endif
				
				if(bForceBuildingPlan) ; Doing this last so his skin ends up applied
					kPlotRef.AssignBuildingPlan(FieldHospitalBuildingPlan as SimSettlements:SimBuildingPlan)
				endif
			else
				
			endif
			
			i += 1
		endWhile
	endif
EndFunction

Function HandlePlayerArrivedAtHQ()
	CorrectGangLeaderAssignments()
	
	UpdateConditionals()
	
	CheckForProgressEvents()
EndFunction


Function FailAllJammerQuests()
	if(JammerQuest_BetterLivingThroughCooking.IsRunning())
		JammerQuest_BetterLivingThroughCooking.FailAllObjectives()
		JammerQuest_BetterLivingThroughCooking.Stop()
	endif
	
	if(JammerQuest_DrumlinDiner.IsRunning())
		JammerQuest_DrumlinDiner.FailAllObjectives()
		JammerQuest_DrumlinDiner.Stop()
	endif
	
	if(JammerQuest_KillJared.IsRunning())
		JammerQuest_KillJared.FailAllObjectives()
		JammerQuest_KillJared.Stop()
	endif
	
	if(JammerQuest_KillRedTourette.IsRunning())
		JammerQuest_KillRedTourette.FailAllObjectives()
		JammerQuest_KillRedTourette.Stop()
	endif
	
	if(JammerQuest_KillTowerTom.IsRunning())
		JammerQuest_KillTowerTom.FailAllObjectives()
		JammerQuest_KillTowerTom.Stop()
	endif
	
	if(JammerQuest_ShowMeTheGoods.IsRunning())
		JammerQuest_ShowMeTheGoods.FailAllObjectives()
		JammerQuest_ShowMeTheGoods.Stop()
	endif
	
	if(JammerQuest_ThoreauCleaning.IsRunning())
		JammerQuest_ThoreauCleaning.FailAllObjectives()
		JammerQuest_ThoreauCleaning.Stop()
	endif
	
	Self.FailAllObjectives()
	Self.Stop()
EndFunction


Function ConfigureFactionName(Bool abClearName = false) ; 4.0.2 - Cleared
	if(iGangNameID > -1)
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
		
		if(thisFactionDataStore)
			if(abClearName)
				if(thisFactionDataStore.kFactionNameHolderRef == GangNameHolder.GetRef())
					thisFactionDataStore.kFactionNameHolderRef = None
				endif
			else		
				thisFactionDataStore.kFactionNameHolderRef = GangNameHolder.GetRef()
				thisFactionDataStore.bFactionNameHolderIsTemporary = false ; prevent from deletion
			endif
		endif
	endif	
EndFunction


Function CheckCollectMaterials()
	;/
	Component Property c_NuclearMaterial Auto Const Mandatory
	Component Property c_Copper Auto Const Mandatory
	Component Property c_Circuitry Auto Const Mandatory
	Int iHECollarMats_Nuclear = 3 Const
	Int iHECollarMats_Copper = 2 Const
	Int iHECollarMats_Circuitry = 1 Const
	Formlist Property WallBusterMats Auto Const Mandatory
	Form Property Mentats Auto Const Mandatory
	Form Property ShotgunShell Auto Const Mandatory
	Int iWallBusterMats_Mentats = 1 Const
	Int iWallBusterMats_ShotgunShell = 10 Const
	/;
	if(OpheliaQuest_Collect_HECollar.IsRunning())
		Bool bAllMatsFound = true
		if(PlayerRef.GetComponentCount(c_NuclearMaterial) >= iHECollarMats_Nuclear)
			OpheliaQuest_Collect_HECollar.SetObjectiveCompleted(iObjectiveRemote_CollectResources_HECollar_NuclearMaterial)
		else
			OpheliaQuest_Collect_HECollar.SetObjectiveCompleted(iObjectiveRemote_CollectResources_HECollar_NuclearMaterial, false)
			bAllMatsFound = false
		endif
		
		if(PlayerRef.GetComponentCount(c_Circuitry) >= iHECollarMats_Circuitry)
			OpheliaQuest_Collect_HECollar.SetObjectiveCompleted(iObjectiveRemote_CollectResources_HECollar_Circuitry)
		else
			OpheliaQuest_Collect_HECollar.SetObjectiveCompleted(iObjectiveRemote_CollectResources_HECollar_Circuitry, false)
			bAllMatsFound = false
		endif
		
		if(PlayerRef.GetComponentCount(c_Copper) >= iHECollarMats_Copper)
			OpheliaQuest_Collect_HECollar.SetObjectiveCompleted(iObjectiveRemote_CollectResources_HECollar_Copper)
		else
			OpheliaQuest_Collect_HECollar.SetObjectiveCompleted(iObjectiveRemote_CollectResources_HECollar_Copper, false)
			bAllMatsFound = false
		endif
		
		if(bAllMatsFound)
			OpheliaQuest_Collect_HECollar.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_Turnin, true, true)
			bMatsCollected_HECollar = true
		else
			OpheliaQuest_Collect_HECollar.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_Turnin, false, false)
			bMatsCollected_HECollar = false
		endif
	endif
	
	if(OpheliaQuest_Collect_WallBuster.IsRunning())
		Bool bAllMatsFound = true
		
		if(PlayerRef.GetItemCount(Mentats) >= iWallBusterMats_Mentats)
			OpheliaQuest_Collect_WallBuster.SetObjectiveCompleted(iObjectiveRemote_CollectResources_WallBuster_Mentats)
		else
			OpheliaQuest_Collect_WallBuster.SetObjectiveCompleted(iObjectiveRemote_CollectResources_WallBuster_Mentats, false)
			bAllMatsFound = false
		endif
		
		if(PlayerRef.GetItemCount(ShotgunShell) >= iWallBusterMats_ShotgunShell)
			OpheliaQuest_Collect_WallBuster.SetObjectiveCompleted(iObjectiveRemote_CollectResources_WallBuster_Shells)
		else
			OpheliaQuest_Collect_WallBuster.SetObjectiveCompleted(iObjectiveRemote_CollectResources_WallBuster_Shells, false)
			bAllMatsFound = false
		endif
		
		if(bAllMatsFound)
			OpheliaQuest_Collect_WallBuster.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_Turnin, true, true)
			bMatsCollected_WallBuster = true
		else
			OpheliaQuest_Collect_WallBuster.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_Turnin, false, false)
			bMatsCollected_WallBuster = false
		endif
	endif
EndFunction


Function StartCollectQuest(Quest aQuestToStart)
	aQuestToStart.Start()
	
	if(aQuestToStart == OpheliaQuest_Collect_HECollar)	
		bMatsCollected_HECollar = false
		AddInventoryEventFilter(HECollarMats)
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
		OpheliaQuest_Collect_HECollar.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_HECollar_Circuitry, true, true)
		OpheliaQuest_Collect_HECollar.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_HECollar_NuclearMaterial, true, true)
		OpheliaQuest_Collect_HECollar.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_HECollar_Copper, true, true)
	elseif(aQuestToStart == OpheliaQuest_Collect_WallBuster)
		bMatsCollected_WallBuster = false
		AddInventoryEventFilter(WallBusterMats)
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
		OpheliaQuest_Collect_WallBuster.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_WallBuster_Mentats, true, true)
		OpheliaQuest_Collect_WallBuster.SetObjectiveDisplayed(iObjectiveRemote_CollectResources_WallBuster_Shells, true, true)
	endif
	
	CheckCollectMaterials()
EndFunction


Function FinishCollectQuest(Quest aQuestToFinish)
	if(aQuestToFinish == OpheliaQuest_Collect_HECollar)
		if(OpheliaQuest_Collect_HECollar.IsRunning())
			if(PlayerRef.GetComponentCount(c_NuclearMaterial) < iHECollarMats_Nuclear || PlayerRef.GetComponentCount(c_Circuitry) < iHECollarMats_Circuitry || PlayerRef.GetComponentCount(c_Copper) < iHECollarMats_Copper)
				CheckCollectMaterials()
			else
				PlayerRef.RemoveComponents(c_NuclearMaterial, iHECollarMats_Nuclear)
				PlayerRef.RemoveComponents(c_Circuitry, iHECollarMats_Circuitry)
				PlayerRef.RemoveComponents(c_Copper, iHECollarMats_Copper)
				
				PlayerRef.AddItem(HECollarForm)
				bMatsCollected_HECollar = false
				
				OpheliaQuest_Collect_HECollar.CompleteQuest()
				OpheliaQuest_Collect_HECollar.Stop()
				RemoveInventoryEventFilter(HECollarMats)
			endif
		endif
	elseif(aQuestToFinish == OpheliaQuest_Collect_WallBuster)
		if(OpheliaQuest_Collect_WallBuster.IsRunning())
			if(PlayerRef.GetItemCount(Mentats) < iWallBusterMats_Mentats || PlayerRef.GetItemCount(ShotgunShell) < iWallBusterMats_ShotgunShell)
				CheckCollectMaterials()
			else
				PlayerRef.RemoveItem(Mentats, iWallBusterMats_Mentats)
				PlayerRef.RemoveItem(ShotgunShell, iWallBusterMats_ShotgunShell)
				
				if(TacticalWallBustersQuest.IsCompleted())
					int iConfirm = WallBusterMenu.Show()
					
					if(iConfirm == 0)
						PlayerRef.AddItem(TacticalBusterForm)
					else
						PlayerRef.AddItem(WallBusterForm)
					endif
				else
					PlayerRef.AddItem(WallBusterForm)
				endif
				
				bMatsCollected_WallBuster = false
				
				OpheliaQuest_Collect_WallBuster.CompleteQuest()
				OpheliaQuest_Collect_WallBuster.Stop()
				RemoveInventoryEventFilter(WallBusterMats)
			endif
		endif
	endif
EndFunction


Function DetermineRankSelectionResponse()
	int iSoldiersSent = OutpostManager.iRank1_Sending + OutpostManager.iRank2_Sending + OutpostManager.iRank3_Sending + OutpostManager.iRank4_Sending + OutpostManager.iRank5_Sending
	int iTier3PlusAvailable = OutpostManager.iRank3_Available + OutpostManager.iRank4_Available + OutpostManager.iRank5_Available
	int iTier2PlusAvailable = iTier3PlusAvailable + OutpostManager.iRank2_Available
	
	if(iSoldiersSent == OutpostManager.iRank1_Sending && iTier2PlusAvailable > 0)
		; Sending all greenhorns when options exist
		iRankSelectionResponse = 1
	elseif(iSoldiersSent == OutpostManager.iRank1_Sending && iTier2PlusAvailable <= 0)
		; Sending all greenhorns when no other options exist
		iRankSelectionResponse = 2
	elseif((OutpostManager.iRank1_Sending > 0 || OutpostManager.iRank2_Sending > 0) && (OutpostManager.iRank3_Sending > 0 || OutpostManager.iRank4_Sending > 0 || OutpostManager.iRank5_Sending > 0))
		; Mix of newbies and higher ranks
		iRankSelectionResponse = 3
	elseif(OutpostManager.iRank1_Sending == 0 && OutpostManager.iRank2_Sending == 0 && iSoldiersSent >= 10)
		; 10+ rank 3 or higher
		iRankSelectionResponse = 4
	elseif(OutpostManager.iRank1_Sending == 0 && OutpostManager.iRank2_Sending == 0 && OutpostManager.iRank3_Sending == 0 && iSoldiersSent >= 10)
		; 10+ rank 4 or higher
		iRankSelectionResponse = 5
	elseif((OutpostManager.iRank1_Sending > 0 || OutpostManager.iRank2_Sending > 0) && iTier3PlusAvailable > 5 && OutpostManager.iRank3_Sending <= 0 && OutpostManager.iRank4_Sending <= 0 && OutpostManager.iRank5_Sending > 0)
		; All newbies when lots of higher ranks exist
		iRankSelectionResponse = 6
	else
		; Generic
		iRankSelectionResponse = 0
	endif
EndFunction


Function UpdateConditionals()
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
	
	if(thisFactionDataStore.iNeeds_Wages > thisFactionDataStore.iProduction_Wages)
		bShortage_Wages = true
	else
		bShortage_Wages = false
	endif
	
	if(thisFactionDataStore.iNeeds_Rations > thisFactionDataStore.iProduction_Rations)
		bShortage_Rations = true
	else
		bShortage_Rations = false
	endif
	
	if(thisFactionDataStore.iNeeds_Equipment > thisFactionDataStore.iProduction_Equipment)
		bShortage_Equipment = true
	else
		bShortage_Equipment = false
	endif
	
	if(thisFactionDataStore.iWarriorCount < 15)
		bShortage_Warriors = true
	else
		bShortage_Warriors = false
	endif
	
	if(thisFactionDataStore.iRecruitmentResources < 500)
		bShortage_RecruitmentResources = true
	else
		bShortage_RecruitmentResources = false
	endif
EndFunction


Function CheckForProgressEvents()
	if(MainOutpost == None)
		return
	endif
	
	; Trigger events based on the number of workshops being controlled
	if(bCheckForProgressEventsBlock)
		;Debug.MessageBox("bCheckForProgressEventsBlock in place")
		return
	endif
	
	;Debug.MessageBox("Checking for progress events")
	
	bCheckForProgressEventsBlock = true
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
	
	if(thisFactionDataStore.bAttackOnMainBaseInProgress)
		bCheckForProgressEventsBlock = false
		return
	endIf	
	
	Bool bHQLoaded = MainOutpost.Is3dLoaded()
	Bool bQuestRunning = MainQuestBranchInProgress()
	Bool bSceneRunning = DialogueEventInProgress()
	Int iGangControlled = CountGangControlledWorkshops()
	
	if(bQuestRunning || bSceneRunning)
		bCheckForProgressEventsBlock = false
		return
	endif
	
	if( ! bQuestRunning && ! bSceneRunning && bHQLoaded) ; Run a random event if we have one
		;Debug.MessageBox("Checking for scene")
		if(bShortage_Equipment && ! DialogueEvent_JammerEquipmentShortage.GetStageDone(20))
			EventKeyword_JammerEquipmentShortage.SendStoryEvent(MainOutpost.GetCurrentLocation())
			RegisterForRemoteEvent(DialogueEvent_JammerEquipmentShortage, "OnStageSet")
			bSceneRunning = true
			fLastScriptedEventStarted = Utility.GetCurrentGameTime()
			;Debug.MessageBox("Started DialogueEvent_JammerEquipmentShortage")
		endIf
		
		if( ! bSceneRunning && bShortage_Wages && ! DialogueEvent_JammerWageShortage.GetStageDone(20))
			EventKeyword_JammerWageShortage.SendStoryEvent(MainOutpost.GetCurrentLocation())
			RegisterForRemoteEvent(DialogueEvent_JammerWageShortage, "OnStageSet")
			bSceneRunning = true
			fLastScriptedEventStarted = Utility.GetCurrentGameTime()
			;Debug.MessageBox("Started DialogueEvent_JammerWageShortage")
		endIf
				
		
		if( ! bSceneRunning && ! GetStageDone(iStage_SlaveCollarScenePlayed) && ! bIsJammerTeammate && iGangControlled >= 3)
			DialogueAboutSlaveCollarsQuest.Start()
			RegisterForRemoteEvent(DialogueAboutSlaveCollarsQuest, "OnStageSet")
			fLastScriptedEventCompleted = Utility.GetCurrentGameTime()
			bSceneRunning = true
			;Debug.MessageBox("Started DialogueAboutSlaveCollarsQuest")
		endif
		
		if( ! bSceneRunning && GetStageDone(iStage_OpheliaIntroCompleted) && ! bIsOpheliaTeammate && ! bIsJammerTeammate)
			;Debug.MessageBox("Checking for post Ophelia scene: fLastScriptedEventCompleted: " + fLastScriptedEventCompleted + ", CurrentTime: " + Utility.GetCurrentGameTime())
			if( ! DialogueEvent_JammerOpheliaAboutCorvega.IsCompleted())
				if(fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
					EventKeyword_JammerOpheliaAboutCorvega.SendStoryEvent(MainOutpost.GetCurrentLocation())
					RegisterForRemoteEvent(DialogueEvent_JammerOpheliaAboutCorvega, "OnStageSet")
					bSceneRunning = true
					fLastScriptedEventStarted = Utility.GetCurrentGameTime()
					
					;Debug.MessageBox("Started DialogueEvent_JammerOpheliaAboutCorvega")
				else
					;Debug.MessageBox("Cannot Start DialogueEvent_JammerOpheliaAboutCorvega")
				endif
			elseif(OpheliaQuest_HeadlessGunman.IsCompleted() && ! DialogueEvent_OpheliaKillsAbuser.GetStageDone(10))
				if(fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 3)
					EventKeyword_OpheliaKillsAbuser.SendStoryEvent(MainOutpost.GetCurrentLocation())
					RegisterForRemoteEvent(DialogueEvent_OpheliaKillsAbuser, "OnStageSet")
					bSceneRunning = true
					fLastScriptedEventStarted = Utility.GetCurrentGameTime()
					;Debug.MessageBox("Started DialogueEvent_OpheliaKillsAbuser")
				else
					;Debug.MessageBox("Cannot Start DialogueEvent_OpheliaKillsAbuser")
				endif
			elseif(DialogueEvent_OpheliaKillsAbuser.IsCompleted() && ! DialogueEvent_JammerConsolesOphelia.GetStageDone(10))
				if( ! bIsJammerTeammate && ! bIsOpheliaTeammate && fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
					EventKeyword_JammerConsolesOphelia.SendStoryEvent(MainOutpost.GetCurrentLocation())
					RegisterForRemoteEvent(DialogueEvent_JammerConsolesOphelia, "OnStageSet")
					bSceneRunning = true
					fLastScriptedEventStarted = Utility.GetCurrentGameTime()
					;Debug.MessageBox("Started DialogueEvent_JammerConsolesOphelia")
				else
					;Debug.MessageBox("Cannot Start DialogueEvent_JammerConsolesOphelia")
				endif
			elseif(DialogueEvent_JammerConsolesOphelia.GetStageDone(10) && ! DialogueEvent_JammerRepairsTurret.GetStageDone(10))
				if( ! bIsJammerTeammate && ! bIsOpheliaTeammate && fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 2)
					EventKeyword_JammerRepairsTurret.SendStoryEvent(MainOutpost.GetCurrentLocation())
					RegisterForRemoteEvent(DialogueEvent_JammerRepairsTurret, "OnStageSet")
					bSceneRunning = true
					fLastScriptedEventStarted = Utility.GetCurrentGameTime()
					;Debug.MessageBox("Started DialogueEvent_JammerRepairsTurret")
				else
					;Debug.MessageBox("Cannot Start DialogueEvent_JammerRepairsTurret")
				endif
			elseif(MMCQuest_MutantsBestFriend.IsCompleted() && WillieQuest_HallOfTheToiletKing.IsCompleted() && bKennelInMainBase && ! bIsMaulTeammate && ! DialogueEvent_Kennel.GetStageDone(10) && fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 2)
				EventKeyword_Kennel.SendStoryEvent(MainOutpost.GetCurrentLocation())
				RegisterForRemoteEvent(DialogueEvent_Kennel, "OnStageSet")
				bSceneRunning = true
				fLastScriptedEventStarted = Utility.GetCurrentGameTime()
				;Debug.MessageBox("Started DialogueEvent_Kennel")
			elseif(MMCQuest_MechanizedMakeover.IsCompleted() && ! bIsOpheliaTeammate && ! DialogueEvent_PostMechanizedMakeover01.GetStageDone(10) && fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
				EventKeyword_PostMechanizedMakeover01.SendStoryEvent(MainOutpost.GetCurrentLocation())
				RegisterForRemoteEvent(DialogueEvent_PostMechanizedMakeover01, "OnStageSet")
				bSceneRunning = true
				fLastScriptedEventStarted = Utility.GetCurrentGameTime()
				;Debug.MessageBox("Started DialogueEvent_PostMechanizedMakeover01")
			elseif(DialogueEvent_PostMechanizedMakeover01.GetStageDone(10) && ! bIsOpheliaTeammate && ! DialogueEvent_PostMechanizedMakeover02.GetStageDone(10) && fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
				EventKeyword_PostMechanizedMakeover02.SendStoryEvent(MainOutpost.GetCurrentLocation())
				RegisterForRemoteEvent(DialogueEvent_PostMechanizedMakeover02, "OnStageSet")
				bSceneRunning = true
				fLastScriptedEventStarted = Utility.GetCurrentGameTime()
				;Debug.MessageBox("Started DialogueEvent_PostMechanizedMakeover02")
			elseif(DialogueEvent_PostMechanizedMakeover02.GetStageDone(10) && ! bIsOpheliaTeammate && ! bIsJammerTeammate && ! DialogueEvent_PostMechanizedMakeover03.GetStageDone(10) && fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
				EventKeyword_PostMechanizedMakeover03.SendStoryEvent(MainOutpost.GetCurrentLocation())
				RegisterForRemoteEvent(DialogueEvent_PostMechanizedMakeover03, "OnStageSet")
				bSceneRunning = true
				fLastScriptedEventStarted = Utility.GetCurrentGameTime()
				;Debug.MessageBox("Started DialogueEvent_PostMechanizedMakeover03")
			elseif(DialogueEvent_PostMechanizedMakeover03.GetStageDone(10) && ! DialogueEvent_MaulMeetsMsNanny.IsCompleted() && ! bIsMaulTeammate)
				if(fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
					EventKeyword_MaulMeetsMsNanny.SendStoryEvent(MainOutpost.GetCurrentLocation())
					RegisterForRemoteEvent(DialogueEvent_MaulMeetsMsNanny, "OnStageSet")
					bSceneRunning = true
					fLastScriptedEventStarted = Utility.GetCurrentGameTime()
				endif
			elseif(MMCQuest_BurdenToBear.IsCompleted() && ! DialogueEvent_JammerAndTheYaoGuai.IsCompleted() && ! bIsMaulTeammate && ! bIsJammerTeammate && ! bIsOpheliaTeammate && bKennelInMainBase)
				if(fLastScriptedEventCompleted < Utility.GetCurrentGameTime() - 1)
					EventKeyword_JammerAndTheYaoGuai.SendStoryEvent(MainOutpost.GetCurrentLocation())
					RegisterForRemoteEvent(DialogueEvent_JammerAndTheYaoGuai, "OnStageSet")
					bSceneRunning = true
					fLastScriptedEventStarted = Utility.GetCurrentGameTime()
					;Debug.MessageBox("Started EventKeyword_JammerAndTheYaoGuai")
				else
					;Debug.MessageBox("Cannot Start EventKeyword_JammerAndTheYaoGuai")
				endif
			endif
		endif
	endif
	
	
	; Start up any sequences based on current progress
	if( ! bQuestRunning && ! bSceneRunning)
		if( ! GetStageDone(iStage_FirstMinutemenAttackDefeated))
			if(iGangControlled > 4)
				Utility.Wait(10.0)
				
				ForceTriggerAttackOnMainOutpost(MinutemenFactionData)
				
				bQuestRunning = true
			endif
		endif
		
		if( ! bQuestRunning && bHQLoaded)
			if(iGangControlled >= 3 && ! RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_IntroduceSarahDialogueStart))
				bQuestRunning = true
				RaiderLeadersQuest.SetStage(RaiderLeadersQuest.iStage_IntroduceSarah)
			elseif(GetStageDone(iStage_OpheliaAtHQ) && ! bIsJammerTeammate && ! bIsOpheliaTeammate && ! GetStageDone(iStage_OpheliaIntroCompleted))
				OpheliaIntroScene.Start()
				bQuestRunning = true
			elseif(MeetOpheliaQuest.IsCompleted() && GetStageDone(iStage_OpheliaIntroCompleted) && ! bIsJammerTeammate && ! bIsOpheliaTeammate)
				if(OpheliaQuest_WallBuster.IsCompleted() && ! OpheliaQuest_HeadlessGunman.IsCompleted() && iGangControlled >= 5)
					bQuestRunning = true
					OpheliaQuest_HeadlessGunman.Start()
					RegisterForRemoteEvent(OpheliaQuest_HeadlessGunman, "OnStageSet")
				elseif(OpheliaQuest_HeadlessGunman.IsCompleted() && ! OpheliaQuest_BackroadButchery.IsCompleted() && iGangControlled >= 6) ; 4.1.0 - Eliminating these checks as many people who don't capture these think the game is stuck && (TenPinesBluffWorkshop.HasKeyword(OutpostKeyword) || OutpostZimonjaWorkshop.HasKeyword(OutpostKeyword) || TenPinesBluffWorkshop.HasKeyword(VassalKeyword) || OutpostZimonjaWorkshop.HasKeyword(VassalKeyword)))
					bQuestRunning = true
					SetStage(iStage_BackroadButcheryIntroScene)
				elseif(OpheliaQuest_BackroadButchery.IsCompleted() && iGangControlled >= 7 && ! MMCQuest_UnwelcomeGuests.IsCompleted())
					bQuestRunning = true
					MMCQuest_UnwelcomeGuests.Start()
				elseif( ! bIsMaulTeammate && MMCQuest_MutantsBestFriend.IsCompleted() && MMCQuest_MechanizedMakeover.IsCompleted() && iGangControlled >= 8 && ! MMCQuest_NoQuarterForTheWicked.IsCompleted())
					bQuestRunning = true
					MMCQuest_NoQuarterForTheWicked.Start()
					RegisterForRemoteEvent(MMCQuest_NoQuarterForTheWicked, "OnStageSet")
				elseif( ! bIsOpheliaTeammate && MMCQuest_BurdenToBear.IsCompleted() && iGangControlled >= 9 && ! MMC10_Testing123.IsCompleted())
					bQuestRunning = true
					MMC10_Testing123.Start()
				elseif( ! bIsOpheliaTeammate && ! bIsJammerTeammate && ! bIsMaulTeammate && MMC10_Testing123.IsCompleted() && iGangControlled >= 9 && ! MMC11_SolicitingSaugus.IsCompleted())
					bQuestRunning = true
					MMC11_SolicitingSaugus.Start()
				elseif( ! bIsOpheliaTeammate && ! bIsJammerTeammate && ! bIsMaulTeammate && MMC14_DeadForADucat.IsCompleted() && iGangControlled >= 10 && ! MMC15_BottleneckBlues.IsCompleted())
					bQuestRunning = true
					MMC15_BottleneckBlues.Start()
				endif
			else
				if(GetStageDone(iStage_SlaveCollarScenePlayed) && ! bIsJammerTeammate && iGangControlled >= 4)
					bQuestRunning = true
					SetStage(iStage_OpheliaQuestTrigger)
				endif
			endif
		endif
	endif
	
	CheckForSideQuestTriggers()
	bCheckForProgressEventsBlock = false
EndFunction


; TODO- Migrate this to Workshop Framework
Function AssignNonWorkshopNPC(Actor akActorRef, WorkshopObjectScript akWorkshopObject, Bool abSkipCleanup = false)
	if( ! akActorRef as WorkshopNPCScript)
		if(akWorkshopObject as SimSettlements:SimPlot)
			; TODO - Until we solve this issue - let's just block
			SlaveCantBeAssigned.Show()
			
			return
		endif
		
		if(akWorkshopObject.bAllowPlayerAssignment)
			; turn off favor state
			akActorRef.SetDoingFavor(false, false) ; going back to using normal command mode for now
			
			; assign this NPC to me if this is a work object
			if(akWorkshopObject.RequiresActor() || akWorkshopObject.IsBed())
				akWorkshopObject.AssignActor(None) ; Clear previous owner
				
				akActorRef.SayCustom(WorkshopParent.WorkshopParentAssignConfirmTopicType)
				akWorkshopObject.AssignActorOwnership(akActorRef) ; Take advantage of the special function built in to handle assignment directly
				
				WorkshopParent.WorkshopResourceAssignedMessage.Show()
				
				if( ! abSkipCleanup)
					CleanupNonWorkshopNPCOwnership(akActorRef, akWorkshopObject)
				endif
				
				; if food/water/safety are missing, run check if this is that kind of object
				if(akWorkshopObject.IsBed() == false)
					WorkshopScript workshopRef = WorkshopParent.GetWorkshop(akWorkshopObject.workshopID)
					workshopRef.RecalculateResources()
				endif
			endif
			
			akActorRef.EvaluatePackage()
		else
			WorkshopParent.WorkshopResourceNoAssignmentMessage.Show()
		endif
	endif
EndFunction


Function CleanupNonWorkshopNPCOwnership(Actor akActorRef, WorkshopObjectScript akLastAssigned)
	WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(akLastAssigned.workshopID)
	
	Bool bLastAssignedIsBed = akLastAssigned.IsBed()
	SimSettlements:SimPlot asPlot = akLastAssigned as SimSettlements:SimPlot
	Bool bLastAssignedIsResidential = false
	ActorValue MultiResource = None
	Float fTotalResources = 0.0
	Float fMaxResources = 0.0
	if(asPlot)
		if(SimParent.GetBaseType(asPlot.PlotTypeKeyword) == SimParent.ResidentialTypeKeyword)
			bLastAssignedIsResidential = true
		endif
	elseif( ! bLastAssignedIsBed)
		MultiResource = akLastAssigned.GetMultiResourceValue()
		fTotalResources = akLastAssigned.GetValue(MultiResource)
		
		if(MultiResource == SafetyAV)
			fMaxResources = WorkshopParent.MaxDefenseWorkPerSettler
		else
			fMaxResources = WorkshopParent.MaxFoodWorkPerSettler
		endif
	endif
	
	ObjectReference[] OwnedObjects = thisWorkshop.GetWorkshopOwnedObjects(akActorRef)
	
	bool bHasBed = bLastAssignedIsBed || bLastAssignedIsResidential
	bool bHasWork = ! bHasBed && ((asPlot && ! bLastAssignedIsResidential) || ! MultiResource || (MultiResource && fTotalResources >= fMaxResources))
	int i = 0
	while(i < OwnedObjects.Length)
		Bool bUnassign = false
		
		if( ! bHasWork && MultiResource && fTotalResources >= fMaxResources)
			bHasWork = true
		endif
		
		if(OwnedObjects[i] != akLastAssigned)
			WorkshopObjectScript asWorkshopObject = OwnedObjects[i] as WorkshopObjectScript
			SimSettlements:SimPlot thisPlot = OwnedObjects[i] as SimSettlements:SimPlot
			
			if(asWorkshopObject.IsBed() || (thisPlot && SimParent.GetBaseType(thisPlot.PlotTypeKeyword) == SimParent.ResidentialTypeKeyword))
				if(bHasBed)
					bUnassign = true
				else
					bHasBed = true
				endif			
			else
				if(bHasWork)
					bUnassign = true
					;Debug.Trace("Fix Assignment - Already has work, unassigning: " + OwnedObjects[i])
				else
					if(thisPlot)
						bHasWork = true
					else
						ActorValue thisResource = asWorkshopObject.GetMultiResourceValue()
						if(thisResource == None)
							bHasWork = true
						else
							Float fResourceValue = asWorkshopObject.GetValue(thisResource)
							
							if(MultiResource)
								if(thisResource != MultiResource)
									bUnassign = true
									;Debug.Trace("Fix Assignment - Different multiresource (Previous: " + MultiResource + ", This: " + thisResource + "), unassigning: " + OwnedObjects[i])
								else
									if(fTotalResources + fResourceValue > fMaxResources)
										bUnassign = true
										;Debug.Trace("Fix Assignment - Excessive value " + (fTotalResources + fResourceValue) + ", unassigning: " + OwnedObjects[i])
									else
										fTotalResources += fResourceValue
									endif
								endif
							else
								MultiResource = thisResource
								if(MultiResource == SafetyAV)
									fMaxResources = WorkshopParent.MaxDefenseWorkPerSettler
								else
									fMaxResources = WorkshopParent.MaxFoodWorkPerSettler
								endif
								fTotalResources += fResourceValue
							endif
						endif
					endif
				endif
			endif
			
			if(bUnassign)
				asWorkshopObject.AssignActor(None)
			endif
		endif
		
		i += 1
	endWhile	
	
	if(MultiResource != None && fTotalResources <= fMaxResources)
		AssignNonWorkshopNPCToMultiResource(akActorRef, thisWorkshop, MultiResource, fTotalResources)
	endif
EndFunction


; TODO- Migrate this to Workshop Framework
Function AssignNonWorkshopNPCToMultiResource(Actor akActorRef, WorkshopScript akWorkshopRef, ActorValue aValue, Float afCurrentValue = -1.0)
	; Find all unassigned objects of that resource, and assign them to that user
	if(afCurrentValue < 0)
		; First tally how much this actor is assigned to
		ObjectReference[] OwnedObjects = akWorkshopRef.GetWorkshopOwnedObjects(akActorRef)
		
		afCurrentValue = 0
		
		int i = 0
		while(i < OwnedObjects.Length)
			afCurrentValue += OwnedObjects[i].GetValue(aValue)
			
			i += 1
		endWhile
	endif
	
	Float fMaxValue = WorkshopParent.MaxDefenseWorkPerSettler
	if(aValue != SafetyAV)
		fMaxValue = WorkshopParent.MaxFoodWorkPerSettler
	endif
	
	ObjectReference[] ResourceObjects = akWorkshopRef.GetWorkshopResourceObjects(aValue)
	
	WorkshopObjectScript asWorkshopObject
	int i = 0
	while(i < ResourceObjects.Length && afCurrentValue < fMaxValue)
		Float fValue = ResourceObjects[i].GetValue(aValue)
		if(fValue > 0)
			if(ResourceObjects[i].GetActorRefOwner() != akActorRef)
				asWorkshopObject = ResourceObjects[i] as WorkshopObjectScript
				AssignNonWorkshopNPC(akActorRef, asWorkshopObject, abSkipCleanup = true)
				afCurrentValue += fValue
			endif
		endif
		
		i += 1
	endWhile
EndFunction

Int Property iTesting_GangControlledWorkshopCount = -1 Auto Hidden
Int Function CountGangControlledWorkshops(Bool abOutpostsOnly = false) ; 4.0.2 - Cleared
	if(iTesting_GangControlledWorkshopCount > -1)
		return iTesting_GangControlledWorkshopCount
	else
		int iControlled = OutpostManager.CountFactionControlledWorkshops(PlayerGangFaction, abOutpostsOnly)
		
		return iControlled
	endif
EndFunction


Bool Function CheckWornKeywords(WornKeyword[] aCheckWornKeywords) ; 4.0.2 - Cleared
	int i = 0
	while(i < aCheckWornKeywords.Length)
		if(PlayerRef.WornHasKeyword(aCheckWornKeywords[i].CheckKeyword))
			;Debug.Trace(">>>>>>>> Player has keyword equipped " + aCheckWornKeywords[i].CheckKeyword)
			if( ! aCheckWornKeywords[i].bHasKeyword)	
				return false
			elseif( ! aCheckWornKeywords[i].bAllRequired)
				return true
			endif
		else
			if(aCheckWornKeywords[i].bHasKeyword)
				return false
			elseif( ! aCheckWornKeywords[i].bAllRequired)
				return true
			endif
		endif
		
		i += 1
	endWhile
	
	return true
EndFunction

Idle[] Function FilterExecuteIdles(Idle[] aIdleSet) ; 4.0.2 - Cleared
	Idle[] AvailableIdles = new Idle[0]
	
	int i = 0
	while(i < aIdleSet.Length)
		int iRequirementIndex = ExecuteIdleRequirements.FindStruct("PairedKill", aIdleSet[i])
		
		if(iRequirementIndex < 0 || (ExecuteIdleRequirements[iRequirementIndex].bStabWeaponRequired && PlayerRef.WornHasKeyword(AnimsStabWeapon)) || (ExecuteIdleRequirements[iRequirementIndex].bBayonetteRequired && PlayerRef.WornHasKeyword(AnimsBayonet)))
			AvailableIdles.Add(aIdleSet[i])
		endif
		
		i += 1 
	endWhile
	
	return AvailableIdles
EndFunction


Idle[] Function GetExecuteIdles(Actor akTargetRef) ; 4.0.2 - Cleared
	Race TargetRace = akTargetRef.GetRace()
	if((TargetRace != HumanRace && TargetRace != GhoulRace) || akTargetRef.IsChild())
		return None
	endif
	
	; NOTE: The order of these is important for the sake of fallbacks. We're mirroring the config in the animation manager for ActionRightSyncAttack > MeleeRighSyncRoot > MeleeRightSync_KillRoot > MeleeRightSyncKill_HumanRoot
	; Pistol
	if(CheckWornKeywords(WornKeywords_Pistol))
		return FilterExecuteIdles(Execute_Pistol)
	endif
	
	; Rifle
	if(CheckWornKeywords(WornKeywords_Rifle))
		return FilterExecuteIdles(Execute_Rifle)
	endif
	
	; 1HMShort
	if(CheckWornKeywords(WornKeywords_1HMShort))
		return FilterExecuteIdles(Execute_1HMShort)
	endif
	
	; 2HM
	if(CheckWornKeywords(WornKeywords_2HM))
		return FilterExecuteIdles(Execute_2HM)
	endif
	
	; Ripper
	if(CheckWornKeywords(WornKeywords_Ripper))
		return FilterExecuteIdles(Execute_Ripper)
	endif
	
	; DeathclawGauntlet
	if(CheckWornKeywords(WornKeywords_DeathclawGauntlet))
		return FilterExecuteIdles(Execute_DeathclawGauntlet)
	endif
	
	; PowerFist
	if(CheckWornKeywords(WornKeywords_PowerFist))
		return FilterExecuteIdles(Execute_PowerFist)
	endif
	
	; 1HM
	if(CheckWornKeywords(WornKeywords_1HM))
		return FilterExecuteIdles(Execute_1HM)
	endif
	
	if(CheckWornKeywords(WornKeywords_H2H))
		return FilterExecuteIdles(Execute_H2H)
	endif
	
	return None
EndFunction


Function AttemptToExecuteNPC(Actor akActorRef) ; 4.0.2 - Cleared
	if(akActorRef != PlayerRef)
		Float fCurrentHealth = akActorRef.GetValue(Game.GetHealthAV())
		Float fRestore = 10.0
		
		if(fCurrentHealth < 0)
			fRestore += fCurrentHealth * -1
		endif
		
		akActorRef.RestoreValue(Game.GetHealthAV(), fRestore)
		akActorRef.SetEssential(false)
		Bool bThirdPersonExecuted = false
		
		if( ! PlayerRef.HasPerk(InPowerArmorPerk))
			Idle[] ExecuteIdles = GetExecuteIdles(akActorRef)
			
			PlayerRef.SayCustom(PlayerShout)
			Utility.Wait(0.3)
			
			if(ExecuteIdles != None)
				if(PlayerRef.GetAnimationVariableBool("IsFirstPerson"))
					Game.ForceThirdPerson()
				endIf
				
				Utility.Wait(0.25)
				
				if( ! PlayerRef.IsWeaponDrawn())
					PlayerRef.DrawWeapon()
				endif
				
				Utility.Wait(0.5)
				
				bThirdPersonExecuted = PlayerRef.PlayIdleWithTarget(ExecuteIdles[Utility.RandomInt(0, ExecuteIdles.Length - 1)], akActorRef)
				
				if( ! bThirdPersonExecuted)
					; Try again
					bThirdPersonExecuted = PlayerRef.PlayIdleWithTarget(ExecuteIdles[Utility.RandomInt(0, ExecuteIdles.Length - 1)], akActorRef)
				endif
			endif
			
			if( ! bThirdPersonExecuted)
				bThirdPersonExecuted = PlayerRef.PlayIdleWithTarget(NeckBreakIdle, akActorRef)
			endif
		endif
		
		if( ! bThirdPersonExecuted)
			if( ! PlayerRef.GetAnimationVariableBool("IsFirstPerson"))
				Game.ForceFirstPerson()
			endif
			
			Utility.Wait(0.2)
			
			if( ! PlayerRef.IsWeaponDrawn())
				PlayerRef.DrawWeapon()
			endif
			
			if(PlayerRef.GetEquippedWeapon().GetAmmo() != None)
				PlayerRef.PlayIdle(MeleeGunAttackIdle)
			else
				PlayerRef.PlayIdle(MeleeAttackIdle)
			endif
			
			Utility.Wait(1.5) ; The swing will most likely kill them, so delay the KillEssential 
		endif
		
		akActorRef.KillEssential(PlayerRef)
	endif
EndFunction


Bool Function CanCaptureAnimal(Actor akActorRef)
	SimSettlements:FactionUnitData thisUnitData = OutpostManager.GetFactionUnitData(akActorRef, SS_RaiderGangControlData)
	
	if( ! thisUnitData || thisUnitData == None)
		ActorBase BaseActorForm = akActorRef.GetActorBase()
		ActorBase LeveledActorForm = akActorRef.GetLeveledActorBase()
		
		int i = 0
		while(i < AnimalUnitMaps.Length && thisUnitData == None)
			if((AnimalUnitMaps[i].MatchingRace && LeveledActorForm.GetRace() == AnimalUnitMaps[i].MatchingRace) || (AnimalUnitMaps[i].MatchingUnits && AnimalUnitMaps[i].MatchingUnits.HasForm(BaseActorForm)))
				thisUnitData = AnimalUnitMaps[i].UnitData
			endif
			
			i += 1
		endWhile
		
		if( ! thisUnitData || thisUnitData == None)
			return false
		endif
	endif
	
	return SoldierManager.CanRecruitSpecialUnit(thisUnitData, MainOutpost)
EndFunction


Function AttemptToCaptureAnimal(Actor akActorRef)
	if(PlayerRef.GetItemCount(AnimalCollar) < 1)
		OutOfAnimalCollars.Show()
	else
		Bool bSendAlarm = true
		if(akActorRef.GetValue(HoldUpAV) > 0 || akActorRef.HasKeyword(AnimalFeedingKeyword))
			bSendAlarm = false
		endif
		
		if(CanCaptureAnimal(akActorRef))
			PlayerRef.RemoveItem(AnimalCollar)
			
			CaptureAnimal(akActorRef, abPlayerInitiatedManually = true)	
			
			if(bSendAlarm)
				; Player didn't pacify or feed the creature first
				; Send an assault alarm and detection event so nearby actors can react. Then stop combat on victim actor.
				akActorRef.CreateDetectionEvent(PlayerRef, 100)
				akActorRef.SendAssaultAlarm()
				akActorRef.StopCombat()
			endif
		else
			akActorRef.StartCombat(PlayerRef)
		endif
		
		akActorRef.EvaluatePackage()
	endif
EndFunction


Function CaptureAnimal(Actor akActorRef, Bool abPlayerInitiatedManually = false)
	if(abPlayerInitiatedManually)
		CapturedAnimalSuccess.Show()
	endif
	
	akActorRef.StopCombat()
	
	; Stop companion combat
	Actor[] Companions = Game.GetPlayerFollowers()
	int i = 0
	while(i < Companions.Length)
		Companions[i].StopCombat()
		
		i += 1
	endWhile
	
	if(MMCQuest_MutantsBestFriend.IsRunning() && ! MMCQuest_MutantsBestFriend.IsCompleted())
		MMCQuest_MutantsBestFriend.CaptureDog(akActorRef)
		return
	endif
	
	SimSettlements:FactionUnitData thisFactionUnit = None	
	ActorBase BaseActorForm = akActorRef.GetActorBase()
	ActorBase LeveledActorForm = akActorRef.GetLeveledActorBase()
	
	i = 0
	while(i < AnimalUnitMaps.Length && thisFactionUnit == None)
		if((AnimalUnitMaps[i].MatchingRace && LeveledActorForm.GetRace() == AnimalUnitMaps[i].MatchingRace) || (AnimalUnitMaps[i].MatchingUnits && AnimalUnitMaps[i].MatchingUnits.HasForm(BaseActorForm)))
			thisFactionUnit = AnimalUnitMaps[i].UnitData
		endif
		
		i += 1
	endWhile
	
	Bool bRespectCharisma = thisFactionUnit.bRequiresBed
	Location RequestedLocation = None
	
	if(abPlayerInitiatedManually)
		RequestedLocation = SoldierManager.AddActorToOutpostPlayerChoice(akActorRef, bRespectCharisma, abAutoAddToSettlement = false)
	endif
	
	WorkshopScript kTargetWorkshop = MainOutpost
	if(RequestedLocation != None)
		kTargetWorkshop = WorkshopParent.GetWorkshopFromLocation(RequestedLocation)
		
		if( ! kTargetWorkshop)
			kTargetWorkshop = MainOutpost
		endif
	endif
	
	RegisterForRemoteEvent(akActorRef, "OnUnload")
	VirtualCollaredAnimalStamp.ApplyToRef(akActorRef)
	; Make them walk towards the settlement
	akActorRef.SetLinkedRef(kTargetWorkshop, WorkshopLinkHome)
	SoldierManager.TryToRecruitSpecialUnit(SS_RaiderGangControlData, thisFactionUnit, kTargetWorkshop)
EndFunction


Function AttemptToEnslaveNPC(Actor akActorRef) ; 4.0.2 - Cleared
	if(akActorRef.IsInFaction(PlayerGangFaction))
		return
	endif
	
	; Check if in NukaWorld Can Be Shock Collared Faction
	if(Game.IsPluginInstalled("DLCNukaWorld.esm"))
		ScriptObject InterfaceScript = CastAs("SimSettlements:NukaWorldInterface")
		if(InterfaceScript)
			Faction ShockCollarFaction = Game.GetFormFromFile(0x00032AE0, "DLCNukaWorld.esm") as Faction
			
			if(akActorRef.IsInFaction(ShockCollarFaction))
				Var[] kArgs = new Var[1]
				kArgs[0] = akActorRef
				
				InterfaceScript.CallFunction("TriggerNukaWorldShockCollar", kArgs)
				
				return
			endif
		endif
	endif
	
	if(PlayerRef.GetItemCount(SlaveCollar) < 1 && PlayerRef.GetItemCount(HECollarForm) < 1)
		OutOfSlaveCollars.Show()
	else
		EnslaveSound.Play(akActorRef)
		Bool bSendAlarm = false
		if( ! (akActorRef as WorkshopNPCScript))
			bSendAlarm = true
		else
			WorkshopScript thisWorkshop = akActorRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
			
			if(thisWorkshop)
				int iWorkshopID = thisWorkshop.GetWorkshopID()
				if((AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).VassalToFaction != PlayerGangFaction && (AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ControllingFaction != PlayerGangFaction)
					bSendAlarm = true
				endif
			else
				bSendAlarm = true
			endif
		endif
		
		EnslaveNPC(akActorRef, abPlayerInitiatedManually = true)	
		
		if(PlayerRef.GetItemCount(SlaveCollar) >= 1)
			akActorRef.EquipItem(SlaveCollar, true)
			PlayerRef.RemoveItem(SlaveCollar)
		else
			akActorRef.EquipItem(HECollarForm, true)
			PlayerRef.RemoveItem(HECollarForm)
		endif
						
		akActorRef.PlayIdle(PanicIdle)	
		
		; Stop companion combat so they don't kill the NPC
		Actor[] Companions = Game.GetPlayerFollowers()
		int i = 0
		while(i < Companions.Length)
			Companions[i].StopCombat()
			
			i += 1
		endWhile
		
		if(bSendAlarm)
			; Player is snagging someone out in the world or in an unowned workshop
			; Send an assault alarm and detection event so nearby actors can react. Then stop combat on victim actor.
			akActorRef.CreateDetectionEvent(PlayerRef, 100)
			akActorRef.SendAssaultAlarm()
			akActorRef.StopCombat()
		endif
			
		
		akActorRef.EvaluatePackage()	
	endif
EndFunction

Function EnslaveNPC(Actor akActorRef, Bool abPlayerInitiatedManually = false) ; 4.0.2 - Cleared
	if(akActorRef.IsDead())
		return
	endif	
	
	Race thisRace = akActorRef.GetRace()
	if(thisRace != HumanRace && thisRace != GhoulRace)
		return
	endif
	
	; Kick out of Power Armor (exception for Danse)
	if(akActorRef.GetActorBase() != DanseForm && akActorRef.IsInPowerArmor())
		akActorRef.SwitchToPowerArmor(None)
	endif
	
	; Remove all weapons and ammo
	ObjectReference kTargetContainer = akActorRef.GetLinkedRef(WorkshopItemKeyword)
	Bool bShouldOfferSendOption = false
	Outfit SlaveOutfit = EnslavedOutfit
	
	if(abPlayerInitiatedManually || ( ! kTargetContainer && (akActorRef as WorkshopNPCScript) && (akActorRef as WorkshopNPCScript).GetWorkshopID() > 0))
		kTargetContainer = PlayerRef
	endif
	
	akActorRef.RemoveItem(TakeAwayFromEnslavedList, -1, akOtherContainer = kTargetContainer)
	
	if(abPlayerInitiatedManually)
		int iOutposts = CountGangControlledWorkshops(abOutpostsOnly = true)
			
		if(iOutposts > 0)
			bShouldOfferSendOption = true
		endif
	else
		; Apply outfit
		akActorRef.SetOutfit(EnslavedOutfit)
	endif
	
	; SetOutfit re-adds a weapon and some ammo to inventory - so remove them into the ether since we already handed the original stuff to the player/workbench
	akActorRef.RemoveItem(WeaponTypeKeyword, -1)
	akActorRef.RemoveItem(AmmoTypeKeyword, -1)
	
	; Apply alias with keyword and AI package
	if(akActorRef.GetLeveledActorBase().IsUnique())
		OutpostManager.CaptiveNoNameAlias.RemoveFromRef(akActorRef)
		StampEnslavedNoName.ApplyToRef(akActorRef)
	else
		OutpostManager.CaptiveNameAlias.RemoveFromRef(akActorRef)
		StampEnslaved.ApplyToRef(akActorRef)
	endif
	
	akActorRef.SetCanDoCommand(true)

	if(bShouldOfferSendOption)
		Utility.Wait(1.0)
		
		Location RequestedLocation = SoldierManager.AddActorToOutpostPlayerChoice(akActorRef, false, abAutoAddToSettlement = (akActorRef as WorkshopNPCScript))
		
		if(RequestedLocation && ! akActorRef as WorkshopNPCScript)
			; Manually configure this NPC to be controllable
			WorkshopScript kTargetWorkshop = WorkshopParent.GetWorkshopFromLocation(RequestedLocation)
			WorkshopParent.AssignHomeMarkerToActor(akActorRef, kTargetWorkshop)
			kTargetWorkshop.SetValue(HasSlaves, 1.0)
			RegisterForRemoteEvent(akActorRef, "OnCommandModeGiveCommand")
			akActorRef.AddToFaction(REIgnoreForCleanup)
			akActorRef.AddKeyword(WorkshopParent.WorkshopAllowCommand)
			akActorRef.AddKeyword(WorkshopParent.WorkshopAllowMove)
			akActorRef.SetLinkedRef(kTargetWorkshop, WorkshopItemKeyword)			
			akActorRef.ClearFromOldLocations()
			akActorRef.SetPersistLoc(RequestedLocation)
			
			akActorRef.EvaluatePackage()
			
			Var[] kArgs = new Var[0]
			kArgs.Add(akActorRef)
			kArgs.Add(kTargetWorkshop)
			
			SendCustomEvent("NonWorkshopNPCEnslaved", kArgs)
		endif
	endif
EndFunction


Function FreeEnslavedNPC(Actor akActorRef) ; 4.0.2 - Cleared
	; Clear enslaved alias
	StampEnslaved.RemoveFromRef(akActorRef)
	
	; Unequip the collar
	akActorRef.UnequipItem(SlaveCollar)
	
	if( ! akActorRef as WorkshopNPCScript)
		UnregisterForRemoteEvent(akActorRef, "OnCommandModeGiveCommand")
		akActorRef.SetLinkedRef(None, WorkshopLinkHome)
		akActorRef.SetLinkedRef(None, WorkshopItemKeyword)
		akActorRef.RemoveKeyword(WorkshopParent.WorkshopAllowCommand)
		akActorRef.RemoveKeyword(WorkshopParent.WorkshopAllowMove)
		akActorRef.ClearFromOldLocations()
		akActorRef.SetPersistLoc(None)
		
		akActorRef.EvaluatePackage()
	endif
	
	if( ! akActorRef.IsInFaction(HasBeenCompanionFaction))
		akActorRef.SetCanDoCommand(false)
	endif
EndFunction


Function DetonateSlaveCollar(Actor akActorRef) ; 4.0.2 - Cleared
	if( ! akActorRef.HasKeyword(PreventCollarTrigger))
		int iDetonatorSound = DetonatorPushSFX.Play(PlayerRef)
		Utility.Wait(0.8)
		DetonatorFireSFX.Play(PlayerRef)
		Utility.Wait(0.3)
		akActorRef.RemoveFromAllFactions()
		akActorRef.Kill(PlayerRef)
	endif
EndFunction


Function UpdateAliases() ; 4.0.2 - Cleared
	if(iLastStageSet == iStage_Initial)
		; Setup aliases for the first time
	endif
	
	; Release unneeded aliases based on stage
EndFunction


Function ConfigureObjectives(Bool bSimpleSwap = false) ; 4.0.2 - Cleared
	Bool bSimple = false
	if(Settings_SimpleObjectives.GetValue() == 1)
		bSimple = true
	endif
	
	if(bSimpleSwap) 
		; Player changed the SimpleObjective setting, so we need to swap all of the objectives
		; SetObjectiveDisplayed false on all hard and simple objectives, the checks after this block will turn on the appropriate ones
	endif
	
	if(iLastStageSet == iStage_JammerYelledToPlayer)
		SetObjectiveDisplayed(iObjective_TalkToJammer, true)
	elseif(iLastStageSet == iStage_PlayerHasJammersRequest)
		SetObjectiveCompleted(iObjective_TalkToJammer)
		SetObjectiveDisplayed(iObjective_EliminateRaiders, true)
		SetObjectiveDisplayed(iObjective_KillMuseumCivilians, true)
	elseif(iLastStageSet == iStage_PlayerHasKilledMuseumRaiders)
		if(GetStageDone(iStage_PlayerHasJammersRequest))
			SetObjectiveCompleted(iObjective_EliminateRaiders)
			SetObjectiveDisplayed(iObjective_ReturnToUnnamedRaider, true)
		endif
	elseif(iLastStageSet == iStage_PlayerHasKilledMuseumCivilians)
		SetObjectiveCompleted(iObjective_KillMuseumCivilians)
		
		; Hide the talk to preston objective
		Min00.SetObjectiveFailed(86, true)
	elseif(iLastStageSet == iStage_PlayerReturnsToJammer)
		if(PrestonAlias.GetActorReference().IsDead())
			Min00.SetObjectiveFailed(86, true)
		endif
		
		SetObjectiveDisplayed(iObjective_KillMuseumCivilians, false)
	elseif(iLastStageSet == iStage_PlayerHasWaldenPondObjective)
		JammerQuest_ThoreauCleaning.Start()
		JammerQuest_ThoreauCleaning.SetObjectiveDisplayed(iObjectiveRemote_WaldenPondGang, true)
	elseif(iLastStageSet == iStage_WaldenPondCleared)
		JammerQuest_ThoreauCleaning.SetObjectiveCompleted(iObjectiveRemote_WaldenPondGang)
		JammerQuest_ThoreauCleaning.SetObjectiveDisplayed(iObjectiveRemote_WaldenPondReportBack, true)
	elseif(iLastStageSet == iStage_WaldenPondTurnedIn)
		JammerQuest_ThoreauCleaning.SetObjectiveCompleted(iObjectiveRemote_WaldenPondReportBack)
	elseif(iLastStageSet == iStage_PlayerHasSuperDuperObjective)
		JammerQuest_ShowMeTheGoods.Start()
		JammerQuest_ShowMeTheGoods.SetObjectiveDisplayed(iObjectiveRemote_SuperDuperStash, true)
	elseif(iLastStageSet == iStage_StashAcquired)
		JammerQuest_ShowMeTheGoods.SetObjectiveCompleted(iObjectiveRemote_SuperDuperStash)
		JammerQuest_ShowMeTheGoods.SetObjectiveDisplayed(iObjectiveRemote_SuperDuperReportBack, true)
	
	elseif(iLastStageSet == iStage_StashTurnedIn)
		JammerQuest_ShowMeTheGoods.SetObjectiveCompleted(iObjectiveRemote_SuperDuperReportBack)
	elseif(iLastStageSet == iStage_PlayerAgreesToKillleaders)
		JammerQuest_KillJared.Start()
		JammerQuest_KillJared.SetObjectiveDisplayed(iObjectiveRemote_KillJared)
	elseif(iLastStageSet == iStage_PlayerKilledJared)
		if(JammerQuest_KillJared.IsObjectiveDisplayed(iObjectiveRemote_KillJared))
			JammerQuest_KillJared.SetObjectiveCompleted(iObjectiveRemote_KillJared)
			JammerQuest_KillJared.SetObjectiveDisplayed(iObjectiveRemote_KillJaredReportBack, true, true)
		endif
	elseif(iLastStageSet == iStage_PlayerTurnedInJaredKill)
		JammerQuest_KillJared.SetObjectiveCompleted(iObjectiveRemote_KillJared)	; For some players this seems to not get marked correctly in previous stage after the actual kill
		JammerQuest_KillJared.SetObjectiveDisplayed(iObjectiveRemote_KillJaredReportBack, false)
	elseif(iLastStageSet == iStage_PlayerMissionToKillRedTourette)
		JammerQuest_KillRedTourette.Start()
		JammerQuest_KillRedTourette.SetObjectiveDisplayed(iObjectiveRemote_KillRed)
	elseif(iLastStageSet == iStage_PlayerKilledRedTourette)
		if(JammerQuest_KillRedTourette.IsObjectiveDisplayed(iObjectiveRemote_KillRed))
			JammerQuest_KillRedTourette.SetObjectiveCompleted(iObjectiveRemote_KillRed)
			JammerQuest_KillRedTourette.SetObjectiveDisplayed(iObjectiveRemote_KillRedReportBack, true, true)
		endif
	elseif(iLastStageSet == iStage_PlayerTurnedInRedTouretteKill)
		JammerQuest_KillRedTourette.SetObjectiveCompleted(iObjectiveRemote_KillRed)	; For some players this seems to not get marked  in the previous stage after the actual kill
		JammerQuest_KillRedTourette.SetObjectiveDisplayed(iObjectiveRemote_KillRedReportBack, false)
	elseif(iLastStageSet == iStage_PlayerMissionToKillTowerTom)
		JammerQuest_KillTowerTom.Start()
		JammerQuest_KillTowerTom.SetObjectiveDisplayed(iObjectiveRemote_KillTom)
	elseif(iLastStageSet == iStage_PlayerKilledTowerTom)
		if(JammerQuest_KillTowerTom.IsObjectiveDisplayed(iObjectiveRemote_KillTom))
			JammerQuest_KillTowerTom.SetObjectiveCompleted(iObjectiveRemote_KillTom)
			JammerQuest_KillTowerTom.SetObjectiveDisplayed(iObjectiveRemote_KillTomReportBack, true, true)
		endif
	elseif(iLastStageSet == iStage_PlayerTurnedInTowerTomKill)
		JammerQuest_KillTowerTom.SetObjectiveCompleted(iObjectiveRemote_KillTom)	; For some players this seems to not get marked  in the previous stage after the actual kill
		JammerQuest_KillTowerTom.SetObjectiveDisplayed(iObjectiveRemote_KillTomReportBack, false)
	elseif(iLastStageSet == iStage_PlayerChoseFirstTargetSettlement)
		; Assume the player is doing our quest line, so we'll let these pop up during that
			; TODO: Follow this pattern with all explanations - ie. ensure there's a way for them to pop up for all factions, and then tag those as already shown at this stage in Jammer's questline, so they aren't shown twice
		ResourceManager.bExplanationShown_Wages = true
		ResourceManager.bExplanationShown_Rations = true
		ResourceManager.bExplanationShown_Equipment = true
	elseif(iLastStageSet == iStage_PlayerConqueredFirstSettlement)
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_Outposts.Show()
		
		SetObjectiveDisplayed(iObjective_ReturnToJammer, true, true)
	elseif(iLastStageSet == iStage_PlayerTurnedInFirstConquest)
		SetObjectiveDisplayed(iObjective_ReturnToJammer, false)
	elseif(iLastStageSet == iStage_PlayerSetupFirstVassalSettlement)
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_Vassals.Show()
		
		if(MainOutpost == None) ; This should never happen
			int i = 0
			WorkshopScript[] Workshops = WorkshopParent.Workshops
			while(i < Workshops.Length && MainOutpost == None)
				if(Workshops[i].HasKeyword(OutpostKeyword))
					MainOutpost = Workshops[i]
				endif
				
				i += 1
			endWhile
		endif
		
		SetObjectiveDisplayed(iObjective_ReturnToJammer, true, true)
	elseif(iLastStageSet == iStage_PlayerTurnedInFirstVassal)
		SetObjectiveDisplayed(iObjective_ReturnToJammer, false)
	elseif(iLastStageSet == iStage_FlagPresented)
		CompleteQuest()
	elseif(iLastStageSet == iStage_UnlockRaiderFarms)
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_RaiderFarms.Show()
		Unlock_RaiderFarms.SetValue(1.0)
		int i = 0 
		while(i < RaiderFarmBuildingPlans.GetSize())
			Agricultural3x3BuildingPlans.AddForm(RaiderFarmBuildingPlans.GetAt(i))
			DefaultAgricultural3x3BuildingPlans.AddForm(RaiderFarmBuildingPlans.GetAt(i))
			
			i += 1
		endWhile
		
		SimParent.ChangePlotTypeAvailability("AgriculturalSize3x3", true) ; In case the player didn't have any other 3x3 plans up to this point
	elseif(iLastStageSet == iStage_ExplainEnslavement)
		EnslavementExplanation01.Show()
		EnslavementExplanation02.Show()
	elseif(iLastStageSet == iStage_ExplainTeardown)
		TearDownExplanation01.Show()
	elseif(iLastStageSet == iStage_ExplainRanks)
		SetStage(iStage_UnlockRanks)
	elseif(iLastStageSet == iStage_UnlockSlaveCollars)
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		PlayerRef.AddPerk(SlaverPerk)
		Unlock_SlaveCollars.SetValue(1.0)
		UnlockMessage_SlaveCollars.Show()	
		
		RegisterForMenuOpenCloseEvent("CookingMenu")
	elseif(iLastStageSet == iStage_UnlockKingpin)
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		PlayerRef.AddPerk(KingpinPerk)
		UnlockMessage_Kingpin.Show()
	elseif(iLastStageSet == iStage_UnlockEyeInTheSky)
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		PlayerRef.AddPerk(EyeInTheSkyPerk)
		UnlockMessage_EyeInTheSky.Show()
	elseif(iLastStageSet == iStage_UnlockWarBears) ; TODO: How did all of these unlocks end up under objectives????
		Utility.Wait(0.5)
		RaiderUnlockSound.Play(PlayerRef)
		Unlock_WarBears.SetValue(1.0)
		UnlockMessage_WarBears.Show()
	elseif(iLastStageSet == iStage_UnlockScouting)
		if(Unlock_Scouting.GetValue() == 0)
			Utility.Wait(0.5)
			RaiderUnlockSound.Play(PlayerRef)
			Unlock_Scouting.SetValue(1.0)
			UnlockMessage_Scouting.Show()
		endif
	elseif(iLastStageSet == iStage_UnlockExecutioner)
		; Give player Executioner perk and explain it
		RaiderUnlockSound.Play(PlayerRef)
		PlayerRef.AddPerk(ExecutionerPerk)
		UnlockMessage_Executioner.Show()
	elseif(iLastStageSet == iStage_UnlockWallBusters)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_WallBusters.Show()
	elseif(iLastStageSet == iStage_UnlockHESlaveCollars)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_HESlaveCollars.Show()		
	elseif(iLastStageSet == iStage_UnlockRanks)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_Ranks.Show()
	elseif(iLastStageSet == iStage_UnlockFieldSurgeon)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_FieldSurgeon.Show()
	elseif(iLastStageSet == iStage_PlayerTaughtAboutWarPlannersDesk)
		RaiderUnlockSound.Play(PlayerRef)
		UnlockMessage_WarPlannersDesk.Show()
		
		SetObjectiveDisplayed(iObjective_BuildWarPlannersDesk)
		
		if(HasWarPlannersDesk(MainOutpost))
			SetStage(iStage_PlayerBuiltWarPlannersDesk)
		endif
	elseif(iLastStageSet == iStage_PlayerBuiltWarPlannersDesk)
		SetObjectiveCompleted(iObjective_BuildWarPlannersDesk)
	elseif(iLastStageSet == iStage_JammerDead)
		FailAllJammerQuests()
		
		gJammerDead.SetValue(1.0)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID) ; 4.0.2 - Cleared
	; Do non-objective related stage handling here
	if(auiStageID == iStage_Initial) ; Setup		
		PlayerRef.AddToFaction(PlayerGangFaction)
		
		Actor kJammerRef = JammerAlias.GetRef() as Actor
		HideJammersNameAlias.ForceRefTo(kJammerRef)
			
		if(MuseumLocation.IsCleared() || MQ102.GetStageDone(iStageRemote_RaidersDead) || MQ102.GetStageDone(iStageRemote_SpokeWithPresonInMuseum)) ; Player already defeated raiders - move NPC to secondary location
			SetStage(iStage_PlayerHasKilledMuseumRaiders)
		else
			RegisterForRemoteEvent(Min00, "OnStageSet") ; 4.0.1
			RegisterForRemoteEvent(MQ102, "OnStageSet")
			RegisterForRemoteEvent(MuseumLocation, "OnLocationCleared")
			PlaceOnRoof()
		endif
	elseif(auiStageID == iStage_PlayerInRange)		
		; Don't do this if the player's first approach is after killing the raiders
		if( ! GetStageDone(iStage_PlayerHasKilledMuseumRaiders))
			PlaceOnRoof()
			
			Scene_BeckonPlayer.Start()
		elseif( ! GetStageDone(iStage_PlayerKnowsJammersName))
			; Instead, just double check that he's in the backyard
			PlaceInYard()
		endif
	elseif(auiStageID == iStage_PlayerInRangeToSpeak)
		if( ! GetStageDone(iStage_PlayerHasKilledMuseumRaiders))
			PlayerRef.AddToFaction(RaiderFaction)
			Actor kJammerRef = JammerAlias.GetRef() as Actor
			Game.StartDialogueCameraOrCenterOnTarget(kJammerRef)
			
			RegisterForDistanceGreaterThanEvent(PlayerRef, kJammerRef, 2000.0)
		elseif( ! GetStageDone(iStage_PlayerKnowsJammersName))
			PlaceInYard()
		endif
	elseif(auiStageID == iStage_PlayerHasJammersRequest)
		PlayerRef.RemoveFromFaction(RaiderFaction)
	elseif(auiStageID == iStage_PlayerHasKilledMuseumRaiders)		
		PlayerRef.RemoveFromFaction(RaiderFaction) ; In case player dodged trigger to give them jammer's request
		PlaceInYard()
	elseif(auiStageID == iStage_PlayerHasKilledMuseumCivilians)
		DN092.SetStage(60) ; This will allow the deathclaw event
	elseif(auiStageID == iStage_PlayerReturnsToJammer)
		if(IsObjectiveDisplayed(iObjective_ReturnToUnnamedRaider))
			SetObjectiveCompleted(iObjective_ReturnToUnnamedRaider)
			
			ClearPrestonGangKillable()
		endif
	elseif(auiStageID == iStage_PlayerKnowsJammersName)
		Actor kJammerRef = JammerAlias.GetRef() as Actor
		HideJammersNameAlias.Clear()
		SetObjectiveDisplayed(iObjective_HelpJammer)
	elseif(auiStageID == iStage_StartDrumlinDinerQuest)
		JammerQuest_DrumlinDiner.Start()
		JammerQuest_DrumlinDiner.bPlayerReceivedQuestFromJammer = true
	elseif(auiStageID == iStage_CompletedDrumlinDinerQuest)
		JammerQuest_DrumlinDiner.SetStage(1000)
		JammerQuest_BetterLivingThroughCooking.Start()
		JammerQuest_BetterLivingThroughCooking.bPlayerReceivedQuestFromJammer = true
	elseif(auiStageID == iStage_FailedDrumlinDinerQuest)
		JammerQuest_DrumlinDiner.SetStage(900)
	elseif(auiStageID == iStage_PlayerHasWaldenPondObjective)
		if(WaldenPondLocation.IsCleared())
			SetStage(iStage_WaldenPondCleared)
		else
			RegisterForRemoteEvent(WaldenPondLocation, "OnLocationCleared")
		endif
	elseif(auiStageID == iStage_WaldenPondTurnedIn)
		JammerQuest_ThoreauCleaning.CompleteQuest()
		JammerQuest_ThoreauCleaning.Stop()
		PlayerRef.AddItem(Reward_WaldenPond)
	elseif(auiStageID == iStage_PlayerHasSuperDuperObjective)
		ObjectReference kStashRef = StashAlias.GetRef()
		kStashRef.Enable()
		RegisterForRemoteEvent(JammerQuest_ShowMeTheGoods, "OnStageSet")
	elseif(auiStageID == iStage_StashTurnedIn)
		PlayerRef.RemoveItem(JammersStash)
		JammerQuest_ShowMeTheGoods.CompleteQuest()
		JammerQuest_ShowMeTheGoods.Stop()
		PlayerRef.AddItem(Reward_ShowMeTheGoods)
		
		; Begin the recruitment loop of getting more members each day
		StartRecruitmentTimer()
	elseif(auiStageID == iStage_PlayerAgreesToKillleaders)
		Location Corvega = CorvegaAlias.GetLocation()
		
		Actor kJaredRef = JaredAlias.GetRef() as Actor
		if(Corvega.IsCleared() || (kJaredRef && kJaredRef.IsDead()))
			if( ! GetStageDone(iStage_PlayerKilledJared))
				SetStage(iStage_PlayerKilledJared)
			else
				iLastStageSet = iStage_PlayerKilledJared
				ConfigureObjectives()
				HandleStageChanges(iStage_PlayerKilledJared, 0)
			endif
		endif
	elseif(auiStageID == iStage_PlayerKilledJared)
		if(GetStageDone(iStage_PlayerAgreesToKillleaders))
			SetStage(iStage_FirstGangMembersRecruited)
		endif
	elseif(auiStageID == iStage_FirstGangMembersRecruited)
		RecruitGangMembers(5)
	elseif(auiStageID == iStage_PlayerTurnedInJaredKill)
		JammerQuest_KillJared.CompleteQuest()
		JammerQuest_KillJared.Stop()
	elseif(auiStageID == iStage_PlayerMissionToKillRedTourette)
		Location FederalRationStockpile = FederalRationStockpileAlias.GetLocation()
		
		Actor kRedTouretteRef = RedTouretteAlias.GetRef() as Actor
		if(FederalRationStockpile.IsCleared() || (kRedTouretteRef && kRedTouretteRef.IsDead()))
			if( ! GetStageDone(iStage_PlayerKilledRedTourette))
				SetStage(iStage_PlayerKilledRedTourette)
			else
				iLastStageSet = iStage_PlayerKilledRedTourette
				ConfigureObjectives()
				HandleStageChanges(iStage_PlayerKilledRedTourette, 0)
			endif
		endif
	elseif(auiStageID == iStage_JammerGivesWillieQuest)
		WillieQuest_AWeaponForWillie.Start()
		WillieQuest_AWeaponForWillie.bPlayerReceivedQuestFromJammer = true
	elseif(auiStageID == iStage_PlayerKilledRedTourette)
		if(GetStageDone(iStage_PlayerAgreesToKillleaders))
			SetStage(iStage_SecondGangMembersRecruited)
		endif
	elseif(auiStageID == iStage_SecondGangMembersRecruited)
		RecruitGangMembers(5)
	elseif(auiStageID == iStage_PlayerTurnedInRedTouretteKill)
		JammerQuest_KillRedTourette.CompleteQuest()
		JammerQuest_KillRedTourette.Stop()
	elseif(auiStageID == iStage_PlayerMissionToKillTowerTom)
		Location BeantownBrewery = BeantownBreweryAlias.GetLocation()
		
		Actor kTowerTomRef = TowerTomAlias.GetRef() as Actor
		if(BeantownBrewery.IsCleared() || (kTowerTomRef && kTowerTomRef.IsDead()))
			if( ! GetStageDone(iStage_PlayerKilledTowerTom))
				SetStage(iStage_PlayerKilledTowerTom)
			else
				iLastStageSet = iStage_PlayerKilledTowerTom
				ConfigureObjectives()
				HandleStageChanges(iStage_PlayerKilledTowerTom, 0)
			endif
		endif
	elseif(auiStageID == iStage_PlayerKilledTowerTom)
		if(GetStageDone(iStage_PlayerAgreesToKillleaders))
			SetStage(iStage_ThirdGangMembersRecruited)
		endif
	elseif(auiStageID == iStage_ThirdGangMembersRecruited)
		RecruitGangMembers(5)
	elseif(auiStageID == iStage_PlayerTurnedInTowerTomKill)
		JammerQuest_KillTowerTom.CompleteQuest()
		JammerQuest_KillTowerTom.Stop()
	elseif(auiStageID == iStage_PlayerConqueredFirstSettlement)	
		; Prevent raids from starting until after our scripted Gunner attack 
		OutpostManager.CancelTimerGameTime(OutpostManager.iTimerID_Attacks)
		
		Unlock_JammerLeader.SetValue(1.0)
		
		if( ! MainOutpost && CountGangControlledWorkshops(abOutpostsOnly = true) > 0)
			int i = 0
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
			
			if(thisFactionDataStore)
				if(thisFactionDataStore.MainOutpost)
					MainOutpost = thisFactionDataStore.MainOutpost
				else
					MainOutpost = thisFactionDataStore.Outposts[0]
				endif
			endif
		endif
		
		CityPlanManager.HandleLeaderAssignment(JammerLeaderCard, MainOutpost.GetWorkshopID())
		
		RegisterForRemoteEvent(JammerAlias.GetActorReference(), "OnWorkshopNPCTransfer")
		
		; Transfer our resources into the general recruitment system
		if(iRecruitmentResources > 0)
			SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
			
			thisFactionDataStore.iRecruitmentResources = iRecruitmentResources
		endif
		
		; Unlock Jammer's building plan silently
		DefaultResidentialIntPlans.AddForm(JammerBuildingPlan)
		ResidentialIntPlans.AddForm(JammerBuildingPlan)
	elseif(auiStageID == iStage_PlayerTurnedInFirstVassal)
		Utility.Wait(0.5)
		if( ! JammerMainLoopScene.IsPlaying())
			SetStage(iStage_UnlockRaiderFarms)
		else
			RegisterForRemoteEvent(JammerMainLoopScene, "OnEnd")
		endif
	elseif(auiStageID == iStage_ExplainSlaveCollars)
		SlaveCollarExplanation01.Show()
		SlaveCollarExplanation02.Show()
	elseif(auiStageID == iStage_FirstAttackTriggered_Mercenaries)
		; Trigger attack from mercenaries on main outpost
		ForceTriggerAttackOnMainOutpost(GunnersFactionData)
	elseif(auiStageID == iStage_FirstAttackDefeated_Mercenaries)
		OutpostManager.StartAttacksTimer()
	elseif(auiStageID == iStage_OpheliaQuestTrigger)
		MeetOpheliaQuest.Start()
	elseif(auiStageID == iStage_OpheliaAtHQ)
		SoldierManager.AddActorToOutpost(OpheliaAlias.GetActorReference(), MainOutpost)
		
		; Unlock Ophelia's building plan silently
		DefaultResidentialIntPlans.AddForm(OpheliaBuildingPlan)
		ResidentialIntPlans.AddForm(OpheliaBuildingPlan)
	elseif(auiStageID == iStage_OpheliaIntroCompleted)
		MeetOpheliaQuest.Stop() ; Make sure this quest has stopped so they don't wander back to Shaw
		SetStage(iStage_StartWallBuster)
	elseif(auiStageID == iStage_StartWallBuster)
		OpheliaQuest_WallBuster.Start()
	elseif(auiStageID == iStage_BackroadButcheryIntroScene)
		BackroadButcheryIntroScene.Start()
	elseif(auiStageID == iStage_StartBackroadButchery)
		OpheliaQuest_BackroadButchery.Start()
	elseif(auiStageID == iStage_PlayerCapturedMostSettlements)
		; Trigger an attack at main outpost to lure the player back
		Utility.Wait(10.0) ; Give a bit of time so the previous capture completes
		SetStage(iStage_FinalAttackSequence)
	elseif(auiStageID == iStage_FinalAttackSequence)
		ForceTriggerAttackOnMainOutpost(MinutemenFactionData)
	elseif(auiStageID == iStage_FinalAttack_BeginWaves)
		MainOutpostAlias.ForceRefTo(MainOutpost)
		FinalAttackQuest.Start()
		RegisterForRemoteEvent(FinalAttackQuest, "OnStageSet")
	elseif(auiStageID == iStage_FlagPresented)
		RewardGangFlag()
	elseif(auiStageID == iStage_JammerHostile)
		Actor kJammerRef = JammerAlias.GetRef() as Actor
		kJammerRef.SetProtected(true)
		kJammerRef.SetEssential(false)
		kJammerRef.RemoveFromFaction(PlayerFriendFaction)
		PlayerRef.RemoveFromFaction(PlayerGangFaction)
		PlayerGangFaction.SetEnemy(PlayerFaction)
		kJammerRef.StartCombat(PlayerRef, true)
	; elseif(auiStageID == iSomeStage)
	endif
	
	
	if(auiStageID == iStage_PlayerTurnedInJaredKill || auiStageID == iStage_PlayerTurnedInRedTouretteKill || auiStageID == iStage_PlayerTurnedInTowerTomKill)
		PlayerRef.AddItem(Reward_KillRaiderLeader)
	endif
EndFunction


Function PlaceOnRoof() ; 4.0.2 - Cleared
	if(gFrameworkVersion.GetValueInt() == 1)
		return
	endif
	
	ObjectReference kStartingPoint = RoofStartingPoint.GetRef()
	Actor kJammerRef = JammerAlias.GetRef() as Actor
		
	kJammerRef.SnapIntoInteraction(kStartingPoint)
EndFunction

Function PlaceInYard() ; 4.0.2 - Cleared
	if(gFrameworkVersion.GetValueInt() == 1)
		return
	endif
	
	ObjectReference kNewLocation = JammerHangout.GetRef()
	Actor kJammerRef = JammerAlias.GetRef() as Actor
	
	kJammerRef.MoveTo(kNewLocation)
EndFunction

Function CheckIfPrestonGangIsKilled() ; 4.0.2 - Cleared
	if(Min01.GetStageDone(iStageRemote_PrestonGangHeadedToSanctuary))
		return 
	endif
	
	Bool bAllDead = true
	Bool bAnyDeadOrBleedingOut = false
	
	int i = 0
	while(i < PrestonGangAliases.Length)
		Actor kActorRef = PrestonGangAliases[i].GetRef() as Actor
		
		if( ! kActorRef.IsDead())
			if(kActorRef.IsBleedingOut())
				bAnyDeadOrBleedingOut = true
			endif
			
			bAllDead = false
		else
			bAnyDeadOrBleedingOut = true
		endif
		
		i += 1
	endWhile
	
	if(PrestonTalkScene.IsPlaying())
		PrestonTalkScene.Stop()
	endif
	
	if(bAllDead)
		SetStage(iStage_PlayerHasKilledMuseumCivilians)
		ConcordAreaFaction.SetPlayerEnemy(false)
	elseif(bAnyDeadOrBleedingOut && GetStageDone(iStage_PlayerHasJammersRequest) && ! GetStageDone(iStage_PlayerReturnsToJammer))
		; Turn remaining hostile to player
		ConcordAreaFaction.SetPlayerEnemy(true)
		i = 0
		while(i < PrestonGangAliases.Length)
			Actor kActorRef = PrestonGangAliases[i].GetRef() as Actor
			if( ! kActorRef.IsDead())
				kActorRef.SetValue(Game.GetAggressionAV(), 2.0)
				kActorRef.StartCombat(PlayerRef, true)
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function ClearPrestonGangKillable() ; 4.0.2 - Cleared
	int i = 0
	while(i < PrestonGangAliases.Length)
		PrestonGangAliases[i].GetActorReference().SetNoBleedoutRecovery(false)
		
		i += 1
	endWhile
	
	bool bAnyDead = false
	
	i = 0
	while(i < PrestonGangAliases.Length && ! bAnyDead)
		Actor kActorRef = PrestonGangAliases[i].GetRef() as Actor
		if(kActorRef.IsDead())
			bAnyDead
		endif
		
		i += 1
	endWhile
	
	if( ! bAnyDead)
		ClearPrestonGangHostility()
	endif
EndFunction


Function ClearPrestonGangHostility() ; 4.0.2 - Cleared
	; Clear hostility to player
	ConcordAreaFaction.SetPlayerEnemy(false)
	
	int i = 0
	while(i < PrestonGangAliases.Length)
		Actor kActorRef = PrestonGangAliases[i].GetRef() as Actor
		if( ! kActorRef.IsDead())
			kActorRef.SetValue(Game.GetAggressionAV(), 0.0)
			kActorRef.StopCombat()
		endif
		
		i += 1
	endWhile
EndFunction


Bool Function HasWarPlannersDesk(WorkshopScript akWorkshopRef)
	ObjectReference[] LinkedRefs = akWorkshopRef.GetRefsLinkedToMe(WorkshopItemKeyword)
	
	int i = 0
	while(i < LinkedRefs.Length)
		if(LinkedRefs[i].HasKeyword(WarPlannersDeskKeyword))
			return true
		endif
		
		i += 1
	endWhile
	
	return false
EndFunction


Function ForceTriggerAttackOnMainOutpost(SimSettlements:FactionControlData akAttackingFaction)
	iForcedMainOutpostRaidIndex = OutpostManager.RecordActiveRaid(aiReserveID = -1, aiCaptureType = -1, akTargetWorkshopRef = MainOutpost, aAttackingFaction = akAttackingFaction, aDefendingFaction = SS_RaiderGangControlData)
		
	OutpostManager.TriggerRaid(iForcedMainOutpostRaidIndex)
EndFunction



Int Function RecruitGangMembers(Int aiSpecificNumber = -1, Workshopscript akWorkshopRef = None) ; 4.0.2 - Cleared
	if( ! GetStageDone(iStage_PlayerConqueredFirstSettlement) && iPreSettlementGangSize >= iMaxGangSize_PreSettlements)
		return 0
	endif
	
	if(MainOutpost != None)
		return 0
	endif
	
	ObjectReference kSpawnPointRef = SpawnPointAlias.GetRef()
	
	if(kSpawnPointRef)
		if(aiSpecificNumber < 0)
			aiSpecificNumber = Utility.RandomInt(1, 3)
		endif
		
		int i = 0
		while(i < aiSpecificNumber)
			Actor kGangMemberRef = kSpawnPointRef.PlaceActorAtMe(SS_RaiderGangControlData.RecruitForm)
			
			if(kGangMemberRef)
				ConfigureNewGangMember(kGangMemberRef)
								
				Location StartLocation = StagingAreaAlias.GetLocation()
					
				kGangMemberRef.SetPersistLoc(StartLocation)
									
				PreOutpostGang.AddRef(kGangMemberRef)
				iPreSettlementGangSize += 1
			endif
			
			i += 1
		endWhile
		
		return aiSpecificNumber
	endif
	
	return 0
EndFunction


; 4.0.1
Function ConfigureNewGangMember(Actor akActorRef) ; 4.0.2 - Cleared
	GangMemberFaction.ApplyToRef(akActorRef)
	
	if( ! akActorRef.GetLeveledActorBase().IsUnique())
		SS_RaiderGangControlData.RankNames[0].ApplyToRef(akActorRef)
		
		if(SS_RaiderGangControlData.RankPerkOverrides != None)
			akActorRef.AddPerk(SS_RaiderGangControlData.RankPerkOverrides[0])
		elseif(SoldierManager.DefaultSoldierLevelPerks[0] != None)
			akActorRef.AddPerk(SoldierManager.DefaultSoldierLevelPerks[0])
		endif
	endif
	
	akActorRef.IgnoreFriendlyHits(true)
	akActorRef.RemoveFromFaction(WorkshopNPCFaction)
				
	iWarriorCount += 1
EndFunction


Function PresentJammerTradeMenu() ; 4.0.2 - Cleared
	if( ! bRecruitmentExplanationShown)
		RecruitmentExplanation01.Show()
		RecruitmentExplanation02.Show()
		bRecruitmentExplanationShown = true
	endif
	
	Actor Jammer = JammerAlias.GetActorReference()
	
	RegisterForMenuOpenCloseEvent("ContainerMenu")
	
	Jammer.OpenInventory(true)
EndFunction


; Version for Jammer's dialogue to call into OutpostManager
Function PresentSettlementRaidMenu(Int aiCaptureType) ; 4.0.2 - Cleared
	int iActiveSquadIndex = SquadManager.iActiveSquadIndex
	if(SquadManager.Squads[iActiveSquadIndex].GetCount() > 0 && SquadManager.SquadFactionControlData[iActiveSquadIndex] != SS_RaiderGangControlData)
		OutpostManager.DimissYourPersonalGuardsFromOtherFactionsToStartAnAssault.Show()
	
		gRaidLocationChosen.SetValue(0.0)
		iDialogueRequestedCaptureType = 0
		
		return
	endif
	
	Location ChosenLocation

	if(MainOutpost == None)
		PrepareRaidOptions()
			
		ChosenLocation = PlayerRef.OpenWorkshopSettlementMenuEx(WorkshopKeyword, SettlementConfirmLabel, None, akExcludeKeywordList = ExcludeRaidTargetList, abExcludeZeroPopulation = false, abOnlyOwnedWorkshops = false, abTurnOffHeader = true, abOnlyPotentialVassalSettlements = false, abDisableReservedByQuests = false)
		
		ClearRaidOptionFlags()
	else
		ChosenLocation = OutpostManager.PresentSettlementRaidMenu(MainOutpost, aiCaptureType)
	endif
	
	if(ChosenLocation)
		bTargetOutpostIsVassal = false
		bTargetOutpostIsPlayerOwned = false
		
		; Set up vars for Jammer's conversation
		WorkshopScript TargetWorkshop = WorkshopParent.GetWorkshopFromLocation(ChosenLocation)
		
		if(TargetWorkshop)
			if(TargetWorkshop.HasKeyword(WorkshopType02Vassal) && TargetWorkshop.ControllingFaction == PlayerGangFaction)
				bTargetOutpostIsVassal = true
			elseif(TargetWorkshop.OwnedByPlayer)
				bTargetOutpostIsPlayerOwned = true
			endif
		endif
	
		
		TargetRaidLocation.ForceLocationTo(ChosenLocation)
		gRaidLocationChosen.SetValue(1.0)
		iDialogueRequestedCaptureType = aiCaptureType
		
		if(iDialogueRequestedCaptureType == iCaptureType_Outpost && bRequestedEnslavement)
			iDialogueRequestedCaptureType = iCaptureType_Enslave
			bRequestedEnslavement = false
		endif
		
		if(iDialogueRequestedCaptureType == iCaptureType_MainBase)
			iDialogueRequestedCaptureType = 0
			bRequestedEnslavement = false
			MakeMainOutpost(TargetWorkshop)
		endif
	else
		TargetRaidLocation.Clear()
		gRaidLocationChosen.SetValue(0.0)
		iDialogueRequestedCaptureType = 0
	endif
EndFunction



Function PresentAttackerMenu() ; 4.0.2 - Cleared
	if(MainOutpost == None)
		; Present pop-up allowing the player to select between 5 and 15
		int iCount = AttackerCountMenu.Show() + 5
		
		; In the future, we'll allow them to select specific people
		SetupRaidingParty(iCount)
	else
		iRankSelectionResponse = -1 ; This is used to control Jammer's dialogue so he can comment on rank selection
		
		if( ! OutpostManager.PresentAttackerMenu(iOutpostManagerAssaultIndex))
			bAssaultFailedToStart = true
			;Debug.MessageBox("PresentAttackerMenu returned false...")
		else
			bRaidingPartyConfigured = true
		endif
	endif
EndFunction



Function PresentGangNameChoice() ; 4.0.2 - Cleared
	; Present gang name message, store choice
	iGangNameID = GangNameSelect.Show()
	
	SetupGangName()
EndFunction


Function SetupGangName() ; 4.0.2 - Cleared
	ObjectReference SpawnAt = SafeSpawnPoint.GetRef()
	ObjectReference kTemp = SpawnAt.PlaceAtMe(GangNameObjects[iGangNameID], abDeleteWhenAble = false)
	
	GangNameHolder.ForceRefTo(kTemp)
	ConfigureFactionName()
EndFunction


Function RewardGangFlag() ; 4.0.2 - Cleared
	; Display flag based on chosen gang name as featured item
	PlayerRef.AddItem(GangFlagRewards[iGangNameID], abSilent = true)
	Utility.Wait(0.1)
	PlayerRef.RemoveItem(GangFlagRewards[iGangNameID], -1, abSilent = true)
	; Wait a couple seconds, then offer to convert all existing outposts to use the new flag
	Utility.Wait(2.0)
	
	int iConfirm = ConvertOutpostsToGangFlag.Show()
	
	if(iConfirm == 1)
		int i = 0
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
		WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
		while(i < FactionOutposts.Length)
			if(FactionOutposts[i] != None)
				OptionsManager.SetMartialFlag(GangFlags[iGangNameID], FactionOutposts[i].GetWorkshopID(), true)
			endif
			
			i += 1
		endWhile
	endif
EndFunction


Function DonateCaps(Int aiCaps, Bool abFromPlayer = true) ; 4.0.2 - Cleared
	if(abFromPlayer)
		if(PlayerRef.GetItemCount(Caps001) >= aiCaps)
			bLastCapDonationSuccess = true
			PlayerRef.RemoveItem(Caps001, aiCaps)
		else
			bLastCapDonationSuccess = false
		endif
	endif
	
	if(bLastCapDonationSuccess)
		if(MainOutpost)
			OutpostManager.DonateCaps(MainOutpost.GetWorkshopID(), aiCaps, abFromPlayer = false)
		else
			iRecruitmentResources += aiCaps
		endif
	endif
EndFunction



Function SetupRaidingParty(Int aiCount) ; 4.0.2 - Cleared
	ReturnRaidingPartyHome()
	
	if(MainOutpost != None)
		Actor[] kAttackers = OutpostManager.GetAttackersForAssault(MainOutpost, aiCount)
		
		if(kAttackers.Length < OutpostManager.iMinAttackersForAssault)
			OutpostManager.CancelAssault(iOutpostManagerAssaultIndex)
			bAssaultFailedToStart = true
		else
			bRaidingPartyConfigured = OutpostManager.SetupRaidingParty(iOutpostManagerAssaultIndex, kAttackers)
		endif
	else
		;Debug.MessageBox("Setting up raiders via RaidGangManager")
		; First return previous raiding party home
		int i = 0
		while(i < aiCount)
			if(PreOutpostGang.GetCount() > i)
				Actor thisActor = PreOutpostGang.GetAt(i) as Actor
				
				if( ! thisActor.IsDead())
					RaidingParty.AddRef(thisActor)
				endif
			endif
			
			i += 1
		endWhile
		
		if(iActiveAssaultReserveID > -1)
			RaidingParty.RemoveFromFaction(WorkshopNPCFaction)
			
			; Send our raiding party to the assault quest/location
			AssaultManager.SetupAttackers(iActiveAssaultReserveID, WSFW_RaiderGangControlData.FactionForm, aOtherAttackers = RaidingParty)
			
			bRaidingPartyConfigured = true
			
			; Setup an ActiveAssault on the OutpostManager which is monitoring for their completion
			WorkshopScript kTargetWorkshop = WorkshopParent.GetWorkshopFromLocation(TargetRaidLocation.GetLocation())
			
			iOutpostManagerAssaultIndex = OutpostManager.RecordActiveAssault(iActiveAssaultReserveID, iCaptureType_Outpost, kTargetWorkshop, None, SS_RaiderGangControlData, None, RaidingParty)
			
			OutpostManager.ActiveAssaults[iOutpostManagerAssaultIndex].bRaidConfigured = true
			
			; Tell the assault manager we're ready to start
			AssaultManager.SetupComplete(iActiveAssaultReserveID)
		else
			; Something went wrong
			CancelAssault(true)
		endif
	endif
EndFunction


Function ReturnRaidingPartyHome() ; 4.0.2 - Cleared
	bRaidingPartyReadyToComeHome = false
	
	ObjectReference kDefaultReturnTo = JammerAlias.GetRef().GetLinkedRef(WorkshopLinkHome)
	
	int i = 0
	while(i < RaidingParty.GetCount())
		Actor thisActor = RaidingParty.GetAt(i) as Actor
		
		if( ! thisActor.IsDead())
			ObjectReference kHomeRef = thisActor.GetLinkedRef(WorkshopLinkHome)
			
			if(kHomeRef)
				thisActor.MoveTo(kHomeRef)
			else
				thisActor.MoveTo(kDefaultReturnTo)
			endif
		endif
		
		i += 1
	endWhile
	
	RaidingParty.RemoveAll()
EndFunction




Function MakeMainOutpost(WorkshopScript akWorkshopRef) ; 4.0.2 - Cleared
	MainOutpost = akWorkshopRef
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
	
	thisFactionDataStore.MainOutpost = akWorkshopRef
	
	Actor Jammer = JammerAlias.GetActorReference()
	SoldierManager.AddActorToOutpost(Jammer, MainOutpost)
	
	; Make Jammer the leader
	CityPlanManager.HandleLeaderAssignment(JammerLeaderCard, MainOutpost.GetWorkshopID())
	
	; Ensure Jammer walks to new outpost - this is particularly relevant before the first outpost is established and he is in Concord
	ForceTravelHome.AddRef(Jammer)	
	RegisterForDistanceLessThanEvent(Jammer, MainOutpost, 1500.0)
	
	; Ensure all lieutenants are at HQ
	if(GetStageDone(iStage_OpheliaAtHQ))
		SoldierManager.AddActorToOutpost(OpheliaAlias.GetActorReference(), MainOutpost)
	endif
	
	if(MMCQuest_EaterOfThePack.IsCompleted())
		SoldierManager.AddActorToOutpost(MaulAlias.GetActorReference(), MainOutpost)
	endif
	
	if(DialogueEvent_PostMechanizedMakeover03.GetStageDone(10))
		SoldierManager.AddActorToOutpost(MsNannyAlias.GetActorReference(), MainOutpost)
	endif
	
	if(PreOutpostGang.GetCount() > 0)
		WorkshopParent.AddCollectionToWorkshopPUBLIC(PreOutpostGang, MainOutpost)
		
		int i = 0
		while(i < PreOutpostGang.GetCount())
			Actor thisActor = PreOutpostGang.GetAt(i) as Actor
			
			SoldierManager.AddActorToOutpost(thisActor, MainOutpost)
			ForceTravelHome.AddRef(thisActor)
			
			RegisterForDistanceLessThanEvent(thisActor, MainOutpost, 1500.0)
	
			i += 1
		endWhile
		
		PreOutpostGang.RemoveAll()
		RaidingParty.RemoveAll()
	endif
	
	MainOutpostAlias.ForceRefTo(akWorkshopRef)
EndFunction


Function StartAssault(int aiCaptureType, Bool abFromDialogue = true)
	if(MainOutpost != None)
		if(abFromDialogue && iDialogueRequestedCaptureType != 0)
			aiCaptureType = iDialogueRequestedCaptureType
			iDialogueRequestedCaptureType = 0
		endif
		
		iOutpostManagerAssaultIndex = OutpostManager.StartAssault(MainOutpost, TargetRaidLocation.GetLocation(), aiCaptureType)
		; Note - we'll catch the AssaultPlanned event to override the factions and other things necessary for the quest
		
		; Setup dialogue conditionals
		if(iOutpostManagerAssaultIndex < 0)
			bAssaultCanceled = true
			bAssaultStarting = false
			bAssaultFailedToStart = true
		else
			bAssaultFailedToStart = false
			bAssaultStarting = true
			bAssaultCanceled = false
			bRaidingPartyReadyToComeHome = false
			bRaidingPartyConfigured = false
		endif
	else	
		; 4.0.1 - Make sure all events are correctly registered
		RegisterForCustomEvent(AssaultManager, "AssaultStarted")
		RegisterForCustomEvent(AssaultManager, "AssaultStopped")

		if(iActiveAssaultReserveID > -1)
			; Check if our previous is still running
			Quest kQuestRef = AssaultManager.FindAssaultQuest(iActiveAssaultReserveID)
			
			if(kQuestRef && kQuestRef.IsRunning())
				bAssaultCanceled = true
				bAssaultStarting = false
				return
			endif
		endif
		
		; Make a save here so the player can roll back if something gets stuck (that won't be a concern long term when we solve all of the corner cases)
		Game.RequestAutoSave() ; TODO: Offer setting to allow this to be a hard save instead of an auto
		
		iActiveAssaultReserveID = AssaultManager.SetupNewAssault(TargetRaidLocation.GetLocation(), AssaultManager.iType_Attack_Wipeout)
		
		if(iActiveAssaultReserveID < 0)
			bAssaultCanceled = true
			bAssaultStarting = false
		else
			; Prep assault
			Quest kQuestRef = AssaultManager.FindAssaultQuest(iActiveAssaultReserveID)
			kQuestRef.CancelTimer(100) ; Prevent auto startup as we need the player to configure the attackers
			AssaultManager.SetupAutoCompleteRules(iActiveAssaultReserveID, afAutoEndTime = 24.0, abAutoCalculateVictor = false)
			
			AssaultManager.SetupOptionsV2(iActiveAssaultReserveID, abAutoStartAssaultOnLoad = false, abAlwaysSubdueUniques = false, abGuardsKillableEvenOnSubdue = true, abForceAttackersKillable = true) ; Make sure our guys are mortal
							
			AssaultManager.SetupDefenders(iActiveAssaultReserveID, None, SettlerFarmer, 2)
					
			bAssaultStarting = true
			bAssaultCanceled = false
			bRaidingPartyReadyToComeHome = false
			bRaidingPartyConfigured = false
		endif
	endif
EndFunction


Function CancelAssault(Bool abFailedToGetReserveID = false) ; 4.0.2 - Cleared
	ReturnRaidingPartyHome()
	
	bAssaultStarting = false
	bAssaultCanceled = ( ! abFailedToGetReserveID)
	bRaidingPartyReadyToComeHome = false
	bRaidingPartyConfigured = false
EndFunction



Function PrepareRaidOptions() ; 4.0.2 - Cleared
	; Loop through and prepare which workshops can be raided
	WorkshopScript[] kWorkshops = WorkshopParent.Workshops
	
	int i = 0
	int iAvailable = 0
	while(i < kWorkshops.Length)
		if(( ! kWorkshops[i].myMapMarker || ! kWorkshops[i].myMapMarker.IsMapMarkerVisible()) && ! kWorkshops[i].HasKeyword(PlayerKnowsSettlement))
			kWorkshops[i].AddKeyword(ExcludeRaidTargetKeyword)
		else
			kWorkshops[i].RemoveKeyword(ExcludeRaidTargetKeyword)
			iAvailable += 1
		endif
	
		i += 1
	endWhile
	
	if(iAvailable == 0 && ! GetStageDone(iStage_PlayerChoseFirstTargetSettlement))
		; Make sure there's one available for the first attempt
		RedRocketTruckStop.RemoveKeyword(ExcludeRaidTargetKeyword)
		OutpostManager.ScoutSettlement(RedRocketTruckStop)
	endif
EndFunction


Function ClearRaidOptionFlags() ; 4.0.2 - Cleared
	WorkshopScript[] kWorkshops = WorkshopParent.Workshops
	
	; Clear our temporary keyword
	int i = 0
	while(i < kWorkshops.Length)
		kWorkshops[i].RemoveKeyword(ExcludeRaidTargetKeyword)
		
		i += 1
	endWhile
EndFunction


Function CheckForVassalTargets() ; 4.0.2 - Cleared
	; Updated for 4.0.2
	bTargetCheckCompleted = false
	bVassalTargetsAvailable = false
	
	OutpostManager.CheckForTargets(MainOutpost)
	bVassalTargetsAvailable = OutpostManager.bVassalTargetsAvailableForCurrentOutpost
	
	;Debug.TraceAndBox("OutpostManager returned check for targets on " + MainOutpost + ", Vassal Targets?: " + OutpostManager.bVassalTargetsAvailableForCurrentOutpost)
	
	bTargetCheckCompleted = true
EndFunction


Function CheckForOutpostTargets() ; 4.0.2 - Cleared
	; Updated for 4.0.2
	bTargetCheckCompleted = false
	bOutpostTargetsAvailable = false
	bEverythingOwned = false
	
	if(MainOutpost == None)
		
		PrepareRaidOptions()
		
		int iAvailableTargets = (JammerAlias.GetActorReference() as WorkshopNPCScript).RaidTargetsAvailable(WorkshopKeyword, akExcludeKeywordList = ExcludeRaidTargetList, abExcludeZeroPopulation = true, abOnlyOwnedWorkshops = false, abOnlyPotentialVassalSettlements = true)
		
		ClearRaidOptionFlags()
		
		if(iAvailableTargets > 0)
			bOutpostTargetsAvailable = true
		endif
	else
		OutpostManager.CheckForTargets(MainOutpost)
		bOutpostTargetsAvailable = OutpostManager.bOutpostTargetsAvailableForCurrentOutpost
	endif
	
	WorkshopScript[] AllWorkshops = WorkshopParent.Workshops
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(SS_RaiderGangControlData)
	
	bEverythingOwned = true
	int i = 0
	WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
	WorkshopScript[] FactionVassals = thisFactionDataStore.Vassals
	while(i < AllWorkshops.Length && bEverythingOwned)
		if( ! AllWorkshops[i].HasKeyword(WorkshopType02AlwaysExclude) && FactionOutposts.Find(AllWorkshops[i]) < 0 && FactionVassals.Find(AllWorkshops[i]) < 0)
			bEverythingOwned = false
		endif
		
		i += 1
	endWhile
	
	bTargetCheckCompleted = true
EndFunction


Faction Function GetFactionFromFactionUnitRecord(FactionUnit aFactionUnit) ; 4.0.2 - Cleared
	if(aFactionUnit.FactionForm != None)
		return aFactionUnit.FactionForm
	else
		if(Game.IsPluginInstalled(aFactionUnit.sPlugin_Faction))
			return Game.GetFormFromFile(aFactionUnit.iFormID_Faction, aFactionUnit.sPlugin_Faction) as Faction
		endif
	endif
	
	return None
EndFunction


ActorBase Function GetUnitFromFactionUnitRecord(FactionUnit aFactionUnit) ; 4.0.2 - Cleared
	if(aFactionUnit.UnitForm != None)
		return aFactionUnit.UnitForm
	else
		if(Game.IsPluginInstalled(aFactionUnit.sPlugin_Unit))
			return Game.GetFormFromFile(aFactionUnit.iFormID_Unit, aFactionUnit.sPlugin_Unit) as ActorBase
		endif
	endif
	
	return None
EndFunction


ActorBase Function GetAttackingFactionUnit(Faction akFaction) ; 4.0.2 - Cleared
	int index = FactionAttackers.FindStruct("FactionForm", akFaction)
	if(index < 0)
		; Check each manually
		int i = 0
		while(i < FactionAttackers.Length && index < 0)
			Faction thisFaction = GetFactionFromFactionUnitRecord(FactionAttackers[i])
			
			if(thisFaction == akFaction)
				index = i
			endif
			
			i += 1
		endWhile
	endif
	
	return GetUnitFromFactionUnitRecord(FactionAttackers[index])
EndFunction




Function UpdateWarriorCount() ; 4.0.2 - Cleared
	; Updated for 4.0.2
	iWarriorCount = 0
	if( ! GetStageDone(iStage_PlayerConqueredFirstSettlement))
		int i = 0 
		while(i < PreOutpostGang.GetCount())
			Actor thisActor = PreOutpostGang.GetAt(i) as Actor
			
			if(thisActor && ! thisActor.IsDead())
				iWarriorCount += 1
			endif
			
			i += 1
		endWhile
	else
		iWarriorCount = SoldierManager.GetWarriorCountOfOutpostFaction(MainOutpost)
	endif
EndFunction


; 4.0.2 - Let this quest handle this until player establishes initial outpost, at which point we'll transition to outpost manager handling.
Function SpendRecruitmentResources() ; 4.0.2 - Cleared
	; Recruitment points should be spent each day up to a max amount per day
	bool bOutOfResources = false
	int iRecruited = 0
	WorkshopScript kRecruitAtRef = None
	if(MainOutpost != None)
		kRecruitAtRef = MainOutpost
	endif
			
	while(iRecruited < iMaxRecruitmentPerDay && ! bOutOfResources)
		int iCost = iRecruitmentCostBase 
		
		; Make adjustments to cost here
		if(iRecruitmentResources >= iCost)
			int iSuccessfullyRecruited = RecruitGangMembers(1, kRecruitAtRef)
			
			if(iSuccessfullyRecruited > 0)
				iRecruitmentResources -= iCost
				iRecruited += 1
			else
				bOutOfResources = true ; Break the loop as something went wrong with recuitment
			endif
		else
			bOutOfResources = true
		endif
	endWhile
	
	if( ! GetStageDone(iStage_PlayerConqueredFirstSettlement) && iRecruited == 0)
		; Get at least one new recruit each day until after the player has established outposts
		RecruitGangMembers(1, kRecruitAtRef)
	endif
	
	UpdateWarriorCount()
EndFunction


Function ClearAliasesFromCorpses()
	; TODO - Find all corpses in the area and remove our applied aliases 
	; GangMemberFaction.RemoveFromRef
	; StampEnslaved.RemoveFromRef
EndFunction



Function SetJammerTeammate(Bool abMakeTeammate = true, Bool abAllowFavor = true, Bool abGivePlayerXP = true, Bool abForceTravelHomeIfNotTeammate = true, Bool abToggleWorkshopPackages = true)
	Actor JammerRef = JammerAlias.GetActorReference()
	
	if(JammerRef)
		JammerRef.SetPlayerTeammate(abMakeTeammate, abAllowFavor, abGivePlayerXP)
		
		if(abMakeTeammate)
			bIsJammerTeammate = true
			JammerAsTeammateAlias.ForceRefTo(JammerRef)
			ForceTravelHome.RemoveRef(JammerRef)
			
			if(abToggleWorkshopPackages)
				JammerRef.AddToFaction(WorkshopNoPackages)
			endif
		else
			bIsJammerTeammate = false
			JammerAsTeammateAlias.Clear()
			
			if(abToggleWorkshopPackages)
				JammerRef.RemoveFromFaction(WorkshopNoPackages)
			endif
			
			if(abForceTravelHomeIfNotTeammate)
				ForceTravelHome.AddRef(JammerRef)	
				JammerRef.EvaluatePackage()
				RegisterForDistanceLessThanEvent(JammerRef, MainOutpost, 1500.0)
			endif
		endif
	endif
EndFunction


Function SetOpheliaTeammate(Bool abMakeTeammate = true, Bool abAllowFavor = true, Bool abGivePlayerXP = true, Bool abForceTravelHomeIfNotTeammate = true, Bool abToggleWorkshopPackages = true)
	Actor OpheliaRef = OpheliaAlias.GetActorReference()
	
	if(OpheliaRef)
		OpheliaRef.SetPlayerTeammate(abMakeTeammate, abAllowFavor, abGivePlayerXP)
		
		if(abMakeTeammate)
			bIsOpheliaTeammate = true
			OpheliaAsTeammateAlias.ForceRefTo(OpheliaRef)
			ForceTravelHome.RemoveRef(OpheliaRef)
			
			if(abToggleWorkshopPackages)
				OpheliaRef.AddToFaction(WorkshopNoPackages)
			endif
		else
			bIsOpheliaTeammate = false
			OpheliaAsTeammateAlias.Clear()
			
			if(abToggleWorkshopPackages)
				OpheliaRef.RemoveFromFaction(WorkshopNoPackages)
			endif
			
			if(abForceTravelHomeIfNotTeammate)
				ForceTravelHome.AddRef(OpheliaRef)	
				OpheliaRef.EvaluatePackage()
				RegisterForDistanceLessThanEvent(OpheliaRef, MainOutpost, 1500.0)
			endif
		endif
	endif
EndFunction


Function SetMaulTeammate(Bool abMakeTeammate = true, Bool abAllowFavor = true, Bool abGivePlayerXP = true, Bool abForceTravelHomeIfNotTeammate = true, Bool abToggleWorkshopPackages = true)
	Actor MaulRef = MaulAlias.GetActorReference()
	
	if(MaulRef)
		MaulRef.SetPlayerTeammate(abMakeTeammate, abAllowFavor, abGivePlayerXP)
		
		if(abMakeTeammate)
			bIsMaulTeammate = true
			MaulAsTeammateAlias.ForceRefTo(MaulRef)
			ForceTravelHome.RemoveRef(MaulRef)
			
			if(abToggleWorkshopPackages)
				MaulRef.AddToFaction(WorkshopNoPackages)
			endif
		else
			bIsMaulTeammate = false
			MaulAsTeammateAlias.Clear()
			
			if(abToggleWorkshopPackages)
				MaulRef.RemoveFromFaction(WorkshopNoPackages)
			endif
			
			if(abForceTravelHomeIfNotTeammate)
				ForceTravelHome.AddRef(MaulRef)	
				MaulRef.EvaluatePackage()
				RegisterForDistanceLessThanEvent(MaulRef, MainOutpost, 1500.0)
			endif
		endif
	endif
EndFunction


Function SetPandoraTeammate(Bool abMakeTeammate = true, Bool abAllowFavor = true, Bool abGivePlayerXP = true, Bool abForceTravelHomeIfNotTeammate = true, Bool abToggleWorkshopPackages = true)
	Actor PandoraRef = PandoraAlias.GetActorReference()
	
	if(PandoraRef)
		PandoraRef.SetPlayerTeammate(abMakeTeammate, abAllowFavor, abGivePlayerXP)
		
		if(abMakeTeammate)
			bIsPandoraTeammate = true
			MaulAsTeammateAlias.ForceRefTo(PandoraRef)
			ForceTravelHome.RemoveRef(PandoraRef)
			
			if(abToggleWorkshopPackages)
				PandoraRef.AddToFaction(WorkshopNoPackages)
			endif
		else
			bIsPandoraTeammate = false
			PandoraAsTeammateAlias.Clear()
			
			if(abToggleWorkshopPackages)
				PandoraRef.RemoveFromFaction(WorkshopNoPackages)
			endif
			
			if(abForceTravelHomeIfNotTeammate)
				ForceTravelHome.AddRef(PandoraRef)	
				PandoraRef.EvaluatePackage()
				RegisterForDistanceLessThanEvent(PandoraRef, MainOutpost, 1500.0)
			endif
		endif
	endif
EndFunction


Bool bRustDevilVisitorsInjected = false
Bool bDiscipleVisitorsInjected = false
Bool bPackVisitorsInjected = false
Bool bOperatorVisitorsInjected = false

Function InjectDLCRaiderVisitors()
	if( ! bRustDevilVisitorsInjected && Game.IsPluginInstalled("DLCRobot.esm") && PlayerRef.GetLevel() > 14)
		ActorBase RustDevilBase = Game.GetFormFromFile(0x000008D8, "DLCRobot.esm") as ActorBase
		
		if(RustDevilBase)
			RaiderVisitorTemplate.AddForm(RustDevilBase, 1)
			bRustDevilVisitorsInjected = true
		endif
	endif
	
	if(Game.IsPluginInstalled("DLCNukaWorld.esm") && PlayerRef.GetLevel() > 19)
		if( ! bDiscipleVisitorsInjected)
			LeveledActor DiscipleBase = Game.GetFormFromFile(0x0002E7F7, "DLCNukaWorld.esm") as LeveledActor
			LeveledActor DiscipleFaces = Game.GetFormFromFile(0x0001108C, "DLCNukaWorld.esm") as LeveledActor
			if(DiscipleBase)
				RaiderVisitorTemplate.AddForm(DiscipleBase, 1)
				
				if(DiscipleFaces)
					RaiderVisitorFaceTemplate.AddForm(DiscipleFaces, 1)
				endif
				
				bDiscipleVisitorsInjected = true
			endif
		endif
		
		if( ! bPackVisitorsInjected)
			LeveledActor PackBase = Game.GetFormFromFile(0x0002E80F, "DLCNukaWorld.esm") as LeveledActor
			LeveledActor PackFaces = Game.GetFormFromFile(0x0001108E, "DLCNukaWorld.esm") as LeveledActor
			if(PackBase)
				RaiderVisitorTemplate.AddForm(PackBase, 1)
				
				if(PackFaces)
					RaiderVisitorFaceTemplate.AddForm(PackFaces, 1)
				endif
				
				bPackVisitorsInjected = true
			endif
		endif
		
		if( ! bOperatorVisitorsInjected)
			LeveledActor OperatorBase = Game.GetFormFromFile(0x0002E80E, "DLCNukaWorld.esm") as LeveledActor
			LeveledActor OperatorFaces = Game.GetFormFromFile(0x0001108D, "DLCNukaWorld.esm") as LeveledActor
			if(OperatorBase)
				RaiderVisitorTemplate.AddForm(OperatorBase, 1)
				
				if(OperatorFaces)
					RaiderVisitorFaceTemplate.AddForm(OperatorFaces, 1)
				endif
				
				bOperatorVisitorsInjected = true
			endif
		endif
	endif
EndFunction


Bool Function UseMinutemenAsEnemy()
	if( ! GetStageDone(iStage_FinalAttack_InitialLureDefeated))
		if(MMC16_PandorasGambit.IsCompleted())
			if(Utility.RandomInt(0, 9) < 8) ; Switch to a 80% chance of MM attack
				return true
			endif
		elseif(MMC14_DeadForADucat.IsCompleted())
			if(Utility.RandomInt(0, 9) < 6) ; Switch to a 60% chance of MM attack
				return true
			endif
		elseif(MMCQuest_NoQuarterForTheWicked.IsCompleted())	
			if(Utility.RandomInt(0, 9) < 5) ; Switch to a 50% chance of MM attack
				return true
			endif
		elseif(MMCQuest_RaucousReconnoitering.IsCompleted())
			if(Utility.RandomInt(0, 9) < 4) ; Switch to a 40% chance of MM attack
				return true
			endif
		elseif(Utility.RandomInt(0,3) == 0) ; 25% are minutemen until Chapter 1 is finished
			return true
		endif
	endif
	
	return false
EndFunction


Bool Function MainBaseHasBuildingPlan(Int aiPlanType)
	if(aiPlanType == iPlanType_Kennel)
		return bKennelInMainBase
	elseif(aiPlanType == iPlanType_FeldHospital)
		return bFieldHospitalInMainBase
	endif
	
	return false
EndFunction


Function CheckForSideQuestTriggers()
	if( ! LeechMasterQuest.IsRunning() && GetStageDone(iStage_OpheliaIntroCompleted) && JammerQuest_BetterLivingThroughCooking.IsCompleted() && V81Intro.GetStageDone(iStageRemote_V81DoorOpen))
		LeechMasterQuest.Start()
	endif
	
	; Raider Leaders
	if(RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_SarahRecruited) || RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_SarahWaiting)) ; Player had conversation with Sarah
		Float fRoll = Utility.RandomFloat()
		
		if(fRoll < 0.15) ; 15% chance to trigger another leader
			if( ! RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_JasonTriggered))
				; Jason - doing a silly one next so player is prepared that not all characters are to be taken seriously
				RaiderLeadersQuest.SetStage(RaiderLeadersQuest.iStage_JasonTriggered)
			elseif( ! RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_BrutusTriggered) && (RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_JasonRecruited) || RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_JasonWaiting)))
				; Brutus - More subdued character
				RaiderLeadersQuest.SetStage(RaiderLeadersQuest.iStage_BrutusTriggered)
			elseif( ! RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_TorqueTriggered) && (RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_BrutusRecruited) || RaiderLeadersQuest.GetStageDone(RaiderLeadersQuest.iStage_BrutusWaiting)))
				; Torque - Crazy character
				RaiderLeadersQuest.SetStage(RaiderLeadersQuest.iStage_TorqueTriggered)
			endif
		endif
	endif
EndFunction


Function ChangeProtectedStatusOfPlayersGang(WorkshopScript akOutpostRef = None, Bool abMakeProtected = true)
	; Gather all Warriors and any Doggies left over from Mutants Best Friend
	if(akOutpostRef == None)
		akOutpostRef = MainOutpost
	endif
	
	; Gather all warriors
	Int[] GrabTypes = new Int[2]
	GrabTypes[0] = SoldierManager.iNPCType_Warrior
	GrabTypes[1] = SoldierManager.iNPCType_Worker
	Actor[] ChangeStatusOnMe = SoldierManager.GetWorkshopActors(akOutpostRef, GrabTypes)
	
	int i = 0
	while(i < ChangeStatusOnMe.Length)
		ChangeStatusOnMe[i].SetProtected(abMakeProtected)
		i += 1
	endWhile
	
	; Check for Mutant's Best Friend Doggies
	if(MMCQuest_MutantsBestFriend.IsRunning())
		i = 0
		while(i < MMCQuest_MutantsBestFriend.Doggies.Length)
			MMCQuest_MutantsBestFriend.Doggies[i].GetActorReference().SetProtected(abMakeProtected)
			
			i += 1
		endWhile
	endif
EndFunction


Function SetupOpheliaSpeakOutsideSettlement()
	Actor kOpheliaRef = OpheliaAlias.GetActorRef()
	Location thisLocation = kOpheliaRef.GetCurrentLocation()
	
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_FindLocationMarkers.SendStoryEventAndWait(thisLocation, aiValue1 = iCallerID))	
		Utility.Wait(0.01) ; Brief pause to allow grabber to catch its own event and set the caller id
		SimSettlementsConqueror:Quests:FindLocationMarkers thisQuest
		int iAttempts = 0
		while(thisQuest == None && iAttempts < 5)
			int iQuestIndex = 0
		
			Utility.Wait(0.1)
			while(iQuestIndex < FindLocationMarkerQuests.Length && thisQuest == None)
				if(FindLocationMarkerQuests[iQuestIndex].iCallerID == iCallerID)
					thisQuest = FindLocationMarkerQuests[iQuestIndex]
				endif
				
				iQuestIndex += 1
			endWhile
		endwhile
		
		if(thisQuest != None)
			OpheliaDialogueTravelToAlias.ForceRefTo(thisQuest.EdgeMarker01.GetRef())
		endif
	endif
EndFunction


Bool Function TryToTriggerEyeInTheSky(Actor akPotentialTarget)
	if(akPotentialTarget == None)
		return false
	endif
	
	if(bWillieShotReady)
		Actor kWillieRef = WillieOneEyeAlias.GetActorRef()
		if(kWillieRef.Is3dLoaded() && ! kWillieRef.IsDead() && ! akPotentialTarget.IsEssential() && ! akPotentialTarget.GetActorBase().IsProtected() && ! akPotentialTarget.GetActorBase().IsUnique())
			Utility.Wait(0.25)
			
			if(bWillieShotReady)
				bWillieShotReady = false ; Prevent from being spammed
				
				; Play gunshot sound from Willie's direction
				Willie50Cal.Play(kWillieRef)
				Willie50CalAtPlayer.Play(PlayerRef)
				Utility.Wait(0.25)
				
				
				; Explode enemy head
				akPotentialTarget.Dismember("Head1", true, true)
				akPotentialTarget.Kill(kWillieRef)
				
				EyeInTheSkyTriggerMessage.Show()
				
				; Wait 15 seconds before he can take another shot
				StartTimer(fTimerLength_WillieShotReady, iTimerID_WillieShotReady)
				
				return true
			endif
		endif
	endif
	
	return false
EndFunction

;
;
; Testing Functions
;
;

Function SkipToRaiding()
	if( ! IsRunning())
		Start()
	endif
	
	SetStage(iStage_PlayerHasKilledMuseumRaiders)
	SetStage(iStage_PlayerReturnsToJammer)
	SetStage(iStage_PlayerKnowsJammersName)
	SetStage(iStage_PlayerHasWaldenPondObjective)
	SetStage(iStage_WaldenPondCleared)
	SetStage(iStage_WaldenPondTurnedIn)
	SetStage(iStage_PlayerHasSuperDuperObjective)
	SetStage(iStage_StashAcquired)
	SetStage(iStage_StashTurnedIn)
	SetStage(iStage_PlayerKnowsJammersPlan)
	SetStage(iStage_PlayerAgreesToKillleaders)
	SetStage(iStage_PlayerKilledJared)
	SetStage(iStage_PlayerTurnedInJaredKill)
	SetStage(iStage_PlayerMissionToKillTowerTom)
	SetStage(iStage_PlayerKilledTowerTom)
	SetStage(iStage_PlayerTurnedInTowerTomKill)
	SetStage(iStage_PlayerMissionToKillRedTourette)
	SetStage(iStage_PlayerKilledRedTourette)
	SetStage(iStage_PlayerTurnedInRedTouretteKill)
EndFunction