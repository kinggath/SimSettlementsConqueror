Scriptname SimSettlementsConqueror:Quests:MMC15_BottleneckBlues extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions
import SimSettlementsConqueror:DataStructures


int iTimerID_QuestStartupComplete = 100 Const
int iTimerID_DoubleCheckMinutemenDead = 101 Const

Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property MaulIntroMarker Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property OpheliaIntroMarker Auto Const Mandatory
	ReferenceAlias Property Aiden Auto Const Mandatory
	ReferenceAlias Property Dewitt Auto Const Mandatory
	
	ReferenceAlias Property AidenAmbushMarker Auto Const Mandatory
	ReferenceAlias Property AidenMoveToMarker01 Auto Const Mandatory
	ReferenceAlias Property AidenMoveToMarker02 Auto Const Mandatory
	ReferenceAlias Property AidenJumpMarker Auto Const Mandatory
	
	ReferenceAlias Property DewittAmbushMarker Auto Const Mandatory
	ReferenceAlias Property AmbushTriggerNear Auto Const Mandatory
	ReferenceAlias Property OpheliaAmbushMarker Auto Const Mandatory
	ReferenceAlias Property PlayerTiedUpMarker Auto Const Mandatory
		
	ReferenceAlias Property Blockade01EnableParent Auto Const Mandatory
	ReferenceAlias Property Blockade02EnableParent Auto Const Mandatory
	ReferenceAlias Property Blockade03EnableParent Auto Const Mandatory
	ReferenceAlias Property Blockade04EnableParent Auto Const Mandatory
	
	ReferenceAlias Property Blockade01MeetingPoint Auto Const Mandatory
	ReferenceAlias Property Blockade02MeetingPoint Auto Const Mandatory
	ReferenceAlias Property Blockade03MeetingPoint Auto Const Mandatory
	ReferenceAlias Property Blockade04MeetingPoint Auto Const Mandatory
	
	RefCollectionAlias Property CurrentBlockadeMinutemen Auto Const Mandatory
EndGroup

Group Assets
	Quest Property MMC16 Auto Const Mandatory
	Scene[] Property TrainingScenes Auto Const Mandatory
	DynamicSceneObject[] Property IntroSceneObjects Auto Const Mandatory
	DynamicSceneObject[] Property RadioTrainingSceneObjects Auto Const Mandatory
	Scene Property IntroScene Auto Const Mandatory
	Scene Property IntroSetupScene Auto Const Mandatory
	Scene Property Blockade1Scene Auto Const Mandatory
	Scene Property Blockade2Scene Auto Const Mandatory
	Scene Property Blockade3Scene Auto Const Mandatory
	Scene Property Blockade4Scene Auto Const Mandatory
	
	Scene Property AmbushScene Auto Const Mandatory
	Scene Property AidenScene Auto Const Mandatory
	
	Idle Property RaiderMantleCover Auto Const Mandatory
	Idle Property GunButt Auto Const Mandatory
	Sound Property KnockoutSound Auto Const Mandatory
	Sound Property PAKnockoutSound Auto Const Mandatory
	
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	
	Keyword Property LinkCustom02 Auto Const Mandatory
	Keyword Property LinkCustom04 Auto Const Mandatory
	Keyword Property PowerArmorKeyword Auto Const Mandatory
	
	Keyword Property EventKeyword_LocalNPCGrabber Auto Const Mandatory
	SimSettlementsConqueror:LocalNPCGrabber[] Property LocalNPCGrabberQuests Auto Const Mandatory
	
	Spell Property StealthSpell Auto Const Mandatory
	Sound Property StealthBoySound Auto Const Mandatory
	
	MusicType Property CombatMusic Auto Const Mandatory
	MusicType Property DramaticMusic Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_QuestRunning = 2 autoReadOnly
int Property iStage_IntroPrepped = 3 autoReadOnly
int Property iStage_IntroStarted = 5 autoReadOnly
int Property iStage_IntroComplete = 10 autoReadOnly
	; First Blockade
int Property iStage_PlayerNear1stBlockade = 15 autoReadOnly
int Property iStage_1stReachedOphelia = 19 autoReadOnly
int Property iStage_Started1stBlockadeAssault = 20 autoReadOnly
int Property iStage_Cleared1stBlockade = 21 autoReadOnly
int Property iStage_SpokeToOpheliaAfter1stBlockade = 22 autoReadOnly
int Property iStage_PlayerLeft1stBlockade = 23 autoReadOnly
	; Second Blockade
