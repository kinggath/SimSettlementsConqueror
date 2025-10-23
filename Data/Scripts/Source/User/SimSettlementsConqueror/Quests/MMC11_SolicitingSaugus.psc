Scriptname SimSettlementsConqueror:Quests:MMC11_SolicitingSaugus extends Quest Conditional

import SimSettlementsConqueror:DataStructures
import SimSettlementsConqueror:UtilityFunctions
import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

int iTimerID_CheckForDead = 100 Const

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	Quest Property MMC12 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Hugo Auto Const Mandatory
	ReferenceAlias Property Bellows Auto Const Mandatory
	ReferenceAlias Property BellowsFightFrom Auto Const Mandatory
	ReferenceAlias Property BellowsLackey01 Auto Const Mandatory
	ReferenceAlias Property BellowsLackey02 Auto Const Mandatory
	ReferenceAlias Property BellowsLackiesEnableParent Auto Const Mandatory
	ReferenceAlias Property IntroSceneMarker Auto Const Mandatory
	ReferenceAlias Property HolotapeAlias Auto Const Mandatory
	LocationAlias Property SaugusLocation Auto Const Mandatory
	ReferenceAlias Property Slag Auto Const Mandatory
	RefCollectionAlias Property MinutemenAlias Auto Const Mandatory
	RefCollectionAlias Property BellowsGangAlias Auto Const Mandatory
	ReferenceAlias Property MinutmenBattleEnableParent Auto Const Mandatory
	ReferenceAlias Property InsideSaugusMarker Auto Const Mandatory
	RefCollectionAlias Property ForgedSpawns Auto Const Mandatory
EndGroup

Group Assets
	ActorBase Property AidenMinutemanForm Auto Const Mandatory
	ActorBase Property BellowsGangMemberForm Auto Const Mandatory
	Keyword Property DMP_Sandbox_1024 Auto Const Mandatory
	Keyword Property LinkCustom01 Auto Const Mandatory
	Keyword Property LinkCustom02 Auto Const Mandatory
	Keyword Property EventKeyword_LocalNPCGrabber Auto Const Mandatory
	SimSettlementsConqueror:LocalNPCGrabber[] Property LocalNPCGrabberQuests Auto Const Mandatory
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
	Keyword Property TurretKeyword Auto Const Mandatory
	Keyword Property LinkTerminalTurret Auto Const Mandatory
	Faction Property ForgedFaction Auto Const Mandatory
	Faction Property BellowsFaction Auto Const Mandatory
	DynamicSceneObject[] Property IntroSceneObjects Auto Const Mandatory
	Cell Property BlastFurnaceCell Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_IntroSceneReady = 5 autoReadOnly
int Property iStage_AcceptedQuest = 30 autoReadOnly
int Property iStage_SpokeToBellows = 40 autoReadOnly
int Property iStage_KillSlagMission = 50 autoReadOnly
int Property iStage_SlagDead = 59 autoReadOnly
int Property iStage_SaugusCleared = 60 autoReadOnly
int Property iStage_StartMinutemenAttack = 70 autoReadOnly
int Property iStage_MinutemenDead = 80 autoReadOnly
int Property iStage_HolotapeLooted = 85 autoReadOnly
int Property iStage_QuestComplete = 90 autoReadOnly

; Objectives
int Property iObjective_MeetBellows = 10 autoReadOnly
int Property iObjective_KillSlag = 20 autoReadOnly
int Property iObjective_ClearSaugus = 21 autoReadOnly
int Property iObjective_ReturnToBellows = 30 autoReadOnly
int Property iObjective_KillMinutemen = 40 autoReadOnly
int Property iObjective_LootHolotape = 45 autoReadOnly
int Property iObjective_TalkToBellows = 50 autoReadOnly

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
	if(aiTimerID == iTimerID_CheckForDead)
		CheckForMinutemenDead(abNavmeshCheck = true)
	endif
EndEvent

