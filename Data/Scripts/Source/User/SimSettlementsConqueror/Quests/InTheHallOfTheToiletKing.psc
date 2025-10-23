Scriptname SimSettlementsConqueror:Quests:InTheHallOfTheToiletKing extends Quest

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	GlobalVariable Property CollectedTongueCount Auto Const Mandatory
	GlobalVariable Property TotalTongueCount Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Willie Auto Const Mandatory
	ReferenceAlias Property SafePassageNote Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property ToiletKing Auto Const Mandatory
	ReferenceAlias Property Rook Auto Const Mandatory
	ReferenceAlias Property Skeezits Auto Const Mandatory
	ReferenceAlias Property StartSceneTriggerBox Auto Const Mandatory
	ReferenceAlias Property EncounterController Auto Const Mandatory
	ReferenceAlias Property RewardObject Auto Const Mandatory
	RefCollectionAlias Property ToiletKingsEnemies Auto Const Mandatory
	RefCollectionAlias Property CollectedTongues Auto Const Mandatory
	
EndGroup

Group Assets
	Projectile Property CapMineProjectile Auto Const Mandatory
	MiscObject Property TongueObject Auto Const Mandatory
	Weapon Property MolotovCocktail Auto Const Mandatory
	Race Property HumanRace Auto Const Mandatory
	LeveledItem Property CapReward Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property EMSystemLinkToTurf Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestReceived = 1 autoReadOnly
int Property iStage_MissionToTalkToToiletKing = 10 autoReadOnly
int Property iStage_StartIntroScene = 15 autoReadOnly
int Property iStage_SpokeToToiletKing = 20 autoReadOnly
int Property iStage_ToiletKingReadsNote = 25 autoReadOnly
int Property iStage_HasTKObjectives = 30 autoReadOnly
int Property iStage_CheckedInWithSkeezits = 35 autoReadOnly
int Property iStage_LeftBuildingAfterCheckingInWithSkeezits = 36 autoReadOnly
int Property iStage_CollectedFirstTongue = 39 autoReadOnly
int Property iStage_CollectedTongues = 40 autoReadOnly
int Property iStage_TurnedInTongues = 50 autoReadOnly
int Property iStage_CollectedReward = 60 autoReadOnly
int Property iStage_ReportedBackToWillie = 70 autoReadOnly

; Objectives
int Property iObjective_SpeakToToiletKing = 10 autoReadOnly
int Property iObjective_CollectTongues = 20 autoReadOnly
int Property iObjective_CollectTonguesCounter = 21 autoReadOnly
int Property iObjective_TalkToSkeezits = 25 autoReadOnly
int Property iObjective_ReturnToSkeezits = 30 autoReadOnly
int Property iObjective_SpeakToRook = 40 autoReadOnly
int Property iObjective_ReportBackToWillie = 50 autoReadOnly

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


Event OnQuestShutdown()
	UnregisterForAllEvents()
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Skeezits.GetRef())
		if( ! GetStageDone(iStage_CollectedTongues))
			SetStage(iStage_LeftBuildingAfterCheckingInWithSkeezits)
		endif
		
		UnregisterForRemoteEvent(akSender, "OnUnload")
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == ToiletKing.GetRef())
		ObjectReference[] CapMines = ToiletKing.GetRef().FindAllReferencesOfType(CapMineProjectile, 5000.0)
		
		int i = 0
		while(i < CapMines.Length)
			CapMines[i].Disable(false)
			
			i += 1
		endWhile
	elseif(akSender == EncounterController.GetRef())
		ObjectReference[] Enemies = akSender.GetLinkedRefChildren(EMSystemLinkToTurf)
		
		int i = 0
		while(i < Enemies.Length)
			if(ToiletKingsEnemies.Find(Enemies[i]) < 0 && ! Enemies[i].IsDisabled() && (Enemies[i] as Actor).GetRace() == HumanRace)
				ToiletKingsEnemies.AddRef(Enemies[i])
				ObjectReference kTongueRef = Enemies[i].PlaceAtMe(TongueObject)
				CollectedTongues.AddRef(kTongueRef)
				Enemies[i].AddItem(kTongueRef)
			endif
			
			i += 1
		endWhile
		
		Int iTotal = ToiletKingsEnemies.GetCount()
		TotalTongueCount.SetValue(iTotal as Float)
	
		UpdateTongueQuestObjective()
	endif
EndEvent


