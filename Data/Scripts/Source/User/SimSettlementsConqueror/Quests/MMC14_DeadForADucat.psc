Scriptname SimSettlementsConqueror:Quests:MMC14_DeadForADucat extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions
import SimSettlementsConqueror:DataStructures

int iTimerID_QuestStartupComplete = 100 Const
int iTimerID_OpheliaWorking = 101 Const

int Property iScanningLoop = -1 Auto Hidden

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property BackupRedshirt Auto Const Mandatory
	ReferenceAlias Property ScannerDevice Auto Const Mandatory
	ReferenceAlias Property Traitor Auto Const Mandatory
	ReferenceAlias Property LastScannedActor Auto Const Mandatory
	ReferenceAlias Property TerminalAlias Auto Const Mandatory
	ReferenceAlias Property BeatdownMarker Auto Const Mandatory
EndGroup

Group Assets
	Sound Property ScannerLoopingSound Auto Const Mandatory
	Sound Property ScannerSuccessSound Auto Const Mandatory
	VoiceType Property RedShirtVT Auto Const Mandatory
	Idle[] Property PairedBeatdowns Auto Const Mandatory
	Keyword Property ObjectTypeWeapon Auto Const Mandatory
	Weapon Property Unarmed Auto Const Mandatory
	Weapon Property JammersGun Auto Const Mandatory
	Scene Property Holotape01Scene Auto Const Mandatory
	Scene Property TraitorMoveIntoPosition Auto Const Mandatory
	DynamicSceneObject[] Property IntroSceneObjects Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_QuestRunning = 2 autoReadOnly
int Property iStage_IntroSceneReady = 5 autoReadOnly
int Property iStage_SpokeToJammer = 10 autoReadOnly
int Property iStage_OpheliaWorkingOnDevice = 20 autoReadOnly
int Property iStage_TimerComplete = 30 autoReadOnly
int Property iStage_PlayerHasDevice = 40 autoReadOnly
int Property iStage_TraitorFound = 50 autoReadOnly
int Property iStage_TurnedInToJammer = 60 autoReadOnly
int Property iStage_TraitorShove = 64 autoReadOnly
int Property iStage_TraitorDialogueComplete = 65 autoReadOnly
int Property iStage_Beatdown1Complete = 66 autoReadOnly
int Property iStage_Beatdown2 = 67 autoReadOnly
int Property iStage_Beatdown2Complete = 68 autoReadOnly
int Property iStage_Beatdown3 = 69 autoReadOnly
int Property iStage_TraitorDead = 70 autoReadOnly
int Property iStage_PullGun = 71 autoReadOnly
int Property iStage_QuestComplete = 80 autoReadOnly

; Objectives
int Property iObjective_MeetJammer = 10 autoReadOnly
int Property iObjective_WaitForOphelia = 20 autoReadOnly
int Property iObjective_CheckInWithOphelia = 30 autoReadOnly
int Property iObjective_ScanGang = 40 autoReadOnly
int Property iObjective_ReportToJammer = 50 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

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

Event OnTimerGameTime(Int aiTimerID)
	if(aiTimerID == iTimerID_OpheliaWorking)
		SetStage(iStage_TimerComplete)
	endif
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

Event OnAnimationEvent(ObjectReference akSource, string asEventName)
	if(akSource == PlayerRef)
		Sound.StopInstance(iScanningLoop)
		
		if(asEventName == "weaponDraw")
			if(PlayerRef.GetEquippedWeapon() as Form == ScannerDevice.GetRef().GetBaseObject())
				iScanningLoop = ScannerLoopingSound.Play(PlayerRef)
			endif
		endif
	elseif(akSource == Jammer.GetRef())
		if(iLastAttack == 1)
			SetStage(iStage_Beatdown1Complete)
		elseif(iLastAttack == 2)
			SetStage(iStage_Beatdown2Complete)
		elseif(iLastAttack == 3)
			Traitor.GetActorRef().KillEssential()
		endif
	endif
