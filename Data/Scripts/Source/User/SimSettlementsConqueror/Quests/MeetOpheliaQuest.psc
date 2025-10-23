Scriptname SimSettlementsConqueror:Quests:MeetOpheliaQuest extends Quest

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
	ReferenceAlias Property Blueshirt01 Auto Const Mandatory
	ReferenceAlias Property MurderedPatrolMarker Auto Const Mandatory
	ReferenceAlias Property CampMarker Auto Const Mandatory
	ReferenceAlias Property ShawMarker Auto Const Mandatory
	ReferenceAlias Property ShawRespawningSuperMutant Auto Const Mandatory
	ReferenceAlias Property JammerIntroSceneStandAt Auto Const Mandatory
	LocationAlias Property ShawHighSchool Auto Const Mandatory
EndGroup

Group Assets
	MiscObject Property MentatsCase Auto Const Mandatory
	Faction Property WorkshopNoPackagesFaction Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property FaceActorLinkKeyword Auto Const Mandatory
EndGroup

Group Scenes
	Scene Property JammerAtMurderedPatrolScene Auto Const Mandatory
	Scene Property JammerAtCampScene Auto Const Mandatory
	Scene Property OpheliaIntroScene Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Timers

Int iTimerID_ShawAttackTimer = 101 Const
Int iTimerID_ShawCheckClear = 102 Const
Int iTimerID_MoveScoutTimer = 103 Const

; Stages
int Property iInitialStage = 0 autoReadOnly
int Property iStage_BlueshirtArrived = 1 autoReadOnly
int Property iStage_BlueshirtDialogueStart = 2 autoReadOnly
int Property iStage_BlueshirtDialogueFinish = 3 autoReadOnly
int Property iStage_PlayerAskedQuestion = 5 autoReadOnly
int Property iStage_PlayerAgreedToSearchForOphelia = 10 autoReadOnly
int Property iStage_ArrivedAtMurderedPatrol = 15 autoReadOnly
int Property iStage_JammerSuggestsSearchingUphill = 20 autoReadOnly
int Property iStage_ArrivedAtCamp = 25 autoReadOnly
int Property iStage_JammerSuggestsHighSchool = 30 autoReadOnly
int Property iStage_ShawEnemiesDead = 35 autoReadOnly
int Property iStage_OpheliaIntroComplete = 40 autoReadOnly
int Property iStage_MentatsObjective = 45 autoReadOnly
int Property iStage_CollectedMentats = 47 autoReadOnly
int Property iStage_CompleteQuest = 50 autoReadOnly
int Property iStage_Patch417Fix_TeleportScoutTimerStart = 100 autoReadOnly

; Objectives
int Property iObjective_InvestigatePatrol = 10 autoReadOnly
int Property iObjective_SearchForCamp = 20 autoReadOnly
int Property iObjective_SearchHighSchool = 30 autoReadOnly
int Property iObjective_FindMentats = 40 autoReadOnly
int Property iObjective_ReturnToOphelia = 50 autoReadOnly

