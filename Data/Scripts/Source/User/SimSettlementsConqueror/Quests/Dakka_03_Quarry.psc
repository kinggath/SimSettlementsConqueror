Scriptname SimSettlementsConqueror:Quests:Dakka_03_Quarry extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Dakka Auto Const Mandatory
	ReferenceAlias Property AckAck Auto Const Mandatory
	ReferenceAlias Property AckAckMeetPoint Auto Const Mandatory
	RefCollectionAlias Property ThicketRaiders Auto Const Mandatory
	RefCollectionAlias Property DakkaRaiders Auto Const Mandatory
	{ Grab all dakka's raiders from USAF, we'll clear them out later }
EndGroup

Group Assets
	Weapon Property SyringerForm Auto Const Mandatory
	Potion Property RageAmmo Auto Const Mandatory
	SimSettlementsConqueror:LocalNPCGrabber[] Property LocalNPCGrabberQuests Auto Const Mandatory
	Keyword Property EventKeyword_LocalNPCGrabber Auto Const Mandatory
	LeveledItem Property Reward Auto Const Mandatory
	Scene Property AckAckTravelToThicketScene Auto Const Mandatory
	Scene Property AckAckSyringerScene Auto Const Mandatory
	Location Property ThicketExcavationsLocation Auto Const Mandatory
	Keyword Property usePowerArmorFrameRaider Auto Const Mandatory	
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
	Faction Property RaiderFaction Auto Const Mandatory
	ActorBase Property DakkaRaiderForm Auto Const Mandatory
	LocationRefType Property BossRefType Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_JobOffered = 10 autoReadOnly
int Property iStage_JobAccepted = 30 autoReadOnly
int Property iStage_AckAckArrived = 34 autoReadOnly
int Property iStage_MetAckAck = 35 autoReadOnly
int Property iStage_StartedAttack = 50 autoReadOnly
int Property iStage_SyringedRaiders = 70 autoReadOnly
int Property iStage_RaidersDead = 80 autoReadOnly
int Property iStage_QuestComplete = 90 autoReadOnly

; Objectives
int Property iObjective_MeetDakka = 10 autoReadOnly
int Property iObjective_MeetAckAck = 20 autoReadOnly
int Property iObjective_ClearOutThicket = 30 autoReadOnly
int Property iObjective_UseRageSyringes = 40 autoReadOnly
int Property iObjective_SpeakToAckAck = 50 autoReadOnly


int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

Actor kThicketBossRef
Int iSyringeHitTracker = 0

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


Event ObjectReference.OnLoad(ObjectReference akSender)
	UnregisterForRemoteEvent(akSender, "OnLoad")
		
	if(akSender == AckAckMeetPoint.GetRef())
		Utility.Wait(2.0)
		
		GrabThicketRaiders()
	elseif(akSender == Dakka.GetRef())		
		if( ! GetStageDone(iStage_JobAccepted))
			Actor kDakkaRef = Dakka.GetActorReference()
			ObjectReference[] RaiderRefs = kDakkaRef.FindAllReferencesWithKeyword(usePowerArmorFrameRaider, 20000.0)
		
			int i = 0
			while(i < RaiderRefs.Length)
				if(RaiderRefs[i] != AckAck.GetRef() && RaiderRefs[i] != kDakkaRef && ! (RaiderRefs[i] as Actor).IsDead() && ! RaiderRefs[i].IsDisabled() && ! (RaiderRefs[i] as Actor).GetLeveledActorBase().IsUnique())
					DakkaRaiders.AddRef(RaiderRefs[i])
				endif
				
				i += 1
			endWhile
		elseif(GetStageDone(iStage_QuestComplete))
			; Populate Thick with DakkaRaiders
			HijackThicketRaiders()
			Stop()
		endif
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == AckAck.GetRef())
		; Move Dakka to Thicket
		Actor kDakkaRef = Dakka.GetActorReference()
		
		kDakkaRef.MoveTo(kThicketBossRef)
		CopyLinks(kThicketBossRef, kDakkaRef)
		kDakkaRef.ClearFromOldLocations()
		
		; Delete all of DakkaRaiders
		int i = 0
		while(i < DakkaRaiders.GetCount())
			ObjectReference thisRef = DakkaRaiders.GetAt(i)
			thisRef.Disable(false)
			thisRef.Delete()
			
			i += 1
		endWhile
		
		UnregisterForRemoteEvent(akSender, "OnUnload")
		
		; Wait for Dakka to load again and then we'll hijack Thicket completely
		RegisterForRemoteEvent(Dakka.GetRef(), "OnLoad")
	endif
