Scriptname SimSettlementsConqueror:Quests:UnwelcomeGuests extends Quest Conditional

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	Quest Property RaucousReconnoitering Auto Const Mandatory
	Scene Property TurnInScene Auto Const Mandatory
EndGroup

Group ActorValues
	ActorValue Property SafetyAV Auto Const Mandatory
	ActorValue Property PowerGeneratedAV Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Aiden Auto Const Mandatory
	ReferenceAlias Property Jammer Auto Const Mandatory	
	ReferenceAlias Property SpawnAtAlias Auto Const Mandatory
	ReferenceAlias[] Property Imposters Auto Const Mandatory
	ReferenceAlias Property AidenFleeAlias Auto Const Mandatory
	ReferenceAlias Property Redshirt01 Auto Const Mandatory
	ReferenceAlias Property SceneCenterAlias Auto Const Mandatory
EndGroup

Group Assets
	Faction Property MinutemanImposterFaction Auto Const Mandatory
	Faction Property AidenMinutemanFaction Auto Const Mandatory
	Faction Property PlayerGangFaction Auto Const Mandatory
	Faction Property PlayerFaction Auto Const Mandatory
	MusicType Property CombatMusic Auto Const Mandatory
	Outfit Property RaiderOutfit Auto Const Mandatory
	{ Aiden's disguise }
	Form Property XMarker Auto Const Mandatory
	Explosion Property RiggedExplosion Auto Const Mandatory
	Sound Property StealthBoySound Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property AO_Type_WorkshopResourceObject Auto Const Mandatory
	{ In combination with PowerGeneratedAV, should be a way to find all animated generators }
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_InitialSceneReadyForPlayer = 10 autoReadOnly
int Property iStage_InitialSceneStarted = 20 autoReadOnly
int Property iStage_StartMusic = 25 autoReadOnly
int Property iStage_TriggerExplosions = 30 autoReadOnly
int Property iStage_AidenFlees = 40 autoReadOnly
int Property iStage_ImpostersKilled = 50 autoReadOnly
int Property iStage_JammerInPositionForFinalConversation = 51 autoReadOnly
int Property iStage_QuestComplete = 60 autoReadOnly

; Objectives
int Property iObjective_Listen = 10 autoReadOnly
int Property iObjective_Kill = 20 autoReadOnly
int Property iObjective_Talk = 30 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals


; Found refs
ObjectReference[] kFoundTurrets
ObjectReference[] kFoundGenerators
ObjectReference kWatchMe
int iImpostersKilled = 0 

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
	
	kFoundGenerators = new ObjectReference[0]
	kFoundTurrets = new ObjectReference[0]
	kWatchMe = None
	
	Stop()
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Aiden.GetRef())
		if(GetStageDone(iStage_AidenFlees))
			; We don't need Aiden again for a bit, disable him for now
			Aiden.GetRef().Disable()
		endif
	endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	iImpostersKilled += 1
	
	if(iImpostersKilled >= Imposters.Length)
		SetStage(iStage_ImpostersKilled)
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
	
	if(iLastStageSet == iStage_InitialSceneReadyForPlayer)
		SetObjectiveDisplayed(iObjective_Listen, true)
	elseif(iLastStageSet == iStage_AidenFlees)
		SetObjectiveDisplayed(iObjective_Listen, false)
		SetObjectiveDisplayed(iObjective_Kill, true)
	elseif(iLastStageSet == iStage_ImpostersKilled)
		SetObjectiveCompleted(iObjective_Kill)
	elseif(iLastStageSet == iStage_JammerInPositionForFinalConversation)
		SetObjectiveDisplayed(iObjective_Talk, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		Actor AidenRef = Aiden.GetActorReference()
		AidenRef.Enable()
		AidenRef.SetOutfit(RaiderOutfit)
		AidenRef.MoveTo(SpawnAtAlias.GetRef())
		
		ObjectReference kJammerRef = Jammer.GetRef()
		ObjectReference kSceneCenter = SceneCenterAlias.GetRef()
		Float[] fNewPosition = kJammerRef.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
		if(fNewPosition.Length == 3)
			kSceneCenter.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
		endif
		
		PlantExplosives()
	elseif(auiStageID == iStage_InitialSceneStarted)
		Utility.Wait(0.1)
		Game.StartDialogueCameraOrCenterOnTarget(Redshirt01.GetActorReference())
		FindPotentialExplosionToWatch()
		
		int i = 0
		while(i < Imposters.Length)
			RegisterForRemoteEvent(Imposters[i].GetActorReference(), "OnDeath")
			
			i += 1
		endWhile
	elseif(auiStageID == iStage_StartMusic)
		CombatMusic.Add()
	elseif(auiStageID == iStage_TriggerExplosions)
		TriggerExplosives()
		Utility.Wait(0.7)		
		Game.StopDialogueCamera()
		
		MinutemanImposterFaction.SetEnemy(PlayerFaction)
		MinutemanImposterFaction.SetEnemy(PlayerGangFaction)
	elseif(auiStageID == iStage_AidenFlees)
		Actor AidenRef = Aiden.GetActorReference()
		AidenFleeAlias.ApplyToRef(AidenRef)
		StealthBoySound.Play(AidenRef)
		
		RegisterForRemoteEvent(AidenRef, "OnUnload")
	elseif(auiStageID == iStage_ImpostersKilled)
		CombatMusic.Remove()
		Aiden.GetRef().Disable() ; We don't need him again for a bit
		
		; Return to neutral status for now - we'll use this during encounters to quickly toggle them into enemies
		MinutemanImposterFaction.SetEnemy(PlayerFaction, false, false)
		MinutemanImposterFaction.SetEnemy(PlayerGangFaction, false, false)
		
		TurnInScene.Start()
	elseif(auiStageID == iStage_QuestComplete)
		CompleteAllObjectives()
		CompleteQuest()
		
		AidenFleeAlias.RemoveFromRef(Aiden.GetRef())
		RaucousReconnoitering.Start()
		
		Stop()	
	endif
EndFunction


Function PlantExplosives()
	ObjectReference[] kFound = RaidGangManager.MainOutpost.GetWorkshopResourceObjects(SafetyAV)
	kFoundTurrets = new ObjectReference[0]
	kFoundGenerators = new ObjectReference[0]
	
	int i = 0
	while(i < kFound.Length)
		if(kFound[i] as WorkshopObjectActorScript)
			kFoundTurrets.Add(kFound[i])
		endif
		
		i += 1
	endWhile
	
	kFound = RaidGangManager.MainOutpost.GetWorkshopResourceObjects(PowerGeneratedAV)
	i = 0
	while(i < kFound.Length)
		if(kFound[i].HasKeyword(AO_Type_WorkshopResourceObject))
			kFoundGenerators.Add(kFound[i])
		endif
		
		i += 1
	endWhile	
EndFunction


Function TriggerExplosives()
	if(kWatchMe)
		kWatchMe.PlaceAtMe(RiggedExplosion)
	endif
	
	int i = 0
	while(i < kFoundTurrets.Length)
		kFoundTurrets[i].PlaceAtMe(RiggedExplosion)
		
		i += 1
	endWhile
	
	i = 0
	while(i < kFoundGenerators.Length)
		kFoundGenerators[i].PlaceAtMe(RiggedExplosion)
		
		i += 1
	endWhile
	
	i = 0
	while(i < kFoundTurrets.Length)
		(kFoundTurrets[i] as WorkshopObjectScript).ModifyResourceDamage(SafetyAV, 100)
		
		i += 1
	endWhile
	
	i = 0
	while(i < kFoundGenerators.Length)
		(kFoundGenerators[i] as WorkshopObjectScript).ModifyResourceDamage(PowerGeneratedAV, 1000)
		
		i += 1
	endWhile
	
EndFunction


Function FindPotentialExplosionToWatch()
	int i = 0
	while(i < kFoundTurrets.Length)
		if(PlayerRef.HasDetectionLOS(kFoundTurrets[i]))
			kWatchMe = kFoundTurrets[i]
			
			return
		endif
		
		i += 1
	endWhile
	
	
	i = 0
	while(i < kFoundGenerators.Length)
		if(PlayerRef.HasDetectionLOS(kFoundGenerators[i]))
			kWatchMe = kFoundGenerators[i]
			
			return
		endif
				
		i += 1
	endWhile	
	
	if(kFoundTurrets.Length > 0)
		kWatchMe = kFoundTurrets[0]
		return
	endif
	
	if(kFoundGenerators.Length > 0)
		kWatchMe = kFoundGenerators[0]
		return
	endif
EndFunction