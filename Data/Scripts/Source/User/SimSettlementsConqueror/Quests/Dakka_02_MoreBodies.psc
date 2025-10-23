Scriptname SimSettlementsConqueror:Quests:Dakka_02_MoreBodies extends Quest Conditional


Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Dakka Auto Const Mandatory
	ReferenceAlias Property SentryBot Auto Const Mandatory
	ReferenceAlias Property MoleratSpawnPoint01 Auto Const Mandatory
	ReferenceAlias Property ExplosionCenter Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias[] Property CaveRocks Auto Const Mandatory
EndGroup

Group Assets
	Formlist Property NuclearExplosions Auto Const Mandatory
	Explosion Property RubbleExplosion Auto Const Mandatory
	ActorBase Property Molerat Auto Const Mandatory
	Quest Property DN116 Auto Const Mandatory
	LeveledItem Property Reward Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_JobOffered = 10 autoReadOnly
int Property iStage_JobAccepted = 30 autoReadOnly
int Property iStage_ActivatedSentry = 40 autoReadOnly
int Property iStage_SentryRigged = 45 autoReadOnly
int Property iStage_TunnelCollapsed = 50 autoReadOnly
int Property iStage_QuestComplete = 60 autoReadOnly

; Objectives
int Property iObjective_MeetDakka = 10 autoReadOnly
int Property iObjective_CollapseTunnel = 20 autoReadOnly
int Property iObjective_UseSentry = 30 autoReadOnly
int Property iObjective_ReturnToDakka = 40 autoReadOnly


int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	EnableParent01.TryToEnable()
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

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	Bool bEntranceHit = false
	
	int i = 0
	while(i < CaveRocks.length && ! bEntranceHit)
		if(akTarget == CaveRocks[i].GetRef())
			bEntranceHit = true
		endif
		
		i += 1
	endWhile		
	
	if(bEntranceHit)
		ObjectReference kExplosionCenter = ExplosionCenter.GetRef()
		Actor[] kMoleratRefs = new Actor[0]
		i = 0
		while(i < 2)
			Actor kMoleratRef = kExplosionCenter.PlaceAtMe(Molerat) as Actor
			kMoleratRefs.Add(kMoleratRef)
			
			i += 1
		endWhile
		
		if(RubbleExplosion != None)
			kExplosionCenter.PlaceAtMe(RubbleExplosion)
		endif
		
		i = 0
		while(i < kMoleratRefs.Length)
			kMoleratRefs[i].Kill()
			kMoleratRefs[i].Dismember("Torso", true, true, true)
			
			i += 1
		endWhile
		
		EnableParent01.GetRef().Disable()
		SetStage(iStage_TunnelCollapsed)
	elseif(akTarget == SentryBot.GetRef())
		if(PlayerRef.GetEquippedWeapon().GetAmmo() != None)
			DN116.SetStage(600)
			SentryBot.GetActorReference().StopCombat()
		else
			RegisterForHitEvent(SentryBot.GetRef(), akAggressorFilter = PlayerRef)
		endif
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
		SetObjectiveDisplayed(iObjective_CollapseTunnel, true)
		
		if(SentryBot.GetActorReference() != None && ! SentryBot.GetActorReference().IsDead())
			SetObjectiveDisplayed(iObjective_UseSentry, true)
		endif
	elseif(iLastStageSet == iStage_TunnelCollapsed)
		SetObjectiveCompleted(iObjective_CollapseTunnel)
		SetObjectiveCompleted(iObjective_UseSentry)
		SetObjectiveDisplayed(iObjective_ReturnToDakka, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_JobAccepted)
		int i = 0
		while(i < CaveRocks.length)
			RegisterForHitEvent(CaveRocks[i].GetRef(), akSourceFilter = NuclearExplosions)
			
			i += 1
		endWhile
	elseif(auiStageID == iStage_SentryRigged)
		RegisterForHitEvent(SentryBot.GetRef(), akAggressorFilter = PlayerRef)
	elseif(auiStageID == iStage_QuestComplete)
		PlayerRef.AddItem(Reward)
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction