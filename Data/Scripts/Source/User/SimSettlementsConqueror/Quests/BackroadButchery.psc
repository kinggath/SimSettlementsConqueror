Scriptname SimSettlementsConqueror:Quests:BackroadButchery extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:Quests:FindLoadedMarkerHeadings Property FindLoadedMarkerHeadings Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property MeetingPoint01 Auto Const Mandatory
	ReferenceAlias Property PatrolPoint01 Auto Const Mandatory
	ReferenceAlias Property InspectDeadPatrol Auto Const Mandatory
	ReferenceAlias Property MinutemanWithNote Auto Const Mandatory
	ReferenceAlias Property MinutemanNote Auto Const Mandatory
	ReferenceAlias Property MinutemanScout01 Auto Const Mandatory
	ReferenceAlias Property MinutemanScout02 Auto Const Mandatory
	ReferenceAlias Property MinutemanScout03 Auto Const Mandatory
	ReferenceAlias Property FlareTargetMarker Auto Const Mandatory
	ReferenceAlias Property FlareReturnShooter Auto Const Mandatory
	ReferenceAlias Property FlareCameraMarker Auto Const Mandatory
	RefCollectionAlias Property MinutemanReinforcements Auto Const Mandatory
EndGroup

Group Assets
	Static Property XMarker Auto Const Mandatory
	ActorBase Property LvlMinuteman Auto Const Mandatory
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	Activator Property FlareShooterForm Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property LinkCustom01 Auto Const Mandatory
	Keyword Property Event_FindLoadedMarkerHeadings Auto Const Mandatory
EndGroup

Group Scenes
	MusicType Property CombatMusic Auto Const Mandatory
	Scene Property MeetupScene Auto Const Mandatory
	Int[] Property PatrolStages Auto Const Mandatory
	{ Stage numbers that should be set for each patrol point }
	Keyword Property WalkingComment01 Auto Const Mandatory
	Keyword Property WalkingComment02 Auto Const Mandatory
	Keyword Property WalkingComment03 Auto Const Mandatory
	Keyword Property WalkingComment04 Auto Const Mandatory
	Scene Property ReturnToHQScene Auto Const Mandatory
	Scene Property PostReinforcementsScene Auto Const Mandatory
	Scene Property FinalScene Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestReceived = 1 autoReadOnly
int Property iStage_PlayerAgreesToQuest = 20 autoReadOnly
int Property iStage_PlayerArrivesAtMeetingPoint01 = 30 autoReadOnly
int Property iStage_OpheliaLeadingPlayer = 40 autoReadOnly
int Property iStage_ReachPatrolPoint01 = 45 autoReadOnly
int Property iStage_ReachPatrolPoint02 = 50 autoReadOnly
int Property iStage_ReachPatrolPoint03 = 55 autoReadOnly
int Property iStage_ReachPatrolPoint04 = 60 autoReadOnly
int Property iStage_ReachPatrolPoint05 = 65 autoReadOnly
int Property iStage_ReachPatrolPoint06 = 67 autoReadOnly
int Property iStage_OpheliaSpotsMinutemen = 70 autoReadOnly
int Property iStage_PlayerFindsNote = 80 autoReadOnly
int Property iStage_PlayerReadsNote = 90 autoReadOnly
int Property iStage_OpheliaChimesIn = 95 autoReadOnly
int Property iStage_StartCombatMusic = 97 autoReadOnly
int Property iStage_MinutemanScoutFlare = 100 autoReadOnly
int Property iStage_MinutemenScoutsAttack = 105 autoReadOnly
int Property iStage_MinutemenScoutsDead = 110 autoReadOnly
int Property iStage_OpheliaSuggestsReturnToHQ = 115 autoReadOnly
int Property iStage_PlayerTellsOpheliaToLeave = 116 autoReadOnly
int Property iStage_PlayerTellsOpheliaToStay = 117 autoReadOnly
int Property iStage_MinutemenReinforcements = 120 autoReadOnly
int Property iStage_ReinforcementsKilled = 130 autoReadOnly
int Property iStage_OpheliaReturningToHQ = 139 autoReadOnly
int Property iStage_FinalScene = 140 autoReadOnly
int Property iStage_FinalSceneCamera = 145 autoReadOnly
int Property iStage_CompleteQuest = 1000 autoReadOnly