EndEvent



Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(GetStageDone(iStage_AckAckArrived) && ! GetStageDone(iStage_RaidersDead))
		if(akObj1 == PlayerRef || akObj2 == PlayerRef)
			; Waiting for player to return
			AckAck.GetActorReference().SetPlayerTeammate(true, false, true)
			SetObjectiveCompleted(iObjective_MeetAckAck)
		endif
	else
		SetStage(iStage_AckAckArrived)
	endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	CheckForThicketCleared()
	UnregisterForRemoteEvent(akSender, "OnDeath")
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
	CheckIfPlayerLeftThicket()
EndEvent

Event OnPlayerTeleport()
	CheckIfPlayerLeftThicket()
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	if(akSource == RageAmmo)
		iSyringeHitTracker += 1
		(akTarget as Actor).StartCombat(ThicketRaiders.GetAt(Utility.RandomInt(0, ThicketRaiders.GetCount())) as Actor)
	endif
	
	if(iSyringeHitTracker >= 3)
		SetStage(iStage_SyringedRaiders)
	else
		RegisterForHitEvent(ThicketRaiders, akAggressorFilter = PlayerRef)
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
	
	if(iLastStageSet == iStage_QuestStarted)
		SetObjectiveDisplayed(iObjective_MeetDakka, true)
	elseif(iLastStageSet == iStage_JobOffered)
		SetObjectiveCompleted(iObjective_MeetDakka)
	elseif(iLastStageSet == iStage_JobAccepted)
		SetObjectiveDisplayed(iObjective_MeetAckAck, true)
	elseif(iLastStageSet == iStage_StartedAttack)
		SetObjectiveCompleted(iObjective_MeetAckAck)
		SetObjectiveDisplayed(iObjective_ClearOutThicket, true)
		SetObjectiveDisplayed(iObjective_UseRageSyringes, true)
	elseif(iLastStageSet == iStage_SyringedRaiders)
		SetObjectiveCompleted(iObjective_UseRageSyringes)
	elseif(iLastStageSet == iStage_RaidersDead)
		SetObjectiveCompleted(iObjective_ClearOutThicket)
		SetObjectiveDisplayed(iObjective_SpeakToAckAck, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		RegisterForRemoteEvent(Dakka.GetRef(), "OnLoad")
	elseif(auiStageID == iStage_JobAccepted)
		ThicketExcavationsLocation.Reset()
		RegisterForDistanceLessThanEvent(AckAck.GetRef(), AckAckMeetPoint.GetRef(), 200.0)
		if(PlayerRef.GetItemCount(SyringerForm) == 0)
			PlayerRef.AddItem(SyringerForm)
		endif
		PlayerRef.AddItem(RageAmmo, 5)
		AckAckTravelToThicketScene.Start()
		RegisterForRemoteEvent(AckAckMeetPoint.GetRef(), "OnLoad")
	elseif(auiStageID == iStage_StartedAttack)
		PlayerRef.AddItem(RageAmmo, 5)
		AckAck.GetRef().SetLinkedRef(PlayerRef) ; Ensures the default master package doesn't send her back to her editor location
		AckAck.GetActorReference().SetPlayerTeammate(true, true, true)
		AckAck.GetActorReference().EvaluatePackage()
		GrabThicketRaiders() ; Grab one more time to make sure we have them all
		RegisterForHitEvent(ThicketRaiders, akAggressorFilter = PlayerRef)
		RegisterForRemoteEvent(PlayerRef, "OnLocationChange")
		RegisterForPlayerTeleport()
	elseif(auiStageID == iStage_SyringedRaiders)
		AckAckSyringerScene.Start()
	elseif(auiStageID == iStage_RaidersDead)
		UnregisterForRemoteEvent(PlayerRef, "OnLocationChange")
		UnregisterForPlayerTeleport()
		UnregisterForDistanceEvents(AckAck.GetRef(), AckAckMeetPoint.GetRef())
		UnregisterForDistanceEvents(PlayerRef, AckAckMeetPoint.GetRef())
		
		Actor kAckAckRef = AckAck.GetActorReference()
		kAckAckRef.SetLinkedRef(None) ; Clear player as linked ref
		kAckAckRef.SetPlayerTeammate(false)
		CopyLinks(kThicketBossRef, kAckAckRef)

		kAckAckRef.ClearFromOldLocations()
		kAckAckRef.EvaluatePackage()
	elseif(auiStageID == iStage_QuestComplete)
		PlayerRef.AddItem(Reward)
		CompleteAllObjectives()
		CompleteQuest()
		
		RegisterForRemoteEvent(AckAck.GetRef(), "OnUnload")
	endif
EndFunction


Function CheckIfPlayerLeftThicket()
	if(PlayerRef.GetCurrentLocation() != ThicketExcavationsLocation && ! AckAckMeetPoint.GetRef().Is3dLoaded())
		AckAck.GetActorReference().SetPlayerTeammate(false)
		AckAckTravelToThicketScene.Start()
		
		RegisterForDistanceLessThanEvent(PlayerRef, AckAckMeetPoint.GetRef(), 500.0)
		SetObjectiveCompleted(iObjective_MeetAckAck, false)
		SetObjectiveDisplayed(iObjective_MeetAckAck, true)
	endif
EndFunction


Function HijackThicketRaiders()
	; Check corpses for linked refs, spawn Dakka raiders and give them all of those linked refs
	int i = 0
	while(i < ThicketRaiders.GetCount())
		Actor thisActor = ThicketRaiders.GetAt(i) as Actor
		
		if( ! thisActor.GetLeveledActorBase().IsUnique() && thisActor != kThicketBossRef)
			thisActor.MoveToMyEditorLocation()
			Actor thisReplacementActor = thisActor.PlaceAtMe(DakkaRaiderForm, abDeleteWhenAble = false) as Actor
			
			if(thisReplacementActor)
				thisReplacementActor.SetPersistLoc(ThicketExcavationsLocation)
				
				CopyLinks(thisActor, thisReplacementActor)
			endif
		endif
			
		i += 1
	endWhile
EndFunction


Function CopyLinks(Actor akCopyFrom, Actor akCopyTo)
	Keyword[] RaiderLinkChecks = RaidGangManager.DMPLinkKeywords
	
	int i = 0
	while(i < RaiderLinkChecks.Length)
		ObjectReference kLinkedRef = akCopyFrom.GetLinkedRef(RaiderLinkChecks[i])
		
		if(kLinkedRef && ! kLinkedRef.IsDisabled() && ! (kLinkedRef as Actor))
			akCopyTo.SetLinkedRef(kLinkedRef, RaiderLinkChecks[i])
		endif
		
		i += 1
	endWhile
	
	; Also check for linkedref on no keyword
	ObjectReference kLinkedRef = akCopyFrom.GetLinkedRef()
		
	if(kLinkedRef && ! kLinkedRef.IsDisabled() && ! (kLinkedRef as Actor))
		akCopyTo.SetLinkedRef(kLinkedRef)
	endif
EndFunction


Function GrabThicketRaiders()
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_LocalNPCGrabber.SendStoryEventAndWait(ThicketExcavationsLocation, aiValue1 = iCallerID))	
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
				
				if(thisActor.GetCurrentLocation() == ThicketExcavationsLocation)
					if(thisActor.HasLocRefType(BossRefType))
						kThicketBossRef = thisActor
					endif
					
					if(thisActor.IsInFaction(RaiderFaction) && (thisActor.GetRace() == HumanRace || thisActor.GetRace() == GhoulRace) && thisActor != PlayerRef)
						ThicketRaiders.AddRef(thisActor)
						RegisterForRemoteEvent(thisActor, "OnDeath")
					endif
				endif
					
				i += 1
			endWhile
			
			; Finished with quest
			GrabberQuest.Stop()
		endif
	endif	
