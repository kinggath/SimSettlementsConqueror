Scriptname SimSettlementsConqueror:Quests:MMC12_IntoTheDepths extends Quest Conditional
; Note - We put Jammer in the HasBeenCompanionFaction as it prevents the player from asking him to exit power armor
import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

int iTimerID_CheckForDead = 100 Const

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC13_RiteofSuccession Property MMC13 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property JammersPowerArmor Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property WillieEnableParent Auto Const Mandatory
	ReferenceAlias Property Willie Auto Const Mandatory
	ReferenceAlias Property BestFriend Auto Const Mandatory
	ReferenceAlias Property WillieFightFrom_Dunwich Auto Const Mandatory
	ReferenceAlias Property OthersFightFrom_Dunwich Auto Const Mandatory
	ReferenceAlias Property Bedlam Auto Const Mandatory	
	ReferenceAlias[] Property RitualSceneCultists Auto Const Mandatory
	ReferenceAlias Property SaugusMessenger Auto Const Mandatory	
	LocationAlias Property DunwichLocation Auto Const Mandatory
	RefCollectionAlias Property DunwichSpawnsExterior Auto Const Mandatory
	RefCollectionAlias Property DunwichSpawnsInterior Auto Const Mandatory
	RefCollectionAlias Property MinutemenExterior Auto Const Mandatory
	RefCollectionAlias Property MinutemenInterior Auto Const Mandatory
	ReferenceAlias Property CircuitBreaker Auto Const Mandatory
	ReferenceAlias Property KremvhsTooth Auto Const Mandatory
	ReferenceAlias Property BackupKremvhsTooth Auto Const Mandatory
	ReferenceAlias Property BedlamRitualEnableParent Auto Const Mandatory
	ReferenceAlias Property MinutemenInteriorEnableParent Auto Const Mandatory
	ReferenceAlias Property MinutemenExteriorEnableParent Auto Const Mandatory
	RefCollectionAlias Property BedlamGangAlias Auto Const Mandatory
	
	ReferenceAlias Property SceneMarker_Jammer Auto Const Mandatory
	ReferenceAlias Property SceneMarker_Maul Auto Const Mandatory
	ReferenceAlias Property SceneMarker_Twin Auto Const Mandatory
	ReferenceAlias Property SceneMarker_Willie Auto Const Mandatory
	; TODO: After MMC13, if sided with Bedlam, replace dead bedlam gang members on unload
	; TODO: After MMC13, if sided with Bellows, kill everyone
EndGroup

Group Assets
	ActorBase Property BedlamGangMemberForm Auto Const Mandatory
	Keyword Property TurretKeyword Auto Const Mandatory
	Keyword Property LinkTerminalTurret Auto Const Mandatory
	Faction Property RaiderFaction Auto Const Mandatory
	Faction Property BedlamFaction Auto Const Mandatory
	Faction Property PlayableFaction Auto Const Mandatory
	Keyword Property EventKeyword_LocalNPCGrabber Auto Const Mandatory
	Keyword Property LinkCustom01 Auto Const Mandatory
	Keyword Property LinkCustom02 Auto Const Mandatory
	Keyword Property LinkCustom05 Auto Const Mandatory
	SimSettlementsConqueror:LocalNPCGrabber[] Property LocalNPCGrabberQuests Auto Const Mandatory
	Race Property HumanRace Auto Const Mandatory
	Race Property GhoulRace Auto Const Mandatory
	Form Property KremvhsToothForm Auto Const Mandatory
	{ Place me if player had already grabbed the tooth previously }
	Scene Property JammerWalkToWillieFromMMC11 Auto Const Mandatory
	Scene Property RitualScene Auto Const Mandatory
	Scene Property OpheliaRadioScene Auto Const Mandatory
	Scene Property JammerRadioScene Auto Const Mandatory
	Scene Property QuestEndScene Auto Const Mandatory
	Scene Property OpheliaLoopRadioScene Auto Const Mandatory
	Keyword Property WeaponTypeKeyword Auto Const Mandatory
	MusicType Property CombatMusic Auto Const Mandatory
	Faction Property WorkshopNoPackages Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_HasToothObjective = 5 autoReadOnly
int Property iStage_ToothAcquired = 10 autoReadOnly
int Property iStage_RitualSceneStarted = 15 autoReadOnly
int Property iStage_RitualComplete = 16 autoReadOnly
int Property iStage_MinutemenAttack = 20 autoReadOnly
int Property iStage_OpheliaWarning = 30 autoReadOnly
int Property iStage_MinutemenDeadInterior = 40 autoReadOnly
int Property iStage_PlayerOutside = 50 autoReadOnly
int Property iStage_JammerRadioScene = 60 autoReadOnly
int Property iStage_MinutemenDeadExterior = 70 autoReadOnly
int Property iStage_PlayerChoice = 90 autoReadOnly
int Property iStage_HelpBedlam = 100 autoReadOnly
int Property iStage_HelpBellows = 110 autoReadOnly

; Objectives
int Property iObjective_SpeakToBedlam = 10 autoReadOnly
int Property iObjective_RetrieveTheArtifact = 20 autoReadOnly
int Property iObjective_ReturnTheBlade = 30 autoReadOnly
int Property iObjective_WatchRitual = 40 autoReadOnly
int Property iObjective_KillInsideMinutemen = 50 autoReadOnly
int Property iObjective_GetOutside = 60 autoReadOnly
int Property iObjective_KillOutsideMinutemen = 70 autoReadOnly
int Property iObjective_SpeakToJammer = 80 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

Float Property fLastKnownFrequency = 0.0 Auto Hidden

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

EndEvent

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_CheckForDead)
		if(PlayerRef.IsInInterior())
			CheckForMinutemenDead(MinutemenInterior, abNavmeshCheck = true)
		else
			CheckForMinutemenDead(MinutemenExterior, abNavmeshCheck = true)
		endif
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

Bool Property bExteriorHijacked = false Auto Hidden Conditional
Bool Property bInteriorHijacked = false Auto Hidden Conditional
Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	GrabDunwichRaiders()
	
	if(akObj1 == MinutemenExteriorEnableParent.GetRef() && ! bExteriorHijacked)
		HijackDunwich(DunwichSpawnsExterior)
		bExteriorHijacked = true
	elseif(akObj1 == MinutemenInteriorEnableParent.GetRef() && ! bInteriorHijacked)
		HijackDunwich(DunwichSpawnsInterior)
		bInteriorHijacked = true
	endif
EndEvent