; Objectives
int Property iObjective_MeetOphelia = 10 autoReadOnly
int Property iObjective_ScoutWithOphelia = 20 autoReadOnly
int Property iObjective_InvestigateDeadPatrol = 30 autoReadOnly
int Property iObjective_ReadNote = 40 autoReadOnly
int Property iObjective_KillThePatrol = 50 autoReadOnly
int Property iObjective_AmbushBackup = 55 autoReadOnly
int Property iObjective_KillRemainingBackup = 56 autoReadOnly
int Property iObjective_ReturnToHQ = 60 autoReadOnly
int Property iObjective_MeetWithJammerAndOphelia = 70 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

ObjectReference[] PatrolRefs

; Conditionals


; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()
	PatrolRefs = new ObjectReference[0]
EndEvent


Event OnTimer(Int aiTimerID)
	if( ! InspectDeadPatrol.GetRef().Is3dLoaded())
		StartTimer(10.0)
	else
		SetStage(iStage_MinutemenReinforcements)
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
	PatrolRefs = new ObjectReference[0]
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == RaidGangManager.MainOutpost)
		SetStage(iStage_FinalScene)
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Ophelia.GetRef())
		if(GetStageDone(iStage_MinutemenScoutsDead) && ! GetStageDone(iStage_FinalScene))
			Ophelia.GetRef().MoveTo(RaidGangManager.JammerAlias.GetRef())
		elseif( ! GetStageDone(iStage_PlayerArrivesAtMeetingPoint01))
			Ophelia.GetRef().MoveTo(MeetingPoint01.GetRef())
		endif
		
		UnregisterForRemoteEvent(akSender, "OnUnload")
	endif
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akSender == PlayerRef && akBaseItem == MinutemanNote.GetRef().GetBaseObject())
		SetStage(iStage_PlayerFindsNote)
		
		UnregisterForRemoteEvent(akSender, "OnItemAdded")
	endif
EndEvent


Event ObjectReference.OnRead(ObjectReference akSender)
	SetStage(iStage_PlayerReadsNote)
	
	UnregisterForRemoteEvent(akSender, "OnRead")
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	UnregisterForRemoteEvent(akSender, "OnDeath")
	
	IsPatrolDead()
EndEvent


Event RefCollectionAlias.OnDeath(RefCollectionAlias akSender, ObjectReference akDead, Actor akKiller)
	MinutemanReinforcements.RemoveRef(akDead)
	
	if(MinutemanReinforcements.GetCount() == 0)
		SetObjectiveCompleted(iObjective_KillRemainingBackup)
		SetStage(iStage_ReinforcementsKilled)
	elseif(MinutemanReinforcements.GetCount() < 5 && ! IsObjectiveDisplayed(iObjective_KillRemainingBackup))
		SetObjectiveCompleted(iObjective_AmbushBackup)
		SetObjectiveDisplayed(iObjective_KillRemainingBackup)
	endif
