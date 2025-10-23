Scriptname SimSettlementsConqueror:Quests:MsNannyRecruitment extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property MsNanny Auto Const Mandatory
EndGroup

Group Messages
	Message Property ReprogramToHQMessage Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_MsNannyBootedUp = 10 autoReadOnly
int Property iStage_MsNannyShutDown = 15 autoReadOnly
int Property iStage_MsNannyAssignedToHQ = 20 autoReadOnly
int Property iStage_MsNannyArrivedAtHQ = 30 autoReadOnly

; Objectives
; int Property iObjective_MeetJammerAndOphelia = 10 autoReadOnly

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


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == MsNanny.GetRef())
		if(GetStageDone(iStage_MsNannyAssignedToHQ) && ! GetStageDone(iStage_MsNannyArrivedAtHQ))
			UnregisterForRemoteEvent(akSender as Actor, "OnLocationChange")
			akSender.MoveTo(RaidGangManager.MainOutpost)
			SetStage(iStage_MsNannyArrivedAtHQ)
			
			UnregisterForRemoteEvent(akSender, "OnUnload")
		endif
	endif
EndEvent


Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
	if(akSender == MsNanny.GetRef() && akNewLoc == RaidGangManager.MainOutpost.myLocation)
		SetStage(iStage_MsNannyArrivedAtHQ)
		UnregisterForRemoteEvent(akSender as Actor, "OnLocationChange")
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
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		MsNanny.GetActorReference().SetUnconscious(true)
	elseif(auiStageID == iStage_MsNannyAssignedToHQ)
		ReprogramToHQMessage.Show()
		Actor kMsNannyRef = MsNanny.GetActorReference()
		kMsNannyRef.AddToFaction(RaidGangManager.PlayerGangFaction)
		RaidGangManager.OutpostManager.AddActorToOutpost(kMsNannyRef, RaidGangManager.MainOutpost)
		kMsNannyRef.EvaluatePackage()
		
		RegisterForRemoteEvent(kMsNannyRef, "OnLocationChange")
		RegisterForRemoteEvent(kMsNannyRef, "OnUnload")
	elseif(auiStageID == iStage_MsNannyArrivedAtHQ)
		MsNanny.GetActorReference().SetUnconscious(true)
	endif
EndFunction