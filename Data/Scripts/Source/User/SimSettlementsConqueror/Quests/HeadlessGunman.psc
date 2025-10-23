Scriptname SimSettlementsConqueror:Quests:HeadlessGunman extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property EnslavedGunner Auto Const Mandatory
	ReferenceAlias Property OpheliaCheckpoint Auto Const Mandatory
	ReferenceAlias Property GunnerCheckpoint Auto Const Mandatory
	ReferenceAlias Property CheckpointMarker Auto Const Mandatory
EndGroup

Group Assets
	Form Property SensorModule Auto Const Mandatory
	Form Property NuclearMaterialComponent Auto Const Mandatory
	Form Property HighPoweredMagnet Auto Const Mandatory
	Form Property SlaveCollar Auto Const Mandatory
	Form Property HighExplosiveCollar Auto Const Mandatory
	Formlist Property NuclearMaterialJunk Auto Const Mandatory
	
	Faction Property GunnerFaction Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property ForceFaceKeyword Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


int iTimerID_BuildFirstCollar = 101 Const
int iTimerID_CheckMaterials = 102 Const

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestAccepted = 20 autoReadOnly
int Property iStage_MaterialsCollected = 25 autoReadOnly
int Property iStage_GunnerEnslaved = 30 autoReadOnly
int Property iStage_MaterialTurnIn = 40 autoReadOnly
int Property iStage_BuildCollarTimerComplete = 50 autoReadOnly
int Property iStage_CheckpointObjective = 60 autoReadOnly
int Property iStage_MetAtCheckpoint = 70 autoReadOnly
int Property iStage_GunnerMoving = 75 autoReadOnly
int Property iStage_GunnerExploded = 80 autoReadOnly
int Property iStage_GiveReward = 90 autoReadOnly
int Property iStage_CompleteQuest = 100 autoReadOnly

; Objectives
int Property iObjective_CollectSensor = 10 autoReadOnly
int Property iObjective_CollectMagnet = 11 autoReadOnly
int Property iObjective_CollectNuclearMaterial = 12 autoReadOnly
int Property iObjective_EnslaveGunner = 15 autoReadOnly
int Property iObjective_ReturnToOphelia = 16 autoReadOnly
int Property iObjective_MeetOphelia = 20 autoReadOnly
int Property iObjective_WatchDemonstration = 30 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals
Bool Property bActuallyHasMaterials = false Auto Hidden Conditional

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


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_CheckMaterials)
		CheckForMaterials()
	endif
EndEvent


Event OnTimerGameTime(Int aiTimerID)
	if(aiTimerID == iTimerID_BuildFirstCollar)
		SetStage(iStage_BuildCollarTimerComplete)
	endif
EndEvent


