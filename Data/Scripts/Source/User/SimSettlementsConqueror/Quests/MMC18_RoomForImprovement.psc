Scriptname SimSettlementsConqueror:Quests:MMC18_RoomForImprovement extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions
import SimSettlementsConqueror:DataStructures


int iTimerID_QuestStartupComplete = 100 Const
Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
	SimSettlements:SimParentScript Property SimParent Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Pandora Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
EndGroup

Group Assets
	Scene Property MaulWalkToPandora Auto Const Mandatory
	Keyword Property VassalKeyword Auto Const Mandatory
	ActorValue Property FoodAV Auto Const Mandatory
	ActorValue Property WaterAV Auto Const Mandatory
	ActorValue Property SafetyAV Auto Const Mandatory
	Form Property ChemYardBuildingPlan Auto Const Mandatory
	Form Property Recreational2x2PlotForm Auto Const Mandatory
	Message Property AssignRolesExplanation Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_QuestRunning = 2 autoReadOnly
int Property iStage_IntroStarted = 5 autoReadOnly
int Property iStage_IntroComplete = 10 autoReadOnly
int Property iStage_RecreationalPlotBuilt = 20 autoReadOnly
int Property iStage_MaulInPosition = 25 autoReadOnly
int Property iStage_AssignGuardObjective = 30 autoReadOnly
int Property iStage_AssignGuardComplete = 40 autoReadOnly
int Property iStage_SetupPatrolObjective = 50 autoReadOnly
int Property iStage_SetupPatrolComplete = 60 autoReadOnly
int Property iStage_DefendHQObjective = 70 autoReadOnly
int Property iStage_DefendHQComplete = 80 autoReadOnly
int Property iStage_QuestComplete = 90 autoReadOnly

; Objectives
int Property iObjective_InitialSpeak = 1 autoReadOnly
int Property iObjective_BuildRecreationalPlot = 10 autoReadOnly
int Property iObjective_AssignGuard = 20 autoReadOnly
int Property iObjective_SetupPatrol = 30 autoReadOnly
int Property iObjective_DefendHQ = 40 autoReadOnly
int Property iObjective_ReturnToPandora = 50 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

EndEvent


Event OnStageSet(int auiStageID, int auiItemID)
	if(auiStageID >= iInitialStage)
		iLastStageSet = auiStageID
	endif
	
	if(auiStageID == -1)
		if(auiItemID == -3)
			; Called by MaintenanceQuest when simple objectives are toggled
			ConfigureObjectives(true)
		elseif(auiItemID == -1)
			; Player loaded game
			Startup()
		endif
	else
		bRecentStageChange = true
		UpdateAliases()
		ConfigureObjectives()
		HandleStageChanges(auiStageID, auiItemID)
	endif
EndEvent

Event OnQuestShutdown()
	UnregisterForAllEvents()
EndEvent

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_QuestStartupComplete)
		if(IsRunning())
			SetStage(iStage_QuestRunning)
		else
			StartTimer(2.0, iTimerID_QuestStartupComplete)
		endif
	endif
EndEvent


Event AutoBuilder:AutoBuildParentScript.OnPlotLevelChanged(AutoBuilder:AutoBuildParentScript akSender, Var[] akArgs)
	;/
	kargs[0] = plotref
	kargs[1] = previousLevel 
	kargs[2] = aiLevel
	kargs[3] = isBuildingComplete
	/;
	
	if( ! GetStageDone(iStage_RecreationalPlotBuilt))
		SimSettlements:SimPlot asPlot = akArgs[0] as SimSettlements:SimPlot
		if(asPlot && asPlot.CurrentLevel > 0 && SimParent.GetBaseType(asPlot.PlotTypeKeyword) == SimParent.RecreationalTypeKeyword)
			CheckForChemYard()
		endif
	elseif(GetStageDone(iStage_DefendHQObjective) && ! GetStageDone(iStage_DefendHQComplete))
		CheckHQDefenses()
	endif
EndEvent

	
Event SimSettlementsConqueror:SoldierManager.PlayerChangedNPCRole(SimSettlementsConqueror:SoldierManager akSender, Var[] akArgs)
	;/
	akArgs[0] = akActorRef
	akArgs[1] = thisWorkshop
	akArgs[2] = iClassChange
	akArgs[3] = iLastSoldier_Class
	/;
		
	; Confirm class is guard, check that actor is now assigned at a vassal
	if(akArgs[2] as Int == SoldierManager.iNPCType_Guard && (akArgs[1] as WorkshopScript).HasKeyword(VassalKeyword))
		SetStage(iStage_AssignGuardComplete)
	endif
EndEvent

Event SimSettlementsConqueror:SoldierManager.PatrolAdded(SimSettlementsConqueror:SoldierManager akSender, Var[] akArgs)
	;/
	akArgs[0] = akActorRef
	akArgs[1] = akOriginRef
	akArgs[2] = akDestinationRef
	/;
		
	if(akArgs[1] as WorkshopScript == RaidGangManager.MainOutpost && (akArgs[2] as WorkshopScript).HasKeyword(VassalKeyword))
		SetStage(iStage_SetupPatrolComplete)
	endif
EndEvent

Event ObjectReference.OnWorkshopObjectPlaced(ObjectReference akSender, ObjectReference akActionRef)
	if( ! GetStageDone(iStage_DefendHQComplete))
		CheckHQDefenses()
	endif
EndEvent

Event ObjectReference.OnWorkshopObjectDestroyed(ObjectReference akSender, ObjectReference akActionRef)
	if( ! GetStageDone(iStage_DefendHQComplete))
		CheckHQDefenses()
	endif
