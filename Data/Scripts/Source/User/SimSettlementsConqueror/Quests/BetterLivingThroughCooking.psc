Scriptname SimSettlementsConqueror:Quests:BetterLivingThroughCooking extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	LocationAlias Property GorskiCabinLocation Auto Const Mandatory
	ReferenceAlias Property GorskiCenterMarker Auto Const Mandatory
	ReferenceAlias Property TheCook Auto Const Mandatory
	ReferenceAlias Property GorskiEnableParent01 Auto Const Mandatory
	ReferenceAlias Property GorskiEnableParent02 Auto Const Mandatory
	ReferenceAlias Property Bethany Auto Const Mandatory
	ReferenceAlias Property GhoulDoctorAlias Auto Const Mandatory
	ReferenceAlias Property BethanysStash Auto Const Mandatory
EndGroup

Group Assets
	Form Property BethanysStashForm Auto Const Mandatory
	ActorBase Property GhoulDoctorForm Auto Const Mandatory
	FormList Property GhoulSpawns Auto Const Mandatory
EndGroup

Group Scenes
	Scene Property ShakedownScene Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestReceived = 1 autoReadOnly
int Property iStage_GorskiCabinCleared = 10 autoReadOnly
int Property iStage_ReturnedToJammer = 20 autoReadOnly
int Property iStage_MeetUpWithCook = 30 autoReadOnly
int Property iStage_SpokeToCook = 40 autoReadOnly
int Property iStage_ShakedownBethany = 50 autoReadOnly
int Property iStage_BethanyRobbed = 60 autoReadOnly
int Property iStage_BethanyKilled = 70 autoReadOnly
int Property iStage_FailedQuest = 900 autoReadOnly
int Property iStage_CompleteQuest = 1000 autoReadOnly

; Objectives
int Property iObjective_ClearGorski = 10 autoReadOnly
int Property iObjective_ReportBackToJammer = 20 autoReadOnly
int Property iObjective_MeetTheCook = 30 autoReadOnly
int Property iObjective_ShakedownBethany = 40 autoReadOnly
int Property iObjective_ReportBackToTheCook = 50 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals

Bool Property bPlayerReceivedQuestFromJammer = false Auto Hidden Conditional

ObjectReference[] GorskiSpawns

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


Event OnTimerGameTime(Int aiTimerID)
	GorskiEnableParent02.TryToEnable()
	Stop()
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(akSender == GhoulDoctorAlias.GetActorReference())
		if( ! GetStageDone(iStage_BethanyRobbed))
			SetStage(iStage_BethanyKilled)
		endif
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == TheCook.GetRef())
		StartTimerGameTime(3.0)
	endif
EndEvent


Event Location.OnLocationCleared(Location akSender)
	if(akSender == GorskiCabinLocation.GetLocation())
		SetStage(iStage_GorskiCabinCleared)
		UnregisterForRemoteEvent(akSender, "OnLocationCleared")
	endif
EndEvent


Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
	if(akSender == PlayerRef && akBaseItem == BethanysStashForm)
		SetStage(iStage_BethanyRobbed)
		
		UnregisterForRemoteEvent(akSender, "OnItemAdded")
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == GorskiEnableParent01.GetRef() || akObj2 == GorskiEnableParent01.GetRef())
		UnregisterForDistanceEvents(akObj1, akObj2)
		
		GrabGorskiSpawns()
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
	
	if(iLastStageSet == iStage_QuestReceived)
		SetObjectiveDisplayed(iObjective_ClearGorski)
	elseif(iLastStageSet == iStage_GorskiCabinCleared)
		SetObjectiveCompleted(iObjective_ClearGorski)
		SetObjectiveDisplayed(iObjective_ReportBackToJammer)
	elseif(iLastStageSet == iStage_MeetUpWithCook)
		SetObjectiveCompleted(iObjective_ReportBackToJammer)
		SetObjectiveDisplayed(iObjective_MeetTheCook)
	elseif(iLastStageSet == iStage_SpokeToCook)
		SetObjectiveCompleted(iObjective_MeetTheCook)
	elseif(iLastStageSet == iStage_ShakedownBethany)
		SetObjectiveDisplayed(iObjective_ShakedownBethany)
	elseif(iLastStageSet == iStage_BethanyRobbed)
		SetObjectiveCompleted(iObjective_ShakedownBethany)
		SetObjectiveDisplayed(iObjective_ReportBackToTheCook)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestReceived)
		Location Gorski = GorskiCabinLocation.GetLocation()
		Gorski.Reset() ; Reset so the player has to clear it again
		RegisterForRemoteEvent(Gorski, "OnLocationCleared")
		RegisterForDistanceLessThanEvent(GorskiEnableParent01, PlayerRef, 1000.0)
	elseif(auiStageID == iStage_MeetUpWithCook)
		; Enable Cook
		GorskiEnableParent01.TryToEnable()
		TheCook.TryToEnable()
		
		; Disable all respawns
		int i = 0
		while(i < GorskiSpawns.Length)
			GorskiSpawns[i].Disable()
			
			i += 1
		endWhile
		
		GorskiSpawns = new ObjectReference[0]
	elseif(auiStageID == iStage_ShakedownBethany)
		Actor GhouldDoctorRef = GhoulDoctorAlias.GetActorReference()
		if(GhouldDoctorRef.IsDead())
			GhouldDoctorRef = GhoulDoctorAlias.GetRef().PlaceActorAtMe(GhoulDoctorForm)
			GhouldDoctorRef.AddItem(BethanysStash.GetRef())
			
			GhoulDoctorAlias.ForceRefTo(GhouldDoctorRef)
		endif
		
		Actor BethanyRef = Bethany.GetActorReference()
		if( ! BethanyRef.IsDead())
			RegisterForRemoteEvent(BethanyRef, "OnDeath")
		endif
		
		AddInventoryEventFilter(BethanysStashForm)
		RegisterForRemoteEvent(PlayerRef, "OnItemAdded")
	elseif(auiStageID == iStage_BethanyRobbed)
		ObjectReference StashRef = BethanysStash.GetRef()
		
		if(PlayerRef.GetItemCount(StashRef) < 1)
			GhoulDoctorAlias.GetActorReference().RemoveItem(StashRef, akOtherContainer = PlayerRef)
		endif
	elseif(auiStageID == iStage_CompleteQuest)
		PlayerRef.RemoveItem(BethanysStashForm, -1)
		CompleteAllObjectives()
		CompleteQuest()
		
		RegisterForRemoteEvent(TheCook.GetRef(), "OnUnload")
	endif
EndFunction


Function GrabGorskiSpawns()
	return ; TODO: This doesn't currently work - likely we'll need to setup a special quest to grab all of the refs when it's run via alias
	
	
	GorskiSpawns = new ObjectReference[0]
	ObjectReference kCenterPoint = GorskiEnableParent01.GetRef()
	
	int i = 0
	while(i < GhoulSpawns.GetSize())
		ObjectReference[] kTemp = kCenterPoint.FindAllReferencesOfType(GhoulSpawns.GetAt(i), 2000.0)
		
		if(kTemp.Length > 0)
			int j = 0
			while(j < kTemp.Length)
				GorskiSpawns.Add(kTemp[j])
				
				j += 1
			endWhile
		endif
		
		i += 1
	endWhile
EndFunction


Function StartShakedownScene()
	ShakedownScene.Start()
EndFunction