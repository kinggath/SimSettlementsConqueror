Scriptname SimSettlementsConqueror:Quests:TacticalBusting extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	GlobalVariable Property CollectRadioCounter Auto Const Mandatory
	GlobalVariable Property DetonatorRecipeUnlock Auto Const Mandatory
	{ Allow player to craft a replacement detonator }
	
	Quest Property TacticalTriggerQuest Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias[] Property RadioKitAliases Auto Const Mandatory
	LocationAlias Property WattzLocation Auto Const Mandatory
	ReferenceAlias Property PrototypeBuster Auto Const Mandatory
EndGroup

Group Assets
	Form Property RadioKit Auto Const Mandatory
	Weapon Property TacticalBusterReward Auto Const Mandatory
	Weapon Property DetonatorForm Auto Const Mandatory
EndGroup

Group Messages
	Message Property Explanation_TacticalBusters Auto Const Mandatory
	Message Property Unlock_TacticalBusters Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_EnteredWattz = 10 autoReadOnly
int Property iStage_CollectedRadioKits = 20 autoReadOnly
int Property iStage_TurnedInKits = 30 autoReadOnly
int Property iStage_TimerFinished = 40 autoReadOnly
int Property iStage_PrototypeReceived = 50 autoReadOnly
int Property iStage_PrototypeTested = 60 autoReadOnly
int Property iStage_QuestCompleted = 70 autoReadOnly

; Objectives
int Property iObjective_SearchWattz = 10 autoReadOnly
int Property iObjective_CollectKits = 20 autoReadOnly
int Property iObjective_ReturnToOphelia = 30 autoReadOnly
int Property iObjective_CheckInWithOphelia = 40 autoReadOnly
int Property iObjective_TestPrototype = 50 autoReadOnly
int Property iObjective_ReportToOphelia = 60 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

EndEvent


Event OnTimerGameTime(Int auiTimerID)
	SetStage(iStage_TimerFinished)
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


Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
	if(akSender == PlayerRef)
		if(PlayerRef.GetCurrentLocation() == RadioKitAliases[0].GetRef().GetCurrentLocation())
			SetStage(iStage_EnteredWattz)
			
			UnregisterForRemoteEvent(akSender, "OnLocationChange")
		endif
	endif
EndEvent

Event ObjectReference.OnContainerChanged(ObjectReference akSender, ObjectReference akNewContainer, ObjectReference akOldContainer)
	if(akNewContainer == PlayerRef)
		ModObjectiveGlobal(1.0, CollectRadioCounter, iObjective_CollectKits, afTargetValue = 4)
		
		if(PlayerRef.GetItemCount(RadioKit) >= 4)
			SetStage(iStage_CollectedRadioKits)
		endif
		
		UnregisterForRemoteEvent(akSender, "OnContainerChanged")
	endif
EndEvent

Event Quest.OnQuestShutdown(Quest akSender)
	if(akSender == TacticalTriggerQuest && PlayerRef.GetItemCount(PrototypeBuster.GetRef().GetBaseObject()) == 0)
		SetStage(iStage_PrototypeTested)
		
		UnregisterForRemoteEvent(akSender, "OnQuestShutdown")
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
	
	if(iLastStageSet == iStage_QuestStarted)
		SetObjectiveDisplayed(iObjective_SearchWattz, true)
	elseif(iLastStageSet == iStage_EnteredWattz)
		SetObjectiveDisplayed(iObjective_SearchWattz, false)
		SetObjectiveDisplayed(iObjective_CollectKits, true)
	elseif(iLastStageSet == iStage_CollectedRadioKits)
		SetObjectiveDisplayed(iObjective_ReturnToOphelia, true)
	elseif(iLastStageSet == iStage_TurnedInKits)
		SetObjectiveCompleted(iObjective_ReturnToOphelia)
	elseif(iLastStageSet == iStage_TimerFinished)
		SetObjectiveDisplayed(iObjective_CheckInWithOphelia, true)
	elseif(iLastStageSet == iStage_PrototypeReceived)
		SetObjectiveCompleted(iObjective_CheckInWithOphelia)
		SetObjectiveDisplayed(iObjective_TestPrototype, true)
	elseif(iLastStageSet == iStage_PrototypeTested)
		SetObjectiveCompleted(iObjective_TestPrototype)
		SetObjectiveDisplayed(iObjective_ReportToOphelia, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		WattzLocation.GetLocation().Reset()
		
		int i = 0
		while(i < RadioKitAliases.Length)
			ObjectReference thisRadioRef = RadioKitAliases[i].GetRef()
			
			thisRadioRef.Enable()
			RegisterForRemoteEvent(thisRadioRef, "OnContainerChanged")
			
			
			i += 1
		endWhile
		
		RegisterForRemoteEvent(PlayerRef, "OnLocationChange")
	elseif(auiStageID == iStage_TurnedInKits)
		PlayerRef.RemoveItem(RadioKit, -1)
		
		StartTimerGameTime(3.0)
	elseif(auiStageID == iStage_PrototypeReceived)
		PlayerRef.AddItem(PrototypeBuster.GetRef())
		PlayerRef.AddItem(DetonatorForm)
		RegisterForRemoteEvent(TacticalTriggerQuest, "OnQuestShutdown")
		
		Explanation_TacticalBusters.Show()
		
		DetonatorRecipeUnlock.SetValue(1.0)
	elseif(auiStageID == iStage_QuestCompleted)
		PlayerRef.AddItem(TacticalBusterReward, 3)
		
		Utility.Wait(0.5)
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		Unlock_TacticalBusters.Show()
	
		CompleteAllObjectives()
		CompleteQuest()
		Stop()
	endif
EndFunction