Event ObjectReference.OnContainerChanged(ObjectReference akSender, ObjectReference akNewContainer, ObjectReference akOldContainer)
	if(akNewContainer == PlayerRef)
		SetStage(iStage_ToothAcquired)
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(PlayerRef.IsInInterior())
		CheckForMinutemenDead(MinutemenInterior)
	else
		CheckForMinutemenDead(MinutemenExterior)
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(GetStageDone(iStage_MinutemenDeadInterior) && ! GetStageDone(iStage_PlayerOutside))
		SetStage(iStage_PlayerOutside)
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
		Bedlam.GetRef().Enable()
		SetObjectiveDisplayed(iObjective_SpeakToBedlam)
	elseif(iLastStageSet == iStage_HasToothObjective)
		SetObjectiveCompleted(iObjective_SpeakToBedlam)
		SetObjectiveDisplayed(iObjective_RetrieveTheArtifact)
	elseif(iLastStageSet == iStage_ToothAcquired)
		SetObjectiveCompleted(iObjective_RetrieveTheArtifact)
		SetObjectiveDisplayed(iObjective_ReturnTheBlade)
	elseif(iLastStageSet == iStage_RitualSceneStarted)
		SetObjectiveCompleted(iObjective_ReturnTheBlade)
		SetObjectiveDisplayed(iObjective_WatchRitual)
	elseif(iLastStageSet == iStage_RitualComplete)
		SetObjectiveCompleted(iObjective_WatchRitual)
	elseif(iLastStageSet == iStage_MinutemenAttack)
		SetObjectiveDisplayed(iObjective_KillInsideMinutemen)
	elseif(iLastStageSet == iStage_MinutemenDeadInterior)
		SetObjectiveCompleted(iObjective_KillInsideMinutemen)
		SetObjectiveDisplayed(iObjective_GetOutside, true, true)
	elseif(iLastStageSet == iStage_OpheliaWarning)
		SetObjectiveDisplayed(iObjective_GetOutside)
		SetObjectiveDisplayed(iObjective_KillInsideMinutemen, true, true)		
	elseif(iLastStageSet == iStage_PlayerOutside)
		SetObjectiveCompleted(iObjective_GetOutside)
	elseif(iLastStageSet == iStage_JammerRadioScene)
		SetObjectiveDisplayed(iObjective_KillOutsideMinutemen)
	elseif(iLastStageSet == iStage_MinutemenDeadExterior)
		SetObjectiveCompleted(iObjective_KillOutsideMinutemen)
		SetObjectiveDisplayed(iObjective_SpeakToJammer)
	elseif(iLastStageSet == iStage_HelpBedlam || iLastStageSet == iStage_HelpBellows)
		CompleteAllObjectives()
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		RegisterForDistanceLessThanEvent(MinutemenExteriorEnableParent.GetRef(), PlayerRef, 6000.0)
		RegisterForDistanceLessThanEvent(MinutemenInteriorEnableParent.GetRef(), PlayerRef, 6000.0)		
		RegisterForRemoteEvent(KremvhsTooth.GetRef(), "OnContainerChanged")
		
		if(KremvhsTooth.GetRef() == BackupKremvhsTooth.GetRef())
			; Player must have already looted the original, so we need to enable our replacement
			BackupKremvhsTooth.TryToEnable()
		endif
	elseif(auiStageID == iStage_ToothAcquired)
		BedlamRitualEnableParent.GetRef().Enable()
		RitualScene.Start()
		Bedlam.GetActorRef().MoveTo(BedlamRitualEnableParent.GetRef())
		
		ObjectReference[] kLinked = CircuitBreaker.GetRef().GetRefsLinkedToMe(LinkCustom01)
		DN033_CircuitBreakerScript CircuitMaster = kLinked[0] as DN033_CircuitBreakerScript
		
		if(CircuitMaster && ! CircuitMaster.OnPosition)
			CircuitBreaker.GetRef().Activate(PlayerRef)
		endif
	elseif(auiStageID == iStage_RitualSceneStarted)
		Actor kBedlamRef = Bedlam.GetActorRef()
		kBedlamRef.RemoveItem(WeaponTypeKeyword, -1)
		PlayerRef.RemoveItem(KremvhsTooth.GetRef(), akOtherContainer = kBedlamRef)
		kBedlamRef.EquipItem(KremvhsTooth.GetRef())
	elseif(auiStageID == iStage_MinutemenAttack)
		CombatMusic.Add()
		Bedlam.GetActorRef().SetPlayerTeammate(true, false, true)
		Bedlam.GetRef().SetLinkedRef(PlayerRef)
		Bedlam.GetActorRef().IgnoreFriendlyHits(true)
		
		int i = 0
		while(i < RitualSceneCultists.Length)
			Actor thisCultist = RitualSceneCultists[i].GetActorRef()
			
			if( ! thisCultist.IsDead())
				thisCultist.SetPlayerTeammate(true, false, true)
				thisCultist.SetLinkedRef(PlayerRef)
				thisCultist.IgnoreFriendlyHits(true)
			endif
		
			i += 1
		endWhile
		
		ObjectReference kParentRef = MinutemenInteriorEnableParent.GetRef()
		kParentRef.Enable()
		
		ObjectReference[] kMinutemen = kParentRef.GetLinkedRefChildren(LinkCustom01)
		MinutemenInterior.AddArray(kMinutemen)
		i = 0
		while(i < MinutemenInterior.GetCount())
			RegisterForRemoteEvent(MinutemenInterior.GetAt(i) as Actor, "OnDeath")
			i += 1
		endWhile
	elseif(auiStageID == iStage_MinutemenDeadInterior)
		RegisterForRemoteEvent(WillieFightFrom_Dunwich.GetRef(), "OnLoad")
		
		ObjectReference kOthersFightFrom = OthersFightFrom_Dunwich.GetRef()
		ObjectReference kWillieFightFrom = WillieFightFrom_Dunwich.GetRef()
		Actor kJammerRef = Jammer.GetActorRef()
		Actor kWillieRef = Willie.GetActorRef()
		Actor kMaulRef = Maul.GetActorRef()
		Actor kBestFriendRef = BestFriend.GetActorRef()
		kBestFriendRef.Enable()
		
		if(kWillieRef.IsDisabled())
			WillieEnableParent.GetRef().Enable()
		endif
		
		kJammerRef.SwitchToPowerArmor(JammersPowerArmor.GetRef())
		kJammerRef.SetLinkedRef(kOthersFightFrom, LinkCustom02) ; 256 radius hold position
		kJammerRef.AddToFaction(WorkshopNoPackages)
		kJammerRef.MoveTo(kOthersFightFrom)
		kMaulRef.SetLinkedRef(kOthersFightFrom, LinkCustom02) ; 512 radius hold position
		kMaulRef.AddToFaction(WorkshopNoPackages)
		kMaulRef.MoveTo(kOthersFightFrom)
		kBestFriendRef.MoveTo(kOthersFightFrom)
	
		kWillieRef.SetLinkedRef(kWillieFightFrom, LinkCustom01) ; 128 radius hold position
		kWillieRef.MoveTo(kWillieFightFrom)
	elseif(auiStageID == iStage_PlayerOutside)
		ObjectReference kParentRef = MinutemenExteriorEnableParent.GetRef()
		kParentRef.Enable()
		
		ObjectReference[] kMinutemen = kParentRef.GetLinkedRefChildren(LinkCustom01)
		MinutemenExterior.AddArray(kMinutemen)
		int i = 0
		while(i < MinutemenExterior.GetCount())
			RegisterForRemoteEvent(MinutemenExterior.GetAt(i) as Actor, "OnDeath")
			i += 1
		endWhile
		
		while( ! kParentRef.Is3dLoaded())
			Utility.Wait(2.0)
		endWhile
		
		if(Game.GetPlayerRadioFrequency() != RaidGangManager.fOpheliaPiggybackSignalFrequency)
			fLastKnownFrequency = Game.GetPlayerRadioFrequency()
		endif
		Game.SetPlayerRadioFrequency(RaidGangManager.fOpheliaPiggybackSignalFrequency)
		
		if( ! Game.IsPlayerRadioOn())
			Game.TurnPlayerRadioOn(true)
		endif
		
		JammerWalkToWillieFromMMC11.Stop()
		JammerRadioScene.Start()
		
		i = 0
		while(i < RitualSceneCultists.Length)
			Actor thisCultist = RitualSceneCultists[i].GetActorRef()
			
			if( ! thisCultist.IsDead())
				thisCultist.SetPlayerTeammate(false)
				thisCultist.SetLinkedRef(None)
			endif
		
			i += 1
		endWhile
	elseif(auiStageID == iStage_MinutemenDeadExterior)
		Game.TurnPlayerRadioOn(false)
		
		if(Game.GetPlayerRadioFrequency() == RaidGangManager.fOpheliaPiggybackSignalFrequency)
			Game.SetPlayerRadioFrequency(fLastKnownFrequency)		
		endif
		
		CombatMusic.Remove()
		
		ObjectReference kOthersFightFrom = OthersFightFrom_Dunwich.GetRef()
		Actor kJammerRef = Jammer.GetActorRef()
		Actor kWillieRef = Willie.GetActorRef()
		Actor kMaulRef = Maul.GetActorRef()
		Actor kBedlamRef = Bedlam.GetActorRef()
		
		kBedlamRef.SetPlayerTeammate(false)
		kBedlamRef.SetLinkedRef(kOthersFightFrom)
		; Clear LinkCustom02's
		kJammerRef.SetLinkedRef(None, LinkCustom02)
		kMaulRef.SetLinkedRef(None, LinkCustom02)
		
		; Setup all for scene work
		if( ! PlayerRef.HasDetectionLOS(kBedlamRef) && ! PlayerRef.HasDetectionLOS(kOthersFightFrom))
			kBedlamRef.MoveTo(kOthersFightFrom)
			kBedlamRef.MoveToNearestNavmeshLocation()
		endif
		kJammerRef.SetLinkedRef(SceneMarker_Jammer.GetRef(), LinkCustom01)
		if( ! PlayerRef.HasDetectionLOS(kJammerRef) && ! PlayerRef.HasDetectionLOS(SceneMarker_Jammer.GetRef()))
			kJammerRef.MoveTo(SceneMarker_Jammer.GetRef())
			kJammerRef.MoveToNearestNavmeshLocation()
		endif
		kMaulRef.SetLinkedRef(SceneMarker_Maul.GetRef(), LinkCustom01)
		if( ! PlayerRef.HasDetectionLOS(kMaulRef) && ! PlayerRef.HasDetectionLOS(SceneMarker_Maul.GetRef()))
			kMaulRef.MoveTo(SceneMarker_Maul.GetRef())
			kMaulRef.MoveToNearestNavmeshLocation()
		endif
		kWillieRef.SetLinkedRef(SceneMarker_Willie.GetRef(), LinkCustom01)
		if( ! PlayerRef.HasDetectionLOS(kWillieRef) && ! PlayerRef.HasDetectionLOS(SceneMarker_Willie.GetRef()))
			kWillieRef.MoveTo(SceneMarker_Willie.GetRef())
			kWillieRef.MoveToNearestNavmeshLocation()
		endif
		SaugusMessenger.GetRef().Enable()
		QuestEndScene.Start()
	elseif(auiStageID == iStage_HelpBedlam || auiStageID == iStage_HelpBellows)
		SaugusMessenger.GetRef().SetLinkedRef(MMC13.MeetingPoint_Saugus.GetRef())
		SaugusMessenger.GetActorRef().EvaluatePackage()
		
		CompleteQuest()
		
		Utility.Wait(5.0) ; Brief pause to ensure final scene has shut down so that the first scene in MMC13 can start successfully
		MMC13.Start()
	endif