Event Location.OnLocationCleared(Location akSender)
	SetStage(iStage_SaugusCleared)
	
	; Kill all remaining forged
	int i = 0
	while(i < ForgedSpawns.GetCount())
		Actor thisActor = ForgedSpawns.GetAt(i) as Actor
		
		if(thisActor && ! thisActor.IsDead())
			thisActor.KillSilent()
		endif
		
		i += 1
	endWhile
EndEvent

Event Location.OnLocationLoaded(Location akSender)
	GrabForged()
	HijackForged()
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	Actor kSlagRef = Slag.GetActorRef()
	if(kSlagRef != None && akSender == kSlagRef)
		SetStage(iStage_SlagDead)
	else
		CheckForMinutemenDead()
	endif
EndEvent

Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == IntroSceneMarker.GetRef())
		StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
	
		SetStage(iStage_IntroSceneReady)
	else
		GrabForged()
		HijackForged()
	endif
EndEvent

Event ObjectReference.OnUnload(ObjectReference akSender)
	if(GetStageDone(iStage_QuestComplete))
		; Disable our parents to avoid these respawning
		MinutmenBattleEnableParent.GetRef().Disable()
		BellowsLackiesEnableParent.GetRef().Disable()
		
		UnregisterForRemoteEvent(akSender, "OnUnload")
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	SetStage(iStage_StartMinutemenAttack)
	UnregisterForDistanceEvents(akObj1, akObj2)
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
	
	if(iLastStageSet == iStage_AcceptedQuest)
		SetObjectiveDisplayed(iObjective_MeetBellows)
	elseif(iLastStageSet == iStage_SpokeToBellows)
		SetObjectiveCompleted(iObjective_MeetBellows)
	elseif(iLastStageSet == iStage_KillSlagMission)
		if( ! SaugusLocation.GetLocation().HasEverBeenCleared())
			SetObjectiveDisplayed(iObjective_KillSlag)
		endif
		
		SetObjectiveDisplayed(iObjective_ClearSaugus)
	elseif(iLastStageSet == iStage_SlagDead)
		if(IsObjectiveDisplayed(iObjective_KillSlag))
			SetObjectiveCompleted(iObjective_KillSlag)
		endif
	elseif(iLastStageSet == iStage_SaugusCleared)
		if(IsObjectiveDisplayed(iObjective_KillSlag))
			SetObjectiveCompleted(iObjective_KillSlag)
		endif
		
		SetObjectiveCompleted(iObjective_ClearSaugus)
		SetObjectiveDisplayed(iObjective_ReturnToBellows)
	elseif(iLastStageSet == iStage_StartMinutemenAttack)
		SetObjectiveDisplayed(iObjective_ReturnToBellows, false)
		SetObjectiveDisplayed(iObjective_KillMinutemen)
	elseif(iLastStageSet == iStage_MinutemenDead)
		SetObjectiveCompleted(iObjective_KillMinutemen)
		
		if(GetStageDone(iStage_HolotapeLooted))
			SetObjectiveDisplayed(iObjective_TalkToBellows)
		else
			SetObjectiveDisplayed(iObjective_LootHolotape)
		endif
	elseif(iLastStageSet == iStage_HolotapeLooted)
		if(IsObjectiveDisplayed(iObjective_LootHolotape))
			SetObjectiveCompleted(iObjective_LootHolotape)
		endif
		
		if(GetStageDone(iStage_MinutemenDead))
			SetObjectiveDisplayed(iObjective_TalkToBellows)
		endif
	elseif(iLastStageSet == iStage_QuestComplete)
		CompleteAllObjectives()
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		if(IntroSceneMarker.GetRef().Is3dLoaded())
			StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
	
			SetStage(iStage_IntroSceneReady)
		else
			RegisterForRemoteEvent(IntroSceneMarker.GetRef(), "OnLoad")
		endif
		
		if(SaugusLocation.GetLocation().IsLoaded())
			GrabForged()
			HijackForged()
		else
			RegisterForRemoteEvent(SaugusLocation.GetLocation(), "OnLocationLoaded")
		endif
	elseif(auiStageID == iStage_AcceptedQuest)
		BellowsLackiesEnableParent.GetRef().Enable()
		Actor kBellowsRef = Bellows.GetActorRef()
		kBellowsRef.Enable(false)
		kBellowsRef.MoveTo(BellowsFightFrom.GetRef())
		kBellowsRef.MoveToPackageLocation()
		kBellowsRef.EvaluatePackage()
	elseif(auiStageID == iStage_KillSlagMission)
		GrabForged() ; Check again for forged now that we're sure the player is next to Bellows and therefore close to the building
		HijackForged()
		
		Location Saugus = SaugusLocation.GetLocation()
		Bool bHasBeenCleared = false
		if(Saugus.HasEverBeenCleared())
			bHasBeenCleared = true
			Saugus.Reset() ; Make sure there are enemies
		endif
		
		RegisterForRemoteEvent(Slag.GetActorRef(), "OnLoad")
		RegisterForRemoteEvent(InsideSaugusMarker.GetRef(), "OnLoad")
		RegisterForRemoteEvent(Saugus, "OnLocationCleared")
				
		if( ! bHasBeenCleared)
			RegisterForRemoteEvent(Slag.GetActorRef(), "OnDeath")
		endif
	elseif(auiStageID == iStage_SaugusCleared)
		ObjectReference kParentRef = MinutmenBattleEnableParent.GetRef()
		kParentRef.Enable()
		
		ObjectReference[] kMinutemen = kParentRef.GetLinkedRefChildren(LinkCustom02)
		MinutemenAlias.AddArray(kMinutemen)
		int i = 0
		while(i < MinutemenAlias.GetCount())
			RegisterForRemoteEvent(MinutemenAlias.GetAt(i) as Actor, "OnDeath")
			i += 1
		endWhile
		
		Actor kHugoRef = Hugo.GetActorRef()
		MinutemenAlias.AddRef(kHugoRef)
		kHugoRef.MoveTo(kMinutemen[0])		
		RegisterForRemoteEvent(kHugoRef, "OnDeath")
		
		ObjectReference[] kBellowsGang = kParentRef.GetLinkedRefChildren(LinkCustom01)
		BellowsGangAlias.AddArray(kBellowsGang)
		
		
		ObjectReference kFightFrom = BellowsFightFrom.GetRef()
		Actor kBellowsRef = Bellows.GetActorRef()
		kBellowsRef.MoveTo(kFightFrom)
		kBellowsRef.SetLinkedRef(kFightFrom, LinkCustom02)
		kBellowsRef.SetLinkedRef(kFightFrom, DMP_Sandbox_1024)
		BellowsLackey01.GetRef().MoveTo(kFightFrom)
		BellowsLackey01.GetRef().SetLinkedRef(kFightFrom, DMP_Sandbox_1024)
		BellowsLackey02.GetRef().MoveTo(kFightFrom)
		BellowsLackey02.GetRef().SetLinkedRef(kFightFrom, DMP_Sandbox_1024)
		
		RegisterForDistanceLessThanEvent(kBellowsRef, PlayerRef, 3000.0)
	elseif(auiStageID == iStage_StartMinutemenAttack)
		ObjectReference kFightFrom = BellowsFightFrom.GetRef()
		MinutemenAlias.StartCombatAll(PlayerRef)
		
		BellowsGangAlias.StartCombatAll(MinutemenAlias.GetAt(0) as Actor)
		BellowsGangAlias.EvaluateAll()
		
		Utility.Wait(5.0)
		int i = 0
		while(i < MinutemenAlias.GetCount())
			MinutemenAlias.GetAt(i).SetLinkedRef(kFightFrom, LinkCustom01)
			i += 1
		endWhile
	elseif(auiStageID == iStage_QuestComplete)
		UnregisterForRemoteEvent(SaugusLocation.GetLocation(), "OnLocationLoaded")
		CompleteQuest()
		MMC12.Start()
		RegisterForRemoteEvent(Bellows.GetRef(), "OnUnload")
	endif
