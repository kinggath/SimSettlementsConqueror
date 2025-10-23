Scriptname SimSettlementsConqueror:Quests:CambridgeConJob extends Quest

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	Quest Property ToiletKingQuest Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Willie Auto Const Mandatory
	ReferenceAlias Property Danse Auto Const Mandatory
	ReferenceAlias Property ScribeHaylen Auto Const Mandatory
	ReferenceAlias Property PoliceStationDoor Auto Const Mandatory
	ReferenceAlias Property AmmoStash Auto Const Mandatory
EndGroup

Group Assets
	Key Property PoliceStationDoorKey Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestReceived = 1 autoReadOnly
int Property iStage_MissionToGetIntoStation = 10 autoReadOnly
int Property iStage_DanseDead = 14 autoReadOnly
int Property iStage_PlayerHasAccessToStation = 15 autoReadOnly
int Property iStage_CollectedStash = 20 autoReadOnly
int Property iStage_ReturnedToWillie = 30 autoReadOnly

; Objectives
int Property iObjective_ConYourWayIn = 10 autoReadOnly
int Property iObjective_CollectAmmoStash = 20 autoReadOnly
int Property iObjective_ReportBackToWillie = 30 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false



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


Event ObjectReference.OnContainerChanged(ObjectReference akSender, ObjectReference akNewContainer, ObjectReference akOldContainer)
	if(akNewContainer == PlayerRef)
		SetStage(iStage_CollectedStash)
		
		UnregisterForRemoteEvent(akSender, "OnContainerChanged")
	endif
EndEvent

Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == AmmoStash.GetRef())
		SetStage(iStage_PlayerHasAccessToStation)
		
		UnregisterForRemoteEvent(akSender, "OnLoad")
	endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(akSender == Danse.GetActorReference())
		SetStage(iStage_DanseDead)
	endif
EndEvent

Event OnQuestShutdown()
	UnregisterForAllEvents()
	
	Actor HalyenRef = ScribeHaylen.GetActorReference()
	if((HalyenRef.IsDead() && HalyenRef.GetItemCount(PoliceStationDoorKey) > 1) || PlayerRef.GetItemCount(PoliceStationDoorKey) > 0)
		HalyenRef.RemoveItem(PoliceStationDoorKey)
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
	
	if(iLastStageSet == iStage_MissionToGetIntoStation)
		if(PoliceStationDoor.GetRef().IsLocked())
			SetObjectiveDisplayed(iObjective_ConYourWayIn)
		else
			SetObjectiveDisplayed(iObjective_CollectAmmoStash)
		endif
	elseif(iLastStageSet == iStage_PlayerHasAccessToStation)
		if(IsObjectiveDisplayed(iObjective_ConYourWayIn))
			SetObjectiveCompleted(iObjective_ConYourWayIn)
			SetObjectiveDisplayed(iObjective_CollectAmmoStash)
		endif
	elseif(iLastStageSet == iStage_CollectedStash)
		SetObjectiveCompleted(iObjective_CollectAmmoStash)
		SetObjectiveDisplayed(iObjective_ReportBackToWillie)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestReceived)
		AmmoStash.TryToEnable()
		RegisterForRemoteEvent(AmmoStash.GetRef(), "OnContainerChanged")
		RegisterForRemoteEvent(AmmoStash.GetRef(), "OnLoad")
		RegisterForRemoteEvent(Danse.GetActorReference(), "OnDeath")
		if(PoliceStationDoor.GetRef().IsLocked())
			; Give player chance to pick-pocket key
			ScribeHaylen.GetRef().AddItem(PoliceStationDoorKey)
		endif
	elseif(auiStageID == iStage_ReturnedToWillie)
		PlayerRef.RemoveItem(AmmoStash.GetRef())
		CompleteAllObjectives()
		CompleteQuest()
		
		ToiletKingQuest.Start()
		
		
		Utility.Wait(3.0)
		Stop()
	endif
EndFunction