; ---------------------------------------------
; SimSettlementsConqueror:CityPlanStarter.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:CityPlanStarter extends Quest Conditional

import SimSettlements:SimStructures
import WorkshopFramework:Library:UtilityFunctions
import WorkshopFramework:Library:DataStructures

; -----------------------------------
; Consts
; -----------------------------------

Bool bUseWorkshopFramework = true Const 

int iTimerID_NewGameWizard = 100 Const
int iTimerID_ReshowWizard = 101 Const
int iTimerID_TriggerPostProcessing = 102 Const
int iTimerID_ClearAssigned = 103 Const
int iTimerID_PostProcessingMonitor = 104 Const ; 4.0.1 Progress monitor
int iTimerID_RegisterHUDWidgets = 105 Const ; 4.0.1

int iProgressStage_ShowHUD = 0 Const
int iProgressStage_Preparation = 1 Const
int iProgressStage_Placement = 2 Const
int iProgressStage_Population = 3 Const
int iProgressStage_Markers = 4 Const
int iProgressStage_PostProcessing = 5 Const
int iProgressStage_Complete = 99 Const
int iProgressStage_HideHUD = 100 Const

int iBarterType_Settlements = 1 Const
int iBarterType_CityPlans = 2 Const
int iBarterType_Factions = 3 Const
int iBarterType_PreConqueredSettlements = 4 Const

int Property iHUD_ShowWidget = 201 AutoReadOnly ; All widgets will share this
int Property iHUD_HideWidget = 202 AutoReadOnly ; All widgets will share this
int Property iHUD_UpdateProgressMeter = 401 AutoReadOnly

float fTimerLength_ClearAssigned = 120.0 Const ; Every 2 minutes
float fTimerLength_PostProcessingMontior = 10.0 Const ; Every 10 seconds

String sConquerorLog = "Conqueror" Const
String Property sProgressWidget = "Conqueror_ProgressMeter.swf" Auto Hidden

Float Property fProgressWidgetX = 20.0 Auto Hidden
Float Property fProgressWidgetY = 20.0 Auto Hidden

int iFormID_SanctuaryWorkshopRef = 0x000250FE Const

Float Property fPreBuildStarted = 0.0 Auto Hidden

; -----------------------------------
; Editor Properties
; -----------------------------------

Group Controllers
	WorkshopFramework:NPCManager Property NPCManager Auto Const Mandatory
	WorkshopFramework:MainThreadManager Property ThreadManager Auto Const Mandatory
	WorkshopFramework:PlaceObjectManager Property PlaceObjectManager Auto Const Mandatory
	WorkshopFramework:WorkshopControlManager Property ControlManager Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
	SimSettlements:SimParentScript Property SimParent Auto Const Mandatory
	KGHelpers:OptionsManagerScript Property OptionsManager Auto Const Mandatory
	KGHelpers:MasterQuestMaintenanceScript Property SSMasterQuest Auto Const Mandatory
	SimSettlements:CreationManager Property CreationManager Auto Const Mandatory
	SimSettlements:CityPlanManager Property CityPlanManager Auto Const Mandatory
	SimSettlements:RecruitmentManager Property RecruitmentManager Auto Const Mandatory
	SimSettlements:ObjectSpawnPostProcessor Property ObjectSpawnPostProcessor Auto Const Mandatory
	SimSettlements:ObjectSpawner Property ObjectSpawner Auto Const Mandatory
	{ Use one of the last ObjectSpawner quests, as it will likely be dormant if the player is using Cinematic Mode to build cities }
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	KGHelpers:DoorManagerScript Property DoorManager Auto Const Mandatory
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	GlobalVariable Property Setting_SelfStartingCities Auto Const Mandatory
	GlobalVariable Property Setting_FactionDecorations Auto Const Mandatory
	GlobalVariable Property PerformanceSetting_UseComplexCityPlans Auto Const Mandatory
	GlobalVariable Property ESMIncludesExplansions Auto Const Mandatory	
	Actor Property PlayerRef Auto Const Mandatory
	Quest Property MQ101 Auto Const Mandatory
	Scene Property MirrorCharGenScene Auto Const Mandatory
	Quest Property PlayerRaiderGangQuest Auto Const Mandatory
	Faction Property MakeStolenItemsFaction Auto Const Mandatory
	Faction Property CaptiveFaction Auto Const Mandatory
	Quest Property CarCleanupQuest Auto Const Mandatory
	Quest Property EnemyKillerQuest Auto Const Mandatory
	GlobalVariable Property HolotapeRunFlag Auto Const Mandatory
	{ Going to mark this as installed to unlock buildable items from SS immediately, since we've already broken immersion by doing the game start pop-up. }
EndGroup


Group ActorValues
	ActorValue Property PopulationAV Auto Const Mandatory
	ActorValue Property TemporaryResourceAV Auto Const Mandatory
	ActorValue Property BlueprintIndexAV Auto Const Mandatory
EndGroup

Group Aliases
	
	RefCollectionAlias Property NewWorkshopObjects Auto Const Mandatory
	RefCollectionAlias Property PowerAnimationsQueue Auto Const Mandatory
	RefCollectionAlias Property WPMObjects Auto Const Mandatory
	RefCollectionAlias Property Doors Auto Const Mandatory
	RefCollectionAlias Property UnassignedNPCs Auto Const Mandatory
	
	LocationAlias[] Property SettlementNameAliases Auto Const Mandatory
	ReferenceAlias[] Property SettlementObjectAliases Auto Const Mandatory
	
	ReferenceAlias Property SafeSpawnPoint Auto Const Mandatory
	ReferenceAlias Property PhantomVendor_CityPlans Auto Const Mandatory
	ReferenceAlias Property PhantomVendor_Settlements Auto Const Mandatory
	ReferenceAlias Property PhantomVendorContainer_CityPlans Auto Const Mandatory
	ReferenceAlias Property PhantomVendorContainer_Settlements Auto Const Mandatory	
	ReferenceAlias Property HoldingContainer_CityPlans Auto Const Mandatory
	ReferenceAlias Property HoldingContainer_Settlements Auto Const Mandatory
	
	ReferenceAlias Property PhantomVendor_Factions Auto Const Mandatory
	ReferenceAlias Property PhantomVendor_PreConqueroredSettlements Auto Const Mandatory
	ReferenceAlias Property PhantomVendorContainer_Factions Auto Const Mandatory
	ReferenceAlias Property PhantomVendorContainer_PreConqueroredSettlements Auto Const Mandatory
	ReferenceAlias Property HoldingContainer_Factions Auto Const Mandatory
	ReferenceAlias Property HoldingContainer_PreConqueredSettlements Auto Const Mandatory
	
	ReferenceAlias Property HoldingContainer_Intermediary Auto Const Mandatory
	
	ReferenceAlias Property ClosestWorkshopToStart Auto Const Mandatory
	{ Will default to Sanctuary, alternate start mods can adjust this to make DetermineCityPlanOrder fire in a better order for the start location the player chooses }
	
	ReferenceAlias Property ScrapCenter Auto Const Mandatory
	RefCollectionAlias Property CollectedScrap Auto Const Mandatory
	
	LocationAlias Property NextSettlementLocation Auto Const Mandatory
	RefCollectionAlias Property CollectedEnemies Auto Const Mandatory
EndGroup

Group Assets
	Form Property PlaceCityPlanObjectThreadForm Auto Const Mandatory
	Form[] Property SettlementSelectForms Auto Const Mandatory
	ActorBase Property CivilianForm Auto Const Mandatory
	{ Our re-voiced NPCs that aren't just traditional settlers }
	ActorBase Property CivilianLeaderForm Auto Const Mandatory
	{ Normal settler voice, but named Civilian }
	Faction Property WorkshopNPCFaction Auto Const Mandatory
	Faction Property PhyllisFaction Auto Const Mandatory
	Worldspace Property PreWarSanctuaryWorldspace Auto Const Mandatory
EndGroup

Group Formlists
	Formlist Property FarHarborRequired Auto Const Mandatory
	Formlist Property RotCRequired Auto Const Mandatory
	Formlist Property DefaultCityPlansList Auto Const Mandatory
	Formlist Property CityPlansList Auto Const Mandatory
	Formlist Property ConquerorIncludedCityPlansList Auto Const Mandatory
	Formlist Property ConqCityPlansList Auto Const Mandatory
	{ Blank list for organizing eligible city plans }
	Formlist Property ConqAllowedCityPlansList Auto Const Mandatory
	{ Blank list for organizing eligible city plans }
	Formlist Property ConqAppliedLayersList Auto Const Mandatory
	{ Blank list for tracking which layers were applied }
	Formlist Property AllowedFactionsList Auto Const Mandatory
	{ Blank list for organizing factions the player allowed }
	Formlist Property DefaultFactionControlList Auto Const Mandatory
EndGroup

Group Globals
	GlobalVariable Property gSettings_AutoAssignment Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property WorkshopWorkObject Auto Const Mandatory
	Keyword Property CityPlanSpawnKeyword Auto Const Mandatory
	Keyword Property CityPlanPlotSpawnKeyword Auto Const Mandatory
	Keyword Property SleepFurnitureKeyword Auto Const Mandatory
	Keyword Property DogSleepFurnitureKeyword Auto Const Mandatory
	Keyword Property ForceOwnershipKeyword Auto Const Mandatory
	Keyword Property ResidentialPlotKeyword Auto Const Mandatory
	Keyword Property WPMBedKeyword Auto Const Mandatory	
	Keyword Property WorkshopLinkCenter Auto Const Mandatory
	LocationRefType Property SettlementLeader Auto Const Mandatory
	LocationRefType Property SettlementBoss Auto Const Mandatory
	LocationRefType Property NonSpeakingBoss Auto Const Mandatory	
	LocationRefType Property CaptiveRefType Auto Const Mandatory
	Keyword Property WorkshopKeyword Auto Const Mandatory
EndGroup

Group Messages
	Message Property Wizard_Confirm Auto Const Mandatory
	Message Property Wizard_ApproveConfirm Auto Const Mandatory
	Message Property Wizard_DeclineConfirm Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Main Auto Const Mandatory
	Message Property Wizard_OptionsMenu_SettlementsAndCityPlans Auto Const Mandatory
	Message Property Wizard_OptionsMenu_WarOptions Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Levels Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Levels_Starting Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Settlers Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Settlers_Starting Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization_Settlements_Min Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization_Settlements_Max Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization_Settlers_Min Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization_Settlers_Max Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization_Levels_Min Auto Const Mandatory
	Message Property Wizard_OptionsMenu_Randomization_Levels_Max Auto Const Mandatory
	Message Property Wizard_OptionsMenu_ProgressNotifications Auto Const Mandatory
	Message Property Explanation_SettlementLockout Auto Const Mandatory
	Message Property Explanation_CityPlanScreen Auto Const Mandatory
	Message Property Explanation_Civilians Auto Const Mandatory
	Message Property Explanation_WarOptions Auto Const Mandatory
	Message Property Explanation_FactionGuardDensity Auto Const Mandatory
	Message Property Explanation_FactionLockout Auto Const Mandatory
	Message Property Explanation_PreConquerorSettlementSelect Auto Const Mandatory
	Message Property Notice_GeneratingCityPlanList Auto Const Mandatory
	Message Property Notice_UpdatingCityPlanList Auto Const Mandatory
	Message Property Notice_UpdatingOptions Auto Const Mandatory
	Message Property Warning_DangerOfHigherLevels Auto Const Mandatory
	Message Property Warning_MissingCityPlans Auto Const Mandatory
	Message Property ProgressNotification_Placement Auto Const Mandatory
	{ 4.0.1 }
	Message Property ProgressNotification_Population Auto Const Mandatory
	{ 4.0.1 }
	Message Property ProgressNotification_Markers Auto Const Mandatory
	{ 4.0.1 }
	Message Property ProgressNotification_PostProcessing Auto Const Mandatory
	{ 4.0.1 }
	Message Property ProgressNotification_Complete Auto Const Mandatory
	{ 4.0.1 }
EndGroup


; Copying These From CityPlanManager
FormList DetailedLightsList
FormList AnimatedObjectsList
FormList SpecialEffectsList
FormList RadiosList
FormList SoundEmittersList
FormList ActorsList
FormList ClutterList
FormList WaterPlanesList
FormList AnimationMarkerList
Bool bPerformance_SomeToggled = false
Bool bPerformance_DetailedLights = true
Bool bPerformance_AnimatedObjects = true
Bool bPerformance_SpecialEffects = true
Bool bPerformance_Radios = true
Bool bPerformance_SoundEmitters = true
Bool bPerformance_Actors = true
Bool bPerformance_Clutter = true
Bool bPerformance_WaterPlanes = true
Bool bPerformance_AnimationMarkers = true
Int iMaxCityLevel = 3
Int iCityStage_Construction = 2
Int iCityStage_Complete = 3

; -----------------------------------
; Dynamic Properties
; -----------------------------------

Bool Property bCityPlanStartSequenceComplete = false Auto Hidden Conditional
Bool Property bCityPlanStartSequencePostProcessingComplete = false Auto Hidden Conditional

; -----------------------------------
; Conditionals
; -----------------------------------

	; Wizard Option Controls
Bool bShowProgressMessages = true Conditional
Bool bShowProgressMeter = true Conditional
Bool bShowProgressCompletePopup = true Conditional
Bool bDesignersChoice = true Conditional
Bool bPlotsMatchCityLevel = true Conditional
Bool bAllowUpgrades = true Conditional
Bool bUseCivilians = true Conditional
Bool bAllowPopulationGrowth = true Conditional
Bool bPreConquerSettlements = false Conditional
Bool bConquerorsHostile = true Conditional
Bool bLiberatorsHostile = false Conditional
Int iFactionGuardDensity = 0 Conditional
Int iNonRandomStartingLevel = 1 Conditional
Int iMinStartingLevel = -1 Conditional
Int iMaxStartingLevel = -1 Conditional
Float fNonRandomPopulationPercentage = 1.0 Conditional
Float fMinStartingPopulationPercentage = -1.0 Conditional
Float fMaxStartingPopulationPercentage = -1.0 Conditional
Float fNonRandomSettlementPercentage = 1.0 Conditional
Float fMinStartingSettlementPercentage = -1.0 Conditional
Float fMaxStartingSettlementPercentage = -1.0 Conditional

Bool bHUDFrameworkInstalled = false Conditional


; -----------------------------------
; Vars
; -----------------------------------

WorkshopScript NukaWorldDummyWorkshop
WorkshopScript[] Workshops ; Record of all workshops we found City Plans for
Location[] WorkshopLocations ; Record of all workshops we found City Plans for
WorkshopScript[] WorkshopsWithCityPlans 
WorkshopScript[] SortedWorkshops ; ApplyToWorkshops sorted by distance from the player's starting point
WorkshopScript[] ApplyToWorkshops ; Workshops the player options decided should get city plans
WorkshopScript[] PreconquerWorkshops ; Workshops the player options decided should be conquered
SimSettlements:CityPlan[] AppliedPlans
Int[] iStartingLevel
Float[] fStartingNPCPercentage ; Of the supported NPC count, what percentage are we filling
Int[] iSupportedNPCCount
Int[] iLastSpawnIndex

Int iApplyingToWorkshopID = -1
Int iTotalObjectsToPostProcess = 0

Int iLastBarterType = 0

Bool bIsFarHarborInstalled = false
Bool bIsNukaWorldInstalled = false
Bool bIsRotCInstalled = false
Bool bIsIRInstalled = false

Bool bPreparationRunning = false
Bool bAutoStartWizardComplete = false
Bool bPreparationComplete = false
Bool bSafeToStartBuilding = false
Bool bBuildingStarted = false
Bool bCityStartingComplete = false

Bool bLockoutWarningShown = false
Bool bCityPlanSelectExplanationShown = false
Bool bFirstCityPlanSelectAttempt = true
Bool bHigherLevelWarningShown = false
Bool bCivilianExplanationShown = false
Bool bWarOptionsExplanationShown = false
Bool bFactionGuardDensityExplanationShown = false
Bool bFactionLockoutExplanationShown = false
Bool bPreConquerSettlementsExplanationShown = false

; HUDFramework
ScriptObject HudInstance = None

; -----------------------------------
; Events
; -----------------------------------

Event OnQuestInit()
	Debug.OpenUserLog(sConquerorLog)
	
	if(Game.IsPluginInstalled("DLCCoast.esm"))
		bIsFarHarborInstalled = true
	endif
	
	if(Game.IsPluginInstalled("DLCNukaWorld.esm"))
		bIsNukaWorldInstalled
	endif
		
	if(ESMIncludesExplansions.GetValue() == 1.0 || Game.IsPluginInstalled("SimSettlements_XPAC_RiseOfTheCommonwealth.esp"))
		bIsRotCInstalled = true
	endif
	
	Workshops = new WorkshopScript[0]
	WorkshopLocations = new Location[0]
	SortedWorkshops = new WorkshopScript[0]
	ApplyToWorkshops = new WorkshopScript[0]
	AppliedPlans = new SimSettlements:CityPlan[0]
	iStartingLevel = new Int[128]
	fStartingNPCPercentage = new Float[128]
	iSupportedNPCCount = new Int[128]
	iLastSpawnIndex = new Int[128]
	
	RegisterForRemoteEvent(PlayerRef, "OnPlayerLoadGame")
	
	if(Game.IsPluginInstalled("DLCNukaWorld.esm"))
		NukaWorldDummyWorkshop = Game.GetFormFromFile(0x00047DFB, "DLCNukaWorld.esm") as WorkshopScript
	endif
	
	; Determine if we should trigger the wizard
	UpdateQuestChecks()
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_ClearAssigned)
		ClearAssignedNPCs()
	elseif(aiTimerID == iTimerID_NewGameWizard)
		UpdateQuestChecks()
	elseif(aiTimerID == iTimerID_ReshowWizard)
		RunStartCityPlansWizard()
	elseif(aiTimerID == iTimerID_TriggerPostProcessing)
		ObjectSpawnPostProcessor.bSuppressAllProcessing = false
		ObjectSpawnPostProcessor.StartTimer(1.0, ObjectSpawnPostProcessor.iTimerID_ImmediateCheckNewWorkshopObjectQueue) 
		
		StartTimer(fTimerLength_ClearAssigned, iTimerID_ClearAssigned)
	elseif(aiTimerID == iTimerID_PostProcessingMonitor)
		ObjectSpawnPostProcessor.StartTimer(1.0, ObjectSpawnPostProcessor.iTimerID_ImmediateCheckNewWorkshopObjectQueue) 
		
		if(bCityPlanStartSequenceComplete)
			Int iRemainingToPostProcess = ObjectSpawnPostProcessor.NewWorkshopObjectQueueMirrors[4].GetCount()
			
			if(iRemainingToPostProcess > iTotalObjectsToPostProcess)
				iRemainingToPostProcess = iTotalObjectsToPostProcess
			endif
			
			;Debug.MessageBox("City Plan Sequence Complete, Post Progress Status: Remaining " + iRemainingToPostProcess + "/" + iTotalObjectsToPostProcess)
			
			if(iRemainingToPostProcess <= 0)
				bCityPlanStartSequencePostProcessingComplete = true
				UpdateHUDProgress(iProgressStage_PostProcessing, 100)
				UpdateHUDProgress(iProgressStage_Complete, 0)
				
				if(bShowProgressMessages)
					ProgressNotification_Complete.Show()
				endif
				
				Utility.Wait(5.0)
			
				;Debug.MessageBox("City Plan Sequence Completed in " + (Utility.GetCurrentRealTime() - fPreBuildStarted) + " seconds.")
				
				; TODO: Can we flash this HUD?
				UpdateHUDProgress(iProgressStage_HideHUD, 0)
			else
				Float fProgress = ((iTotalObjectsToPostProcess - iRemainingToPostProcess) as Float/iTotalObjectsToPostProcess as Float) * 100
				
				if(bShowProgressMessages)
					ProgressNotification_PostProcessing.Show(fProgress)
				endif
				
				UpdateHUDProgress(iProgressStage_PostProcessing, fProgress as Int)
			endif
		endif
		
		if( ! bCityPlanStartSequencePostProcessingComplete)
			StartTimer(fTimerLength_PostProcessingMontior, iTimerID_PostProcessingMonitor)
		endif
	elseif(aiTimerID == iTimerID_RegisterHUDWidgets)
		RegisterHUDWidgets()
	endif
EndEvent


Event OnMenuOpenCloseEvent(string asMenuName, bool abOpening)
	if(asMenuName == "BarterMenu")
		if( ! abOpening)
			Notice_UpdatingOptions.Show() ; Let player know we're processing the options they changed
			
			if(iLastBarterType == iBarterType_CityPlans || iLastBarterType == iBarterType_Settlements)
				ObjectReference kSettlementHoldingContainer = HoldingContainer_Settlements.GetRef()
				ObjectReference kCityPlanHoldingContainer = HoldingContainer_CityPlans.GetRef()			
				ObjectReference kSettlementVendorContainer = PhantomVendorContainer_Settlements.GetRef()
				ObjectReference kCityPlanVendorContainer = PhantomVendorContainer_CityPlans.GetRef()
				
				; Find all settlements in vendor container and update our ApplyToWorkshops array
				ApplyToWorkshops = new WorkshopScript[0]
				
				int i = 0
				while(i < SettlementSelectForms.Length)
					if(kSettlementVendorContainer.GetItemCount(SettlementSelectForms[i]) > 0)
						Int iWorkshopIndex = WorkshopParent.WorkshopLocations.Find(SettlementNameAliases[i].GetLocation())
						
						if(iWorkshopIndex >= 0)
							ApplyToWorkshops.Add(Workshops[iWorkshopIndex])
						endif
					else
						; Move unused back to holding container
						PlayerRef.RemoveItem(SettlementSelectForms[i], -1, abSilent = true, akOtherContainer = kSettlementHoldingContainer)
					endif
					
					i += 1
				endWhile
				
				; Find all City Plans in vendor container and update our formlist
				ConqAllowedCityPlansList.Revert()
				
				i = 0
				int iSize = ConqCityPlansList.GetSize()
				while(i < iSize)
					Form thisForm = ConqCityPlansList.GetAt(i)
						
					if(kCityPlanVendorContainer.GetItemCount(thisForm) > 0)
						ConqAllowedCityPlansList.AddForm(thisForm)
					else
						; Move unused back to holding container
						PlayerRef.RemoveItem(thisForm, -1, abSilent = true, akOtherContainer = kCityPlanHoldingContainer)
					endif
					
					i += 1
				endWhile
				
				; Re-open options
				ShowWizardMenu(Wizard_OptionsMenu_SettlementsAndCityPlans)
			elseif(iLastBarterType == iBarterType_Factions)
				ObjectReference kFactionHoldingContainer = HoldingContainer_Factions.GetRef()
				ObjectReference kFactionVendorContainer = PhantomVendorContainer_Factions.GetRef()
				
				; Find all Factions in vendor container and update our formlist
				AllowedFactionsList.Revert()
				
				int i = 0
				Formlist FullFactionsList = OutpostManager.FactionControlDataPool
				int iSize = FullFactionsList.GetSize()
				while(i < iSize)
					Form thisForm = FullFactionsList.GetAt(i)
						
					if(kFactionVendorContainer.GetItemCount(thisForm) > 0)
						AllowedFactionsList.AddForm(thisForm)
					else
						; Move unused back to holding container
						PlayerRef.RemoveItem(thisForm, -1, abSilent = true, akOtherContainer = kFactionHoldingContainer)
					endif
					
					i += 1
				endWhile
				
				; Re-open options
				ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
			elseif(iLastBarterType == iBarterType_PreConqueredSettlements)
				ObjectReference kPreconqueredSettlementsContainer = HoldingContainer_PreConqueredSettlements.GetRef()
				ObjectReference kSettlementVendorContainer = PhantomVendorContainer_PreConqueroredSettlements.GetRef()
				
				; Find all settlements in vendor container and update our PreconquerWorkshops array
				PreconquerWorkshops = new WorkshopScript[0]
				
				int i = 0
				while(i < SettlementSelectForms.Length)
					if(kSettlementVendorContainer.GetItemCount(SettlementSelectForms[i]) > 0)
						Int iWorkshopIndex = WorkshopParent.WorkshopLocations.Find(SettlementNameAliases[i].GetLocation())
						
						if(iWorkshopIndex >= 0)
							PreconquerWorkshops.Add(Workshops[iWorkshopIndex])
						endif
					else
						; Move unused back to holding container
						PlayerRef.RemoveItem(SettlementSelectForms[i], -1, abSilent = true, akOtherContainer = kPreconqueredSettlementsContainer)
					endif
					
					i += 1
				endWhile
				
				; Re-open options
				ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
			endif
		endif
	endif
EndEvent


Event Quest.OnQuestInit(Quest akSenderRef)
	if(akSenderRef == WorkshopParent)
		UpdateQuestChecks()
	endif
EndEvent


Event Quest.OnStageSet(Quest akSenderRef, Int aiStageID, Int aiItemID)
	if(akSenderRef == SSMasterQuest)
		if(aiStageID == 20)
			UnregisterForRemoteEvent(SSMasterQuest, "OnStageSet")
			
			UpdateQuestChecks()
		endif
	endif
EndEvent


Event Scene.OnEnd(Scene akSender)
	if(akSender == MirrorCharGenScene)
		UnregisterForRemoteEvent(MirrorCharGenScene, "OnEnd")
		
		StartTimer(3.0, iTimerID_NewGameWizard)
	endif
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akSenderRef, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akItemReference)
		akItemReference.SetFactionOwner(MakeStolenItemsFaction)
		
		if(akSenderRef == HoldingContainer_Intermediary.GetRef())
			PlayerRef.AddItem(akItemReference, abSilent = true)
		endif
	else
		ObjectReference kTemp = akSenderRef.DropObject(akBaseItem, 1)
		
		kTemp.SetFactionOwner(MakeStolenItemsFaction)
		PlayerRef.AddItem(kTemp, abSilent = true) ; Even if the sender is our intermediary container we still want to add it to the player inventory
	endif
	
	Utility.Wait(0.05) ; Prevent this event processing from spamming to the point of crashing