EndEvent

Event OnLostLOS(ObjectReference akViewer, ObjectReference akTarget)
	Traitor.GetRef().MoveTo(BeatdownMarker.GetRef())
	
	UnregisterForLOS(akViewer, akTarget)
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(akSender == Traitor.GetActorRef())
		SetStage(iStage_TraitorDead)
	endif
EndEvent

Event ObjectReference.OnLoad(ObjectReference akSender)
	if( ! GetStageDone(iStage_IntroSceneReady))
		StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
	
		Jammer.GetRef().MoveTo(IntroSceneObjects[3].RefAlias.GetRef())
		Ophelia.GetRef().MoveTo(IntroSceneObjects[4].RefAlias.GetRef())
		SetStage(iStage_IntroSceneReady)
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
	
	if(iLastStageSet == iStage_QuestRunning)
		SetObjectiveDisplayed(iObjective_MeetJammer)
	elseif(iLastStageSet == iStage_SpokeToJammer)
		SetObjectiveCompleted(iObjective_MeetJammer)
	elseif(iLastStageSet == iStage_OpheliaWorkingOnDevice)
		SetObjectiveDisplayed(iObjective_WaitForOphelia)
	elseif(iLastStageSet == iStage_TimerComplete)
		SetObjectiveCompleted(iObjective_WaitForOphelia)
		SetObjectiveDisplayed(iObjective_CheckInWithOphelia)
	elseif(iLastStageSet == iStage_PlayerHasDevice)
		SetObjectiveCompleted(iObjective_CheckInWithOphelia)
		SetObjectiveDisplayed(iObjective_ScanGang)
	elseif(iLastStageSet == iStage_TraitorFound)
		SetObjectiveCompleted(iObjective_ScanGang)
		SetObjectiveDisplayed(iObjective_ReportToJammer)
	elseif(iLastStageSet == iStage_TurnedInToJammer)
		CompleteAllObjectives()
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		StartTimer(2.0, iTimerID_QuestStartupComplete)
	elseif(auiStageID == iStage_QuestRunning)
		if(RaidGangManager.MainOutpost.Is3dLoaded())
			StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
	
			SetStage(iStage_IntroSceneReady)
		else
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnLoad")
		endif
	elseif(auiStageID == iStage_IntroSceneReady)
		Holotape01Scene.Start()
	elseif(auiStageID == iStage_SpokeToJammer)
		Holotape01Scene.Stop()
	elseif(auiStageID == iStage_OpheliaWorkingOnDevice)
		StartTimerGameTime(3.0, iTimerID_OpheliaWorking)
	elseif(auiStageID == iStage_PlayerHasDevice)
		PickTraitor()
		PlayerRef.AddItem(ScannerDevice.GetRef())
		RegisterForAnimationEvent(PlayerRef, "weaponSheathe")
		RegisterForAnimationEvent(PlayerRef, "weaponDraw")
	elseif(auiStageID == iStage_TraitorFound)
		TraitorMoveIntoPosition.Start()
		RegisterForDetectionLOSLost(PlayerRef, Traitor.GetRef())
	elseif(auiStageID == iStage_TurnedInToJammer)
		Traitor.GetRef().RemoveItem(ObjectTypeWeapon, -1)
	elseif(auiStageID == iStage_TraitorShove)
		Jammer.GetActorRef().EquipItem(Unarmed, abSilent=True)
		BeatdownNPC(Traitor.GetActorRef(), 0)
	elseif(auiStageID == iStage_TraitorDialogueComplete)
		Game.StopDialogueCamera()
		RegisterForRemoteEvent(Traitor.GetActorRef(), "OnDeath")
		TraitorBeatdown(1)
	elseif(auiStageID == iStage_Beatdown2)
		TraitorBeatdown(2)
	elseif(auiStageID == iStage_Beatdown3)
		Traitor.GetActorRef().SetEssential(false)
		TraitorBeatdown(3)
	elseif(auiStageID == iStage_QuestComplete)
		PlayerRef.RemoveItem(ScannerDevice.GetRef(), abSilent = true)
		
		Jammer.GetActorRef().EquipItem(JammersGun, abSilent=True)
		CompleteQuest()
		Stop()
	endif