EndFunction


Function CheckForMinutemenDead(Bool abNavmeshCheck = false)
	bool bAllDead = true
	int i = 0
	int iDead = 0
	while(i < MinutemenAlias.GetCount())
		Actor thisActor = MinutemenAlias.GetAt(i) as Actor
		
		if(thisActor && ! thisActor.IsDead())
			bAllDead = false
			
			if(abNavmeshCheck && ! PlayerRef.HasDetectionLOS(thisActor))
				thisActor.MoveToNearestNavmeshLocation()
			endif
		else
			iDead += 1
		endif
		
		i += 1
	endWhile
	
	if(bAllDead)
		SetStage(iStage_MinutemenDead)
	else
		StartTimer(10.0, iTimerID_CheckForDead)
	endif
EndFunction


Function GrabForged()
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_LocalNPCGrabber.SendStoryEventAndWait(SaugusLocation.GetLocation(), aiValue1 = iCallerID))	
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
				
				if(thisActor.GetParentCell() != BlastFurnaceCell)
					if(thisActor.IsInFaction(ForgedFaction) && (thisActor.GetRace() == HumanRace || thisActor.GetRace() == GhoulRace) && thisActor != PlayerRef)
						ForgedSpawns.AddRef(thisActor)
					elseif(thisActor.HasKeyword(TurretKeyword))
						ForgedSpawns.AddRef(thisActor)
					endif
				endif
				
				i += 1
			endWhile
			
			; Finished with quest
			GrabberQuest.Stop()
		endif
	endif	
