Scriptname SimSettlementsConqueror:Quests:AWeaponForWillie extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	
	Quest Property CambridgeConJob Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Willie Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property EnableParent02 Auto Const Mandatory
	ReferenceAlias Property WeaponParts Auto Const Mandatory
	ReferenceAlias Property RaiderBoss Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestReceived = 1 autoReadOnly
int Property iStage_FirstDialogueChoice = 10 autoReadOnly
int Property iStage_MissionToGetParts = 20 autoReadOnly
int Property iStage_CollectedParts = 30 autoReadOnly
int Property iStage_ReturnedToWillie = 40 autoReadOnly

; Objectives
int Property iObjective_MeetWillie = 10 autoReadOnly
int Property iObjective_FetchParts = 20 autoReadOnly
int Property iObjective_ReportBackToWillie = 30 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals

Bool Property bPlayerReceivedQuestFromJammer = false Auto Hidden Conditional


; -------------------------------------------
; Events
; -------------------------------------------


Event OnStageSet(int auiStageID, int auiItemID)
	Bool bSimple = false
	if(Settings_SimpleObjectives.GetValue() == 1)
		bSimple = true
	endif
	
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
	
	; Don't want to leave our leveled raiders enabled forever
	EnableParent02.GetRef().Disable()
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akSender == PlayerRef)
		SetStage(iStage_CollectedParts)
		
		UnregisterForRemoteEvent(akSender, "OnItemAdded")
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == PlayerRef || akObj2 == PlayerRef)
		Actor boss = RaiderBoss.GetActorReference()
		if(boss)
			boss.Kill()
			boss.Disable(false)
			
			UnregisterForDistanceEvents(akObj1, akObj2)
		endif				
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
	if(Settings_SimpleObjectives.GetValue() == 1)
		bSimple = true
	endif
	
	if(bSimpleSwap) 
		; Player changed the SimpleObjective setting, so we need to swap all of the objectives
		; SetObjectiveDisplayed false on all hard and simple objectives, the checks after this block will turn on the appropriate ones
	endif
	
	if(iLastStageSet == iStage_QuestReceived)
		SetObjectiveDisplayed(iObjective_MeetWillie)
	elseif(iLastStageSet == iStage_MissionToGetParts)
		SetObjectiveCompleted(iObjective_MeetWillie)
		SetObjectiveDisplayed(iObjective_FetchParts)
	elseif(iLastStageSet == iStage_CollectedParts)
		SetObjectiveCompleted(iObjective_FetchParts)
		SetObjectiveDisplayed(iObjective_ReportBackToWillie)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestReceived)
		EnableParent01.GetRef().Enable()
		Willie.TryToEnable()
		RegisterForDistanceLessThanEvent(Willie.GetRef(), PlayerRef, 1600.0)
	elseif(auiStageID == iStage_MissionToGetParts)
		EnableParent02.GetRef().Enable()
		
		AddInventoryEventFilter(WeaponParts.GetRef().GetBaseObject())
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
	elseif(auiStageID == iStage_ReturnedToWillie)
		PlayerRef.RemoveItem(WeaponParts.GetRef().GetBaseObject())
		CompleteAllObjectives()
		CompleteQuest()
		
		CambridgeConJob.Start()
		
		Utility.Wait(3.0)
		Stop()
	endif
EndFunction