Event ObjectReference.OnTriggerEnter(ObjectReference akSender, ObjectReference akTriggeredBy)
	if(akTriggeredBy == PlayerRef)
		SetStage(iStage_StartIntroScene)
		UnregisterForRemoteEvent(akSender, "OnTriggerEnter")
	endif
EndEvent

Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akSender == PlayerRef && akBaseItem == TongueObject)
		SetStage(iStage_CollectedFirstTongue)
		ToiletKingsEnemies.RemoveRef(akSourceContainer)
		UpdateTongueQuestObjective()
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


Function UpdateTongueQuestObjective()
	Int iCollected = PlayerRef.GetItemCount(TongueObject)
	
	if(iCollected > 0)
		if(IsObjectiveDisplayed(iObjective_CollectTongues))
			SetObjectiveDisplayed(iObjective_CollectTongues, false)
		endif
		
		CollectedTongueCount.SetValue(iCollected as Float)
		
		UpdateCurrentInstanceGlobal(CollectedTongueCount)
		UpdateCurrentInstanceGlobal(TotalTongueCount)
		SetObjectiveDisplayed(iObjective_CollectTonguesCounter, true, true)
		
		if(iCollected >= TotalTongueCount.GetValue())
			SetObjectiveCompleted(iObjective_CollectTonguesCounter)
			SetStage(iStage_CollectedTongues)
		endif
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
	
	if(iLastStageSet == iStage_MissionToTalkToToiletKing)
		SetObjectiveDisplayed(iObjective_SpeakToToiletKing)
	elseif(iLastStageSet == iStage_SpokeToToiletKing)
		SetObjectiveCompleted(iObjective_SpeakToToiletKing)
	elseif(iLastStageSet == iStage_HasTKObjectives)
		SetObjectiveDisplayed(iObjective_CollectTongues)
		SetObjectiveDisplayed(iObjective_TalkToSkeezits)
	elseif(iLastStageSet == iStage_CheckedInWithSkeezits)
		SetObjectiveCompleted(iObjective_TalkToSkeezits)
	elseif(iLastStageSet == iStage_CollectedTongues)
		SetObjectiveDisplayed(iObjective_CollectTongues, false)
		SetObjectiveCompleted(iObjective_CollectTonguesCounter)
		SetObjectiveDisplayed(iObjective_ReturnToSkeezits)
	elseif(iLastStageSet == iStage_TurnedInTongues)
		SetObjectiveCompleted(iObjective_ReturnToSkeezits)
		SetObjectiveDisplayed(iObjective_SpeakToRook)
	elseif(iLastStageSet == iStage_CollectedReward)
		SetObjectiveCompleted(iObjective_SpeakToRook)
		SetObjectiveDisplayed(iObjective_ReportBackToWillie)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_MissionToTalkToToiletKing)
		Willie.GetRef().RemoveItem(SafePassageNote.GetRef(), 1, false, PlayerRef)
		EnableParent01.GetRef().Enable()
		ToiletKing.TryToEnable()
		Rook.TryToEnable()
		Skeezits.TryToEnable()
		RegisterForRemoteEvent(ToiletKing.GetRef(), "OnLoad")
		RegisterForRemoteEvent(StartSceneTriggerBox.GetRef(), "OnTriggerEnter")
	elseif(auiStageID == iStage_ToiletKingReadsNote)
		PlayerRef.RemoveItem(SafePassageNote.GetRef())
	elseif(auiStageID == iStage_HasTKObjectives)
		RegisterForRemoteEvent(EncounterController.GetRef(), "OnLoad")
		AddInventoryEventFilter(TongueObject)
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
	elseif(auiStageID == iStage_CheckedInWithSkeezits)
		PlayerRef.AddItem(MolotovCocktail, 4)
		RegisterForRemoteEvent(Skeezits.GetRef(), "OnUnload")
	elseif(auiStageID == iStage_TurnedInTongues)
		PlayerRef.RemoveItem(TongueObject, -1)
	elseif(auiStageID == iStage_CollectedReward)
		Rook.GetRef().RemoveItem(RewardObject.GetRef(), 1, false, PlayerRef)
		PlayerRef.AddItem(CapReward)
	elseif(auiStageID == iStage_CollectedTongues)
		UnregisterForRemoteEvent(PlayerRef, "OnItemAdded")
		UnregisterForRemoteEvent(EncounterController.GetRef(), "OnLoad")
	elseif(auiStageID == iStage_ReportedBackToWillie)
		PlayerRef.RemoveItem(RewardObject.GetRef())
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction