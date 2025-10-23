Scriptname SimSettlementsConqueror:Quests:EaterOfThePack extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	
	Scene Property MeetMaulScene Auto Const Mandatory
	Scene Property JammerMeetsMaulScene Auto Const Mandatory
	
	Quest Property MMC05 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory	
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property MeetOpheliaMarker Auto Const Mandatory
	ReferenceAlias Property OpheliaMaulSceneMarker_Maul Auto Const Mandatory
	ReferenceAlias Property OpheliaMaulSceneMarker_Ophelia Auto Const Mandatory
	ReferenceAlias Property MinutemanGuard01 Auto Const Mandatory
	ReferenceAlias Property MinutemanGuard02 Auto Const Mandatory
	ReferenceAlias Property WoundedMarker Auto Const Mandatory
	ReferenceAlias[] Property Minutemen Auto Const Mandatory
	ReferenceAlias Property JammerMaulSceneMarker_Jammer Auto Const Mandatory
	ReferenceAlias Property JammerMaulSceneMarker_Ophelia Auto Const Mandatory
	ReferenceAlias Property JammerMaulSceneMarker_Maul Auto Const Mandatory
EndGroup

Group Assets
	ActorValue Property LeftMobilityCondition Auto Const Mandatory
	ActorValue Property RightMobilityCondition Auto Const Mandatory
	ActorValue Property LeftAttackCondition Auto Const Mandatory
	ActorValue Property RightAttackCondition Auto Const Mandatory
	ActorValue Property EnduranceCondition Auto Const Mandatory
	ActorValue Property PerceptionCondition Auto Const Mandatory
	
	MusicType Property CombatMusic Auto Const Mandatory
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	Faction Property PlayerGangFaction Auto Const Mandatory
	Keyword Property AidenMinutemanKeyword Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_OpheliaTravels = 10 autoReadOnly
int Property iStage_PlayerMeetsOphelia = 20 autoReadOnly
int Property iStage_OpheliaLeadsPlayer = 30 autoReadOnly
int Property iStage_MaulSighted = 40 autoReadOnly
int Property iStage_StartCombatMusic = 45 autoReadOnly
int Property iStage_MinutemenDead = 50 autoReadOnly
int Property iStage_MinutemanGuardDowned = 55 autoReadOnly
int Property iStage_MaulIntroComplete = 60 autoReadOnly
int Property iStage_PlayerSpokeToJammerBeforeOpheliaReturned = 70 autoReadOnly
int Property iStage_OpheliaReturned = 80 autoReadOnly
int Property iStage_JammerMaulMeetScene = 90 autoReadOnly
int Property iStage_QuestComplete = 100 autoReadOnly

; Objectives
int Property iObjective_MeetOphelia = 10 autoReadOnly
int Property iObjective_FollowOphelia = 20 autoReadOnly
int Property iObjective_HelpSupermutant = 30 autoReadOnly
int Property iObjective_TalkToSupermutant = 35 autoReadOnly
int Property iObjective_ReturnToHQ = 40 autoReadOnly
int Property iObjective_CheckInWithOphelia = 50 autoReadOnly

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

Event OnTimer(Int aiTimerID)
	if(AreMinutemenDead())
		if(MinutemanGuard01.GetActorReference().GetSitState() != 3)
			MinutemanGuard01.GetActorReference().SnapIntoInteraction(WoundedMarker.GetRef())
		endif
		
		SetStage(iStage_MinutemenDead)
	else
		StartTimer(3.0)
	endif
EndEvent

Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == Jammer.GetRef())
		StartJammerMaulScene(abTeleport = true)
	endif
EndEvent

Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Ophelia.GetRef())
		if(GetStageDone(iStage_OpheliaTravels) && ! GetStageDone(iStage_MaulIntroComplete))
			akSender.MoveTo(MeetOpheliaMarker.GetRef())
			
			UnregisterForRemoteEvent(akSender, "OnUnload")
		elseif(GetStageDone(iStage_MaulIntroComplete))
			MeetMaulScene.Stop() ; Stop scene so both of them make their way back with workshop packages
			
			UnregisterForRemoteEvent(akSender, "OnUnload")
		endif
	endif
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
	if(akSender == Ophelia.GetRef() && akNewLoc == RaidGangManager.MainOutpost.myLocation)
		SetStage(iStage_OpheliaReturned)
		
		if(Maul.GetRef().GetCurrentLocation() != akNewLoc)
			Maul.GetRef().MoveTo(Ophelia.GetRef())
		endif
	endif
EndEvent

Event Actor.OnEnterBleedout(Actor akSender)
	if(akSender == MinutemanGuard01.GetRef())
		; Set him to limp
		ActorValue HealthAV = Game.GetHealthAV()
		akSender.RestoreValue(HealthAV, akSender.GetBaseValue(HealthAV))
		akSender.RestoreValue(LeftMobilityCondition, akSender.GetBaseValue(LeftMobilityCondition))
		akSender.RestoreValue(RightMobilityCondition, akSender.GetBaseValue(RightMobilityCondition))
		akSender.RestoreValue(LeftAttackCondition, akSender.GetBaseValue(LeftAttackCondition))
		akSender.RestoreValue(RightAttackCondition, akSender.GetBaseValue(RightAttackCondition))
		akSender.RestoreValue(EnduranceCondition, akSender.GetBaseValue(EnduranceCondition))
		akSender.RestoreValue(PerceptionCondition, akSender.GetBaseValue(PerceptionCondition))
		akSender.SetValue(RightMobilityCondition, 0.0)
		akSender.RemoveFromAllFactions()
		akSender.StopCombat()
		
		SetStage(iStage_MinutemanGuardDowned)
		akSender.EvaluatePackage()
	endif
	
	StartTimer(3.0)
EndEvent

Event Actor.OnCombatStateChanged(Actor akSender, Actor akTarget, int aeCombatState)
	if(akTarget == PlayerRef || akTarget == Ophelia.GetActorReference())
		Actor kMaulRef = Maul.GetActorReference()
		kMaulRef.SetFactionRank(PlayerGangFaction, 0)
		kMaulRef.EvaluatePackage()
		kMaulRef.StartCombat(MinutemanGuard01.GetActorReference())
		
		UnregisterForRemoteEvent(akSender, "OnCombatStateChanged")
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
	
	if(iLastStageSet == iStage_OpheliaTravels)
		SetObjectiveDisplayed(iObjective_MeetOphelia, true)
	elseif(iLastStageSet == iStage_OpheliaLeadsPlayer)
		SetObjectiveCompleted(iObjective_MeetOphelia)
		SetObjectiveDisplayed(iObjective_FollowOphelia, true)
	elseif(iLastStageSet == iStage_StartCombatMusic)
		SetObjectiveDisplayed(iObjective_FollowOphelia, false)
		SetObjectiveDisplayed(iObjective_HelpSupermutant)
	elseif(iLastStageSet == iStage_MinutemenDead)
		SetObjectiveCompleted(iObjective_HelpSupermutant)
		SetObjectiveDisplayed(iObjective_TalkToSupermutant, true)
	elseif(iLastStageSet == iStage_MaulIntroComplete)
		SetObjectiveCompleted(iObjective_TalkToSupermutant)
		SetObjectiveDisplayed(iObjective_ReturnToHQ, true)
	elseif(iLastStageSet == iStage_PlayerSpokeToJammerBeforeOpheliaReturned)
		SetObjectiveCompleted(iObjective_ReturnToHQ)
	elseif(iLastStageSet == iStage_OpheliaReturned)
		SetObjectiveDisplayed(iObjective_CheckInWithOphelia)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_OpheliaTravels)
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
	elseif(auiStageID == iStage_PlayerMeetsOphelia)
		EnableParent01.GetRef().Enable()
		Maul.GetRef().Enable()
		
		int i = 0
		while(i < Minutemen.Length)
			RegisterForRemoteEvent(Minutemen[i].GetActorReference(), "OnEnterBleedout")
			
			i += 1
		endWhile
	elseif(auiStageID == iStage_StartCombatMusic)
		CombatMusic.Add()
		RaidGangManager.SetOpheliaTeammate()
		
		; If one of the guards goes into combat with the player, have Maul attack
		RegisterForRemoteEvent(MinutemanGuard01.GetActorReference(), "OnCombatStateChanged")
		RegisterForRemoteEvent(MinutemanGuard02.GetActorReference(), "OnCombatStateChanged")
	elseif(auiStageID == iStage_MinutemenDead)
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = false, abForceTravelHomeIfNotTeammate = false)
		CombatMusic.Remove()
		
		Maul.GetActorReference().StopCombat()
		Ophelia.GetActorReference().StopCombat()
		PlayerRef.StopCombat()
		
		MeetMaulScene.Start()
	elseif(auiStageID == iStage_MaulIntroComplete)
		Actor kMaulRef = Maul.GetActorReference()
		kMaulRef.SetFactionRank(RaidGangManager.PlayerGangFaction, 0)
		RaidGangManager.OutpostManager.AddActorToOutpost(kMaulRef, RaidGangManager.MainOutpost)
		
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
		RegisterForRemoteEvent(Ophelia.GetActorReference(), "OnLocationChange")
	elseif(auiStageID == iStage_OpheliaReturned)
		if(Jammer.GetRef().Is3dLoaded())
			StartJammerMaulScene()
		else
			RegisterForRemoteEvent(Jammer.GetRef(), "OnLoad")
		endif
	elseif(auiStageID == iStage_QuestComplete)
		EnableParent01.GetRef().Disable() ; Clean up the dogs and dead minutemen
		
		CompleteAllObjectives()
		CompleteQuest()
		
		MMC05.Start()
		
		Stop()
	endif