EndEvent


Bool bCarCleanupInProgress = false
Event Location.OnLocationLoaded(Location akLocationRef)
	UnregisterForRemoteEvent(akLocationRef, "OnLocationLoaded")
	WorkshopScript thisWorkshop = Workshopparent.GetWorkshopFromLocation(akLocationRef)
	
	if(thisWorkshop)
		ScrapCars(thisWorkshop)
	endif	
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	UnregisterForDistanceEvents(akObj1, akObj2)
	
	WorkshopScript thisWorkshop = akObj1 as WorkshopScript
	if( ! thisWorkshop)
		thisWorkshop = akObj2 as WorkshopScript
	endif
	
	if(thisWorkshop)
		ScrapCars(thisWorkshop)
	endif
EndEvent


Event Actor.OnPlayerLoadGame(Actor akSenderRef) 
	Startup()
EndEvent

; -----------------------------------
; States
; -----------------------------------

State NoHud
	Function UpdateHUDProgress(Int aiStage, Int aiProgress)
		; Not available
	EndFunction
EndState


; -----------------------------------
; Functions
; -----------------------------------

Function Startup()
	if(bBuildingStarted && ( ! bCityStartingComplete || ( ! bCityPlanStartSequenceComplete && iTotalObjectsToPostProcess > 0)) )
		CheckForHUDFramework()
		
		if(HudInstance)
			; Make sure the hud is still showing
			UpdateHUDProgress(iProgressStage_ShowHUD, 0)
		endif
	endif
EndFunction

Function CheckForHUDFramework()
	; Check if HUDFramework was installed or removed
	if( ! HudInstance)
		if(Game.IsPluginInstalled("HUDFramework.esm"))	
			HudInstance = Game.GetFormFromFile(0xF99, "HUDFramework.esm").CastAs("HUDFramework")
		elseif(Game.IsPluginInstalled("HUDFramework.esp"))
			HudInstance = Game.GetFormFromFile(0xF99, "HUDFramework.esp").CastAs("HUDFramework")
		endif
	elseif( ! Game.IsPluginInstalled("HUDFramework.esm") && ! Game.IsPluginInstalled("HUDFramework.esp"))
		HudInstance = None
	endif
	
	if(HudInstance)
		StartTimer(3.0, iTimerID_RegisterHUDWidgets) ; Give HUDFramework to finish initialization or RegisterWidgets will fail

		bHUDFrameworkInstalled = true
		bShowProgressMessages = false
		bShowProgressCompletePopup = false
		bShowProgressMeter = true
		GoToState("")			
	else
		bShowProgressMessages = true
		bShowProgressCompletePopup = true
		bShowProgressMeter = false
		GoToState("NoHud")
	endif
EndFunction


Function HUD_WidgetLoaded(string asWidget)
	Debug.Trace("Conqueror HUD Framework Widget " + asWidget + " successfully loaded!")
EndFunction