int Property iStage_PlayerNear2ndBlockade = 25 autoReadOnly
int Property iStage_2ndReachedOphelia = 29 autoReadOnly
int Property iStage_Started2ndBlockadeAssault = 30 autoReadOnly
int Property iStage_Cleared2ndBlockade = 31 autoReadOnly
int Property iStage_SpokeToOpheliaAfter2ndBlockade = 32 autoReadOnly
int Property iStage_PlayerLeft2ndBlockade = 33 autoReadOnly
	; Third Blockade
int Property iStage_PlayerNear3rdBlockade = 35 autoReadOnly
int Property iStage_3rdReachedOphelia = 39 autoReadOnly
int Property iStage_Started3rdBlockadeAssault = 40 autoReadOnly
int Property iStage_Cleared3rdBlockade = 41 autoReadOnly
int Property iStage_SpokeToOpheliaAfter3rdBlockade = 42 autoReadOnly
int Property iStage_PlayerLeft3rdBlockade = 43 autoReadOnly
	; Fourth Blockade
int Property iStage_PlayerNear4thBlockade = 45 autoReadOnly
int Property iStage_4thReachedOphelia = 49 autoReadOnly
int Property iStage_Started4thBlockadeAssault = 50 autoReadOnly
int Property iStage_Cleared4thBlockade = 51 autoReadOnly
int Property iStage_AmbushSceneStart = 52 autoReadOnly
int Property iStage_PlayerKnockedOut = 55 autoReadOnly
int Property iStage_PlayerWakeUp = 60 autoReadOnly
int Property iStage_OpheliaInPosition = 70 autoReadOnly
int Property iStage_OpheliaDestealths = 71 autoReadOnly
int Property iStage_AidenEscape = 75 autoReadOnly
int Property iStage_FinalSceneFinished = 80 autoReadOnly
int Property iStage_QuestComplete = 100 autoReadOnly

; Objectives
int Property iObjective_1stBlockadeMeetup = 10 autoReadOnly
int Property iObjective_ClearBlockade = 100 autoReadOnly
int Property iObjective_BlockadeCheckin = 101 autoReadOnly
int Property iObjective_2ndBlockadeMeetup = 40 autoReadOnly
int Property iObjective_3rdBlockadeMeetup = 50 autoReadOnly
int Property iObjective_4thBlockadeMeetup = 60 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

EndEvent


Event OnStageSet(int auiStageID, int auiItemID)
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

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_QuestStartupComplete)
		if(IsRunning())
			SetStage(iStage_QuestRunning)
		else
			StartTimer(2.0, iTimerID_QuestStartupComplete)
		endif
	elseif(aiTimerID == iTimerID_DoubleCheckMinutemenDead)
		CheckForAllMinutemenDead()
	endif
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if( ! GetStageDone(iStage_Cleared1stBlockade))
		if( ! GetStageDone(iStage_Started1stBlockadeAssault))
			SetStage(iStage_Started1stBlockadeAssault)	
		endif
	elseif( ! GetStageDone(iStage_Cleared2ndBlockade))
		if( ! GetStageDone(iStage_Started2ndBlockadeAssault))
			SetStage(iStage_Started2ndBlockadeAssault)	
		endif
	elseif( ! GetStageDone(iStage_Cleared3rdBlockade))
		if( ! GetStageDone(iStage_Started3rdBlockadeAssault))
			SetStage(iStage_Started3rdBlockadeAssault)	
		endif
	elseif( ! GetStageDone(iStage_Cleared4thBlockade))
		if( ! GetStageDone(iStage_Started4thBlockadeAssault))
			SetStage(iStage_Started4thBlockadeAssault)	
		endif
	endif
EndEvent