int iObjective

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



Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	ObjectReference JammerRef = Jammer.GetRef()
	if(akObj1 == JammerRef || akObj2 == JammerRef)
		if( ! GetStageDone(iStage_ArrivedAtMurderedPatrol))
			SetStage(iStage_ArrivedAtMurderedPatrol)
		endif
		
		UnregisterForDistanceEvents(akObj1, akObj2)
	elseif(akObj1 == PlayerRef || akObj2 == PlayerRef)
		if( ! GetStageDone(iStage_ArrivedAtCamp))
			SetStage(iStage_ArrivedAtCamp)
		endif
		
		UnregisterForDistanceEvents(akObj1, akObj2)
	endif
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_ShawAttackTimer)
		if( ! GetStageDone(iStage_ShawEnemiesDead))
			ShawAttackLoop()
		endif
	elseif(aiTimerID == iTimerID_ShawCheckClear)
		CheckIfShawCleared()
	elseif(aiTimerID == iTimerID_MoveScoutTimer)
		if( ! GetStageDone(iStage_BlueshirtDialogueStart))
			if(Jammer.GetRef().Is3dLoaded())
				Actor kBlueShirtRef = Blueshirt01.GetActorRef() 
				
				if(kBlueShirtRef.IsDisabled())
					; This could have happened due to a bug in patch 4.1.7
					kBlueShirtRef = Jammer.GetRef().PlaceAtMe(kBlueShirtRef.GetActorBase()) as Actor
					kBlueShirtRef.SetOverrideVoiceType(Game.GetFormFromFile(0x0000AA9B, "SimSettlements_XPAC_Conqueror.esp") as VoiceType)
					Blueshirt01.ForceRefTo(kBlueShirtRef)
				else
					; Problem getting scout to Jammer, teleport him
					Blueshirt01.GetRef().MoveTo(Jammer.GetRef())
				endif
			else
				; Check again if player is in area
				StartTimer(5.0, iTimerID_MoveScoutTimer)
			endif
		endif
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == Ophelia.GetRef())
		if( ! GetStageDone(iStage_ShawEnemiesDead))
			RegisterForRemoteEvent(ShawHighSchool.GetLocation(), "OnLocationCleared")
			RegisterForRemoteEvent(Ophelia.GetActorReference(), "OnCombatStateChanged")
			ShawAttackLoop()
			
			Utility.Wait(10.0)
			CheckIfShawCleared()
		else
			UnregisterForRemoteEvent(akSender, "OnLoad")
		endif
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	Actor kJammerRef = Jammer.GetActorReference()
	
	if(akSender == kJammerRef && GetStageDone(iStage_CompleteQuest))
		kJammerRef.RemoveFromFaction(WorkshopNoPackagesFaction)
		kJammerRef.MoveTo(RaidGangManager.MainOutpost)
		
		WorkshopNPCScript kOpheliaRef = Ophelia.GetActorReference() as WorkshopNPCScript
		
		kOpheliaRef.MoveTo(kJammerRef)
		SoldierManager.AddActorToOutpost(kOpheliaRef, RaidGangManager.MainOutpost)
		
		RaidGangManager.SetStage(RaidGangManager.iStage_OpheliaAtHQ)
		
		UnregisterForRemoteEvent(akSender, "OnUnload")
		RegisterForRemoteEvent(akSender, "OnLoad")
		
		; Stop the quest so we clear out the aliases
		Stop()
	endif
EndEvent


Event Location.OnLocationCleared(Location akSender)
	if(akSender == ShawHighSchool.GetLocation())
		SetStage(iStage_ShawEnemiesDead)
	endif
EndEvent


Event Actor.OnCombatStateChanged(Actor akSender, Actor akTarget, int aiCombatState)
	if(aiCombatState == 0)
		CheckIfShawCleared()	
	endif
EndEvent


Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(auiActionID == 27)
		StartTimer(10.0, iTimerID_MoveScoutTimer)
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

Function CheckIfShawCleared()
	if(( ! Ophelia.GetActorReference().IsInCombat() && ! PlayerRef.IsInCombat()) || ShawHighSchool.GetLocation().IsCleared())
		SetStage(iStage_ShawEnemiesDead)	
	elseif( ! GetStageDone(iStage_ShawEnemiesDead))
		StartTimer(3.0, iTimerID_ShawCheckClear)
	endif
EndFunction

Function UpdateAliases()
	if(iLastStageSet == iInitialStage)
		; Setup aliases for the first time
	endif
	
	; Release unneeded aliases based on stage
	ObjectReference Blueshirt01Ref = Blueshirt01.GetRef()
	
	if(Blueshirt01Ref && ! Blueshirt01Ref.Is3dLoaded() && GetStageDone(iStage_PlayerAgreedToSearchForOphelia))
		Blueshirt01Ref.Disable()
		Blueshirt01Ref.Delete()
		
		Blueshirt01.Clear()
	endif
EndFunction


Function ShawAttackLoop()
	if(ShawRespawningSuperMutant.GetActorReference().IsDead())
		((Self as Quest) as DefaultQuestRespawnScript).TryToRespawn(ShawRespawningSuperMutant)
	endif
	
	StartTimer(5.0, iTimerID_ShawAttackTimer)
EndFunction