Function RegisterHUDWidgets()	
	Var[] Args = new Var[1]
	Args[0] = sProgressWidget
	Var WidgetCheck = HudInstance.CallFunction("GetWidgetByID", Args)
	
	; Progress Meter
	if( ! WidgetCheck)
		Args = new Var[6]
		Args[0] = Self as ScriptObject
		Args[1] = sProgressWidget
		Args[2] = fProgressWidgetX
		Args[3] = fProgressWidgetY
		Args[4] = true
		Args[5] = true
		
		HudInstance.CallFunction("RegisterWidget", Args)
		
		; NOTE: If adding additional widgets, we don't need to wait here
		Args = new Var[1]
		Args[0] = sProgressWidget
		WidgetCheck = HudInstance.CallFunction("GetWidgetByID", Args)
		if( ! WidgetCheck)
			StartTimer(2.0, iTimerID_RegisterHUDWidgets)
			return
		endif
	endif
EndFunction


Function ScrapCars(WorkshopScript akWorkshopRef)
	if(akWorkshopRef)
		while(bCarCleanupInProgress || CarCleanupQuest.IsRunning() || CarCleanupQuest.IsStarting())
			Utility.Wait(3.0)
		endWhile
		
		bCarCleanupInProgress = true
		
		ObjectReference kScrapCenter = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
		
		if( ! kScrapCenter)
			kScrapCenter = akWorkshopRef
		endif
		
		ScrapCenter.ForceRefTo(kScrapCenter)
		CarCleanupQuest.Start()
		
		int i = 0
		while(i < CollectedScrap.GetCount())
			ObjectReference kCarRef = CollectedScrap.GetAt(i)
			
			if(kCarRef && kCarRef.IsWithinBuildableArea(akWorkshopRef))
				PlaceObjectManager.ScrapObject(kCarRef, false)
			endif
			
			i += 1
		endWhile
		
		CarCleanupQuest.Stop()
		bCarCleanupInProgress = false
	endif
EndFunction


Function UpdateQuestChecks()
	CheckForHUDFramework()
	
	if(MQ101.GetStageDone(12) && ( ! MQ101.IsRunning() || ! MirrorCharGenScene.IsPlaying())) ; Character creation done
		if(SSMasterQuest.GetStageDone(20))
			bSafeToStartBuilding = true
			
			if(bAutoStartWizardComplete && ! bBuildingStarted)
				StartCityPlanBuilding()
			endif
		else
			RegisterForRemoteEvent(SSMasterQuest, "OnStageSet")
		endif
		
		if( ! WorkshopParent.PlayerOwnsAWorkshop)
			HolotapeRunFlag.SetValue(1.0)
			PrepareToRunWizard()
		else
			RegisterForRemoteEvent(WorkshopParent, "OnQuestInit")
		endif
	else
		RegisterForRemoteEvent(MirrorCharGenScene, "OnEnd")
	endif
EndFunction

Function PrepareToRunWizard()
	if(bAutoStartWizardComplete || bPreparationRunning || bPreparationComplete)
		return
	endif
	
	bPreparationRunning = true
	
	; Show player performance wizard immediately
	OptionsManager.ShowPerformanceWizard()
	
	; Setup some default options based on performance
	if(OptionsManager.iSystemLevel < 3)
		bAllowUpgrades = false
	endif
	
	if( ! SimParent.IsRunning())
		SimParent.Start()
		
		SimParent.CheckForExpansions()
	endif
	
	PrepareCityPlans()
	PrepareSettlementNames()
	PreparePreConqueredSettlements()
	
	OutpostManager.UpdateAddonFactionControlData()
	PrepareFactions()
	
	AddInventoryEventFilter(None)
	RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
	RegisterForRemoteEvent(HoldingContainer_Intermediary.GetRef(), "OnItemAdded")
	
	AutoBuildParent.UpdateWorkshopDynamicDataStore()

	
	bPreparationComplete = true
	bPreparationRunning = false
	
	; Show the wizard
	RunStartCityPlansWizard()
EndFunction


Function EndWizard(Bool abNotUsingSystem = false)
	RemoveInventoryEventFilter(None)
	
	UnRegisterForRemoteEvent(PlayerRef, "OnItemAdded")
	
	if(abNotUsingSystem)
		UpdateHUDProgress(iProgressStage_HideHUD, 0)
		UnregisterForAllEvents()
	endif
EndFunction


Function PrepareCityPlans()
	; Clear out previous items - necessary if Reset Lists option called
	ObjectReference kHoldingContainer = HoldingContainer_CityPlans.GetRef()
	ObjectReference kVendorContainer = PhantomVendorContainer_CityPlans.GetRef()
	kHoldingContainer.RemoveAllItems()
	kVendorContainer.RemoveAllItems()
	PlayerRef.RemoveItem(CityPlansList, -1, abSilent = true)
	
	int i = 0
	while(i < SettlementSelectForms.Length)
		PlayerRef.RemoveItem(SettlementSelectForms[i], -1, abSilent = true)
			
		i += 1
	endWhile
	
	WorkshopsWithCityPlans = new WorkshopScript[0]
	CityPlanLockout[] CityPlanLocks = CityPlanManager.CityPlanLocks
	
	i = 0
	int iSize = DefaultCityPlansList.GetSize()
	
	while(i < iSize)
		SimSettlements:CityPlan thisPlan = DefaultCityPlansList.GetAt(i) as SimSettlements:CityPlan
		
		if(Game.IsPluginInstalled(thisPlan.WorkbenchRefPlugin))
			WorkshopScript PlanWorkshop = Game.GetFormFromFile(thisPlan.WorkbenchRefID, thisPlan.WorkbenchRefPlugin) as WorkshopScript
			
			if(PlanWorkshop && CityPlanManager.CheckPlanEligibility(thisPlan) && ( ! thisPlan.bHighEndOnly || PerformanceSetting_UseComplexCityPlans.GetValue() == 1))
				if(WorkshopsWithCityPlans.Find(PlanWorkshop) < 0)
					WorkshopsWithCityPlans.Add(PlanWorkshop)
				endif
				
				if(kVendorContainer.GetItemCount(thisPlan) == 0)
					kVendorContainer.AddItem(thisPlan)
				endif
				
				ConqCityPlansList.AddForm(thisPlan)
				ConqAllowedCityPlansList.AddForm(thisPlan)
			else
				ModTraceCustom(sConquerorLog, "[CP Starter] PrepareCityPlans: Excluding city plan due to a missing workshop or a failed eligibility check: " + thisPlan)
			endif
		endif
		
		i += 1
	endWhile
	
	
	i = 0
	iSize = CityPlansList.GetSize()
	
	while(i < iSize)
		SimSettlements:CityPlan thisPlan = CityPlansList.GetAt(i) as SimSettlements:CityPlan
		
		if(Game.IsPluginInstalled(thisPlan.WorkbenchRefPlugin))
			WorkshopScript PlanWorkshop = Game.GetFormFromFile(thisPlan.WorkbenchRefID, thisPlan.WorkbenchRefPlugin) as WorkshopScript
			
			if(PlanWorkshop)
				if(WorkshopsWithCityPlans.Find(PlanWorkshop) < 0)
					WorkshopsWithCityPlans.Add(PlanWorkshop)
				endif
				
				if(kVendorContainer.GetItemCount(thisPlan) == 0)
					kVendorContainer.AddItem(thisPlan)
				endif
				
				ConqCityPlansList.AddForm(thisPlan)
				ConqAllowedCityPlansList.AddForm(thisPlan)
			else
				ModTraceCustom(sConquerorLog, "[CP Starter] PrepareCityPlans: Excluding city plan due to the settlement failing to be found: " + thisPlan)
			endif
		else
			ModTraceCustom(sConquerorLog, "[CP Starter] PrepareCityPlans: Excluding city plan due to the settlement not being installed: " + thisPlan)
		endif
		
		i += 1
	endWhile
EndFunction


Function PrepareSettlementNames()
	ObjectReference kSpawnAt = SafeSpawnPoint.GetRef()
	ObjectReference kHoldingContainer = HoldingContainer_Settlements.GetRef()
	ObjectReference kVendorContainer = PhantomVendorContainer_Settlements.GetRef()
	CityPlanLockout[] CityPlanLocks = CityPlanManager.CityPlanLocks
	ApplyToWorkshops = new WorkshopScript[0]
	SortedWorkshops = new WorkshopScript[0]
	
	kHoldingContainer.RemoveAllItems()
	kVendorContainer.RemoveAllItems()
	
	; Make reference copies of workshops arrays so we don't have to continuously pester WorkshopParent
	Workshops = WorkshopParent.Workshops
	WorkshopLocations = WorkshopParent.WorkshopLocations
	
	int i = 0
	while(i < WorkshopLocations.Length)
		if(Workshops.Length > i && WorkshopsWithCityPlans.Find(Workshops[i]) >= 0)
			SettlementNameAliases[i].ForceLocationTo(WorkshopLocations[i])
			
			ObjectReference kSelectableRef = kSpawnAt.PlaceAtMe(SettlementSelectForms[i])
			
			if(kSelectableRef)
				SettlementObjectAliases[i].ApplyToRef(kSelectableRef)
				
				; Our Phantom vendor is setup to only purchase stolen items so the player can't sell their own clothing.
				kSelectableRef.SetFactionOwner(MakeStolenItemsFaction)
				
				int j = 0
				Bool bWorkshopLocked = false
				Bool bSettlementFound = false
				while(j < CityPlanLocks.Length && ! bSettlementFound)
					if(CityPlanLocks[j].gController.GetValueInt() == 0)
						WorkshopScript lockedWorkshop = Game.GetFormFromFile(CityPlanManager.CityPlanLocks[j].iSettlementRefFormID, CityPlanLocks[j].sPluginName) as WorkshopScript
						
						if(Workshops[i] == lockedWorkshop)
							bWorkshopLocked = true
						endif
					endif
					
					j += 1
				endWhile
				
				; Move the locked ones to the holding container - on first view, the player will be handed those and explained that those might cause conflicts.
				if(bWorkshopLocked)
					if(kHoldingContainer.GetItemCount(SettlementSelectForms[i]) == 0)
						kHoldingContainer.AddItem(kSelectableRef)
					endif
				else
					ApplyToWorkshops.Add(Workshops[i]) ; We need to seed this in case the player doesn't alter anything
					
					if(kVendorContainer.GetItemCount(SettlementSelectForms[i]) == 0)
						kVendorContainer.AddItem(kSelectableRef)
					else
						ModTraceCustom(sConquerorLog, "Prevented from adding an additional copy of a settlement select form for settlement " + i + ": " + Workshops[i] + ". The select form is: " + kSelectableRef)
					endif
				endif				
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function PrepareFactions()
	; Clear out previous items - necessary if Reset Lists option called
	ObjectReference kHoldingContainer = HoldingContainer_Factions.GetRef()
	ObjectReference kVendorContainer = PhantomVendorContainer_Factions.GetRef()
	kHoldingContainer.RemoveAllItems()
	kVendorContainer.RemoveAllItems()
	
	Formlist FullFactionsList = OutpostManager.FactionControlDataPool
	PlayerRef.RemoveItem(FullFactionsList, -1, abSilent = true)
	
	int i = 0
	int iSize = FullFactionsList.GetSize()
	SimSettlements:FactionControlData[] PotentialControlForms = new SimSettlements:FactionControlData[0]
	Faction[] PotentialFactions = new Faction[0]
	
	; Find eligible data
	while(i < iSize)
		SimSettlements:FactionControlData thisFactionControlForm = FullFactionsList.GetAt(i) as SimSettlements:FactionControlData
		
		if(thisFactionControlForm.LightGuardForms != None || thisFactionControlForm.LightAttackerForm != None)
			; Control data is eligible
			PotentialControlForms.Add(thisFactionControlForm)
			PotentialFactions.Add(thisFactionControlForm.FactionForm)
		endif
		
		i += 1
	endWhile
	
	; Clear out default control forms if pack adds replacement
	i = PotentialControlForms.Length - 1
	while(i > 0)
		int currentPosition = PotentialFactions.Find(PotentialControlForms[i].FactionForm)
		int iCount = 0
		while(currentPosition >= 0)
			iCount += 1
			
			if(currentPosition + 1 < PotentialControlForms.Length)
				currentPosition = PotentialFactions.Find(PotentialControlForms[i].FactionForm, currentPosition + 1)
			else
				currentPosition = -1 ; No additional potential factions
			endif
		endWhile
		
		if(iCount > 1 && DefaultFactionControlList.Find(PotentialControlForms[i]) >= 0)
			; There are multiple for this faction, so cut out the default
			PotentialControlForms.Remove(i)
		endif
		
		i -= 1
	endWhile
	
	i = 0
	while(i < PotentialControlForms.Length)
		if(IsFactionControlDataUnlocked(PotentialControlForms[i]))
			if(kVendorContainer.GetItemCount(PotentialControlForms[i]) == 0)
				kVendorContainer.AddItem(PotentialControlForms[i])
			endif
				
			AllowedFactionsList.AddForm(PotentialControlForms[i])
		else
			; Add locked factions to holding container so player can overrride
			if(kHoldingContainer.GetItemCount(PotentialControlForms[i]) == 0)
				kHoldingContainer.AddItem(PotentialControlForms[i])
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function PreparePreConqueredSettlements()
	ObjectReference kSpawnAt = SafeSpawnPoint.GetRef()
	CityPlanLockout[] CityPlanLocks = CityPlanManager.CityPlanLocks	
	ObjectReference kHoldingContainer = HoldingContainer_PreConqueredSettlements.GetRef()
	ObjectReference kVendorContainer = PhantomVendorContainer_PreConqueroredSettlements.GetRef()
	PreconquerWorkshops = new WorkshopScript[0]
	
	kHoldingContainer.RemoveAllItems()
	kVendorContainer.RemoveAllItems()
	
	; Make copies of workshopparent arrays to avoid constant querying
	Workshops = WorkshopParent.Workshops
	WorkshopLocations = WorkshopParent.WorkshopLocations
	
	int i = 0
	while(i < WorkshopLocations.Length)
		if(Workshops.Length > i)
			SettlementNameAliases[i].ForceLocationTo(WorkshopLocations[i])
			
			ObjectReference kSelectableRef = kSpawnAt.PlaceAtMe(SettlementSelectForms[i])
			
			if(kSelectableRef)
				SettlementObjectAliases[i].ApplyToRef(kSelectableRef)
				
				; Our Phantom vendor is setup to only purchase stolen items so the player can't sell their own clothing.
				kSelectableRef.SetFactionOwner(MakeStolenItemsFaction)
				
				int j = 0
				Bool bWorkshopLocked = false
				Bool bSettlementFound = false
				while(j < CityPlanLocks.Length && ! bSettlementFound)
					if(CityPlanLocks[j].gController.GetValueInt() == 0)
						WorkshopScript lockedWorkshop = Game.GetFormFromFile(CityPlanManager.CityPlanLocks[j].iSettlementRefFormID, CityPlanLocks[j].sPluginName) as WorkshopScript
						
						if(Workshops[i] == lockedWorkshop)
							bWorkshopLocked = true
						endif
					endif
					
					j += 1
				endWhile
				
				; Move locked and those without city plans - this will make it more likely we don't grab "non-settlements" such as our dummy settlement
				if(Workshops[i] == NukaWorldDummyWorkshop)
					; Skip this - Bethesda set up something in a silly way for the gang linked workshops
				elseif(WorkshopsWithCityPlans.Find(Workshops[i]) < 0 || bWorkshopLocked)
					if(kHoldingContainer.GetItemCount(SettlementSelectForms[i]) == 0)
						kHoldingContainer.AddItem(kSelectableRef)
					endif
					
					ModTraceCustom(sConquerorLog, "Found locked settlement: " + Workshops[i] + " " + WorkshopLocations[i])
				else
					PreconquerWorkshops.Add(Workshops[i]) ; We need to seed this in case the player doesn't alter anything
					if(kVendorContainer.GetItemCount(SettlementSelectForms[i]) == 0)
						kVendorContainer.AddItem(kSelectableRef)
					endif
				endif				
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Bool Function IsFactionControlDataUnlocked(SimSettlements:FactionControlData aFactionControlData)
	if(aFactionControlData.GlobalRequirements && aFactionControlData.GlobalRequirements.Length)
		int i = 0
		while(i < aFactionControlData.GlobalRequirements.Length)
			if(aFactionControlData.GlobalRequirements[i].gGlobal.GetValue() != aFactionControlData.GlobalRequirements[i].fValue)
				return false
			endif
			
			i += 1
		endWhile
	endif
	
	if(aFactionControlData.QuestRequirements && aFactionControlData.QuestRequirements.Length)
		int i = 0
		while(i < aFactionControlData.QuestRequirements.Length)
			Quest thisQuest = aFactionControlData.QuestRequirements[i].QuestToCheck
			if( ! thisQuest && aFactionControlData.QuestRequirements[i].sPlugin != "")
				thisQuest = Game.GetFormFromFile(aFactionControlData.QuestRequirements[i].iFormID, aFactionControlData.QuestRequirements[i].sPlugin) as Quest
			endif
			
			if(thisQuest)								
				if( ! thisQuest.GetStageDone(aFactionControlData.QuestRequirements[i].iStage))
					return false
				endif
			endif
			
			i += 1
		endWhile
	endif
	
	return true
