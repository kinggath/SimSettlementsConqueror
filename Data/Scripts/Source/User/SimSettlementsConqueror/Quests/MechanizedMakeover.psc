Scriptname SimSettlementsConqueror:Quests:MechanizedMakeover extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	Quest Property SQMsNannyConfig Auto Const Mandatory
	SimSettlementsConqueror:Quests:BountyManager Property BountyManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property MsNanny Auto Const Mandatory	
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property MrSurgery Auto Const Mandatory
	ReferenceAlias Property MedicalLibraryHolderAlias Auto Const Mandatory
	ReferenceAlias Property WarPlannersDesk Auto Const Mandatory
	ReferenceAlias Property BountyPost Auto Const Mandatory
	ReferenceAlias Property DefibrillatorAlias Auto Const Mandatory
	LocationAlias Property GeneralAtomicsFactory Auto Const Mandatory
	ReferenceAlias Property ProcessingUnitAlias Auto Const Mandatory
	ReferenceAlias Property MemoryModuleAlias Auto Const Mandatory
	ReferenceAlias Property MedicalLibraryAlias Auto Const Mandatory
	ReferenceAlias Property AidenCorpseEnablerAlias Auto Const Mandatory
EndGroup

Group Assets
	Form Property Defibrillator Auto Const Mandatory
	Form Property ProcessingUnit Auto Const Mandatory
	Form Property MemoryModule Auto Const Mandatory
	Form Property MedicalLibrary Auto Const Mandatory
	Form Property GeneralAtomicsFactoryBossChest Auto Const Mandatory
	Keyword Property WarPlannersDeskKeyword Auto Const Mandatory
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Form Property ListBounty Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_ToldAboutMsNanny = 5 autoReadOnly
int Property iStage_MsNannyRescued = 10 autoReadOnly
int Property iStage_ToldAboutNote = 15 autoReadOnly
int Property iStage_ReadNote = 20 autoReadOnly
int Property iStage_PlayerHasParts = 30 autoReadOnly
int Property iStage_PlayerTurnedInParts = 40 autoReadOnly
int Property iStage_QuestComplete = 50 autoReadOnly

int iRemoteStage_MsNannyEnrouteToHQ = 20 Const
int iRemoteStage_MsNannyAtHQ = 30 Const

; Objectives
int Property iObjective_FindMissNanny = 10 autoReadOnly
int Property iObjective_CheckWithOphelia = 15 autoReadOnly
int Property iObjective_ReadNote = 20 autoReadOnly
int Property iObjective_FindDefibrillator = 30 autoReadOnly
int Property iObjective_FindMedicalLibrary = 40 autoReadOnly
int Property iObjective_FindProcessingUnit = 50 autoReadOnly
int Property iObjective_FindMemoryModule = 60 autoReadOnly
int Property iObjective_ReturnParts = 70 autoReadOnly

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


Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	ObjectReference kQuestItemRef = PlayerRef.DropObject(akBaseItem)
	if(akBaseItem == Defibrillator)
		DefibrillatorAlias.ForceRefTo(kQuestItemRef)
		
		SetObjectiveCompleted(iObjective_FindDefibrillator)
	elseif(akBaseItem == ProcessingUnit)
		ProcessingUnitAlias.ForceRefTo(kQuestItemRef)
		
		SetObjectiveCompleted(iObjective_FindProcessingUnit)
	elseif(akBaseItem == MemoryModule)
		MemoryModuleAlias.ForceRefTo(kQuestItemRef)
		
		SetObjectiveCompleted(iObjective_FindMemoryModule)
	elseif(akBaseItem == MedicalLibrary)
		MedicalLibraryAlias.ForceRefTo(kQuestItemRef)
		
		SetObjectiveCompleted(iObjective_FindMedicalLibrary)
	endif	
	
	; Toggle off the inventory event filter for a moment so we don't get stuck in an infinite loop
	RemoveInventoryEventFilter(akBaseItem)
	PlayerRef.AddItem(kQuestItemRef)
	AddInventoryEventFilter(akBaseItem)
	
	if(PlayerRef.GetItemCount(Defibrillator) > 0 && PlayerRef.GetItemCount(ProcessingUnit) > 0 && PlayerRef.GetItemCount(MemoryModule) > 0 && PlayerRef.GetItemCount(MedicalLibrary) > 0)
		SetStage(iStage_PlayerHasParts)
	endif