EndFunction


Bool Function AreMinutemenDead()
	int i = 0
	ObjectReference MinutemanGuard01Ref = MinutemanGuard01.GetRef()
	
	while(i < Minutemen.Length)
		if(Minutemen[i].GetRef() == MinutemanGuard01Ref)
			if( ! GetStageDone(iStage_MinutemanGuardDowned))
				return false
			endif
		elseif( ! Minutemen[i].GetActorReference().IsDead())
			return false
		endif
		
		i += 1
	endWhile
	
	return true
EndFunction


Function StartJammerMaulScene(Bool abTeleport = false)
	; Find safe area near Jammer
	ObjectReference kJammerMarker = JammerMaulSceneMarker_Jammer.GetRef()
	ObjectReference kMaulMarker = JammerMaulSceneMarker_Maul.GetRef()
	ObjectReference kOpheliaMarker = JammerMaulSceneMarker_Ophelia.GetRef()
	Float[] fNewPosition = Jammer.GetRef().GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
	if(fNewPosition.Length == 3)
		kJammerMarker.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
	endif
	
	Float[] fEmptyRotationOffset = new Float[3]
	Float[] fMaulOffset = new Float[3]
	fMaulOffset[0] = -69.1574
	fMaulOffset[1] = 101.9054
	fMaulOffset[2] = 0.0
			
	MoveObjectRelativeToObject(kMaulMarker, kJammerMarker, fMaulOffset, fEmptyRotationOffset)
	kMaulMarker.SetAngle(0.0, 0.0, kMaulMarker.Z + kMaulMarker.GetHeadingAngle(kJammerMarker))
	
	Float[] fOpheliaOffset = new Float[3]
	fOpheliaOffset[0] = 63.6213
	fOpheliaOffset[1] = 98.5584
	fOpheliaOffset[2] = 0.0
	
	MoveObjectRelativeToObject(kOpheliaMarker, kJammerMarker, fOpheliaOffset, fEmptyRotationOffset)
	kOpheliaMarker.SetAngle(0.0, 0.0, kOpheliaMarker.Z + kOpheliaMarker.GetHeadingAngle(kJammerMarker))
	
	if(abTeleport)
		Jammer.GetRef().MoveTo(kJammerMarker)
		Maul.GetRef().MoveTo(kMaulMarker)
		Ophelia.GetRef().MoveTo(kOpheliaMarker)
	endif
	
	; Move Scene markers for Ophelia and Maul	
	JammerMeetsMaulScene.Start()
EndFunction