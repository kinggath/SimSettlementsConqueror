Scriptname SimSettlementsConqueror:Quests:MMC10_Testing123 extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property RadioTransmitter Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
EndGroup

Group Scenes
	Scene Property RadioLoop Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_JammerMentionsOphelia = 5 autoReadOnly
int Property iStage_SpokeToOphelia = 10 autoReadOnly
int Property iStage_RadioExplained = 20 autoReadOnly
int Property iStage_SignalTested = 30 autoReadOnly
int Property iStage_TurnIn = 40 autoReadOnly
int Property iStage_QuestShutdown = 100 autoReadOnly

; Objectives
int Property iObjective_SpeakToOphelia = 10 autoReadOnly
int Property iObjective_TestSignal = 20 autoReadOnly
int Property iObjective_ReturnToOphelia = 30 autoReadOnly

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
	
	if(iLastStageSet == iStage_JammerMentionsOphelia)
		SetObjectiveDisplayed(iObjective_SpeakToOphelia, true)
	elseif(iLastStageSet == iStage_SpokeToOphelia)
		if(IsObjectiveDisplayed(iObjective_SpeakToOphelia))
			SetObjectiveCompleted(iObjective_SpeakToOphelia)
		endif
	elseif(iLastStageSet == iStage_RadioExplained)
		SetObjectiveDisplayed(iObjective_TestSignal, true)
	elseif(iLastStageSet == iStage_SignalTested)
		SetObjectiveCompleted(iObjective_TestSignal)
		SetObjectiveDisplayed(iObjective_ReturnToOphelia, true)
	elseif(iLastStageSet == iStage_TurnIn)
		CompleteAllObjectives()
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_RadioExplained)
		RadioLoop.Start()
		RadioTransmitter.GetRef().Enable()
	elseif(auiStageID == iStage_TurnIn)
		CompleteQuest()
	endif
EndFunction