EndFunction


Function CheckForMinutemenDead(RefCollectionAlias aCollection, Bool abNavmeshCheck = false)
	bool bAllDead = true
	int i = 0
	int iDead = 0
	while(i < aCollection.GetCount())
		Actor thisActor = aCollection.GetAt(i) as Actor
		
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
	
	;Debug.Notification(iDead + " dead out of " + aCollection.GetCount())
	if(iDead > 10 && ! GetStageDone(iStage_OpheliaWarning) && ! OpheliaRadioScene.IsPlaying())
		fLastKnownFrequency = Game.GetPlayerRadioFrequency()
		Game.SetPlayerRadioFrequency(RaidGangManager.fOpheliaPiggybackSignalFrequency)
		if( ! Game.IsPlayerRadioOn())
			Game.TurnPlayerRadioOn(true)
		endif		
		
		OpheliaLoopRadioScene.Stop()
		OpheliaRadioScene.Start()
	endif
	
	if(bAllDead)
		if(aCollection == MinutemenInterior)
			SetStage(iStage_MinutemenDeadInterior)
		elseif(aCollection == MinutemenExterior)
			SetStage(iStage_MinutemenDeadExterior)
		endif
	else
		StartTimer(10.0, iTimerID_CheckForDead)
	endif
EndFunction