EndFunction


; Called by perk
Bool bBlockScan = false
Function AimedAtGangMember(ObjectReference akActorRef)
	if(bBlockScan || GetStageDone(iStage_TraitorFound))
		return
	endif
	
	bBlockScan = true
	LastScannedActor.ForceRefTo(akActorRef)
	if(akActorRef == Traitor.GetRef())
		Sound.StopInstance(iScanningLoop)
		ScannerSuccessSound.Play(PlayerRef)
		SetStage(iStage_TraitorFound)
	endif
	bBlockScan = false
EndFunction


Function PickTraitor()
	int[] iTypes = new Int[0]
	iTypes.Add(SoldierManager.iNPCType_Warrior)
	iTypes.Add(SoldierManager.iNPCType_Worker)
	iTypes.Add(SoldierManager.iNPCType_Guard)
	
	Actor[] kSoldiers = SoldierManager.GetWorkshopActors(RaidGangManager.MainOutpost, iTypes)
	Actor[] kPotential = new Actor[0]
	int i = 0
	while(i < kSoldiers.Length)
		if(kSoldiers[i].GetLeveledActorBase().GetSex() == 0 && kSoldiers[i].GetActorBase() == RaidGangManager.SS_RaiderGangControlData.RecruitForm)
			kPotential.Add(kSoldiers[i])
		endif
		
		i += 1
	endWhile
	
	if(kPotential.Length > 0)
		Traitor.ForceRefTo(kPotential[Utility.RandomInt(0, kPotential.Length - 1)])
	else
		Traitor.ForceRefTo(BackupRedshirt.GetActorRef())
		BackupRedshirt.TryToEnable()
	endif
	
	Traitor.GetActorReference().SetOverrideVoiceType(RedShirtVT)
	Traitor.GetRef().RemoveItem(ObjectTypeWeapon, -1)
EndFunction


Bool Function BeatdownNPC(Actor akTargetRef, int aiStartIndex = 0)
	Actor kJammerRef = Jammer.GetActorRef()
	
	return kJammerRef.PlayIdleWithTarget(PairedBeatdowns[aiStartIndex], akTargetRef)
EndFunction


int iLastAttack = 0
Function TraitorBeatdown(int aiNextAttack)
	iLastAttack = aiNextAttack
	RegisterForAnimationEvent(Jammer.GetRef(), "PairEnd")

	if(iLastAttack == 1)
		; Jab + Punch
		if( ! BeatdownNPC(Traitor.GetActorRef(), 1))
			; Anim isn't going to play- so just force the scene forward
			SetStage(iStage_Beatdown1Complete)
		else
			; Failsafe
			Utility.Wait(5.0)
			
			if( ! GetStageDone(iStage_Beatdown1Complete))
				SetStage(iStage_Beatdown1Complete)
			endif
		endif
	elseif(iLastAttack == 2)
		; Duck, Duck, Jab
		if( ! BeatdownNPC(Traitor.GetActorRef(), 2))
			; Anim isn't going to play- so just force the scene forward
			SetStage(iStage_Beatdown2Complete)
		else
			; Failsafe
			Utility.Wait(5.0)
			
			if( ! GetStageDone(iStage_Beatdown2Complete))
				SetStage(iStage_Beatdown2Complete)
			endif
		endif
	elseif(iLastAttack == 3)
		; Tackle and punch to death
		if( ! BeatdownNPC(Traitor.GetActorRef(), 3))
			; Anim isn't going to play- so just force the scene forward
			SetStage(iStage_PullGun)
		else
			; Failsafe
			Utility.Wait(5.0)
			
			if( ! GetStageDone(iStage_TraitorDead))
				SetStage(iStage_PullGun)
			endif
		endif
	endif
EndFunction