Scriptname SimSettlementsConqueror:Quests:OutcastOutreach extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property HolotapeAlias Auto Const Mandatory
EndGroup

Group Messages
	Message Property Unlock_CapGrenadeRecipe Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_HasObjective = 10 autoReadOnly
int Property iStage_CollectedHolotape = 20 autoReadOnly
int Property iStage_HolotapeTurnedIn = 30 autoReadOnly

; Objectives
int Property iObjective_FindDeadDrop = 10 autoReadOnly
int Property iObjective_TurnInHolotape = 20 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

EndEvent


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
EndEvent

Event ObjectReference.OnContainerChanged(ObjectReference akSender, ObjectReference akNewContainer, ObjectReference akOldContainer)
	if(akNewContainer == PlayerRef)
		SetStage(iStage_CollectedHolotape)
		
		UnregisterForRemoteEvent(akSender, "OnContainerChanged")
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
	
	if(iLastStageSet == iStage_HasObjective)
		SetObjectiveDisplayed(iObjective_FindDeadDrop, true)
	elseif(iLastStageSet == iStage_CollectedHolotape)
		SetObjectiveCompleted(iObjective_FindDeadDrop)
		SetObjectiveDisplayed(iObjective_TurnInHolotape, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		RegisterForRemoteEvent(HolotapeAlias.GetRef(), "OnContainerChanged")
	elseif(auiStageID == iStage_HolotapeTurnedIn)
		PlayerRef.RemoveItem(HolotapeAlias.GetRef())
		
		Utility.Wait(0.5)
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		Unlock_CapGrenadeRecipe.Show()
	
		CompleteAllObjectives()
		CompleteQuest()
		Stop()
	endif
EndFunction