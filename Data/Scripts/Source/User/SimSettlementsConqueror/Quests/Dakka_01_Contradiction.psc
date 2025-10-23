Scriptname SimSettlementsConqueror:Quests:Dakka_01_Contradiction extends Quest Conditional


Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property AckAck Auto Const Mandatory
	ReferenceAlias Property Dakka Auto Const Mandatory
	ReferenceAlias Property RedShirt Auto Const Mandatory
	ReferenceAlias Property Sully Auto Const Mandatory
	ReferenceAlias Property SullyAsRaider Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property USAFMapMarker Auto Const Mandatory
	ReferenceAlias Property DakkaSceneMarker Auto Const Mandatory
	ReferenceAlias Property RedShirtSceneMarker Auto Const Mandatory
	ReferenceAlias Property SpawnSullyAvengersMarker Auto Const Mandatory
EndGroup

Group Assets
	Scene Property RedShirtScene Auto Const Mandatory
	ActorBase Property DakkaGangMember Auto Const Mandatory
	Form Property PatrolIdleMarker Auto Const Mandatory
	Keyword Property usePowerArmorFrameRaider Auto Const Mandatory
	ActorBase Property SullyForm Auto Const Mandatory
	ActorBase Property SullyAsRaiderForm Auto Const Mandatory
	Faction Property DakkaGangFaction Auto Const Mandatory
	Faction Property RaiderFaction Auto Const Mandatory
	ActorBase Property LvlRaider Auto Const Mandatory
	LeveledItem Property Reward Auto Const Mandatory
	Faction Property PlayableFaction Auto Const Mandatory
	Keyword Property PersonalGuardKeyword Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_GangTakeOver = 5 autoReadOnly
int Property iStage_RedshirtStarted = 10 autoReadOnly
int Property iStage_RedshirtFinished = 20 autoReadOnly
int Property iStage_JobOffered = 30 autoReadOnly
int Property iStage_JobRejected = 40 autoReadOnly
int Property iStage_JobAccepted = 50 autoReadOnly
int Property iStage_JobComplete = 60 autoReadOnly
int Property iStage_QuestComplete = 70 autoReadOnly

; Objectives
int Property iObjective_MeetDakka = 10 autoReadOnly
int Property iObjective_KillSully = 20 autoReadOnly
int Property iObjective_ReturnToDakka = 30 autoReadOnly


int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	EnableParent01.TryToEnable()
	AckAck.TryToEnable()
	Dakka.TryToEnable()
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


Event ObjectReference.OnLoad(ObjectReference akSender)
	if( ! GetStageDone(iStage_GangTakeOver) && akSender == Dakka.GetRef())
		RedShirtScene.Start()
		
		HijackUSAFRaiders()	
		Dakka.GetRef().MoveTo(DakkaSceneMarker.GetRef())
		RedShirt.GetRef().MoveTo(RedShirtSceneMarker.GetRef())
		UnregisterForRemoteEvent(akSender, "OnLoad")
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	SetStage(iStage_JobComplete)
	
	UnregisterForRemoteEvent(akSender, "OnDeath")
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
	elseif(iLastStageSet == iStage_RedshirtFinished)
		SetObjectiveCompleted(iObjective_MeetDakka)
	elseif(iLastStageSet == iStage_JobAccepted)
		SetObjectiveDisplayed(iObjective_KillSully, true)
	elseif(iLastStageSet == iStage_JobComplete)
		SetObjectiveCompleted(iObjective_KillSully)
		SetObjectiveDisplayed(iObjective_ReturnToDakka, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		EnableParent01.TryToEnable()
		AckAck.TryToEnable()
		Dakka.TryToEnable()
		RegisterForRemoteEvent(Dakka.GetRef(), "OnLoad")
	elseif(auiStageID == iStage_JobAccepted)
		if(SullyForm.GetDeadCount() > 0 || SullyAsRaiderForm.GetDeadCount() > 0)
			SetStage(iStage_JobComplete)
		else
			Actor kSullyRef = Sully.GetActorReference()
			if(kSullyRef.IsDisabled())
				kSullyRef = SullyAsRaider.GetActorReference()
			endif
			
			RegisterForRemoteEvent(kSullyRef, "OnDeath")
		endif
	elseif(auiStageID == iStage_JobComplete)
		if(SullyForm.GetDeadCount() > 0) ; Pre-raider version - send attackers, otherwise he'll have his gang
			ObjectReference kSpawnAt = SpawnSullyAvengersMarker.GetRef()
			int i = 0
			while(i < 3)
				Actor thisActor = kSpawnAt.PlaceAtMe(LvlRaider) as Actor
				thisActor.StartCombat(PlayerRef)
				
				i += 1
			endWhile			
		endif
	elseif(auiStageID == iStage_QuestComplete)
		PlayerRef.AddItem(Reward)
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction


Function HijackUSAFRaiders()
	Utility.Wait(2.0)
	Actor kDakkaRef = Dakka.GetActorReference()
	Location thisLocation = kDakkaRef.GetCurrentLocation()
		
	ObjectReference[] RaiderRefs = kDakkaRef.FindAllReferencesWithKeyword(usePowerArmorFrameRaider, 20000.0)
	
	int i = 0
	while(i < RaiderRefs.Length)
		if(RaiderRefs[i] != AckAck.GetRef() && RaiderRefs[i] != kDakkaRef && RaiderRefs[i] != RedShirt.GetRef() && ! (RaiderRefs[i] as Actor).GetLeveledActorBase().IsUnique() && ! RaiderRefs[i].HasKeyword(PersonalGuardKeyword) && ! (RaiderRefs[i] as Actor).IsInFaction(PlayableFaction))
			(RaiderRefs[i] as Actor).KillSilent()
			(RaiderRefs[i] as Actor).Disable(false)
		endif
		
		i += 1
	endWhile
	
	ObjectReference[] PatrolMarkerRefs = kDakkaRef.FindAllReferencesOfType(PatrolIdleMarker, 20000.0)
	i = 0
	while(i < PatrolMarkerRefs.Length)
		if(i as Float/2.0 == Math.Floor(i as Float/2.0))
			; Every other patrol marker gets a new raider
			Actor thisActor = PatrolMarkerRefs[i].PlaceAtMe(DakkaGangMember, abDeleteWhenAble = false) as Actor
			thisActor.SetLinkedRef(PatrolMarkerRefs[i])
			thisActor.SetPersistLoc(thisLocation)
		endif
		
		i += 1
	endWhile
	
	SetStage(iStage_GangTakeOver)
EndFunction