EndEvent


Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	if(akSender == SQMsNannyConfig && auiStageID == iRemoteStage_MsNannyEnrouteToHQ)
		SetStage(iStage_MsNannyRescued)
		
		UnregisterForRemoteEvent(akSender, "OnStageSet")
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == RaidGangManager.MainOutpost)
		if( ! GetStageDone(iStage_PlayerTurnedInParts))
			PrepareForTurnIn()
		endif
	endif
EndEvent


Event OnPlayerTeleport()
	Location GAF = GeneralAtomicsFactory.GetLocation()
	if(Game.IsPluginInstalled("DLCRobot.esm"))
		int iReplacedLocation = 0x00011362
		
		GAF = Game.GetFormFromFile(iReplacedLocation, "DLCRobot.esm") as Location
	endif
	
	if(PlayerRef.GetCurrentLocation() == GAF && PlayerRef.IsInInterior())
		; This location is heavily broken - it will not autofill the BossContainer alias and manually setting up an alias to something causes the precombines to break. So we're doing this the hard way.
		if( ! GetStageDone(iStage_PlayerHasParts))
			ObjectReference[] Chests = PlayerRef.FindAllReferencesOfType(GeneralAtomicsFactoryBossChest, 10000.0)
			
			if(Chests.Length > 0)
				int i = 0 
				while(i < Chests.Length)
					ObjectReference kProcessorRef = Chests[i].PlaceAtMe(ProcessingUnit, abDeleteWhenAble = false)
					ProcessingUnitAlias.ForceRefTo(kProcessorRef)
					Chests[i].AddItem(kProcessorRef)
					
					i += 1
				endWhile
			endif
		endif
	endif
EndEvent


Event WorkshopParentScript.WorkshopObjectBuilt(WorkshopParentScript akSender, Var[] akArgs)
	;/
	akargs[0] = newWorkshopObject
	akargs[1] = workshopRef
	/;

	WorkshopObjectScript kBuiltRef = akArgs[0] as WorkshopObjectScript
	WorkshopScript kWorkshopRef = akArgs[1] as WorkshopScript
	
	if(kWorkshopRef == RaidGangManager.MainOutpost)
		if(kBuiltRef.HasKeyword(WarPlannersDeskKeyword))
			Utility.Wait(2.0)
			FindWarPlannersDesk()
		endif
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if((akObj1 == PlayerRef || akObj2 == PlayerRef) && (akObj1 == WarPlannersDesk.GetRef() || akObj2 == WarPlannersDesk.GetRef()))
		if(GetStageDone(iStage_PlayerHasParts) && ! GetStageDone(iStage_PlayerTurnedInParts))
			SetStage(iStage_PlayerTurnedInParts)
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
	
	if(iLastStageSet == iStage_ToldAboutMsNanny)
		SetObjectiveDisplayed(iObjective_FindMissNanny, true)
	elseif(iLastStageSet == iStage_MsNannyRescued && GetStageDone(iStage_ToldAboutMsNanny))
		SetObjectiveCompleted(iObjective_FindMissNanny)
		SetObjectiveDisplayed(iObjective_CheckWithOphelia, true)
	elseif(iLastStageSet == iStage_ToldAboutNote)
		SetObjectiveCompleted(iObjective_CheckWithOphelia)
		SetObjectiveDisplayed(iObjective_ReadNote, true)
	elseif(iLastStageSet == iStage_ReadNote)
		if(IsObjectiveDisplayed(iObjective_ReadNote))
			SetObjectiveCompleted(iObjective_ReadNote)
		endif
		
		SetObjectiveDisplayed(iObjective_FindDefibrillator, true)
		SetObjectiveDisplayed(iObjective_FindMedicalLibrary, true)
		SetObjectiveDisplayed(iObjective_FindMemoryModule, true)
		SetObjectiveDisplayed(iObjective_FindProcessingUnit, true)
	elseif(iLastStageSet == iStage_PlayerHasParts)
		SetObjectiveCompleted(iObjective_FindDefibrillator)
		SetObjectiveCompleted(iObjective_FindMedicalLibrary)
		SetObjectiveCompleted(iObjective_FindMemoryModule)
		SetObjectiveCompleted(iObjective_FindProcessingUnit)
		
		SetObjectiveDisplayed(iObjective_ReturnParts, true)
	elseif(iLastStageSet == iStage_PlayerTurnedInParts)
		SetObjectiveCompleted(iObjective_ReturnParts)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		if(MedicalLibraryHolderAlias.GetRef().IsDisabled())
			MedicalLibraryHolderAlias.GetRef().Enable()
		endif
		
		ObjectReference kMsNannyRef = MsNanny.GetRef()
		
		if(kMsNannyRef.IsDisabled())
			kMsNannyRef.Enable()
		endif
		
		AddInventoryEventFilter(Defibrillator)
		AddInventoryEventFilter(ProcessingUnit)
		AddInventoryEventFilter(MemoryModule)
		AddInventoryEventFilter(MedicalLibrary)
		
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
		
		if( ! SQMsNannyConfig.GetStageDone(iRemoteStage_MsNannyAtHQ))
			RegisterForRemoteEvent(SQMsNannyConfig, "OnStageSet")
		else
			SetStage(iStage_MsNannyRescued)
		endif
		
		FindWarPlannersDesk()
		
		RegisterForPlayerTeleport()
		
		; Make sure that Aiden's "corpse" is hidden
		AidenCorpseEnablerAlias.GetRef().Disable()
		
		; Update our bounties
		BountyManager.CalculateAvailableBounties()
	elseif(auiStageID == iStage_MsNannyRescued || auiStageID == iStage_ToldAboutNote)
		; Update our bounties
		BountyManager.CalculateAvailableBounties()
		
		if(auiStageID == iStage_ToldAboutNote)
			BountyManager.ForceQueueBounty(ListBounty)
		endif
	elseif(auiStageID == iStage_PlayerHasParts)
		PrepareForTurnIn()
		RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnLoad")
	elseif(auiStageID == iStage_PlayerTurnedInParts)
		PlayerRef.RemoveItem(Defibrillator, -1)
		PlayerRef.RemoveItem(ProcessingUnit, -1)
		PlayerRef.RemoveItem(MemoryModule, -1)
		PlayerRef.RemoveItem(MedicalLibrary, -1)
		
		SetStage(iStage_QuestComplete)
	elseif(auiStageID == iStage_QuestComplete)
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction


Function FindWarPlannersDesk()
	WorkshopScript MainOutpost = RaidGangManager.MainOutpost
	ObjectReference[] WarPlannersDesks = MainOutpost.FindAllReferencesWithKeyword(WarPlannersDeskKeyword, 5000.0)
	
	if(WarPlannersDesks.Length > 0)
		int i = 0
		while(i < WarPlannersDesks.Length && (WarPlannersDesk.GetRef() == None || WarPlannersDesk.GetRef().IsDisabled()))
			if( ! WarPlannersDesks[i].IsDisabled() && WarPlannersDesks[i].GetLinkedRef(WorkshopItemKeyword) == MainOutpost)
				WarPlannersDesk.ForceRefTo(WarPlannersDesks[i])
				
				int j = 0
				SimSettlementsConqueror:WarPlannersDesk WPDesk = WarPlannersDesks[i] as SimSettlementsConqueror:WarPlannersDesk
				
				while(j < WPDesk.SpawnedDeskStuff.Length && (BountyPost.GetRef() == None || BountyPost.GetRef().IsDisabled()))
					if(WPDesk.SpawnedDeskStuff[j] as SimSettlementsConqueror:WPDeskObject_BountyPosts)
						BountyPost.ForceRefTo(WPDesk.SpawnedDeskStuff[j])
					endif
					
					j += 1
				endWhile
			endif
			
			i += 1
		endWhile
	endif		
EndFunction

Function PrepareForTurnIn()
	; Make sure the WP Desk we have in the alias is enabled - if not, search for one, if new found - update objective by displaying it again
	if(WarPlannersDesk.GetRef() == None || WarPlannersDesk.GetRef().IsDisabled())
		FindWarPlannersDesk()
	endif
	
	ObjectReference kDeskRef = WarPlannersDesk.GetRef()
	
	if(kDeskRef == None)
		RegisterForCustomEvent(RaidGangManager.WorkshopParent, "WorkshopObjectBuilt")
	else
		; Once found, register for player getting close to the desk and just take everything and complete it
		RegisterForDistanceLessThanEvent(kDeskRef, PlayerRef, 200.0)
	endif
EndFunction