EndFunction


Function CopyLinks(Actor akCopyFrom, Actor akCopyTo)
	int i = 0
	Keyword[] RaiderLinkChecks = RaidGangManager.DMPLinkKeywords
	
	while(i < RaiderLinkChecks.Length)
		ObjectReference kLinkedRef = akCopyFrom.GetLinkedRef(RaiderLinkChecks[i])
		
		if(kLinkedRef && ! kLinkedRef.IsDisabled() && ! (kLinkedRef as Actor))
			akCopyTo.SetLinkedRef(kLinkedRef, RaiderLinkChecks[i])
		endif
		
		i += 1
	endWhile
EndFunction

; TODO - After Jammer starts wander to Willie scene, register for unload of him and move him, Willie, and Maul to our holding cell until Rite of Succession
; TODO - After Rite - be sure to replace any of our BellowsGangAlias dead with living folks if the player saved Saugus
Function HijackForged()
	; Check corpses for linked refs, spawn raiders and give them all of those linked refs
	Location Saugus = SaugusLocation.GetLocation()
	
	; Quickly loop and kill all former NPCs so they don't fight ours midspawn
	int i = 0
	while(i < ForgedSpawns.GetCount())
		Actor thisActor = ForgedSpawns.GetAt(i) as Actor
		
		if(thisActor.HasKeyword(TurretKeyword))
			thisActor.AddToFaction(BellowsFaction)	
			thisActor.RemoveFromFaction(ForgedFaction)				
		elseif( ! thisActor.GetLeveledActorBase().IsUnique())
			thisActor.Disable(false)
			thisActor.KillSilent()
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < ForgedSpawns.GetCount())
		Actor thisActor = ForgedSpawns.GetAt(i) as Actor
		
		if( ! thisActor.HasKeyword(TurretKeyword) && ! thisActor.GetLeveledActorBase().IsUnique())
			thisActor.MoveToMyEditorLocation()
			Actor thisReplacementActor = thisActor.PlaceAtMe(BellowsGangMemberForm, abDeleteWhenAble = false) as Actor
			
			if(thisReplacementActor)
				thisReplacementActor.SetPersistLoc(Saugus)
				
				CopyLinks(thisActor, thisReplacementActor)
				
				; Store in alias - then after Rite of Succession, if player sides with Cult, we can kill off all of these
				BellowsGangAlias.AddRef(thisReplacementActor)
			endif
		endif
			
		i += 1
	endWhile
	
	ForgedSpawns.RemoveAll()
EndFunction