Function StartOpheliaIntro()
	Game.StartDialogueCameraOrCenterOnTarget(Ophelia.GetRef())
	Jammer.GetRef().MoveTo(JammerIntroSceneStandAt.GetRef())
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
	
	if(iLastStageSet == iStage_PlayerAgreedToSearchForOphelia)
		SetObjectiveDisplayed(iObjective_InvestigatePatrol)
	elseif(iLastStageSet == iStage_ArrivedAtMurderedPatrol)
		SetObjectiveCompleted(iObjective_InvestigatePatrol)
	elseif(iLastStageSet == iStage_JammerSuggestsSearchingUphill)
		SetObjectiveDisplayed(iObjective_SearchForCamp)
	elseif(iLastStageSet == iStage_ArrivedAtCamp)
		SetObjectiveCompleted(iObjective_SearchForCamp)
	elseif(iLastStageSet == iStage_JammerSuggestsHighSchool)
		SetObjectiveDisplayed(iObjective_SearchHighSchool)
	elseif(iLastStageSet == iStage_OpheliaIntroComplete)
		SetObjectiveCompleted(iObjective_SearchHighSchool)
		
		if(PlayerRef.GetItemCount(MentatsCase) > 0)
			SetObjectiveDisplayed(iObjective_FindMentats)
			SetObjectiveCompleted(iObjective_FindMentats)
			SetObjectiveDisplayed(iObjective_ReturnToOphelia)
		endif		
	elseif(iLastStageSet == iStage_MentatsObjective)
		SetObjectiveDisplayed(iObjective_FindMentats)
	elseif(iLastStageSet == iStage_CollectedMentats)
		if(IsObjectiveDisplayed(iObjective_FindMentats))
			SetObjectiveCompleted(iObjective_FindMentats)
			SetObjectiveDisplayed(iObjective_ReturnToOphelia)
		endif		
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(iLastStageSet == iStage_Patch417Fix_TeleportScoutTimerStart)
		Blueshirt01.GetActorRef().MoveToNearestNavmeshLocation()
		StartTimer(30.0, iTimerID_MoveScoutTimer)
	elseif(auiStageID == iStage_BlueshirtDialogueStart)
		Jammer.GetActorReference().SetLinkedRef(Blueshirt01.GetRef(), FaceActorLinkKeyword)
	elseif(auiStageID == iStage_BlueshirtDialogueFinish)
		Jammer.GetActorReference().SetLinkedRef(PlayerRef, FaceActorLinkKeyword)
	elseif(auiStageID == iStage_PlayerAgreedToSearchForOphelia)
		RaidGangManager.SetJammerTeammate()
		ObjectReference MurderedPatrolMarkerRef = MurderedPatrolMarker.GetRef()
		MurderedPatrolMarkerRef.Enable()
		CampMarker.GetRef().Enable()
		ObjectReference kShawMarker = ShawMarker.GetRef()
		kShawMarker.Enable()
		
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnLoad")
		
		RegisterForDistanceLessThanEvent(Jammer.GetRef(), MurderedPatrolMarkerRef, 750.0)
	elseif(auiStageID == iStage_ArrivedAtMurderedPatrol)
		JammerAtMurderedPatrolScene.Start()
	elseif(auiStageID == iStage_JammerSuggestsSearchingUphill)
		RegisterForDistanceLessThanEvent(PlayerRef, CampMarker.GetRef(), 50.0)
	elseif(auiStageID == iStage_ArrivedAtCamp)
		JammerAtCampScene.Start()
	elseif(auiStageID == iStage_JammerSuggestsHighSchool)
		ShawHighSchool.GetLocation().Reset()
	elseif(auiStageID == iStage_ShawEnemiesDead)
		CancelTimer(iTimerID_ShawAttackTimer)
		UnregisterForRemoteEvent(ShawHighSchool.GetLocation(), "OnLocationCleared")
		UnregisterForRemoteEvent(Ophelia.GetActorReference(), "OnCombatStateChanged")
		
		Actor kJammerRef = Jammer.GetActorReference()
		kJammerRef.AddToFaction(WorkshopNoPackagesFaction)
		RaidGangManager.SetJammerTeammate(false)
		
		Utility.Wait(3.0)
		
		OpheliaIntroScene.ForceStart()
		Jammer.GetActorReference().SetLinkedRef(Ophelia.GetActorReference(), FaceActorLinkKeyword)
	elseif(auiStageID == iStage_CompleteQuest)
		RegisterForRemoteEvent(Jammer.GetActorReference(), "OnUnload")
		
		if(PlayerRef.GetItemCount(MentatsCase) > 0)
			PlayerRef.RemoveItem(MentatsCase, -1, ! IsObjectiveDisplayed(iObjective_FindMentats))
		endif
		
		Jammer.GetActorReference().SetLinkedRef(None, FaceActorLinkKeyword)
		RaidGangManager.OpheliaAlias.ForceRefTo(Ophelia.GetRef())
		
		CompleteAllObjectives()
		CompleteQuest()
	endif
EndFunction