Function GrabDunwichRaiders() ; Had to switch the LocalNPCGrabber to use a radius around the map marker since the sublocations of Dunwich are not correctly flagged as part of the Dunwich location
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_LocalNPCGrabber.SendStoryEventAndWait(DunwichLocation.GetLocation(), aiValue1 = iCallerID))	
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
				
				if( ! thisActor.IsDisabled() && thisActor.IsInFaction(RaiderFaction) && (thisActor.GetRace() == HumanRace || thisActor.GetRace() == GhoulRace) && thisActor != PlayerRef && ! thisActor.IsInFaction(PlayableFaction))
					if(thisActor.IsInInterior())
						DunwichSpawnsInterior.AddRef(thisActor)
					else
						DunwichSpawnsExterior.AddRef(thisActor)
					endif
				elseif(thisActor.HasKeyword(TurretKeyword))
					if(thisActor.IsInInterior())
						DunwichSpawnsInterior.AddRef(thisActor)
					else
						DunwichSpawnsExterior.AddRef(thisActor)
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


Function HijackDunwich(RefCollectionAlias aCollection)
	; Check corpses for linked refs, spawn raiders and give them all of those linked refs
	Location Dunwich = DunwichLocation.GetLocation()
	int i = 0
	; Quickly loop and kill all former NPCs so they don't fight ours midspawn
	while(i < aCollection.GetCount())
		Actor thisActor = aCollection.GetAt(i) as Actor
		
		if(thisActor.HasKeyword(TurretKeyword))
			thisActor.AddToFaction(BedlamFaction)
			thisActor.RemoveFromFaction(RaiderFaction)		
		elseif( ! thisActor.GetLeveledActorBase().IsUnique())
			thisActor.Disable()
			thisActor.KillSilent()
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < aCollection.GetCount())
		Actor thisActor = aCollection.GetAt(i) as Actor
		
		if( ! thisActor.HasKeyword(TurretKeyword) && ! thisActor.GetLeveledActorBase().IsUnique())
			thisActor.MoveToMyEditorLocation()
			Actor thisReplacementActor = thisActor.PlaceAtMe(BedlamGangMemberForm, abDeleteWhenAble = false) as Actor
			
			if(thisReplacementActor)
				thisReplacementActor.SetPersistLoc(Dunwich)
				
				CopyLinks(thisActor, thisReplacementActor)
				
				; Store in alias - then after Rite of Succession, if player sides with Cult, we can kill off all of these
				BedlamGangAlias.AddRef(thisReplacementActor)
				
				; Get the original out of here
				thisActor.SetPosition(0.0, 0.0, 0.0)
			endif
		endif
			
		i += 1
	endWhile
EndFunction