Event OnDistanceGreaterThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if( ! GetStageDone(iStage_PlayerLeft1stBlockade))
		SetStage(iStage_PlayerLeft1stBlockade)	
	elseif( ! GetStageDone(iStage_PlayerLeft2ndBlockade))
		SetStage(iStage_PlayerLeft2ndBlockade)
	elseif( ! GetStageDone(iStage_PlayerLeft3rdBlockade))
		SetStage(iStage_PlayerLeft3rdBlockade)	
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
endEvent

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == Blockade01EnableParent.GetRef() || akObj1 == Blockade02EnableParent.GetRef() || akObj1 == Blockade03EnableParent.GetRef() || akObj1 == Blockade04EnableParent.GetRef())
		KillBlockadeEnemies(akObj1)
	elseif(akObj1 == AmbushTriggerNear.GetRef())
		SetStage(iStage_AmbushSceneStart)
	elseif(akObj1 == AidenAmbushMarker.GetRef())
		KillBlockadeEnemies(akObj1)
	elseif(akObj1 == RaidGangManager.MainOutpost)
		Ophelia.GetRef().MoveTo(RaidGangManager.MainOutpost)
		Blockade01EnableParent.GetRef().Disable()
		Blockade02EnableParent.GetRef().Disable()
		Blockade03EnableParent.GetRef().Disable()
		Blockade04EnableParent.GetRef().Disable()
		
		Stop()
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
endEvent


Event ObjectReference.OnCellLoad(ObjectReference akSender)
	if( ! GetStageDone(iStage_IntroPrepped))
		StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
		StageDynamicScene(RadioTrainingSceneObjects[0].RefAlias.GetRef(), RadioTrainingSceneObjects, afSafePositionRadius = 400.0)
		
		SetStage(iStage_IntroPrepped)
	elseif(akSender == Blockade01EnableParent.GetRef())
		SetStage(iStage_PlayerNear1stBlockade)
		
		UnregisterForRemoteEvent(akSender, "OnCellLoad")
	elseif(akSender == Blockade02EnableParent.GetRef())
		SetStage(iStage_PlayerNear2ndBlockade)
		
		UnregisterForRemoteEvent(akSender, "OnCellLoad")
	elseif(akSender == Blockade03EnableParent.GetRef())
		SetStage(iStage_PlayerNear3rdBlockade)
		
		UnregisterForRemoteEvent(akSender, "OnCellLoad")
	elseif(akSender == Blockade04EnableParent.GetRef())
		SetStage(iStage_PlayerNear4thBlockade)
		
		UnregisterForRemoteEvent(akSender, "OnCellLoad")
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	Actor kOpheliaRef = Ophelia.GetActorRef()
	
	if(akSender == kOpheliaRef)
		if( ! GetStageDone(iStage_Cleared1stBlockade))
			int i = 0
			while(i < TrainingScenes.Length)
				TrainingScenes[i].Stop()
				
				i += 1
			endWhile
			
			Blockade1Scene.Start() ; This scene will have Ophelia wait in place
			kOpheliaRef.MoveTo(Blockade01MeetingPoint.GetRef())
		endif
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	CheckForAllMinutemenDead()
	
	UnregisterForRemoteEvent(akSender, "OnDeath")