EndFunction


Function CheckForThicketCleared()
	bool bAllDead = true
	int i = 0
	while(i < ThicketRaiders.GetCount() && bAllDead)
		Actor thisActor = ThicketRaiders.GetAt(i) as Actor
		
		if( ! thisActor.IsDead() && ! thisActor.IsDisabled())
			bAllDead = false
		endif
		
		i += 1
	endWhile
	
	if(bAllDead)
		SetStage(iStage_RaidersDead)
	endif
EndFunction


Function Patch413Fix()
	Actor kDakkaRef
	Actor kAckAckRef
	if(IsRunning())
		kDakkaRef = Dakka.GetActorReference()
		kAckAckRef = AckAck.GetActorReference()
	else
		kDakkaRef = Game.GetFormFromFile(0x0002A3E6, "SimSettlements_XPAC_Conqueror.esp") as Actor
		kAckAckRef = Game.GetFormFromFile(0x0002A3E5, "SimSettlements_XPAC_Conqueror.esp") as Actor
		kThicketBossRef = Game.GetFormFromFile(0x00107713, "Fallout4.esm") as Actor
	endif
	
	kDakkaRef.MoveTo(kThicketBossRef)
	CopyLinks(kThicketBossRef, kDakkaRef)
	kDakkaRef.ClearFromOldLocations()
	
	kAckAckRef.MoveTo(kThicketBossRef)
	CopyLinks(kThicketBossRef, kAckAckRef)
	kAckAckRef.ClearFromOldLocations()
EndFunction