EndEvent


; -------------------------------------------
; Maintenance Functions
; -------------------------------------------

Function Startup()
	if(InstalledVersion < CurrentVersion.GetValueInt())
		if(InstalledVersion > 0)
			InstallModChanges()
		else
			InstalledVersion = CurrentVersion.GetValueInt()
		endif
	endif
EndFunction


Function InstallModChanges()
	; Add stage checks to reboot quest if more content is introduced
	;example
	;if(iLastStageSet == iExperimentLoopWait03Stage && bRecentStageChange)
		; Wait03Stage was last chem introduced - reboot from there as we've added new recipes!
	;	RebootQuestFromPreviousPatch()
	;endif
	
	; Once complete, flag our version as up to date
	InstalledVersion = CurrentVersion.GetValueInt()
EndFunction


; -------------------------------------------
; Quest Functions
; -------------------------------------------


Function UpdateAliases()
	if(iLastStageSet == iInitialStage)
		; Setup aliases for the first time
	endif
EndFunction


Function ConfigureObjectives(Bool bSimpleSwap = false)
	Bool bSimple = false
	
	if(iLastStageSet == iStage_QuestRunning)
		SetObjectiveDisplayed(iObjective_InitialSpeak)
	elseif(iLastStageSet == iStage_IntroComplete)
		SetObjectiveCompleted(iObjective_InitialSpeak)
		SetObjectiveDisplayed(iObjective_BuildRecreationalPlot)
	elseif(iLastStageSet == iStage_RecreationalPlotBuilt)
		SetObjectiveCompleted(iObjective_BuildRecreationalPlot)
		SetObjectiveDisplayed(iObjective_ReturnToPandora)
	elseif(iLastStageSet == iStage_AssignGuardObjective)
		SetObjectiveDisplayed(iObjective_ReturnToPandora, false)
		SetObjectiveDisplayed(iObjective_AssignGuard)
	elseif(iLastStageSet == iStage_AssignGuardComplete)
		SetObjectiveCompleted(iObjective_AssignGuard)
		SetObjectiveDisplayed(iObjective_ReturnToPandora)
	elseif(iLastStageSet == iStage_SetupPatrolObjective)
		SetObjectiveDisplayed(iObjective_ReturnToPandora, false)
		SetObjectiveDisplayed(iObjective_SetupPatrol)
	elseif(iLastStageSet == iStage_SetupPatrolComplete)
		SetObjectiveCompleted(iObjective_SetupPatrol)
		SetObjectiveDisplayed(iObjective_ReturnToPandora)	
	elseif(iLastStageSet == iStage_DefendHQObjective)
		SetObjectiveDisplayed(iObjective_ReturnToPandora, false)
		SetObjectiveDisplayed(iObjective_DefendHQ)
	elseif(iLastStageSet == iStage_DefendHQComplete)
		SetObjectiveCompleted(iObjective_DefendHQ)
		SetObjectiveDisplayed(iObjective_ReturnToPandora)	
	elseif(iLastStageSet == iStage_QuestComplete)
		CompleteAllObjectives()
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		StartTimer(2.0, iTimerID_QuestStartupComplete)
	elseif(auiStageID == iStage_IntroComplete)
		; Register for OnPlotLevelChanged event (do not unregister immediately - needed for defend hq as well)
		RegisterForCustomEvent(AutoBuildParent, "OnPlotLevelChanged")
	elseif(auiStageID == iStage_RecreationalPlotBuilt)
		MaulWalkToPandora.Start()
	elseif(auiStageID == iStage_AssignGuardObjective)
		; Register for change role event
		RegisterForCustomEvent(SoldierManager, "PlayerChangedNPCRole")
		
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		AssignRolesExplanation.Show()
	elseif(auiStageID == iStage_SetupPatrolObjective)
		; Register for setup patrol event
		RegisterForCustomEvent(SoldierManager, "PatrolAdded")
	elseif(auiStageID == iStage_DefendHQObjective)
		CheckHQDefenses()
		
		if( ! GetStageDone(iStage_DefendHQComplete))
			; Register for workshop object changes
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnWorkshopObjectPlaced")
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnWorkshopObjectDestroyed")
		endif
	elseif(auiStageID == iStage_QuestComplete)		
		CompleteQuest()
		
		Stop()
	endif
EndFunction


Function CheckForChemYard()
	WorkshopScript kMainOutpostRef = RaidGangManager.MainOutpost
	int iMainOutpostWorkshopID = kMainOutpostRef.GetWorkshopID()
	ObjectReference[] kRecPlots = kMainOutpostRef.FindAllReferencesOfType(Recreational2x2PlotForm, 20000.0)
	int i = 0
	while(i < kRecPlots.Length)
		SimSettlements:SimPlot kPlotRef = kRecPlots[i] as SimSettlements:SimPlot
		
		if(kPlotRef.workshopID == iMainOutpostWorkshopID && kPlotRef.AssignedBuildingPlan == ChemYardBuildingPlan && kPlotRef.CurrentLevel > 0)
			SetStage(iStage_RecreationalPlotBuilt)
		endif
	endWhile
EndFunction


Function CheckHQDefenses()
	ObjectReference kMainOutpostRef = RaidGangManager.MainOutpost
	
	if(kMainOutpostRef.GetValue(SafetyAV) >= (kMainOutpostRef.GetValue(FoodAV) + kMainOutpostRef.GetValue(WaterAV)))
		SetStage(iStage_DefendHQComplete)
	endif
EndFunction