EndEvent



Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == Ophelia.GetRef() || akObj2 == Ophelia.GetRef())
		int iIndex = PatrolRefs.Find(akObj1)
		
		if(iIndex < 0)
			iIndex = PatrolRefs.Find(akObj2)
		endif
		
		if(iIndex >= 0 && (iIndex == 0 || GetStageDone(PatrolStages[iIndex - 1]))) ; Make sure we can't accidentally skip stages if combat pulls Ophelia further ahead.
			
			SetStage(PatrolStages[iIndex])
			UnregisterForDistanceEvents(akObj1, akObj2)
		endif
	elseif(akObj1 == MeetingPoint01.GetRef() || akObj2 == MeetingPoint01.GetRef())
		SetStage(iStage_PlayerArrivesAtMeetingPoint01)
		UnregisterForDistanceEvents(akObj1, akObj2)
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
	
	if(iLastStageSet == iStage_PlayerAgreesToQuest)
		SetObjectiveDisplayed(iObjective_MeetOphelia)
	elseif(iLastStageSet == iStage_PlayerArrivesAtMeetingPoint01)
		SetObjectiveCompleted(iObjective_MeetOphelia)
	elseif(iLastStageSet == iStage_OpheliaLeadingPlayer)
		SetObjectiveDisplayed(iObjective_ScoutWithOphelia)
	elseif(iLastStageSet == iStage_PlayerFindsNote)
		SetObjectiveDisplayed(iObjective_ReadNote)
	elseif(iLastStageSet == iStage_PlayerReadsNote)
		SetObjectiveCompleted(iObjective_ReadNote)
	elseif(iLastStageSet == iStage_MinutemenScoutsAttack)
		SetObjectiveCompleted(iObjective_ScoutWithOphelia)
		SetObjectiveDisplayed(iObjective_KillThePatrol)
	elseif(iLastStageSet == iStage_MinutemenScoutsDead)
		SetObjectiveCompleted(iObjective_KillThePatrol)	
	elseif(iLastStageSet == iStage_PlayerTellsOpheliaToStay)
		SetObjectiveDisplayed(iObjective_AmbushBackup)
	elseif(iLastStageSet == iStage_OpheliaReturningToHQ)
		SetObjectiveDisplayed(iObjective_ReturnToHQ)
	elseif(iLastStageSet == iStage_FinalScene)
		SetObjectiveCompleted(iObjective_ReturnToHQ)
		SetObjectiveDisplayed(iObjective_MeetWithJammerAndOphelia)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestReceived)
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
		GrabPatrolRefs()
		
		AddInventoryEventFilter(MinutemanNote.GetRef().GetBaseObject())
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
		
		RegisterForRemoteEvent(MinutemanNote.GetRef(), "OnRead")
	elseif(auiStageID == iStage_PlayerAgreesToQuest)
		EnableParent01.TryToEnable()
		RegisterForDistanceLessThanEvent(MeetingPoint01.GetRef(), PlayerRef, 500.0)
		Ophelia.GetRef().SetLinkedRef(MeetingPoint01.GetRef(), LinkCustom01)
	elseif(auiStageID == iStage_OpheliaLeadingPlayer)
		Ophelia.GetRef().SetLinkedRef(PatrolPoint01.GetRef(), LinkCustom01)
	elseif(auiStageID == iStage_ReachPatrolPoint02)
		Ophelia.GetActorReference().SayCustom(WalkingComment01)
	elseif(auiStageID == iStage_ReachPatrolPoint03)
		Ophelia.GetActorReference().SayCustom(WalkingComment02)
	elseif(auiStageID == iStage_ReachPatrolPoint04)
		Ophelia.GetActorReference().SayCustom(WalkingComment03)
	elseif(auiStageID == iStage_ReachPatrolPoint05)
		Ophelia.GetActorReference().SayCustom(WalkingComment04)
	elseif(auiStageID == iStage_ReachPatrolPoint06)
		Ophelia.GetRef().SetLinkedRef(InspectDeadPatrol.GetRef(), LinkCustom01)
	elseif(auiStageID == iStage_OpheliaChimesIn)
		Game.StartDialogueCameraOrCenterOnTarget(Ophelia.GetRef())
		MinutemanScout01.TryToEnable()
		MinutemanScout02.TryToEnable()
		MinutemanScout03.TryToEnable()
		
		Actor kMM01 = MinutemanScout01.GetActorReference()		
		RegisterForRemoteEvent(kMM01, "OnDeath")
		kMM01.RemoveFromAllFactions()
		kMM01.EvaluatePackage()
		
		Actor kMM02 = MinutemanScout02.GetActorReference()
		RegisterForRemoteEvent(kMM02, "OnDeath")
		kMM02.RemoveFromAllFactions()
		kMM02.EvaluatePackage()
		
		Actor kMM03 = MinutemanScout03.GetActorReference()
		RegisterForRemoteEvent(kMM03, "OnDeath")
		kMM03.RemoveFromAllFactions()
		kMM03.EvaluatePackage()	
	elseif(auiStageID == iStage_StartCombatMusic)
		CombatMusic.Add()
	elseif(auiStageID == iStage_MinutemenScoutsAttack)
		MinutemanScout01.GetActorReference().StartCombat(PlayerRef)
		MinutemanScout02.GetActorReference().StartCombat(PlayerRef)
		MinutemanScout03.GetActorReference().StartCombat(PlayerRef)
	elseif(auiStageID == iStage_MinutemenScoutsDead)
		CombatMusic.Remove()
		ReturnToHQScene.Start()
	elseif(auiStageID == iStage_OpheliaSuggestsReturnToHQ)
		ObjectReference	kFlareShooter = FlareReturnShooter.GetRef()
	
		kFlareShooter.PlaceAtMe(FlareShooterForm)
	elseif(auiStageID == iStage_PlayerTellsOpheliaToStay)
		StartTimer(25.0)
		RaidGangManager.SetOpheliaTeammate()
	elseif(auiStageID == iStage_PlayerTellsOpheliaToLeave)
		StartTimer(60.0)
	elseif(auiStageID == iStage_OpheliaReturningToHQ)
		FlareReturnShooter.GetRef().Disable()
		
		RaidGangManager.SetOpheliaTeammate(abMakeTeammate = false, abForceTravelHomeIfNotTeammate = false)
				
		if(RaidGangManager.MainOutpost.Is3dLoaded())
			SetStage(iStage_FinalScene)
		else
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "Onload")
			RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
		endif
	elseif(auiStageID == iStage_MinutemenReinforcements)
		; If the player is still in the area, or player told ophelia they were going to kill the reenforcements, than have them show up
		if(InspectDeadPatrol.GetRef().Is3dLoaded() || GetStageDone(iStage_PlayerTellsOpheliaToStay))
			ObjectReference kSpawnPoint = FlareReturnShooter.GetRef().PlaceAtMe(XMarker)
			kSpawnPoint.MoveTo(kSpawnPoint, 0.0, -6000.0, 0.0) ; Move south a ways
			kSpawnPoint.MoveToNearestNavmeshLocation()
							
			int i = 0
			while(i < 14)
				Actor kTemp = kSpawnPoint.PlaceActorAtMe(LvlMinuteman, 1)
				kTemp.RemoveFromAllFactions()
				MinutemanReinforcements.AddRef(kTemp)
				
				i += 1
			endwhile
			
			Actor kBoss = kSpawnPoint.PlaceActorAtMe(LvlMinuteman, 3)
			kBoss.RemoveFromAllFactions()
			MinutemanReinforcements.AddRef(kBoss)
			
			MinutemanReinforcements.EvaluateAll()
			AidenMinutemenFaction.SetEnemy(RaidGangManager.PlayerGangFaction)
		endif
		
		if(GetStageDone(iStage_PlayerTellsOpheliaToStay))
			RegisterForRemoteEvent(MinutemanReinforcements, "OnDeath")
		endif
	elseif(auiStageID == iStage_ReinforcementsKilled)
		UnregisterForRemoteEvent(MinutemanReinforcements, "OnDeath")
		
		if(GetStageDone(iStage_PlayerTellsOpheliaToStay))
			PostReinforcementsScene.Start()
		endif
	elseif(auiStageID == iStage_FinalScene)
		FinalScene.Start()
	elseif(auiStageID == iStage_FinalSceneCamera)
		Game.StartDialogueCameraOrCenterOnTarget(RaidGangManager.JammerAlias.GetRef())
	elseif(auiStageID == iStage_CompleteQuest)
		AidenMinutemenFaction.SetEnemy(RaidGangManager.PlayerGangFaction, abSelfIsNeutralToOther = true, abOtherIsNeutralToSelf = true)
		CompleteAllObjectives()
		CompleteQuest()
		
		UnregisterForAllEvents()
		
		Stop()
	endif
EndFunction


Function IsPatrolDead()
	if(MinutemanScout01.GetActorReference().IsDead() && MinutemanScout02.GetActorReference().IsDead() && MinutemanScout03.GetActorReference().IsDead())
		SetStage(iStage_MinutemenScoutsDead)
	endif
EndFunction


Function GrabPatrolRefs()
	ObjectReference kPatrolRef = PatrolPoint01.GetRef()
	if( ! PatrolRefs || ! PatrolRefs.Length)
		PatrolRefs = new ObjectReference[0]
	endif
	
	PatrolRefs.Add(kPatrolRef)
	
	ObjectReference kLinkedPatrolRef = kPatrolRef.GetLinkedRef()
	
	while(kLinkedPatrolRef != None)
		PatrolRefs.Add(kLinkedPatrolRef)
		
		; Loop through grabbing all of them
		kLinkedPatrolRef = kLinkedPatrolRef.GetLinkedRef()
	endWhile
	
	int i = 0
	ObjectReference kOpheliaRef = Ophelia.GetRef()
	while(i < PatrolRefs.Length)
		RegisterForDistanceLessThanEvent(kOpheliaRef, PatrolRefs[i], 64.0)
		
		i += 1
	endWhile
EndFunction