endEvent


Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(auiActionID == 30)
		HandleStageChanges(iStage_IntroStarted, 0)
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
	
	if(iLastStageSet == iStage_IntroComplete)
	; 1st
		SetObjectiveDisplayed(iObjective_1stBlockadeMeetup)
	elseif(iLastStageSet == iStage_1stReachedOphelia)
		SetObjectiveCompleted(iObjective_1stBlockadeMeetup)
	elseif(iLastStageSet == iStage_Started1stBlockadeAssault)
		SetObjectiveDisplayed(iObjective_ClearBlockade)
	elseif(iLastStageSet == iStage_Cleared1stBlockade)
		SetObjectiveCompleted(iObjective_ClearBlockade)		
		SetObjectiveDisplayed(iObjective_BlockadeCheckin)		
	elseif(iLastStageSet == iStage_SpokeToOpheliaAfter1stBlockade)
		SetObjectiveCompleted(iObjective_BlockadeCheckin)
	; 2nd
		SetObjectiveDisplayed(iObjective_2ndBlockadeMeetup)
	elseif(iLastStageSet == iStage_2ndReachedOphelia)
		SetObjectiveCompleted(iObjective_2ndBlockadeMeetup)
	elseif(iLastStageSet == iStage_Started2ndBlockadeAssault)
		SetObjectiveCompleted(iObjective_ClearBlockade, false)	
		SetObjectiveDisplayed(iObjective_ClearBlockade)
	elseif(iLastStageSet == iStage_Cleared2ndBlockade)
		SetObjectiveCompleted(iObjective_ClearBlockade)		
		SetObjectiveCompleted(iObjective_BlockadeCheckin, false)
		SetObjectiveDisplayed(iObjective_BlockadeCheckin)		
	elseif(iLastStageSet == iStage_SpokeToOpheliaAfter2ndBlockade)
		SetObjectiveCompleted(iObjective_BlockadeCheckin)
	; 3rd
		SetObjectiveDisplayed(iObjective_3rdBlockadeMeetup)
	elseif(iLastStageSet == iStage_3rdReachedOphelia)
		SetObjectiveCompleted(iObjective_3rdBlockadeMeetup)
	elseif(iLastStageSet == iStage_Started3rdBlockadeAssault)
		SetObjectiveCompleted(iObjective_ClearBlockade, false)	
		SetObjectiveDisplayed(iObjective_ClearBlockade)
	elseif(iLastStageSet == iStage_Cleared3rdBlockade)
		SetObjectiveCompleted(iObjective_ClearBlockade)	
		SetObjectiveCompleted(iObjective_BlockadeCheckin, false)
		SetObjectiveDisplayed(iObjective_BlockadeCheckin)		
	elseif(iLastStageSet == iStage_SpokeToOpheliaAfter3rdBlockade)
		SetObjectiveCompleted(iObjective_BlockadeCheckin)
	; 4th
		SetObjectiveDisplayed(iObjective_4thBlockadeMeetup)
	elseif(iLastStageSet == iStage_4thReachedOphelia)
		SetObjectiveCompleted(iObjective_4thBlockadeMeetup)
	elseif(iLastStageSet == iStage_Started4thBlockadeAssault)
		SetObjectiveCompleted(iObjective_ClearBlockade, false)	
		SetObjectiveDisplayed(iObjective_ClearBlockade)
		
		; Reminder - don't clear the 4th blockade objective when iStage_Cleared4thBlockade occurs - as we want to lure the player into Aiden's trap
	elseif(iLastStageSet == iStage_FinalSceneFinished)
		CompleteAllObjectives()
	endif
EndFunction


