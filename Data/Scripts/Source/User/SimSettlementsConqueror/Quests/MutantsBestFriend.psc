Scriptname SimSettlementsConqueror:Quests:MutantsBestFriend extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	GlobalVariable Property CaptureDogCounter Auto Const Mandatory
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias[] Property Doggies Auto Const Mandatory
EndGroup

Group Assets
	Form Property DogCollar Auto Const Mandatory
	Form Property KennelBuildingPlan Auto Const Mandatory
	Formlist Property Recreational2x2Plans Auto Const Mandatory
	Formlist Property DefaultRecreational2x2Plans Auto Const Mandatory
EndGroup

Group Messages
	Message Property Explanation_Capture Auto Const Mandatory
	Message Property Unlock_WarDogs1of2 Auto Const Mandatory
	Message Property Unlock_WarDogs2of2 Auto Const Mandatory
	Message Property Unlock_Kennel Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_SpokeToOphelia = 10 autoReadOnly
int Property iStage_GaveCollars = 20 autoReadOnly
int Property iStage_GaveObjective = 30 autoReadOnly
int Property iStage_CapturedDogs = 40 autoReadOnly
int Property iStage_ReturnedToMaul = 50 autoReadOnly

; Objectives
int Property iObjective_CaptureDogs = 10 autoReadOnly
int Property iObjective_SpeakToMaul = 20 autoReadOnly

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

Event ObjectReference.OnCellDetach(ObjectReference akSender)
	int i = 0
	while(i < Doggies.Length)
		if(Doggies[i].GetRef().IsCreated())
			Doggies[i].GetRef().Disable(false)
		else
			Doggies[i].GetRef().MoveToMyEditorLocation()
			Doggies[i].GetActorReference().KillSilent()
		endif
		
		i += 1
	endWhile
	
	Stop()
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
	
	if(iLastStageSet == iStage_GaveObjective)
		SetObjectiveDisplayed(iObjective_CaptureDogs, true)
	elseif(iLastStageSet == iStage_CapturedDogs)
		SetObjectiveCompleted(iObjective_CaptureDogs)
		SetObjectiveDisplayed(iObjective_SpeakToMaul, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_GaveCollars)
		PlayerRef.AddItem(DogCollar, 5)
	elseif(auiStageID == iStage_GaveObjective)
		Utility.Wait(0.5)
		Explanation_Capture.Show()
	elseif(auiStageID == iStage_ReturnedToMaul)
		Utility.Wait(0.5)
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		int iConfirm = Unlock_WarDogs1of2.Show()
		Unlock_WarDogs2of2.Show()
		
		Utility.Wait(0.5)
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		Unlock_Kennel.Show()
		
		RaidGangManager.MaulAlias.ForceRefTo(Maul.GetRef())
		
		DefaultRecreational2x2Plans.AddForm(KennelBuildingPlan)
		Recreational2x2Plans.AddForm(KennelBuildingPlan)
				
		CompleteAllObjectives()
		CompleteQuest()
		
		; Now that quest is complete, running CaptureAnimal again will set them up as our special units
		int i = 0
		while(i < Doggies.Length)
			Actor thisDog = Doggies[i].GetActorReference()
			RaidGangManager.CaptureAnimal(thisDog)
			
			i += 1
		endWhile
		
		RegisterForRemoteEvent(Maul.GetRef(), "OnCellDetach")
	endif
EndFunction


Function CaptureDog(Actor akActorRef)
	; Place in one of our 5 aliases and advance the quest
	int i = 0
	bool bFilled = false
	bool bAllFilled = true
	while(i < Doggies.Length)
		if(Doggies[i].GetRef() == None)
			if( ! bFilled)
				Doggies[i].ForceRefTo(akActorRef)
				bFilled = true
			else
				bAllFilled = false
			endif
		endif
		
		i += 1
	endWhile
	
	ModObjectiveGlobal(1.0, CaptureDogCounter, iObjective_CaptureDogs, afTargetValue = 5)
	
	if(bAllFilled)
		SetStage(iStage_CapturedDogs)
	endif
EndFunction