EndFunction


Function ShowSettlementSelect()
	ObjectReference kHoldingContainer = HoldingContainer_Settlements.GetRef()
	Actor kVendorRef = PhantomVendor_Settlements.GetRef() as Actor

	; Move all settlements from holding container to player inventory
	kHoldingContainer.SetFactionOwner(MakeStolenItemsFaction)
	kHoldingContainer.RemoveAllItems(HoldingContainer_Intermediary.GetRef(), abKeepOwnership = true)
	
	RegisterForMenuOpenCloseEvent("BarterMenu")
	iLastBarterType = iBarterType_Settlements
	
	; Display barter menu
	kVendorRef.ShowBarterMenu()
	
	if( ! bLockoutWarningShown)
		; If first time, warn player about lockouts
		Explanation_SettlementLockout.Show()
		bLockoutWarningShown = true
	endif
EndFunction


Function ShowCityPlanSelect()
	Notice_GeneratingCityPlanList.Show()
	
	ObjectReference kHoldingContainer = HoldingContainer_CityPlans.GetRef()
	ObjectReference kVendorContainer = PhantomVendorContainer_CityPlans.GetRef()
	Actor kVendorRef = PhantomVendor_CityPlans.GetRef() as Actor
	
	int i = 0
	int iSize = ConqCityPlansList.GetSize()
	while(i < iSize)
		SimSettlements:CityPlan thisPlan = ConqCityPlansList.GetAt(i) as SimSettlements:CityPlan
		
		if(thisPlan)
			int j = 0
			bool bMatchFound = false
			while(j < ApplyToWorkshops.Length && ! bMatchFound)
				if(PlanMatchesWorkshop(thisPlan, ApplyToWorkshops[j]))
					bMatchFound = true
					
					if(bFirstCityPlanSelectAttempt && kVendorContainer.GetItemCount(thisPlan) == 0)
						kVendorContainer.AddItem(thisPlan)
					endif
				endif
				
				j += 1
			endWhile
			
			if( ! bMatchFound)
				; Player deselected this settlement
				kVendorContainer.RemoveItem(thisPlan, -1)
				kHoldingContainer.RemoveItem(thisPlan, -1)
			endif
		endif
		
		i += 1 
	endWhile
	
	if(bFirstCityPlanSelectAttempt)
		bFirstCityPlanSelectAttempt = false	
	else
		; Give all remaining holding plans (ie. the ones the player opted to exclude for the current settlement set)
		kHoldingContainer.SetFactionOwner(MakeStolenItemsFaction)
		kHoldingContainer.RemoveAllItems(HoldingContainer_Intermediary.GetRef(), abKeepOwnership = true)
	endif
		
	RegisterForMenuOpenCloseEvent("BarterMenu")
	iLastBarterType = iBarterType_CityPlans
	
	; Display barter menu
	kVendorRef.ShowBarterMenu()
	
	if( ! bCityPlanSelectExplanationShown)
		Explanation_CityPlanScreen.Show()
		bCityPlanSelectExplanationShown = true
	endif
EndFunction


Function ShowFactionSelect()
	ObjectReference kHoldingContainer = HoldingContainer_Factions.GetRef()
	Actor kVendorRef = PhantomVendor_Factions.GetRef() as Actor

	; Move all settlements from holding container to player inventory
	kHoldingContainer.SetFactionOwner(MakeStolenItemsFaction)
	kHoldingContainer.RemoveAllItems(HoldingContainer_Intermediary.GetRef(), abKeepOwnership = true)
	
	RegisterForMenuOpenCloseEvent("BarterMenu")
	iLastBarterType = iBarterType_Factions
	
	; Display barter menu
	kVendorRef.ShowBarterMenu()
	
	if( ! bFactionLockoutExplanationShown)
		; If first time, warn player about lockouts
		Explanation_FactionLockout.Show()
		bFactionLockoutExplanationShown = true
	endif
EndFunction


Function ShowPreConqueredSettlementSelect()
	ObjectReference kHoldingContainer = HoldingContainer_PreConqueredSettlements.GetRef()
	Actor kVendorRef = PhantomVendor_PreConqueroredSettlements.GetRef() as Actor

	; Move all settlements from holding container to player inventory
	kHoldingContainer.SetFactionOwner(MakeStolenItemsFaction)
	kHoldingContainer.RemoveAllItems(HoldingContainer_Intermediary.GetRef(), abKeepOwnership = true)
	
	RegisterForMenuOpenCloseEvent("BarterMenu")
	iLastBarterType = iBarterType_PreConqueredSettlements
	
	; Display barter menu
	kVendorRef.ShowBarterMenu()
	
	if( ! bPreConquerSettlementsExplanationShown)
		; If first time, warn player about lockouts and explain that even settlements without city plans can be pre-populated
		Explanation_PreConquerorSettlementSelect.Show()
		bPreConquerSettlementsExplanationShown = true
	endif
EndFunction



Function RunStartCityPlansWizard()
	; Use AutoRun Cities?
	int iConfirm = Wizard_Confirm.Show()
	
	if(iConfirm == 1) ; Player chose No
		iConfirm = Wizard_DeclineConfirm.Show()
		
		if(iConfirm == 0) ; Player committed to choice
			EndWizard(abNotUsingSystem = true)
			
			return
		else
			StartTimer(0.1, iTimerID_ReshowWizard)
			return
		endif
	endif
	
	Setting_SelfStartingCities.SetValue(1.0)

	; Show options
	ShowWizardMenu(Wizard_OptionsMenu_Main)
EndFunction


Function ShowWizardMenu(Message aMenu)
	int iOption = aMenu.Show()

	HandleWizardOption(aMenu, iOption)	
EndFunction


Function HandleWizardOption(Message aMenu, Int aiSelectedOption)
	if(aMenu == Wizard_OptionsMenu_Main)
		if(aiSelectedOption == 0)
			if(CityPlansList.GetSize() <= ConquerorIncludedCityPlansList.GetSize())
				; In case player just installed Conqueror we should let them know they need to install City Plans
				Warning_MissingCityPlans.Show()
			endif
			
			ShowWizardMenu(Wizard_ApproveConfirm)
		elseif(aiSelectedOption == 1)
			ShowWizardMenu(Wizard_DeclineConfirm)
		elseif(aiSelectedOption == 2)
			ShowWizardMenu(Wizard_OptionsMenu_SettlementsAndCityPlans)
		elseif(aiSelectedOption == 3)
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 4)
			ShowWizardMenu(Wizard_OptionsMenu_Settlers)
		elseif(aiSelectedOption == 5)
			ShowWizardMenu(Wizard_OptionsMenu_Randomization)
		elseif(aiSelectedOption == 6)
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 7)
			ShowWizardMenu(Wizard_OptionsMenu_ProgressNotifications)
		endif
	elseif(aMenu == Wizard_OptionsMenu_SettlementsAndCityPlans)
		if(aiSelectedOption == 0)
			ShowWizardMenu(Wizard_OptionsMenu_Main) ; Return to main menu
		elseif(aiSelectedOption == 1)
			ShowSettlementSelect()
		elseif(aiSelectedOption == 2)
			ShowCityPlanSelect()
		elseif(aiSelectedOption == 3)
			Notice_UpdatingCityPlanList.Show()
			PrepareCityPlans()
			PrepareSettlementNames()
			ShowWizardMenu(Wizard_OptionsMenu_SettlementsAndCityPlans)
		endif
	elseif(aMenu == Wizard_OptionsMenu_Levels)
		if(aiSelectedOption == 0)
			ShowWizardMenu(Wizard_OptionsMenu_Main) ; Return to main menu
		elseif(aiSelectedOption >= 1 && aiSelectedOption <= 4)
			int iLevelSelected = Wizard_OptionsMenu_Levels_Starting.Show(iNonRandomStartingLevel as Float)
			
			if(iLevelSelected > 2 && ! bHigherLevelWarningShown && OptionsManager.iSystemLevel < 3)
				bHigherLevelWarningShown = true
				Warning_DangerOfHigherLevels.Show()
			else
				iNonRandomStartingLevel = iLevelSelected
			endif
			
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 5)
			if( ! bHigherLevelWarningShown && OptionsManager.iSystemLevel < 3)
				bHigherLevelWarningShown = true
				Warning_DangerOfHigherLevels.Show()
			else
				bAllowUpgrades = false
			endif
			
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 6)
			bAllowUpgrades = true
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 7)
			bPlotsMatchCityLevel = false
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 8)
			bPlotsMatchCityLevel = true
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 9)
			bDesignersChoice = false
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		elseif(aiSelectedOption == 10)
			bDesignersChoice = true
			ShowWizardMenu(Wizard_OptionsMenu_Levels)
		endif
	elseif(aMenu == Wizard_OptionsMenu_Settlers)
		if(aiSelectedOption == 0)
			ShowWizardMenu(Wizard_OptionsMenu_Main) ; Return to main menu
		elseif(aiSelectedOption == 1)
			bAllowPopulationGrowth = false
						
			ShowWizardMenu(Wizard_OptionsMenu_Settlers)
		elseif(aiSelectedOption == 2)
			bAllowPopulationGrowth = true
			
			ShowWizardMenu(Wizard_OptionsMenu_Settlers)
		elseif(aiSelectedOption >= 3 && aiSelectedOption <= 12)
			int iSelected = Wizard_OptionsMenu_Settlers_Starting.Show(fNonRandomPopulationPercentage * 100)
			
			fNonRandomPopulationPercentage = (iSelected + 1) as Float/10
			
			ShowWizardMenu(Wizard_OptionsMenu_Settlers)
		elseif(aiSelectedOption == 13)
			if( ! bCivilianExplanationShown)
				bCivilianExplanationShown = true
				Explanation_Civilians.Show()
			else
				bUseCivilians = false
			endif
			
			ShowWizardMenu(Wizard_OptionsMenu_Settlers)
		elseif(aiSelectedOption == 14)
			bUseCivilians = true
			
			ShowWizardMenu(Wizard_OptionsMenu_Settlers)
		endif
	elseif(aMenu == Wizard_OptionsMenu_Randomization)
		if(aiSelectedOption == 0)
			ShowWizardMenu(Wizard_OptionsMenu_Main) ; Return to main menu
		else 
			if(aiSelectedOption == 1)
				fMinStartingSettlementPercentage = -1.0
				fMaxStartingSettlementPercentage = -1.0
			elseif(aiSelectedOption == 2)
				fMinStartingSettlementPercentage = 0.5
				fMaxStartingSettlementPercentage = 1.0
			elseif(aiSelectedOption >= 3 && aiSelectedOption <= 12)
				Int iSelected = Wizard_OptionsMenu_Randomization_Settlements_Min.Show(fMinStartingSettlementPercentage * 100)
				
				fMinStartingSettlementPercentage = (iSelected + 1) as Float/10
				
				if(fMinStartingSettlementPercentage > fMaxStartingSettlementPercentage)
					fMaxStartingSettlementPercentage = fMinStartingSettlementPercentage
				endif
			elseif(aiSelectedOption >= 13 && aiSelectedOption <= 22)
				Int iSelected = Wizard_OptionsMenu_Randomization_Settlements_Max.Show(fMaxStartingSettlementPercentage * 100)
				
				fMaxStartingSettlementPercentage = (iSelected + 1) as Float/10
				
				if(fMaxStartingSettlementPercentage < fMinStartingSettlementPercentage)
					fMinStartingSettlementPercentage = fMaxStartingSettlementPercentage
				endif
			elseif(aiSelectedOption == 23)
				iMinStartingLevel = -1
				iMaxStartingLevel = -1
			elseif(aiSelectedOption == 24)
				iMinStartingLevel = 0
				iMaxStartingLevel = 2
				
				if(OptionsManager.iSystemLevel >= 3)
					iMaxStartingLevel = 3
				endif
			elseif(aiSelectedOption >= 25 && aiSelectedOption <= 28)
				Int iSelected = Wizard_OptionsMenu_Randomization_Levels_Min.Show(iMinStartingLevel)
				
				iMinStartingLevel = iSelected
				
				if(iMinStartingLevel > iMaxStartingLevel)
					iMaxStartingLevel = iMinStartingLevel
				endif
			elseif(aiSelectedOption >= 29 && aiSelectedOption <= 32)
				Int iSelected = Wizard_OptionsMenu_Randomization_Levels_Max.Show(iMaxStartingLevel)
				
				iMaxStartingLevel = iSelected
				
				if(iMaxStartingLevel < iMinStartingLevel)
					iMinStartingLevel = iMaxStartingLevel
				endif
			elseif(aiSelectedOption == 33)
				fMinStartingPopulationPercentage = -1.0
				fMaxStartingPopulationPercentage = -1.0
			elseif(aiSelectedOption == 34)
				fMinStartingPopulationPercentage = 0.5
				fMaxStartingPopulationPercentage = 1.0
			elseif(aiSelectedOption >= 35 && aiSelectedOption <= 44)
				Int iSelected = Wizard_OptionsMenu_Randomization_Settlers_Min.Show(fMinStartingPopulationPercentage * 100)
				
				fMinStartingPopulationPercentage = (iSelected + 1) as Float/10
				
				if(fMinStartingPopulationPercentage > fMaxStartingPopulationPercentage)
					fMaxStartingPopulationPercentage = fMinStartingPopulationPercentage
				endif
			elseif(aiSelectedOption >= 45 && aiSelectedOption <= 54)
				Int iSelected = Wizard_OptionsMenu_Randomization_Settlers_Max.Show(fMaxStartingPopulationPercentage * 100)
				
				fMaxStartingPopulationPercentage = (iSelected + 1) as Float/10
				
				if(fMaxStartingPopulationPercentage < fMinStartingPopulationPercentage)
					fMinStartingPopulationPercentage = fMaxStartingPopulationPercentage
				endif
			endif
			
			ShowWizardMenu(Wizard_OptionsMenu_Randomization)
		endif
	elseif(aMenu == Wizard_OptionsMenu_WarOptions)
		if(aiSelectedOption == 0) ; Return to main
			ShowWizardMenu(Wizard_OptionsMenu_Main)
		elseif(aiSelectedOption == 1)
			bPreConquerSettlements = true
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 2)
			bPreConquerSettlements = false
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 3)
			if( ! bFactionGuardDensityExplanationShown)
				Explanation_FactionGuardDensity.Show()
				bFactionGuardDensityExplanationShown = true
			endif
			
			iFactionGuardDensity = 1 ; Low
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 4)
			iFactionGuardDensity = 2 ; Medium
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 5)
			iFactionGuardDensity = 3 ; High
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 6)
			iFactionGuardDensity = 0 ; Return to random
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 7)
			ShowFactionSelect()
		elseif(aiSelectedOption == 8)
			ShowPreConqueredSettlementSelect()
		elseif(aiSelectedOption == 9)
			bConquerorsHostile = false
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 10)
			bConquerorsHostile = true
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 11)
			bLiberatorsHostile = false
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 12)
			bLiberatorsHostile = true
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 13)
			Setting_FactionDecorations.SetValueInt(0)
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		elseif(aiSelectedOption == 14)
			Setting_FactionDecorations.SetValueInt(1)
			ShowWizardMenu(Wizard_OptionsMenu_WarOptions)
		endif
	elseif(aMenu == Wizard_OptionsMenu_ProgressNotifications)
		if(aiSelectedOption == 0) ; Return to main
			ShowWizardMenu(Wizard_OptionsMenu_Main)
		else
			if(aiSelectedOption == 1)
				bShowProgressMeter = false
			elseif(aiSelectedOption == 2)
				bShowProgressMeter = true
			elseif(aiSelectedOption == 3)
				bShowProgressMessages = false
			elseif(aiSelectedOption == 4)
				bShowProgressMessages = true
			elseif(aiSelectedOption == 5)
				bShowProgressCompletePopup = false
			elseif(aiSelectedOption == 6)
				bShowProgressCompletePopup = true
			endif
			
			ShowWizardMenu(Wizard_OptionsMenu_ProgressNotifications)
		endif
	elseif(aMenu == Wizard_ApproveConfirm)
		if(aiSelectedOption == 0) ; Player changed their mind
			ShowWizardMenu(Wizard_OptionsMenu_Main)
		elseif(aiSelectedOption == 1)			
			EndWizard()
			PrepareCityPlanBuilding() ; Prepare and Start the building
		elseif(aiSelectedOption == 2)
			ShowWizardMenu(Wizard_DeclineConfirm)
		endif
	elseif(aMenu == Wizard_DeclineConfirm)
		if(aiSelectedOption == 0) ; Player confirmed
			EndWizard(abNotUsingSystem = true)
		elseif(aiSelectedOption == 1) ; Player changed mind
			ShowWizardMenu(Wizard_OptionsMenu_Main)
		endif
	endif
EndFunction


; Copied from CityPlanManager
Bool Function PlanMatchesWorkshop(SimSettlements:CityPlan aPlan, WorkshopScript akWorkshopRef)
	if( ! Game.IsPluginInstalled(aPlan.WorkbenchRefPlugin))
		return false
	endif
	
	WorkshopScript PlanWorkshop = Game.GetFormFromFile(aPlan.WorkbenchRefID, aPlan.WorkbenchRefPlugin) as WorkshopScript
	
	if(PlanWorkshop != None && PlanWorkshop == akWorkshopRef)
		return true
	endif
	
	return false
EndFunction


Function PrepareCityPlanBuilding()
	UpdateHUDProgress(iProgressStage_ShowHUD, 0)	
	
	Utility.Wait(2.0)
	
	UpdateHUDProgress(iProgressStage_Preparation, 0)
		
	int iBuild = ApplyToWorkshops.Length
	
	if(fMinStartingSettlementPercentage > 0 && fMinStartingSettlementPercentage < 1)
		Float fPercentage = Utility.RandomFloat(fMinStartingSettlementPercentage, fMaxStartingSettlementPercentage)
		
		iBuild = Math.Ceiling(iBuild * fPercentage)
		
		; Use SortedWorkshops array to build a random collection of iBuild count from ApplyToWorkshops
		while(SortedWorkshops.Length < iBuild)
			int j = 0
			while(j < ApplyToWorkshops.Length)
				; 25% chance each will be added up to iBuild count, to ensure we get some randomization and not just always the first iBuild
				if(Utility.RandomInt(0, 3) == 0 && SortedWorkshops.Find(ApplyToWorkshops[j]) < 0)
					SortedWorkshops.Add(ApplyToWorkshops[j])
				endif
				
				j += 1
			endWhile
		endWhile
		
		; Copy the random collection back to the ApplyToWorkshops array
		ApplyToWorkshops = new WorkshopScript[0]
		
		int j = 0
		while(j < SortedWorkshops.Length)
			ApplyToWorkshops.Add(SortedWorkshops[j])
			
			j += 1 
		endWhile
		
		; Clear the SortedWorkshops array so we can re-use it
		SortedWorkshops = new WorkshopScript[0]
	endif	
	
	int i = 0
	while(i < ApplyToWorkshops.Length)
		int iWorkshopID = ApplyToWorkshops[i].GetWorkshopID()
		
		if(fMinStartingPopulationPercentage > -1)
			float fMax = fMaxStartingPopulationPercentage
			
			if(fMax < 0.0)
				fMax = 1.0
			elseif(fMax < fMinStartingPopulationPercentage)
				fMax = fMinStartingPopulationPercentage
			endif
			
			fStartingNPCPercentage[iWorkshopID] = Utility.RandomFloat(fMinStartingPopulationPercentage, fMax)
		else
			fStartingNPCPercentage[iWorkshopID] = fNonRandomPopulationPercentage
		endif
		
		if(iMinStartingLevel > -1)
			int iMax = iMaxStartingLevel
			
			if(iMax < 0)
				iMax = iMaxCityLevel
			elseif(iMax < iMinStartingLevel)
				iMax = iMinStartingLevel
			endif
			
			iStartingLevel[iWorkshopID] = Utility.RandomInt(iMinStartingLevel, iMax)
		else
			iStartingLevel[iWorkshopID] = iNonRandomStartingLevel
		endif
	
		i += 1
	endWhile
	
	if( ! bPreConquerSettlements)
		; Make sure that if player turned this option off, we don't accidentally use the settings they played with
		PreconquerWorkshops = new WorkshopScript[0]
	endif
	
	bAutoStartWizardComplete = true
		; 4.0.1 - Eliminating the need for the alias as it could prevent the quest from starting
	; ObjectReference kStartPointRef = ClosestWorkshopToStart.GetRef()
	ObjectReference kStartPointRef = Game.GetFormFromFile(iFormID_SanctuaryWorkshopRef, "Fallout4.esm") as ObjectReference ; 4.0.1
	DetermineCityPlanOrder(kStartPointRef)
		
	UpdateHUDProgress(iProgressStage_Preparation, 100)
	
	if(bSafeToStartBuilding)
		StartCityPlanBuilding()
	endif
EndFunction



Struct DistanceWorkshopMap
	Float fDistance
	Int iWorkshopID
EndStruct

Function DetermineCityPlanOrder(ObjectReference akStartRef)
	; Sort settlements by closest proximity to player
	WorkshopScript[] CurrentWorkshops = ApplyToWorkshops
	SortedWorkshops = new WorkshopScript[0]
	
	int i = 0
	DistanceWorkshopMap[] DistanceMaps = new DistanceWorkshopMap[0]
	
	while(i < CurrentWorkshops.Length)
		DistanceWorkshopMap thisDistanceMap = new DistanceWorkshopMap
			
		thisDistanceMap.fDistance = akStartRef.GetDistance(CurrentWorkshops[i])
		thisDistanceMap.iWorkshopID = i
		
		DistanceMaps.Add(thisDistanceMap)
		
		i += 1
	endWhile
	
	;Debug.Trace("DistanceMaps: " + DistanceMaps)
	
	Float fAbsurdHighDistance = 10000000.0
	i = 0
	while(i < DistanceMaps.Length)
		int j = 0
		
		Float fNextLowestDistance = fAbsurdHighDistance
		WorkshopScript kNextClosestWorkshop = None
		while(j < DistanceMaps.Length)
			if(SortedWorkshops.Find(CurrentWorkshops[DistanceMaps[j].iWorkshopID]) < 0)
				if(DistanceMaps[j].fDistance <= fNextLowestDistance)
					fNextLowestDistance = DistanceMaps[j].fDistance
					kNextClosestWorkshop = CurrentWorkshops[DistanceMaps[j].iWorkshopID]
				endif
			endif
			
			j += 1
		endWhile
		
		if(kNextClosestWorkshop != None)
			;Debug.Trace("Adding workshop to Sorted array: " + kNextClosestWorkshop + ", Distance = " + fNextLowestDistance)
			SortedWorkshops.Add(kNextClosestWorkshop)
		endif
		
		i += 1
	endWhile
	
	; Finally grab any with a really high distance - this can happen with settlements in internal cells
	i = 0
	while(i < DistanceMaps.Length)
		if(SortedWorkshops.Find(CurrentWorkshops[DistanceMaps[i].iWorkshopID]) < 0)
			SortedWorkshops.Add(CurrentWorkshops[DistanceMaps[i].iWorkshopID])
		endif
		
		i += 1
	endWhile
EndFunction


Function StartCityPlanBuilding()
	if(bBuildingStarted)
		return
	endif
	
	UpdateHUDProgress(iProgressStage_Placement, 0)
	
	Float fPlacementProgress = 0.0
	Int iCPsPlaced = 0
	Int iCPsToPlace = SortedWorkshops.Length
	
	bBuildingStarted = true
	
	Float fAllStarted = Utility.GetCurrentRealTime()
	fPreBuildStarted = fAllStarted
	
	ApplyToWorkshops = new WorkshopScript[0] ; Reuse to store the actual workshops we applied plans to in distance order
	
	if(SortedWorkshops.Length > 0)
		while(SortedWorkshops.Length > 0)	
			WorkshopScript thisWorkshop = SortedWorkshops[0]
			int iWorkshopID = thisWorkshop.GetWorkshopID()
			
			SimSettlements:CityPlan[] MatchingPlans = new SimSettlements:CityPlan[0]
			
			int j = 0
			int iSize = ConqAllowedCityPlansList.GetSize()
			while(j < iSize)
				SimSettlements:CityPlan thisPlan = ConqAllowedCityPlansList.GetAt(j) as SimSettlements:CityPlan
				if(PlanMatchesWorkshop(thisPlan, thisWorkshop))
					MatchingPlans.Add(thisPlan)
				endif
				
				j += 1
			endWhile
			
			; Pick a City Plan		
			if(MatchingPlans.Length > 0)
				SimSettlements:CityPlan SelectedPlan = MatchingPlans[Utility.RandomInt(0, MatchingPlans.Length - 1)]
				Float fStarted = Utility.GetCurrentRealTime()
				ModTraceCustom(sConquerorLog, " >>>>>>>>>>>> Starting background City Plan (" + SelectedPlan + " for settlement " + thisWorkshop + ", Timestamp: " + fStarted)
				AppliedPlans.Add(SelectedPlan)
				ApplyToWorkshops.Add(thisWorkshop)
				iApplyingToWorkshopID = iWorkshopID
				
				SelfStartCityPlan(thisWorkshop, SelectedPlan, iStartingLevel[iWorkshopID])
				
				iCPsPlaced += 1
				fPlacementProgress = (iCPsPlaced as Float/iCPsToPlace as Float) * 100
				
				if(bShowProgressMessages)
					ProgressNotification_Placement.Show(fPlacementProgress)
				endif
				
				UpdateHUDProgress(iProgressStage_Placement, fPlacementProgress as Int)
				
				ModTraceCustom(sConquerorLog, ">>>>>>>>>>>> Completed settlement " + thisWorkshop + " in " + (Utility.GetCurrentRealTime() - fStarted) + " seconds.")
			else
				ModTraceCustom(sConquerorLog, ">>>>>>>>>>>> Could not find City Plan for settlement " + thisWorkshop)
				
				iStartingLevel[iWorkshopID] = 0
				fStartingNPCPercentage[iWorkshopID] = 0.0
			endif
			
			SortedWorkshops.Remove(0)
		endWhile
	else
		UpdateHUDProgress(iProgressStage_Placement, 100)
	endif
	
	bCityStartingComplete = true
	;Debug.MessageBox("Finished placement of " + ApplyToWorkshops.Length + " City Plans in " + (Utility.GetCurrentRealTime() - fAllStarted) + " seconds.")
	ModTraceCustom(sConquerorLog, "Completed stage 1 of all city plans in " + (Utility.GetCurrentRealTime() - fAllStarted) + " seconds.")
	
	CompleteCityPlanBuilding()	
EndFunction


Function CompleteCityPlanBuilding()
	UnregisterForAllEvents()
	
	; Process these things in order of importance
	; Copy all of our city plan data to the SS datastores
	int i = 0
	while(i < AppliedPlans.Length)
		WorkshopScript thisWorkshop = Game.GetFormFromFile(AppliedPlans[i].WorkbenchRefID, AppliedPlans[i].WorkbenchRefPlugin) as WorkshopScript
		Int iWorkshopID = thisWorkshop.GetWorkshopID()
		
		if(iWorkshopID >= 0)
			RegisterForRemoteEvent(thisWorkshop.myLocation, "OnLocationLoaded")
			RegisterForDistanceLessThanEvent(thisWorkshop, PlayerRef, 2000.0)
			
			while(AutoBuildParent.WorkshopDataStore.Length <= iWorkshopID)
				; We need to wait for these data stores to be configured
				Utility.Wait(5.0)
			endWhile			
			
			Int iCityStage = iCityStage_Construction
			if(iStartingLevel[iWorkshopID] == iMaxCityLevel)
				iCityStage = iCityStage_Complete
			endif
			
			CityPlanManager.ResetCity(iWorkshopID, iCityStage)
			if( ! bAllowUpgrades)
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).iPlayerLockedCityUpgrades = 1
			endif
			
			if( ! bAllowPopulationGrowth)
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).iPlayerCappedSettlerCount = thisWorkshop.GetValue(PopulationAV) as Int
			endif
			
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).SettlementPlan = AppliedPlans[i]
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bBasePlotsAdded = true
			
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bSupplyCostPaid = false
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bIsUpgradeReady = false
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bIsLevelLocked = true
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).CityBuildLastUpgradeTime = Utility.GetCurrentGameTime()
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bBlueprintIndexesApplied = true
			
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).iLastSpawnedBedIndex = iLastSpawnIndex[iWorkshopID]
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).iLastSpawnedWorkObjectIndex = iLastSpawnIndex[iWorkshopID]
			
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).iCityLevel = iStartingLevel[iWorkshopID]
			
			CityPlanManager.RegisterManagedWorkshop(iWorkshopID)
			
			if(AppliedPlans[i].bForceNPCsCommandable)
				CityPlanManager.ForceAllWorkshopNPCsCommandable(thisWorkshop)
			endif
			
			if(AppliedPlans[i].CityLayers && AppliedPlans[i].CityLayers.GetSize() > 0)
				; Ensure the arrays are initialized
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ActiveCityLayerKeywords = new Keyword[0]
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ActiveSettlementLayers = new SimSettlements:CityPlanLayer[0]
				(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bLayerPlotsAdded = new Bool[0]
				
				int j = 0
				while(j < AppliedPlans[i].CityLayers.GetSize())
					SimSettlements:CityPlanLayer thisLayer = AppliedPlans[i].CityLayers.GetAt(j) as SimSettlements:CityPlanLayer
					
					if(thisLayer && ConqAppliedLayersList.HasForm(thisLayer))
						(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ActiveSettlementLayers.Add(thisLayer)
						(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).bLayerPlotsAdded.Add(true)
						
						(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).ActiveCityLayerKeywords.Add(thisLayer.LayerKeyword)
								
						; Add new entry to DataStore.LayerSpawnIndexes
						(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes.Add(new LayerSpawnIndexSet)
						
						; Setup last spawn indexes
						((AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes[(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes.Length - 1] as LayerSpawnIndexSet).iLastSpawnIndex = iLastSpawnIndex[iWorkshopID]
						
						((AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes[(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes.Length - 1] as LayerSpawnIndexSet).iLastSpawnedBedIndex = iLastSpawnIndex[iWorkshopID]
						
						((AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes[(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).LayerSpawnIndexes.Length - 1] as LayerSpawnIndexSet).iLastSpawnedWorkObjectIndex = iLastSpawnIndex[iWorkshopID]
					endif
					
					j += 1
				endWhile
			endif	
			
			(AutoBuildParent.WorkshopDataStore[iWorkshopID] as AutoBuilder:DynamicDataStore).iSupportedSettlers = iSupportedNPCCount[iWorkshopID]
		endif
		
		i += 1
	endWhile
	
		; Move all NewWorkshopObjects and PowerAnimationQueues over to the object spawn aliases 
	ObjectSpawner.NewWorkshopObjectQueue.AddRefCollection(NewWorkshopObjects)
	
	NewWorkshopObjects.RemoveAll()
	
	ObjectSpawner.PowerAnimationsQueue.AddRefCollection(PowerAnimationsQueue)
	
	PowerAnimationsQueue.RemoveAll()
	
	Float fPopulationProgress = 0.0
	Int iCPsPopulated = 0
	Int iCPsToPopulate = ApplyToWorkshops.Length
	Int iPreconquerGuardsSpawned = 0
	Int iPreconquerGuardsToSpawn = PreconquerWorkshops.Length
	
	; First configure faction ownership so we can be sure their factions are configured correctly before spawning settlers
	SimSettlements:FactionControlData[] PreconqueredBy = new SimSettlements:FactionControlData[PreconquerWorkshops.Length]
	
	i = 0
	while(i < PreconquerWorkshops.Length)
		SimSettlements:FactionControlData thisFactionControlForm = ChooseFactionForSettlement(PreconquerWorkshops[i])
		
		if(thisFactionControlForm != None)
			PreconqueredBy[i] = thisFactionControlForm		
			
			; Before creating NPCs, clear the location
			NextSettlementLocation.ForceLocationTo(PreconquerWorkshops[i].myLocation)
			EnemyKillerQuest.Start()
			
			int k = 0
			while(k < CollectedEnemies.GetCount())
				Actor thisNPC = CollectedEnemies.GetAt(k) as Actor
				
				if( ! thisNPC.IsInFaction(WorkshopNPCFaction) && ! thisNPC.IsInFaction(PhyllisFaction)) ; PhyllisFaction is to prevent killing the NPC in Egret Tours
					thisNPC.KillSilent()
				endif
				
				k += 1
			endWhile
			
			EnemyKillerQuest.Stop()
			
			if(PreconquerWorkshops[i].EnableAutomaticPlayerOwnership)
				; We're going to end up setting this to false so the player can't just rush past the enemies and take the workbench. Instead we'll need to monitor for these NPCs to die and then grant control that way
				OutpostManager.MonitorForPreconquerClear(PreconquerWorkshops[i])
			endif
			
			Actor BlakeRef = Game.GetFormFromFile(0x0006D3A2, "Fallout4.esm") as Actor
			
			ControlManager.CaptureSettlement(PreconquerWorkshops[i], CreateWSFWControlData(thisFactionControlForm), abSeverEnemySupplyLines = false, abRemoveEnemySettlers = false, abKillEnemySettlers = false, abCaptureTurrets = true, abCaptureContainers = false, abSettlersJoinFaction = (thisFactionControlForm.iFactionType == OutpostManager.iFactionType_Liberator), abTogglePlayerOwnership = false, abPlayerIsEnemy = false)
						
			; Make pre-existing settlers captives
			if(thisFactionControlForm.iFactionType == OutpostManager.iFactionType_Conqueror)
				if(PreconqueredBy[i].CaptiveOutfit != None)
					Int[] iNPCTypes = new Int[2]
					iNPCTypes[0] = OutpostManager.iNPCType_Settler
					iNPCTypes[1] = OutpostManager.iNPCType_Civilian
					Actor[] kFoundSettlers = OutpostManager.GetWorkshopActors(PreconquerWorkshops[i], iNPCTypes)
					
					if(kFoundSettlers.Length > 0)
						Location thisLocation = PreconquerWorkshops[i].myLocation
						k = 0
						while(k < kFoundSettlers.Length)
							kFoundSettlers[k].SetOutfit(PreconqueredBy[i].CaptiveOutfit)
							kFoundSettlers[k].AddToFaction(CaptiveFaction)
							kFoundSettlers[k].SetLocRefType(thisLocation, CaptiveRefType)
							kFoundSettlers[k].ClearFromOldLocations()
							
							k += 1
						endWhile
					endif
				else
					OutpostManager.BoundAllSettlers(PreconquerWorkshops[i], PreconqueredBy[i])
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < ApplyToWorkshops.Length)
		WorkshopScript thisWorkshop = ApplyToWorkshops[i]
		int iWorkshopID = thisWorkshop.GetWorkshopID()
		
		; Spawn NPCs
		int iCurrentNPCCount = thisWorkshop.GetBaseValue(PopulationAV) as Int
		
		;Debug.Trace("NPC REPORT: " + thisWorkshop + " with last spawn index of " + iLastSpawnIndex[iWorkshopID] + ". iSupportedNPCCount[iWorkshopID] = " + iSupportedNPCCount[iWorkshopID] + "; fStartingNPCPercentage[iWorkshopID] = " + fStartingNPCPercentage[iWorkshopID] + "; iCurrentNPCCount = " + iCurrentNPCCount)
		
		int iCreateNPCs = Math.Ceiling(iSupportedNPCCount[iWorkshopID] * fStartingNPCPercentage[iWorkshopID]) - iCurrentNPCCount
		Bool bLeaderCreated = false
		int j = 0
		
		thisWorkshop.SetOwnedByPlayer(false)
		thisWorkshop.EnableAutomaticPlayerOwnership = false
		thisWorkshop.StartsHostile = false
		
		ActorBase OverrideCivilian = None
		int iPreconquerIndex = PreconquerWorkshops.Find(thisWorkshop)
		if(iPreconquerIndex >= 0 && PreconqueredBy[iPreconquerIndex] != None)
			; Use the Civilians from the selected faction (note that settler override already occurs when a faction captures a settlement if that faction defined a settler)
			if(PreconqueredBy[iPreconquerIndex].CivilianForm != None)
				OverrideCivilian = PreconqueredBy[iPreconquerIndex].CivilianForm
			endif
		else 
			; Since enemy killing wasn't done during Preconquer phase we need to do it here
			
			; Before creating NPCs, clear the location
			NextSettlementLocation.ForceLocationTo(thisWorkshop.myLocation)
			EnemyKillerQuest.Start()
			
			int k = 0
			while(k < CollectedEnemies.GetCount())
				Actor thisEnemy = CollectedEnemies.GetAt(k) as Actor
				
				if( ! thisEnemy.IsInFaction(WorkshopNPCFaction) && ! thisEnemy.IsInFaction(PhyllisFaction)) ; PhyllisFaction is to prevent killing the NPC in Egret Tours
					thisEnemy.KillSilent()
				endif
				
				k += 1
			endWhile
			
			EnemyKillerQuest.Stop()
		endif
		
		Location thisLocation = thisWorkshop.myLocation
		thisWorkshop.RadioBeaconFirstRecruit = true ; Prevent NPCs from spawning after player takes control, which if during a raid will cause the NPC to go hostile to the player
		
		while(j < iCreateNPCs)
			WorkshopNPCScript thisNPC = None
			
			if(bUseCivilians)
				if( ! bLeaderCreated)
					; When using civilians, we need at least one NPC with the voice files for radiant quests, so we'll create one generic settler, flagged as Civilian to mark as the leader
					bLeaderCreated = true
					thisNPC = NPCManager.CreateWorkshopNPC(CivilianLeaderForm, thisWorkshop)
					thisNPC.SetLocRefType(thisLocation, SettlementLeader)
				else
					Bool bAddToFaction = true
					if(OverrideCivilian == None)
						bAddToFaction = false
						OverrideCivilian = CivilianForm
					endif
					
					thisNPC = NPCManager.CreateWorkshopNPC(OverrideCivilian, thisWorkshop)
					thisNPC.SetLocRefType(thisLocation, None) ; Clear the Boss reftype to prevent our civilians from being found as the spokespeople
					thisNPC.SetLocRefType(thisLocation, NonSpeakingBoss)
					
					if(bAddToFaction)
						thisNPC.AddToFaction(PreconqueredBy[iPreconquerIndex].FactionForm)
					endif
				endif
			else
				thisNPC = NPCManager.CreateSettler(thisWorkshop)
				
				if(PreconqueredBy[iPreconquerIndex].SettlerForm != None)
					thisNPC.AddToFaction(PreconqueredBy[iPreconquerIndex].FactionForm)
				endif
			endif
			
			if(thisNPC)
				thisNPC.ClearFromOldLocations()
				
				; Persist NPCs until we can manage assignment
				UnassignedNPCs.AddRef(thisNPC)
				
				if(iPreconquerIndex >= 0 && PreconqueredBy[iPreconquerIndex] != None)				
					if(PreconqueredBy[iPreconquerIndex].iFactionType == OutpostManager.iFactionType_Conqueror && ! thisNPC.IsInFaction(PreconqueredBy[iPreconquerIndex].FactionForm))
						; Make NPCs Captives of Conqueror factions - either by putting them in outfits or binding them
						if(PreconqueredBy[iPreconquerIndex].CaptiveOutfit != None)
							thisNPC.SetOutfit(PreconqueredBy[iPreconquerIndex].CaptiveOutfit)
							thisNPC.AddToFaction(CaptiveFaction)
						else
							OutpostManager.BindNPC(thisNPC)
						endif
					endif
				endif
			endif
			
			j += 1
		endWhile
		
		iCPsPopulated += 1
		fPopulationProgress = (iCPsPopulated as Float/(iCPsToPopulate + iPreconquerGuardsToSpawn) as Float) * 100
		
		if(bShowProgressMessages)
			ProgressNotification_Population.Show(fPopulationProgress)
		endif
		
		UpdateHUDProgress(iProgressStage_Population, fPopulationProgress as Int)
			
		i += 1
	endWhile	
	
	; Now loop through and create faction defenders
	i = 0
	while(i < PreconquerWorkshops.Length)
		if(PreconqueredBy[i] != None)
			PreconquerWorkshops[i].EnableAutomaticPlayerOwnership = false
			
			; Calculate NPC guard count based on civilian count, if Civilian count is zero, then just use our defined static numbers
			int iCivilianCount = PreconquerWorkshops[i].GetBaseValue(PopulationAV) as Int
			int iCreateGuards = 0
			
			if(iCivilianCount > 0)
				if(iFactionGuardDensity > 0)
					iCreateGuards = Math.Ceiling(((iFactionGuardDensity as Float)/3.0) * iCivilianCount)
				else
					iCreateGuards = Math.Ceiling(((Utility.RandomInt(1,3) as Float)/3.0) * iCivilianCount)
				endif
			else
				if(iFactionGuardDensity > 0)
					iCreateGuards = iFactionGuardDensity * 5
				else
					iCreateGuards = Utility.RandomInt(1,3) * 5
				endif
			endif
			
			Actor[] kCreatedDefenders = OutpostManager.CreateAIDefenders(PreconquerWorkshops[i], iCreateGuards, PreconqueredBy[i], abAddToFactionControlFaction = true) ; TODO: abAddToFactionControlFaction might cause certain factions - such as Gunners/Raiders to attack Civilians
			
			Bool bIsLiberator = PreconqueredBy[i].iFactionType == OutpostManager.iFactionType_Liberator
			int iCDIndex = 0
			while(iCDIndex < kCreatedDefenders.Length)
				if((bIsLiberator && ! bLiberatorsHostile) || ( ! bIsLiberator && ! bConquerorsHostile))
					OutpostManager.PreconquerNeutralAIAlias.ApplyToRef(kCreatedDefenders[iCDIndex])
				else
					OutpostManager.PreconquerEnemyAIAlias.ApplyToRef(kCreatedDefenders[iCDIndex])
				endif
				
				iCDIndex += 1
			endWhile
		endif		
		
		iPreconquerGuardsSpawned += 1
		fPopulationProgress = ((iCPsPopulated + iPreconquerGuardsSpawned) as Float/(iCPsToPopulate + iPreconquerGuardsToSpawn) as Float) * 100
		
		if(bShowProgressMessages)
			ProgressNotification_Population.Show(fPopulationProgress)
		endif
		
		UpdateHUDProgress(iProgressStage_Population, fPopulationProgress as Int)
		
		i += 1
	endWhile
	
	; WPMObjects
	i = 0
	int iTotalWPMObjects = WPMObjects.GetCount()
	int iProcessedWPMObjects = 0
	Bool bFirstWPMProgressUpdateShown = false
	Float fWPMProgress = 0.0
	if(iTotalWPMObjects > 0)
		while(i < iTotalWPMObjects)
			KGHelpers:WPMObject thisWPM = WPMObjects.GetAt(i) as KGHelpers:WPMObject
			if(thisWPM)
				if(thisWPM.bReverse)
					thisWPM.Enable(false)
				else
					; Manually trigger our onload code
					thisWPM.OnLoad()
				endif
			endif
			
			; 4.0.1
			iProcessedWPMObjects += 1
			fWPMProgress = (iProcessedWPMObjects as Float/iTotalWPMObjects as Float) * 100
			
			if(bShowProgressMessages && ((fWPMProgress >= 1 && ! bFirstWPMProgressUpdateShown) || ((fWPMProgress/5) == Math.Floor(fWPMProgress/5))))
				bFirstWPMProgressUpdateShown = true ; We'll show one message at 1%, then another every 5%
				
				; Show every 5%
				ProgressNotification_Markers.Show(fWPMProgress)
			endif
			
			UpdateHUDProgress(iProgressStage_Markers, fWPMProgress as Int)
			
			i += 1
		endWhile
	else
		UpdateHUDProgress(iProgressStage_Markers, 100)
	endif
	
	WPMObjects.RemoveAll()
	
	; Doors
	i = 0
	while(i < Doors.GetCount())
		ObjectReference thisDoor = Doors.GetAt(i)
		if(thisDoor)
			DoorManager.RegisterDoor(thisDoor)
		endif
		
		i += 1
	endWhile
	
	Doors.RemoveAll()
	
	iTotalObjectsToPostProcess = ObjectSpawner.NewWorkshopObjectQueue.GetCount()
	bCityPlanStartSequenceComplete = true
	
	; Make sure post processing monitor is running
	StartTimer(1.0, iTimerID_TriggerPostProcessing)
	StartTimer(1.5, iTimerID_PostProcessingMonitor) ; 4.0.1 - Immediately trigger our monitor
EndFunction

SimSettlements:FactionControlData Function ChooseFactionForSettlement(WorkshopScript akWorkshopRef)
	if(AllowedFactionsList.GetSize() == 0)
		return None
	endif
	
	; TODO - Inject randomness to allow for some settlements to get None returned
	
	return AllowedFactionsList.GetAt(Utility.RandomInt(0, AllowedFactionsList.GetSize() - 1)) as SimSettlements:FactionControlData
EndFunction



Function SelfStartCityPlan(WorkshopScript akWorkshopRef, SimSettlements:CityPlan aCityPlan, Int aiLevel)
	; Turn on all autoassignment options
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	OptionsManager.SetSettlementOption(OptionsManager.OptionAutoAssignment, 1, iWorkshopID)
	OptionsManager.SetSettlementOption(OptionsManager.OptionAutoAssignAwayFromBeds, 1, iWorkshopID)
	OptionsManager.SetSettlementOption(OptionsManager.OptionAutoAssignAwayFromWorkObjects, 1, iWorkshopID)
	OptionsManager.SetSettlementOption(OptionsManager.OptionAutoAssignUniqueNPCs, 1, iWorkshopID)
	
	SimSettlements:CityPlanLayer[] NewLayers = CheckForLayers(akWorkshopRef, aCityPlan, aiLevel)
	if(NewLayers.Length)
		int i = 0
		while(i < NewLayers.Length)
			ConqAppliedLayersList.AddForm(NewLayers[i])
		
			if(NewLayers[i].ToggleGlobal)
				NewLayers[i].ToggleGlobal.SetValue(1.0)
			endif
			
			i += 1
		endWhile
	endif
		
	; Place Items
	PlaceCityPlanItems(akWorkshopRef, aCityPlan, NewLayers, aiLevel)
	
	; Place Plots
	PlaceCityPlanPlots(akWorkshopRef, aCityPlan, NewLayers, aiLevel)
	
	; Now that all is done, recalculate workshop resources
	akWorkshopRef.RecalculateWorkshopResources()
EndFunction


SimSettlements:CityPlanLayer[] Function CheckForLayers(WorkshopScript akWorkshopRef, SimSettlements:CityPlan akPlanToCheck, Int aiLevelToCheck)
	if(akPlanToCheck.CityLayers && akPlanToCheck.CityLayers.GetSize() > 0)
		; When doing this, anytime multiple eligible layers are found, take a random one from each Layer ID
		int i = 0
		SimSettlements:CityPlanLayer[] EligibleLayers = new SimSettlements:CityPlanLayer[0]
		
		while(i < akPlanToCheck.CityLayers.GetSize())
			SimSettlements:CityPlanLayer thisLayer = akPlanToCheck.CityLayers.GetAt(i) as SimSettlements:CityPlanLayer
			
			if(thisLayer.Requirement_Level <= aiLevelToCheck)
				Bool bPassSection = true
				int j = 0
				while(j < thisLayer.Requirement_GlobalValues.Length && bPassSection)
					if(thisLayer.Requirement_GlobalValues[j].gGlobal.GetValue() != thisLayer.Requirement_GlobalValues[j].fValue)
						bPassSection = false
					endif
					
					j += 1
				endWhile
				
				if(bPassSection)
					j = 0
					while(j < thisLayer.Requirement_QuestStages.Length && bPassSection)
						Quest thisQuest = thisLayer.Requirement_QuestStages[j].QuestToCheck
						if( ! thisQuest && thisLayer.Requirement_QuestStages[j].sPlugin != "")
							thisQuest = Game.GetFormFromFile(thisLayer.Requirement_QuestStages[j].iFormID, thisLayer.Requirement_QuestStages[j].sPlugin) as Quest
						endif
						
						if(thisQuest)								
							if( ! thisQuest.GetStageDone(thisLayer.Requirement_QuestStages[j].iStage))
								bPassSection = false
							endif
						endif
						
						j += 1
					endWhile
					
					if(bPassSection)						
						if(bPassSection)
							j = 0
							
							while(j < thisLayer.Requirement_WorkshopAVs.Length && bPassSection)
								if(akWorkshopRef.GetValue(thisLayer.Requirement_WorkshopAVs[j].avActorValue) < thisLayer.Requirement_WorkshopAVs[j].fValue)
									bPassSection = false
								endif
								
								j += 1
							endWhile
							
							if(bPassSection)
								; We won't have a leader - so don't apply any leader specific layers
								if(thisLayer.Requirement_LeaderAVs.Length > 0)
									bPassSection = false
								endif
							endif
						endif
					endif
				endif
				
				if(bPassSection)
					EligibleLayers.Add(thisLayer)
				endif
			endif
		
			i += 1
		endWhile
		
		if(EligibleLayers.Length)	
			SimSettlements:CityPlanLayer[] FinalLayers = new SimSettlements:CityPlanLayer[0]
			SimSettlements:CityPlanLayer[] ExtraLayers = new SimSettlements:CityPlanLayer[0]
			SimSettlements:CityPlanLayer[] TempLayers = new SimSettlements:CityPlanLayer[0]
			Int[] FoundLayerIDs = new Int[0]
			; Check for duplicate layer IDs
			i = 0
			while(i < EligibleLayers.Length)
				if(EligibleLayers[i].LayerID == 0)
					FinalLayers.Add(EligibleLayers[i])
				else
					ExtraLayers.Add(EligibleLayers[i])
					
					if(FoundLayerIDs.Find(EligibleLayers[i].LayerID) < 0)
						FoundLayerIDs.Add(EligibleLayers[i].LayerID)
					endif
				endif
				
				i += 1
			endWhile
			
			i = 0
			while(i < FoundLayerIDs.Length)
				TempLayers = new SimSettlements:CityPlanLayer[0]
				
				int j = 0
				while(j < ExtraLayers.Length)
					if(ExtraLayers[j].LayerID == FoundLayerIDs[i])
						TempLayers.Add(ExtraLayers[j])
					endif
					
					j += 1
				endWhile
				
				if(TempLayers.Length > 1)
					; If multiple layers on this ID, we can auto-eliminate any tagged as replaceable
					j = 0
					int[] RemoveIndexes = new Int[0]
					while(j < TempLayers.Length)
						 if(TempLayers[j].bReplaceable)
							RemoveIndexes.Add(j)
						 endif
						 
						j += 1
					endWhile
					
					if(RemoveIndexes.Length < TempLayers.Length) ; If all layers are replaceable, then we can switch to any of them
						; Do this in reverse so that the indexes remain accurate
						j = RemoveIndexes.Length
						while(j > 0)
							TempLayers.Remove(RemoveIndexes[j - 1])
							
							j -= 1
						endWhile
					endif
				endif
				
				
				if(TempLayers.Length > 0)
					FinalLayers.Add(TempLayers[Utility.RandomInt(0, TempLayers.Length - 1)]) ; Pick a random eligible layer in this group
				endif
				
				i += 1
			endWhile
			
			return FinalLayers
		endif
	endif
	
	return None
EndFunction


Function PlaceCityPlanItems(WorkshopScript akWorkshopRef, SimSettlements:CityPlan akPlanToPlace, SimSettlements:CityPlanLayer[] akPlanLayers, Int aiStartLevel = 0)
	; Spawn objects in the plan
	SpawnItems(akPlanToPlace.Items, akWorkshopRef, aiStartLevel)
	
	; Now process any eligible layers for this level
	int i = 0
	
	while(i < akPlanLayers.Length)
		if(akPlanLayers[i].Requirement_Level <= aiStartLevel)
			SpawnItems(akPlanLayers[i].Items, akWorkshopRef, aiStartLevel, akPlanLayers[i].LayerKeyword, akPlanLayers[i].bIgnorePerformanceOptions)
		endif
		
		i += 1
	endWhile
EndFunction


Function SpawnItems(CityPlanSpawn[] aSpawnRecords, WorkshopScript akWorkshopRef, Int aiLevel, Keyword aApplyKeyword = None, Bool abIgnorePerformanceOptions = false)
	if(bUseWorkshopFramework)
		SpawnItemsWSFW(aSpawnRecords, akWorkshopRef, aiLevel, aApplyKeyword, abIgnorePerformanceOptions)
	else
		SpawnItemsSS(aSpawnRecords, akWorkshopRef, aiLevel, aApplyKeyword, abIgnorePerformanceOptions)
	endif
EndFunction

Function SpawnItemsWSFW(CityPlanSpawn[] aSpawnRecords, WorkshopScript akWorkshopRef, Int aiLevel, Keyword aApplyKeyword = None, Bool abIgnorePerformanceOptions = false)
	int i = 0
	int iHoldLastSpawnIndex = 0
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	Worldspace kWorkshopWorldspace = akWorkshopRef.GetWorldSpace()
	CopyPerformanceData()
	
	while(i < aSpawnRecords.Length)		
		if(aSpawnRecords[i].iAppearAtLevel <= aiLevel && (aSpawnRecords[i].iRemoveAtLevel == 0 || aSpawnRecords[i].iRemoveAtLevel > aiLevel || (aSpawnRecords[i].iRemoveAtLevel == -1 && aiLevel < iMaxCityLevel)))
			Form planItem = Game.GetFormFromFile(aSpawnRecords[i].FormID, aSpawnRecords[i].FormPlugin)
			
			if(ShouldSpawn(planItem, abIgnorePerformanceOptions))		
				if(aSpawnRecords[i].iRemoveAtLevel == 1)
					Debug.Trace("Spawning record that should not be spawned: " + aSpawnRecords[i])
				endif
				
				SpawnCityObjectWSFW(planItem, aSpawnRecords[i], akWorkshopRef, aApplyKeyword)
				iHoldLastSpawnIndex = i
			endif
		endif			
		
		i += 1
	endWhile
	
	; Record this to be filled into all of the appropriate data store records later
	iLastSpawnIndex[iWorkshopID] = iHoldLastSpawnIndex
EndFunction

Function SpawnCityObjectWSFW(Form aSpawnMe, CityPlanSpawn aSpawnRecord, WorkshopScript akWorkshopRef, Keyword aLayerKeyword = None, Bool abCanBeObsoleted = true)
	SimSettlementsConqueror:WSFWIntegration:Thread_PlaceCityPlanObject kThreadRef = ThreadManager.CreateThread(PlaceCityPlanObjectThreadForm) as SimSettlementsConqueror:WSFWIntegration:Thread_PlaceCityPlanObject
	
	if(kThreadRef)
		kThreadRef.kWorkshopRef = akWorkshopRef
		kThreadRef.kSpawnAt = PlayerRef
		kThreadRef.kTargetWorldSpaceRef = akWorkshopRef
		kThreadRef.SpawnMe = aSpawnMe
		kThreadRef.fPosX = aSpawnRecord.fPositionX
		kThreadRef.fPosY = aSpawnRecord.fPositionY
		kThreadRef.fPosZ = aSpawnRecord.fPositionZ
		kThreadRef.fAngleX = aSpawnRecord.fRotationX
		kThreadRef.fAngleY = aSpawnRecord.fRotationY
		kThreadRef.fAngleZ = aSpawnRecord.fRotationZ
		kThreadRef.fScale = aSpawnRecord.fScale
		
		kThreadRef.bFauxPowered = true
		
		kThreadRef.AddTagKeyword(CityPlanSpawnKeyword)
		
		if(aLayerKeyword)
			kThreadRef.AddTagKeyword(aLayerKeyword)
		endif
		
		; Tag with blueprint index for powering
		kThreadRef.AddTagAVSet(BlueprintIndexAV, (aSpawnRecord.iBlueprintIndex + 1) as Float) ; Adding 1 because blueprint indexing is 0-based which doesn't work when we're recording AVs since every item is naturally 0
		
		if(abCanBeObsoleted && aSpawnRecord.iRemoveAtLevel > 0 || aSpawnRecord.iRemoveAtLevel == -1)
			kThreadRef.AddTagAVSet(TemporaryResourceAV, aSpawnRecord.iRemoveAtLevel)
		endif
		
		ThreadManager.QueueThread(kThreadRef, "Conqueror_SpawnCityObject")
		
		if(aSpawnMe.HasKeyword(WPMBedKeyword) || (aSpawnMe.HasKeyword(SleepFurnitureKeyword) && ! aSpawnMe.HasKeyword(DogSleepFurnitureKeyword) && ! aSpawnMe.HasKeyword(ForceOwnershipKeyword) && aSpawnMe.HasKeyword(WorkshopWorkObject)))
			iSupportedNPCCount[akWorkshopRef.GetWorkshopID()] += 1
		endif
	endif
EndFunction

Function SpawnCityPlotWSFW(Form aSpawnMe, CityPlanPlot aSpawnRecord, WorkshopScript akWorkshopRef, Int aiForceLevel = 0)
	SimSettlementsConqueror:WSFWIntegration:Thread_PlaceCityPlanObject kThreadRef = ThreadManager.CreateThread(PlaceCityPlanObjectThreadForm) as SimSettlementsConqueror:WSFWIntegration:Thread_PlaceCityPlanObject
	
	if(kThreadRef)
		kThreadRef.kWorkshopRef = akWorkshopRef
		kThreadRef.kTargetWorldSpaceRef = akWorkshopRef
		kThreadRef.kSpawnAt = PlayerRef
		kThreadRef.SpawnMe = aSpawnMe
		kThreadRef.fPosX = aSpawnRecord.fPositionX
		kThreadRef.fPosY = aSpawnRecord.fPositionY
		kThreadRef.fPosZ = aSpawnRecord.fPositionZ
		kThreadRef.fAngleX = aSpawnRecord.fRotationX
		kThreadRef.fAngleY = aSpawnRecord.fRotationY
		kThreadRef.fAngleZ = aSpawnRecord.fRotationZ
		
		kThreadRef.bFauxPowered = true
		kThreadRef.bStartEnabled = true
		kThreadRef.bFadeIn = false
		
		kThreadRef.AddTagKeyword(CityPlanPlotSpawnKeyword)
		
		; Tag with blueprint index for powering
		kThreadRef.AddTagAVSet(BlueprintIndexAV, (aSpawnRecord.iBlueprintIndex + 1) as Float) ; Adding 1 because blueprint indexing is 0-based which doesn't work when we're recording AVs since every item is naturally 0
		
		; Building Plan
		SimSettlements:SimBuildingPlan BuildingPlan = None
		if(Game.IsPluginInstalled(aSpawnRecord.BuildingPlanPlugin))
			BuildingPlan = Game.GetFormFromFile(aSpawnRecord.BuildingPlanFormID, aSpawnRecord.BuildingPlanPlugin) as SimSettlements:SimBuildingPlan
		endif
		
		kThreadRef.BuildingPlan = BuildingPlan
		
		; Building Skin
		SimSettlements:SimBuildingPlanSkin BuildingSkin = None
		if(Game.IsPluginInstalled(aSpawnRecord.SkinPlugin))
			BuildingSkin = Game.GetFormFromFile(aSpawnRecord.SkinFormID, aSpawnRecord.SkinPlugin) as SimSettlements:SimBuildingPlanSkin
		endif
		
		kThreadRef.BuildingPlanSkin = BuildingSkin
		
		; VIP Story
		SimSettlements:SimStory VIPStory = None
		if(Game.IsPluginInstalled(aSpawnRecord.VIPStoryPlugin))
			VIPStory = Game.GetFormFromFile(aSpawnRecord.VIPStoryFormID, aSpawnRecord.VIPStoryPlugin) as SimSettlements:SimStory
		endif
		
		kThreadRef.VIPStory = VIPStory
		
		if(aiForceLevel > 0)
			kThreadRef.iForcePlotLevel = aiForceLevel
		endif
		
		ThreadManager.QueueThread(kThreadRef, "Conqueror_SpawnCityObject")
	endif
EndFunction


Function SpawnItemsSS(CityPlanSpawn[] aSpawnRecords, WorkshopScript akWorkshopRef, Int aiLevel, Keyword aApplyKeyword = None, Bool abIgnorePerformanceOptions = false)
	int i = 0
	int iHoldLastSpawnIndex = 0
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	Worldspace kWorkshopWorldspace = akWorkshopRef.GetWorldSpace()
	CopyPerformanceData()
	
	while(i < aSpawnRecords.Length)		
		if(aSpawnRecords[i].iAppearAtLevel <= aiLevel && (aSpawnRecords[i].iRemoveAtLevel == 0 || aSpawnRecords[i].iRemoveAtLevel > aiLevel || (aSpawnRecords[i].iRemoveAtLevel == -1 && aiLevel < iMaxCityLevel)))
			Form planItem = Game.GetFormFromFile(aSpawnRecords[i].FormID, aSpawnRecords[i].FormPlugin)
			
			if(ShouldSpawn(planItem, abIgnorePerformanceOptions))				
				CreationManager.SpawnCityObjectV2(planItem, aSpawnRecords[i], akWorkshopRef, kWorkshopWorldspace, true, aApplyKeyword)
				iHoldLastSpawnIndex = i
			endif
		endif			
		
		i += 1
	endWhile
	
	; Record this to be filled into all of the appropriate data store records later
	iLastSpawnIndex[iWorkshopID] = iHoldLastSpawnIndex
EndFunction


Function PlaceCityPlanPlots(WorkshopScript akWorkshopRef, SimSettlements:CityPlan akPlanToPlace, SimSettlements:CityPlanLayer[] akPlanLayers, Int aiLevel)
	if(bDesignersChoice)
		OptionsManager.SetSettlementOption(OptionsManager.OptionDesignersChoicePlans, 1.0, akWorkshopRef.GetWorkshopID())
	endif
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	; Spawn plots in base plan
	int	i = 0 
	while(i < akPlanToPlace.Plots.Length)
		CityPlanPlot CPPRecord = akPlanToPlace.Plots[i]
		Form PlotToSpawn = CityPlanManager.GetActivePlotType(CPPRecord.PlotForm)
				
		if(PlotToSpawn)
			if(bUseWorkshopFramework)
				Int iForceLevel = 0
				
				if(bPlotsMatchCityLevel)
					iForceLevel = aiLevel
				endif
				
				SpawnCityPlotWSFW(PlotToSpawn, CPPRecord, akWorkshopRef, iForceLevel)
			else			
				CreationManager.SpawnPlot(PlotToSpawn, CPPRecord, akWorkshopRef)
			endif
			
			
			if(PlotToSpawn.HasKeyword(ResidentialPlotKeyword))
				iSupportedNPCCount[iWorkshopID] += 1 
			endif
		endif
		
		i += 1
	endWhile
	
	; Spawn plots in layers
	i = 0
	while(i < akPlanLayers.Length)
		if(akPlanLayers[i].Requirement_Level <= aiLevel)
			int j = 0
			while(j < akPlanLayers[i].Plots.Length)
				CityPlanPlot CPPRecord = akPlanLayers[i].Plots[j]
				Form PlotToSpawn = CityPlanManager.GetActivePlotType(CPPRecord.PlotForm)
				
				if(PlotToSpawn)
					if(bUseWorkshopFramework)
						Int iForceLevel = 0
						
						if(bPlotsMatchCityLevel)
							iForceLevel = aiLevel
						endif
						
						SpawnCityPlotWSFW(PlotToSpawn, CPPRecord, akWorkshopRef, iForceLevel)
					else
						CreationManager.SpawnPlot(PlotToSpawn, CPPRecord, akWorkshopRef)
					endif
					
					if(PlotToSpawn.HasKeyword(ResidentialPlotKeyword))
						iSupportedNPCCount[iWorkshopID] += 1 
					endif
				endif
				
				j += 1
			endWhile
		endif
		
		i += 1
	endWhile
EndFunction


Function ClearAssignedNPCs()
	AutoBuildParent.ProcessAssignmentQueue()
	
	int iIndex = 0
	int iCounter = 0
	int iTotal = UnassignedNPCs.GetCount()
	int iNonesFound = 0
	while(iCounter < iTotal)
		WorkshopNPCScript asWorkshopNPC = UnassignedNPCs.GetAt(iIndex) as WorkshopNPCScript
		
		if( ! asWorkshopNPC || asWorkshopNPC.bIsWorker)
			if(asWorkshopNPC == None)
				iNonesFound += 1
			endif
			
			UnassignedNPCs.RemoveRef(asWorkshopNPC)
			iIndex -= 1 ; The next one in the collection will move down one in the indexing
		endif
		
		iIndex += 1
		iCounter += 1 ; Max loop through once
	endWhile
	
	if(UnassignedNPCs.GetCount() > 0)
		if(UnassignedNPCs.GetCount() == iNonesFound)
			UnassignedNPCs.RemoveAll()
		else
			StartTimer(fTimerLength_ClearAssigned, iTimerID_ClearAssigned)
		endif
	endif
EndFunction


Function CopyPerformanceData()
	CityPlanManager.UpdatePerformanceBools()
	
	if( ! DetailedLightsList)
		DetailedLightsList = CityPlanManager.DetailedLightsList
	endif
	
	if( ! AnimatedObjectsList)
		AnimatedObjectsList = CityPlanManager.AnimatedObjectsList
	endif
	
	if( ! SpecialEffectsList)
		SpecialEffectsList = CityPlanManager.SpecialEffectsList
	endif
	
	if( ! RadiosList)
		RadiosList = CityPlanManager.RadiosList
	endif
	
	if( ! SoundEmittersList)
		SoundEmittersList = CityPlanManager.SoundEmittersList
	endif
	
	if( ! ActorsList)
		ActorsList = CityPlanManager.ActorsList
	endif
	
	if( ! ClutterList)
		ClutterList = CityPlanManager.ClutterList
	endif
	
	if( ! WaterPlanesList)
		WaterPlanesList = CityPlanManager.WaterPlanesList
	endif
	
	if( ! AnimationMarkerList)
		AnimationMarkerList = CityPlanManager.AnimationMarkerList
	endif
	
	bPerformance_SomeToggled = CityPlanManager.bPerformance_SomeToggled
	bPerformance_DetailedLights = CityPlanManager.bPerformance_DetailedLights
	bPerformance_AnimatedObjects = CityPlanManager.bPerformance_AnimatedObjects
	bPerformance_SpecialEffects = CityPlanManager.bPerformance_SpecialEffects
	bPerformance_Radios = CityPlanManager.bPerformance_Radios
	bPerformance_SoundEmitters = CityPlanManager.bPerformance_SoundEmitters
	bPerformance_Actors = CityPlanManager.bPerformance_Actors
	bPerformance_Clutter = CityPlanManager.bPerformance_Clutter
	bPerformance_WaterPlanes = CityPlanManager.bPerformance_WaterPlanes
	bPerformance_AnimationMarkers = CityPlanManager.bPerformance_AnimationMarkers
	
	iMaxCityLevel = CityPlanManager.iMaxCityLevel
	iCityStage_Construction = CityPlanManager.iCityStage_Construction
	iCityStage_Complete = CityPlanManager.iCityStage_Complete
EndFunction



Bool Function ShouldSpawn(Form aForm, Bool abIgnorePerformanceOptions = false)
	if(aForm.HasKeyword(WorkshopKeyword))
		return false
	endif
	
	if((bIsFarHarborInstalled || ! FarHarborRequired.HasForm(aForm)) && (bIsRotCInstalled || ! RotCRequired.HasForm(aForm))) 
		; Check Performance Options
		Bool bPerformanceAllowed = true
		if(bPerformance_SomeToggled && ! abIgnorePerformanceOptions)
			if(ClutterList.HasForm(aForm))
				if( ! bPerformance_Clutter)
					bPerformanceAllowed = false
				endif
			elseif(DetailedLightsList.HasForm(aForm))
				if( ! bPerformance_DetailedLights)
					bPerformanceAllowed = false
				endif
			elseif(SpecialEffectsList.HasForm(aForm))
				if( ! bPerformance_SpecialEffects)
					bPerformanceAllowed = false
				endif
			elseif(RadiosList.HasForm(aForm))
				if( ! bPerformance_Radios)
					bPerformanceAllowed = false
				endif
			elseif(SoundEmittersList.HasForm(aForm))
				if( ! bPerformance_SoundEmitters)
					bPerformanceAllowed = false
				endif
			elseif(ActorsList.HasForm(aForm))
				if( ! bPerformance_Actors)
					bPerformanceAllowed = false
				endif
			elseif(WaterPlanesList.HasForm(aForm))
				if( ! bPerformance_WaterPlanes)
					bPerformanceAllowed = false
				endif
			elseif(AnimationMarkerList.HasForm(aForm))
				if( ! bPerformance_AnimationMarkers)
					bPerformanceAllowed = false
				endif
			endif			
		endif
		
		if(bPerformanceAllowed)
			return true
		endif
	endif
	
	return false
EndFunction


Function UpdateHUDProgress(Int aiStage, Int aiProgress)	
	if( ! bShowProgressMeter)
		return
	endif
	
	Var[] Args = new Var[8]
	Args[0] = sProgressWidget
	Args[1] = 0
	Args[2] = 0.0
	Args[3] = 0.0
	Args[4] = 0.0
	Args[5] = 0.0
	Args[6] = 0.0
	Args[7] = 0.0
	
	if(aiStage == iProgressStage_ShowHUD)
		if(PlayerRef.GetWorldSpace() == PreWarSanctuaryWorldspace)
			Game.SetCharGenHUDMode(2) ; Show compass
		endif
		
		Args[1] = iHUD_ShowWidget
	elseif(aiStage == iProgressStage_HideHUD)
		Args[1] = iHUD_HideWidget
	else
		Args[1] = iHUD_UpdateProgressMeter
		Args[2] = aiStage as Float
		Args[3] = aiProgress as Float
	endif
	
	HudInstance.CallFunction("SendMessage", Args)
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