Bool bTempEssential = false
ObjectReference kPowerArmorRef ; Hold players power armor
Float fLastKnownFrequency = 0.0
Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		StartTimer(2.0, iTimerID_QuestStartupComplete)
	elseif(auiStageID == iStage_QuestRunning)
		if(RaidGangManager.MainOutpost.Is3dLoaded())
			StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
			StageDynamicScene(RadioTrainingSceneObjects[0].RefAlias.GetRef(), RadioTrainingSceneObjects, afSafePositionRadius = 400.0)
			
			SetStage(iStage_IntroPrepped)
		else
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnCellLoad")
		endif
	elseif(auiStageID == iStage_IntroPrepped)
		IntroSetupScene.Start()
		RegisterForRemoteEvent(IntroScene, "OnAction")
	elseif(auiStageID == iStage_IntroStarted)
		; Teleport actors into place
		Ophelia.GetRef().MoveTo(OpheliaIntroMarker.GetRef())
		Maul.GetRef().MoveTo(MaulIntroMarker.GetRef())
	elseif(auiStageID == iStage_IntroComplete)
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
			
		Ophelia.GetRef().SetLinkedRef(Blockade01MeetingPoint.GetRef(), LinkCustom02)
		Ophelia.GetRef().SetLinkedRef(Blockade01EnableParent.GetRef(), LinkCustom04)
		
		Blockade01EnableParent.TryToEnable()
		if(Blockade01EnableParent.GetRef().Is3dLoaded())
			SetStage(iStage_PlayerNear1stBlockade)
		else
			RegisterForRemoteEvent(Blockade01EnableParent.GetRef(), "OnCellLoad")
		endif
	elseif(auiStageID == iStage_PlayerNear1stBlockade)
	; Start 1st
		ObjectReference[] LinkedToMe = Blockade01EnableParent.GetRef().GetLinkedRefChildren(LinkCustom02)
		CurrentBlockadeMinutemen.AddArray(LinkedToMe)
		
		RegisterForDistanceLessThanEvent(Blockade01EnableParent.GetRef(), PlayerRef, 8000.0)
		
		CheckForAllMinutemenDead()
	elseif(auiStageID == iStage_Started1stBlockadeAssault)
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = true, abAllowFavor = true, abGivePlayerXP = true, abForceTravelHomeIfNotTeammate = false, abToggleWorkshopPackages = false)
	elseif(auiStageID == iStage_Cleared1stBlockade)
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = false, abForceTravelHomeIfNotTeammate = false, abToggleWorkshopPackages = false)
		Actor kOpheliaRef = Ophelia.GetActorRef()
		Ophelia.Clear()
		Ophelia.ForceRefTo(kOpheliaRef)
		RegisterForDistanceGreaterThanEvent(Blockade01EnableParent.GetRef(), PlayerRef, 10000.0)
		Blockade02EnableParent.TryToEnable()
	elseif(auiStageID == iStage_PlayerLeft1stBlockade)
	; Start 2nd
		Actor kOpheliaRef = Ophelia.GetActorRef()
		kOpheliaRef.SetLinkedRef(Blockade02MeetingPoint.GetRef(), LinkCustom02)
		kOpheliaRef.SetLinkedRef(Blockade02EnableParent.GetRef(), LinkCustom04)
		
		ObjectReference kBlockadeParent = Blockade02EnableParent.GetRef()
		
		if(kBlockadeParent.Is3dLoaded())
			SetStage(iStage_PlayerNear2ndBlockade)
		else
			RegisterForRemoteEvent(kBlockadeParent, "OnCellLoad")
		endif
		
		Blockade2Scene.Start()
	elseif(auiStageID == iStage_PlayerNear2ndBlockade)
		Ophelia.GetRef().MoveTo(Blockade02MeetingPoint.GetRef())
		
		ObjectReference[] LinkedToMe = Blockade02EnableParent.GetRef().GetLinkedRefChildren(LinkCustom02)
		
		CurrentBlockadeMinutemen.RemoveAll() ; Clear previous group
		CurrentBlockadeMinutemen.AddArray(LinkedToMe)
		
		RegisterForDistanceLessThanEvent(Blockade02EnableParent.GetRef(), PlayerRef, 8000.0)
		CheckForAllMinutemenDead()
	elseif(auiStageID == iStage_Started2ndBlockadeAssault)
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = true, abAllowFavor = true, abGivePlayerXP = true, abForceTravelHomeIfNotTeammate = false, abToggleWorkshopPackages = false)
	elseif(auiStageID == iStage_Cleared2ndBlockade)
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = false, abForceTravelHomeIfNotTeammate = false, abToggleWorkshopPackages = false)
		
		RegisterForDistanceGreaterThanEvent(Blockade02EnableParent.GetRef(), PlayerRef, 10000.0)
		Blockade03EnableParent.TryToEnable()
	elseif(auiStageID == iStage_PlayerLeft2ndBlockade)
	; Start 3rd
		Actor kOpheliaRef = Ophelia.GetActorRef()
		kOpheliaRef.SetLinkedRef(Blockade03MeetingPoint.GetRef(), LinkCustom02)
		kOpheliaRef.SetLinkedRef(Blockade03EnableParent.GetRef(), LinkCustom04)
				
		if(Blockade03EnableParent.GetRef().Is3dLoaded())
			SetStage(iStage_PlayerNear3rdBlockade)
		else
			RegisterForRemoteEvent(Blockade03EnableParent.GetRef(), "OnCellLoad")
		endif
		
		Blockade3Scene.Start()
	elseif(auiStageID == iStage_PlayerNear3rdBlockade)
		Ophelia.GetRef().MoveTo(Blockade03MeetingPoint.GetRef())
		
		ObjectReference[] LinkedToMe = Blockade03EnableParent.GetRef().GetLinkedRefChildren(LinkCustom02)
		
		CurrentBlockadeMinutemen.RemoveAll() ; Clear previous group
		CurrentBlockadeMinutemen.AddArray(LinkedToMe)
		
		RegisterForDistanceLessThanEvent(Blockade03EnableParent.GetRef(), PlayerRef, 8000.0)
		CheckForAllMinutemenDead()
	elseif(auiStageID == iStage_Started3rdBlockadeAssault)
		StealthBoySound.Play(Ophelia.GetRef())
		Ophelia.GetActorRef().AddSpell(StealthSpell)
		
		Ophelia.GetActorRef().StartCombat(CurrentBlockadeMinutemen.GetAt(0) as Actor)
	elseif(auiStageID == iStage_Cleared3rdBlockade)
		Ophelia.GetActorRef().RemoveSpell(StealthSpell)
		RegisterForDistanceGreaterThanEvent(Blockade03EnableParent.GetRef(), PlayerRef, 10000.0)
		Blockade04EnableParent.TryToEnable()
	elseif(auiStageID == iStage_PlayerLeft3rdBlockade)
	; Start 4th
		Actor kOpheliaRef = Ophelia.GetActorRef()
		kOpheliaRef.SetLinkedRef(Blockade04MeetingPoint.GetRef(), LinkCustom02)
		kOpheliaRef.SetLinkedRef(Blockade04EnableParent.GetRef(), LinkCustom04)
		
		if(Blockade04EnableParent.GetRef().Is3dLoaded())
			SetStage(iStage_PlayerNear4thBlockade)
		else
			RegisterForRemoteEvent(Blockade04EnableParent.GetRef(), "OnCellLoad")
		endif
		
		Blockade4Scene.Start()
	elseif(auiStageID == iStage_PlayerNear4thBlockade)
		Ophelia.GetRef().MoveTo(Blockade04MeetingPoint.GetRef())
		ObjectReference kBlockadeParent = Blockade04EnableParent.GetRef()
		ObjectReference[] LinkedToMe = kBlockadeParent.GetLinkedRefChildren(LinkCustom02)
		
		CurrentBlockadeMinutemen.RemoveAll() ; Clear previous group
		CurrentBlockadeMinutemen.AddArray(LinkedToMe)
		
		RegisterForDistanceLessThanEvent(Blockade04EnableParent.GetRef(), PlayerRef, 8000.0)
		CheckForAllMinutemenDead()
	elseif(auiStageID == iStage_Started4thBlockadeAssault)
		StealthBoySound.Play(Ophelia.GetRef())
		Ophelia.GetActorRef().AddSpell(StealthSpell)
		
		Utility.Wait(10.0)
		CombatMusic.Add()
	elseif(auiStageID == iStage_Cleared4thBlockade)
		; Add fake additional attacker markers inside to lure player in
		CurrentBlockadeMinutemen.AddRef(AidenMoveToMarker02.GetRef())
		
		;Move Aiden and Dewitt into position and wait for the player to get near the trigger to enable them and start the scene
		Aiden.GetRef().Disable(false)
		Aiden.GetRef().MoveTo(AidenAmbushMarker.GetRef())
		Dewitt.GetRef().Disable(false)
		Dewitt.GetRef().MoveTo(DewittAmbushMarker.GetRef())
		
		; Hide Ophelia somewhere else
		Ophelia.GetRef().MoveTo(Blockade01EnableParent.GetRef())
		
		RegisterForDistanceLessThanEvent(AmbushTriggerNear.GetRef(), PlayerRef, 32.0)
		
		; Second distance registration to kill raiders inside the building
		RegisterForDistanceLessThanEvent(AidenAmbushMarker.GetRef(), PlayerRef, 6000.0)
	elseif(auiStageID == iStage_AmbushSceneStart)
		CombatMusic.Remove()
		
		PlayerControls = InputEnableLayer.Create()
		; Don't disable fighting or it hides the weapon which feels fake
		PlayerControls.DisablePlayerControls(abMovement = true, abFighting = false, abCamSwitch = true, abLooking = true, abSneaking = true, abMenu = true, abActivate = true, abJournalTabs = true, abVATS = true, abFavorites = true, abRunning = true) 
		
		if( ! PlayerRef.IsEssential())
			PlayerRef.SetEssential(true)
			bTempEssential = true
		endif
		
		Bool bPlayerIsInPowerArmor = PlayerRef.IsInPowerArmor()
		Actor kAidenRef = Aiden.GetActorRef()
		kAidenRef.Enable(false)
		
		if( ! bPlayerIsInPowerArmor)
			kAidenRef.TranslateTo(PlayerRef.X + 100, PlayerRef.Y + 100, PlayerRef.Z + 10, 0.0, 0.0, PlayerRef.GetAngleZ() + 180.0, 200.0)		
		endif
		
		Dewitt.TryToEnable()
		AmbushScene.Start()		
				
		if( ! bPlayerIsInPowerArmor && kAidenRef.PlayIdleWithTarget(GunButt, PlayerRef))
			;Debug.Notification("Idle played.")
			Utility.Wait(2.0)
		else
			; Just play sound effect
			;Debug.Notification("Failed to play idle - using sound.")
			if(bPlayerIsInPowerArmor)
				PAKnockoutSound.Play(PlayerRef)
				Utility.Wait(0.2)
				PAKnockoutSound.Play(PlayerRef)
				PAKnockoutSound.Play(PlayerRef)
			else
				KnockoutSound.Play(PlayerRef)
			endif
		endif
		
		DramaticMusic.Add()
		
		Game.FadeOutGame(true, true, 0.0, 0.25, true)
		
		; Also disable fighting now but enable camera things
		PlayerControls.DisablePlayerControls(abFighting = true) 
		SetStage(iStage_PlayerKnockedOut)
		Utility.Wait(1.0)
		
		ObjectReference kTiedUpMarker = PlayerTiedUpMarker.GetRef()
		PlayerRef.TranslateToRef(kTiedUpMarker, 500.0)
		
		if(bPlayerIsInPowerArmor)
			Utility.Wait(2.0)
			
			Game.SetPlayerAIDriven(true)
			PlayerRef.SwitchToPowerArmor(None)
			
			Utility.Wait(8.0)
			ObjectReference[] kPARefs = PlayerRef.FindAllReferencesWithKeyword(PowerArmorKeyword, 1024.0)
			kPowerArmorRef = kPARefs[0]
			Debug.Trace("Kicking player out of power armor - " + kPowerArmorRef)
			
			
			Game.SetPlayerAIDriven(false)
			kPowerArmorRef.MoveTo(AidenAmbushMarker.GetRef())
		endif
		
		if(bPlayerIsInPowerArmor)
			Utility.Wait(6.0)
		else
			Utility.Wait(15.0)
		endif
		
		PlayerRef.SnapIntoInteraction(kTiedUpMarker)
		kAidenRef.MoveTo(AidenMoveToMarker01.GetRef())
		
		SetStage(iStage_PlayerWakeUp)		
	elseif(auiStageID == iStage_PlayerWakeUp)
		Ophelia.GetRef().MoveTo(DewittAmbushMarker.GetRef()) ; Now hide Ophelia close enough to start the scene but out of sight still
		
		Game.FadeOutGame(false, true, 0.5, 1.0)
		AidenScene.Start()
		
		Dewitt.GetRef().MoveTo(AmbushTriggerNear.GetRef())
	elseif(auiStageID == iStage_OpheliaInPosition)
		Ophelia.GetRef().MoveTo(OpheliaAmbushMarker.GetRef())
		
		; Make sure Ophelia is still stealthed
		Ophelia.GetActorRef().RemoveSpell(StealthSpell)
		Utility.Wait(0.1)
		Ophelia.GetActorRef().AddSpell(StealthSpell)
	elseif(auiStageID == iStage_OpheliaDestealths)
		StealthBoySound.Play(Ophelia.GetRef())
		Ophelia.GetActorRef().RemoveSpell(StealthSpell)
	elseif(auiStageID == iStage_AidenEscape)
		Game.StopDialogueCamera()
		Actor kAidenRef = Aiden.GetActorRef()
		
		Game.StartDialogueCameraOrCenterOnTarget(kAidenRef)
		
		StealthBoySound.Play(kAidenRef)
		kAidenRef.AddSpell(StealthSpell)
		kAidenRef.PlayIdle(RaiderMantleCover)
		AidenJumpMarker.ForceRefTo(Game.GetFormFromFile(0x10F85, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
		kAidenRef.SplineTranslateToRef(AidenJumpMarker.GetRef(), 1.5, 300.0)
		if(bTempEssential)
			PlayerRef.SetEssential(false)
		endif
		
		if(Game.GetPlayerRadioFrequency() != RaidGangManager.fOpheliaPiggybackSignalFrequency)
			fLastKnownFrequency = Game.GetPlayerRadioFrequency()
		endif
		Game.SetPlayerRadioFrequency(RaidGangManager.fOpheliaPiggybackSignalFrequency)
		
		if( ! Game.IsPlayerRadioOn())
			Game.TurnPlayerRadioOn(true)
		endif
		
		Utility.Wait(2.5)
		
		PlayerControls.EnablePlayerControls()
		PlayerControls.Delete()
		
		DramaticMusic.Remove()
		
		Game.StartDialogueCameraOrCenterOnTarget(kPowerArmorRef)
	elseif(auiStageID == iStage_FinalSceneFinished)		
		; Hide these two - we need them later
		Aiden.GetRef().Disable(false)
		Dewitt.GetRef().Disable(false)
		
		; Kill radio
		Game.TurnPlayerRadioOn(false)
		
		if(Game.GetPlayerRadioFrequency() == RaidGangManager.fOpheliaPiggybackSignalFrequency)
			Game.SetPlayerRadioFrequency(fLastKnownFrequency)		
		endif
		
		SetStage(iStage_QuestComplete)
		
		; Make sure Ophelia returns to HQ
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = false, abForceTravelHomeIfNotTeammate = true, abToggleWorkshopPackages = false)
	elseif(auiStageID == iStage_QuestComplete)		
		CompleteQuest()
		
		; Start MMC16
		MMC16.Start()
		
		; Disable all blockades after player gets back to HQ
		RegisterForDistanceLessThanEvent(RaidGangManager.MainOutpost, PlayerRef, 2000.0)
	endif
EndFunction

InputEnableLayer PlayerControls

Function CheckForAllMinutemenDead()
	Bool bAllDead = true
	int iCount = CurrentBlockadeMinutemen.GetCount()
	if(iCount > 0)
		int i = 0
		while(i < iCount && bAllDead)
			Actor kActorRef = CurrentBlockadeMinutemen.GetAt(i) as Actor
			
			if(kActorRef != None && ! kActorRef.IsDead())
				RegisterForRemoteEvent(kActorRef, "OnDeath")
				RegisterForHitEvent(kActorRef, PlayerRef)
				
				bAllDead = false
			endif
			
			i += 1
		endWhile
		
		if(bAllDead)
			if( ! GetStageDone(iStage_Cleared1stBlockade))
				if(GetStageDone(iStage_Started1stBlockadeAssault))
					SetStage(iStage_Cleared1stBlockade)
				endif
			elseif( ! GetStageDone(iStage_Cleared2ndBlockade))
				if(GetStageDone(iStage_Started2ndBlockadeAssault))
					SetStage(iStage_Cleared2ndBlockade)
				endif
			elseif( ! GetStageDone(iStage_Cleared3rdBlockade))
				if(GetStageDone(iStage_Started3rdBlockadeAssault))
					SetStage(iStage_Cleared3rdBlockade)
				endif
			elseif( ! GetStageDone(iStage_Cleared4thBlockade))
				if(GetStageDone(iStage_Started4thBlockadeAssault))
					SetStage(iStage_Cleared4thBlockade)
				endif
			endif
		else
			StartTimer(10.0, iTimerID_DoubleCheckMinutemenDead)
		endif
	endif
EndFunction


Function KillBlockadeEnemies(ObjectReference akBlockadeRef)
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_LocalNPCGrabber.SendStoryEventAndWait(akBlockadeRef.GetCurrentLocation(), aiValue1 = iCallerID))	
		Utility.Wait(0.01) ; Brief pause to allow grabber to catch its own event and set the caller id
		SimSettlementsConqueror:LocalNPCGrabber GrabberQuest
		int iAttempts = 0
		while(GrabberQuest == None && iAttempts < 5)
			int iQuestIndex = 0
		
			Utility.Wait(0.1)
			while(iQuestIndex < LocalNPCGrabberQuests.Length && GrabberQuest == None)
				if(LocalNPCGrabberQuests[iQuestIndex].iCallerID == iCallerID)
					GrabberQuest = LocalNPCGrabberQuests[iQuestIndex]
				endif
				
				iQuestIndex += 1
			endWhile
		endwhile
		
		if(GrabberQuest != None)
			int i = 0					
			while(i < GrabberQuest.FoundActors.GetCount())
				Actor thisActor = GrabberQuest.FoundActors.GetAt(i) as Actor
				
				if( ! thisActor.IsDisabled() && ! thisActor.GetLeveledActorBase().IsUnique() && ! thisActor.IsInFaction(AidenMinutemenFaction) && thisActor != PlayerRef && thisActor.GetFactionReaction(PlayerRef) <= 1 && thisActor.GetDistance(akBlockadeRef) < 2500.0)
					thisActor.KillSilent()
				endif
				
				i += 1
			endWhile
			
			; Finished with quest
			GrabberQuest.Stop()
		endif
	endif	
EndFunction