Event SimSettlementsConqueror:RaidGangManager.NonWorkshopNPCEnslaved(SimSettlementsConqueror:RaidGangManager akSender, Var[] akArgs)
	;/
	kArgs.Add(akActorRef)
	kArgs.Add(kTargetWorkshop)
	/;
	
	Actor kSlaveRef = akArgs[0] as Actor
	WorkshopScript kTargetWorkshop = akArgs[1] as WorkshopScript
	
	if(kSlaveRef.IsInFaction(GunnerFaction) && kTargetWorkshop == RaidGangManager.MainOutpost && ! kSlaveRef.IsDead())
		EnslavedGunner.ForceRefTo(kSlaveRef)
		kSlaveRef.SetCanDoCommand(false)
		SetStage(iStage_GunnerEnslaved)
		
		RegisterForRemoteEvent(kSlaveRef, "OnDeath")
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(GetStageDone(iStage_MetAtCheckpoint))
		SetStage(iStage_GunnerExploded)
	else
		CheckForMaterials()
	endif
	
	UnregisterForRemoteEvent(akSender, "OnDeath")
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akSender == PlayerRef && ! GetStageDone(iStage_MaterialsCollected))
		if(( ! bHasMagnet && akBaseItem == HighPoweredMagnet) || ( ! bHasSensor && akBaseItem == SensorModule) || ! bHasNuclearMaterial)
			StartTimer(2.0, iTimerID_CheckMaterials)
		endif
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Ophelia.GetRef())
		if(GetStageDone(iStage_MetAtCheckpoint))
			if(GetStageDone(iStage_CompleteQuest))
				Ophelia.GetRef().MoveTo(RaidGangManager.MainOutpost)
				
				UnregisterForAllEvents()
				Stop()
			endif
		elseif(GetStageDone(iStage_CheckpointObjective))
			Ophelia.GetRef().MoveTo(OpheliaCheckpoint.GetRef())
			EnslavedGunner.GetRef().MoveTo(GunnerCheckpoint.GetRef())
		endif
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	Actor kGunnerRef = EnslavedGunner.GetActorReference()
	
	if(kGunnerRef == akSender && ! kGunnerRef.IsDead())
		if(GetStageDone(iStage_BuildCollarTimerComplete))
			kGunnerRef.EquipItem(HighExplosiveCollar)
		else
			kGunnerRef.EquipItem(SlaveCollar)
		endif
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	EnslavedGunner.GetActorReference().KillEssential()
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
	
	if(iLastStageSet == iStage_QuestAccepted)
		RegisterForCustomEvent(RaidGangManager, "NonWorkshopNPCEnslaved")
		AddInventoryEventFilter(NuclearMaterialComponent)
		AddInventoryEventFilter(NuclearMaterialJunk)
		AddInventoryEventFilter(SensorModule)
		AddInventoryEventFilter(HighPoweredMagnet)
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
		
		SetObjectiveDisplayed(iObjective_CollectMagnet)
		SetObjectiveDisplayed(iObjective_CollectNuclearMaterial)
		SetObjectiveDisplayed(iObjective_CollectSensor)
		
		CheckForMaterials()
	elseif(iLastStageSet == iStage_GunnerEnslaved)
		CheckForMaterials()
	elseif(iLastStageSet == iStage_MaterialTurnIn)
		SetObjectiveCompleted(iObjective_ReturnToOphelia)
	elseif(iLastStageSet == iStage_BuildCollarTimerComplete)
		SetObjectiveCompleted(iObjective_ReturnToOphelia, false)
		SetObjectiveDisplayed(iObjective_ReturnToOphelia, true)
	elseif(iLastStageSet == iStage_CheckpointObjective)		
		SetObjectiveCompleted(iObjective_ReturnToOphelia)
		SetObjectiveDisplayed(iObjective_MeetOphelia)
	elseif(iLastStageSet == iStage_MetAtCheckpoint)
		SetObjectiveCompleted(iObjective_MeetOphelia)
		SetObjectiveDisplayed(iObjective_WatchDemonstration)		
	elseif(iLastStageSet == iStage_GunnerExploded)
		SetObjectiveCompleted(iObjective_WatchDemonstration)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_MaterialTurnIn)
		PlayerRef.RemoveItem(HighPoweredMagnet)
		PlayerRef.RemoveItem(SensorModule)
		PlayerRef.RemoveItemByComponent(NuclearMaterialComponent, 6)
		
		StartTimerGameTime(3.0, iTimerID_BuildFirstCollar)
	elseif(auiStageID == iStage_BuildCollarTimerComplete)
		Actor kGunnerRef = EnslavedGunner.GetActorReference()
		kGunnerRef.RemoveItem(SlaveCollar)
		kGunnerRef.EquipItem(HighExplosiveCollar)
	elseif(auiStageID == iStage_CheckpointObjective)
		Game.StopDialogueCamera()
		CheckpointMarker.GetRef().Enable()
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
		RegisterForRemoteEvent(EnslavedGunner.GetRef(), "Onload")
	elseif(auiStageID == iStage_MetAtCheckpoint)
		Actor kGunnerRef = EnslavedGunner.GetActorReference()
		kGunnerRef.EquipItem(HighExplosiveCollar)
	elseif(auiStageID == iStage_GunnerMoving)
		RegisterForDistanceLessThanEvent(EnslavedGunner.GetRef(), CheckpointMarker.GetRef(), 100.0)
	elseif(auiStageID == iStage_GiveReward)
		PlayerRef.AddItem(HighExplosiveCollar)
		
		Utility.Wait(1.0)
		
		RaidGangManager.SetStage(RaidGangManager.iStage_UnlockHESlaveCollars)
		
		SetStage(iStage_CompleteQuest)
	elseif(auiStageID == iStage_CompleteQuest)
		CompleteAllObjectives()
		CompleteQuest()
	endif
EndFunction


Bool bHasSensor = false
Bool bHasMagnet = false
Bool bHasNuclearMaterial = false
Function CheckForMaterials()
	bActuallyHasMaterials = true
	
	if(PlayerRef.GetItemCount(SensorModule) < 1)
		SetObjectiveCompleted(iObjective_CollectSensor, false)
		SetObjectiveDisplayed(iObjective_CollectSensor, true)
		bActuallyHasMaterials = false
		bHasSensor = false
	else
		bHasSensor = true
		SetObjectiveCompleted(iObjective_CollectSensor)
	endif
	
	if(PlayerRef.GetItemCount(HighPoweredMagnet) < 1)
		SetObjectiveCompleted(iObjective_CollectMagnet, false)
		SetObjectiveDisplayed(iObjective_CollectMagnet, true)
		bActuallyHasMaterials = false
		bHasMagnet = false
	else
		bHasMagnet = true
		SetObjectiveCompleted(iObjective_CollectMagnet)
	endif
	
	if(PlayerRef.GetComponentCount(NuclearMaterialComponent) < 6)
		SetObjectiveCompleted(iObjective_CollectNuclearMaterial, false)
		SetObjectiveDisplayed(iObjective_CollectNuclearMaterial, true)
		bActuallyHasMaterials = false
		bHasNuclearMaterial = false
	else
		bHasNuclearMaterial = true
		SetObjectiveCompleted(iObjective_CollectNuclearMaterial)
	endif
	
	Actor thisActor = EnslavedGunner.GetActorReference()
	if( ! thisActor || thisActor.IsDead())
		bActuallyHasMaterials = false
		SetObjectiveCompleted(iObjective_EnslaveGunner, false)
		SetObjectiveDisplayed(iObjective_EnslaveGunner, true)
		
		EnslavedGunner.Clear()
	else
		SetObjectiveCompleted(iObjective_EnslaveGunner)
	endif
	
	if(bActuallyHasMaterials)
		SetObjectiveDisplayed(iObjective_ReturnToOphelia, true)
	else
		SetObjectiveDisplayed(iObjective_ReturnToOphelia, false)
	endif
EndFunction