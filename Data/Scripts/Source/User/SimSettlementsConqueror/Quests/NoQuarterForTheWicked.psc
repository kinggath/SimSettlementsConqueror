Scriptname SimSettlementsConqueror:Quests:NoQuarterForTheWicked extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare[] Property ReinforcementQuests Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory	
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property RedShirt01 Auto Const Mandatory
	ReferenceAlias Property MMRedShirt01 Auto Const Mandatory
	ReferenceAlias Property MMRedShirt02 Auto Const Mandatory
	
	ReferenceAlias Property JammerFinalSceneMarker Auto Const Mandatory
	ReferenceAlias Property OpheliaFinalSceneMarker Auto Const Mandatory
	ReferenceAlias Property MaulFinalSceneMarker Auto Const Mandatory
	ReferenceAlias Property RedShirtFinalSceneMarker Auto Const Mandatory
	
	ReferenceAlias Property AttackTarget Auto Const Mandatory
	
	ReferenceAlias Property RadioOne Auto Const Mandatory
	ReferenceAlias Property RadioTwo Auto Const Mandatory
	ReferenceAlias Property RadioThree Auto Const Mandatory
	ReferenceAlias Property RadioOneTalkFrom Auto Const Mandatory
	ReferenceAlias Property RadioOneSceneCorpse Auto Const Mandatory
	ReferenceAlias Property RadioOneSceneMarker Auto Const Mandatory
	
	RefCollectionAlias Property AttackersAlias Auto Const Mandatory
	RefCollectionAlias Property DefendersAlias Auto Const Mandatory
	RefCollectionAlias Property CaptivesAlias Auto Const Mandatory
	RefCollectionAlias[] Property SubGroups Auto Const Mandatory
	ReferenceAlias Property MainOutpost Auto Const Mandatory
	ReferenceAlias Property AttackFront01 Auto Const Mandatory
	ReferenceAlias Property AttackFront02 Auto Const Mandatory
	ReferenceAlias Property AttackFront03 Auto Const Mandatory
EndGroup

Group Assets
	Scene Property SetupScene Auto Const Mandatory
	Scene Property IntroScene Auto Const Mandatory
	Scene Property RadioOneLoopScene Auto Const Mandatory
	Scene Property FinalScene Auto Const Mandatory
	ActorBase Property LvlAidenMinuteman Auto Const Mandatory
	MusicType Property CombatMusic Auto Const Mandatory
	Sound Property RadioShotSound Auto Const Mandatory
	Ammo Property FlareAmmoForm Auto Const Mandatory
	Armor Property MMBackpack Auto Const Mandatory
	Activator Property FlareActivator Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

Int Property iRandomizeLoop = 0 Auto Conditional

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_FirstAttack = 10 autoReadOnly
int Property iStage_FirstAttackOver = 20 autoReadOnly
int Property iStage_RadioMenAttack = 30 autoReadOnly
int Property iStage_RadioMenDead = 40 autoReadOnly
int Property iStage_RadioMenAttackOver = 50 autoReadOnly
int Property iStage_RadioSceneStarted = 60 autoReadOnly
int Property iStage_RadioSceneFinished = 70 autoReadOnly
int Property iStage_QuestComplete = 80 autoReadOnly

; Objectives
int Property iObjective_DefendHQ = 10 autoReadOnly
int Property iObjective_CheckWithJammer = 20 autoReadOnly
int Property iObjective_KillRadioMen = 30 autoReadOnly
int Property iObjective_KillRemainingMinutemen = 40 autoReadOnly
int Property iObjective_CheckWithJammerAgain = 50 autoReadOnly


int iAction_DialogueStarted = 28 Const
int iAction_EnableMMRedShirt02 = 29 Const
int iAction_ResumeFighting = 31 Const

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false


int iTimerID_NextGroup = 100 Const
int iTimerID_MoveFinalSceneActors = 101 Const
int iTimerID_RandomizeRadioLoop = 102 Const
Float fGroupDelayBase = 15.0 Const ; Seconds between groups

ObjectReference[] kAttackFronts
int iCurrentWave = 1
int iCurrentGroup = 0

; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	kAttackFronts = new ObjectReference[0]
	
	ObjectReference kTemp = AttackFront01.GetRef()
	
	if(kTemp)
		kAttackFronts.Add(kTemp)
	endif
	
	kTemp = AttackFront02.GetRef()
	
	if(kTemp)
		kAttackFronts.Add(kTemp)
	endif
	
	kTemp = AttackFront03.GetRef()
	
	if(kTemp)
		kAttackFronts.Add(kTemp)
	endif
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_NextGroup)
		if( ! GetStageDone(iStage_RadioMenAttackOver))
			SendNextGroup()
		endif
	elseif(aiTimerID == iTimerID_MoveFinalSceneActors)
		TryToMoveActorsForFinalScene()
		CleanupAttackersAlias()
	
		if( ! FinalScene.IsActionComplete(iAction_DialogueStarted) && ! GetStageDone(iStage_RadioMenAttackOver))
			StartTimer(5.0, iTimerID_MoveFinalSceneActors)
		endif
	elseif(aiTimerID == iTimerID_RandomizeRadioLoop)
		iRandomizeLoop = Utility.RandomInt(0, 3)
		
		if( ! GetStageDone(iStage_RadioSceneStarted))
			StartTimer(5.0, iTimerID_RandomizeRadioLoop)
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


Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(akSender == SetupScene && auiActionID == 13)
		Actor kMMRedShirt01 = MMRedShirt01.GetActorReference()
		; Start NPC near Jammer
		Float[] fRotationOffset = new Float[3]
		Float[] fOffset = new Float[3]
			
		fOffset[0] = 1500.0
		fOffset[1] = 1500.0
			
		MoveObjectRelativeToObject(kMMRedShirt01, Jammer.GetRef(), fOffset, fRotationOffset)
		kMMRedShirt01.MoveToNearestNavmeshLocation()
				
		kMMRedShirt01.Enable(false)
	elseif(akSender == IntroScene)
		if(auiActionID == iAction_ResumeFighting)
			; Make sure we have plenty of combat going on in the background
			PrepareWave(15)
			StartNextWave()
		elseif(auiActionID == iAction_EnableMMRedShirt02)
			Actor kMMRedShirt02 = MMRedShirt02.GetActorReference()
			Float[] fRotationOffset = new Float[3]
			Float[] fOffset = new Float[3]
				
			fOffset[1] = 1500.0
				
			MoveObjectRelativeToObject(kMMRedShirt02, Jammer.GetRef(), fOffset, fRotationOffset)
			kMMRedShirt02.MoveToNearestNavmeshLocation()
					
			kMMRedShirt02.Enable(false)
		endif
	endif
EndEvent


Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	if(auiStageID == 6 && ReinforcementQuests.Find(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare) >= 0)
		Actor akShooter = (akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Shooter.GetActorReference()
		
		if(akShooter == RadioOne.GetActorReference() || akShooter == RadioTwo.GetActorReference() || akShooter == RadioThree.GetActorReference())
			Utility.Wait(3.0) ; Give the reinforcements quest time to generate the NPCs
			
			if(GetStageDone(iStage_RadioMenAttackOver))
				; Attack already ended - let's just disable these guys
				(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements.DisableAll(false)
			else	
				AttackersAlias.AddRefCollection((akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements)
				
				; Restock the radio man so they can keep calling for more reinforcements
				akShooter.AddItem(FlareAmmoForm)
			endif
		endif
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	if(akSender == RadioOne.GetActorReference())
		RadioOneLoopScene.Start()
		
		StartTimer(5.0, iTimerID_RandomizeRadioLoop)
		
		RegisterForHitEvent(akSender, Ophelia.GetActorReference())
	endif
	
	AreRadioMenDead()
EndEvent


Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, \
	bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)

	if(GetStageDone(iStage_RadioSceneStarted))
		RadioShotSound.Play(akTarget)
	else
		RegisterForHitEvent(RadioOne.GetActorReference(), Ophelia.GetActorReference())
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
	
	if(iLastStageSet == iStage_FirstAttack)
		SetObjectiveDisplayed(iObjective_DefendHQ, true)
	elseif(iLastStageSet == iStage_RadioMenAttack)
		SetObjectiveDisplayed(iObjective_KillRadioMen, true)
	elseif(iLastStageSet == iStage_RadioMenDead)
		SetObjectiveCompleted(iObjective_KillRadioMen)
		SetObjectiveDisplayed(iObjective_DefendHQ, true, true) ; Redisplay
	elseif(iLastStageSet == iStage_RadioMenAttackOver)
		SetObjectiveCompleted(iObjective_DefendHQ)
		SetObjectiveDisplayed(iObjective_CheckWithJammerAgain, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		RegisterForRemoteEvent(SetupScene, "OnAction")
		RegisterForRemoteEvent(IntroScene, "OnAction")
		
		DefendersAlias.AddRef(PlayerRef)
		
		Actor[] SettlementNPCs = RaidGangManager.OutpostManager.GetWorkshopActors(MainOutpost.GetRef() as WorkshopScript)
		int i = 0
		Keyword Enslaved = RaidGangManager.EnslavedKeyword
		while(i < SettlementNPCs.Length)
			if(SettlementNPCs[i].HasKeyword(Enslaved))
				CaptivesAlias.AddRef(SettlementNPCs[i])
			else
				DefendersAlias.AddRef(SettlementNPCs[i])
			endif
			
			i += 1
		endWhile
		
		PrepareWave(7)
		SetStage(iStage_FirstAttack)
	elseif(auiStageID == iStage_FirstAttack)
		PlayerRef.PlaceAtMe(FlareActivator)
		StartNextWave()
		RaidGangManager.SetJammerTeammate()
		RaidGangManager.SetOpheliaTeammate()
		
		RaidGangManager.ChangeProtectedStatusOfPlayersGang(abMakeProtected = false)
		CombatMusic.Add()
	elseif(auiStageID == iStage_FirstAttackOver)
		SetupScene.Start()
	elseif(auiStageID == iStage_RadioMenAttack)
		; Start another wave, and the radio men themselves will call reinforcements
		RaidGangManager.SetJammerTeammate(false)
		RaidGangManager.SetOpheliaTeammate(false)
		
		PrepareWave(15)
		StartNextWave()
		
		; Move the radio men into position
		Actor kRadio1 = RadioOne.GetActorReference()
		Actor kRadio2 = RadioTwo.GetActorReference()
		Actor kRadio3 = RadioThree.GetActorReference()
		RegisterForRemoteEvent(kRadio1, "OnDeath")
		RegisterForRemoteEvent(kRadio2, "OnDeath")
		RegisterForRemoteEvent(kRadio3, "OnDeath")
		
		int i = 0
		while(i < ReinforcementQuests.Length)
			RegisterForRemoteEvent(ReinforcementQuests[i], "OnStageSet")
			
			i += 1
		endWhile
		
		; Move radio one to center of settlement or workbench, this way we can be sure they will be somewhere reasonable for the Aiden scene after combat
		kRadio1.MoveTo(AttackTarget.GetRef())
		kRadio1.Enable(false)
		(kRadio1 as SimSettlementsConqueror:Actors:RadioMan).EventKeyword_MinutemenReinforcementsFlare.SendStoryEventAndWait(kRadio1.GetCurrentLocation(), kRadio1)
		
		kRadio2.MoveTo(kAttackFronts[0])
		kRadio2.Enable(false)
		
		kRadio3.MoveTo(kAttackFronts[1])
		kRadio3.Enable(false)
	elseif(auiStageID == iStage_RadioMenDead)
		TryToMoveActorsForFinalScene()
		StartTimer(5.0, iTimerID_MoveFinalSceneActors)
		
		FinalScene.Start()
	elseif(auiStageID == iStage_RadioMenAttackOver)
		RaidGangManager.ChangeProtectedStatusOfPlayersGang(abMakeProtected = true)
		CombatMusic.Remove()
		CancelTimer(iTimerID_MoveFinalSceneActors)
		
		RadioOne.GetRef().Enable()
		RadioOneTalkFrom.GetRef().Enable()
		RadioOneTalkFrom.GetRef().SetAngle(0.0, 0.0, 0.0)
	elseif(auiStageID == iStage_RadioSceneFinished)
		SetStage(iStage_QuestComplete)
	elseif(auiStageID == iStage_QuestComplete)
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction


Function StartNextWave()
	iCurrentGroup = 0
	SendNextGroup()
EndFunction


Function PrepareWave(int aiAttackerCount)
	; Setup next batch of attackers
	int i = 0
	int iSubGroup = 0
	while(i < aiAttackerCount)
		PrepAttacker(LvlAidenMinuteman, iSubGroup)
		
		iSubGroup += 1
		if(iSubGroup > SubGroups.Length - 1)
			iSubGroup = 0
		endif
		
		i += 1 
	endWhile	
	
	CleanupAttackersAlias()
EndFunction


Function CleanupAttackersAlias()
	; Cleanup Attackers alias (remove corpses)
	int i = 0
	int iCount = AttackersAlias.GetCount()
	int iIndex = 0
	while(i < iCount)
		Actor thisActor = AttackersAlias.GetAt(iIndex) as Actor
		
		if(thisActor.IsDead())
			AttackersAlias.RemoveRef(thisActor)
			
			iIndex -= 1
		elseif(thisActor.IsDisabled())
			thisActor.Enable(false)
			thisActor.EvaluatePackage()
		endif
		
		iIndex += 1
		i += 1
	endWhile
	
	if(AttackersAlias.GetCount() == 0 && GetStageDone(iStage_RadioMenDead))
		SetStage(iStage_RadioMenAttackOver)
	endif
EndFunction


Function PrepAttacker(ActorBase akAttackingUnit, Int aiSubGroupIndex)
	Actor kAttacker = None
	if( ! GetStageDone(iStage_FirstAttack))
		; All from one front
		kAttacker = kAttackFronts[0].PlaceAtMe(akAttackingUnit, abInitiallyDisabled = true) as Actor
	else
		; Split to all fronts
		int iFrontIndex = 0
		if(kAttackFronts.Length >= 3)
			iFrontIndex = aiSubGroupIndex
		elseif(kAttackFronts.Length >= 2)
			iFrontIndex = aiSubGroupIndex
			
			if(aiSubGroupIndex == 2)
				iFrontIndex = Utility.RandomInt(0, 1)
			endif
		endif
		
		kAttacker = kAttackFronts[iFrontIndex].PlaceAtMe(akAttackingUnit, abInitiallyDisabled = true) as Actor
	endif
		
	SubGroups[aiSubGroupIndex].AddRef(kAttacker)
	AttackersAlias.AddRef(kAttacker)
EndFunction


Function SendNextGroup()
	AttackersAlias.AddRefCollection(SubGroups[iCurrentGroup])
	Bool bAttackersFound = false
	if(SubGroups[iCurrentGroup].GetCount() > 0)
		SubGroups[iCurrentGroup].EnableAll(false)	
		SubGroups[iCurrentGroup].EvaluateAll()
		SubGroups[iCurrentGroup].RemoveAll()
		
		bAttackersFound = true
	endif
	
	iCurrentGroup += 1
	
	if(iCurrentGroup > SubGroups.Length - 1)
		iCurrentGroup = 0
	else
		if( ! bAttackersFound)
			CleanupAttackersAlias()
			
			StartTimer(5.0, iTimerID_NextGroup)			
		else
			; Stagger subgroups within wave
			StartTimer(fGroupDelayBase + ((iCurrentWave - 1) * 15), iTimerID_NextGroup)
		endif
	endif
EndFunction


Function AttackerKilled()
	int i = 0
	int iDead = 0
	int iTotalCount = AttackersAlias.GetCount()
	while(i < iTotalCount)
		Actor thisActor = AttackersAlias.GetAt(i) as Actor
		if(thisActor.IsDead())
			iDead += 1
		endif
		
		i += 1
	endWhile
		
	if(iDead >= iTotalCount)
		if( ! GetStageDone(iStage_FirstAttackOver) && GetStageDone(iStage_FirstAttack))
			SetStage(iStage_FirstAttackOver)
		endif
		
		if(GetStageDone(iStage_RadioMenAttack) && GetStageDone(iStage_RadioMenDead))
			SetStage(iStage_RadioMenAttackOver)
		endif
	endif
EndFunction


Bool Function AreRadioMenDead()
	if( ! RadioOne.GetActorReference().IsDead() || ! RadioTwo.GetActorReference().IsDead() || ! RadioThree.GetActorReference().IsDead())
		return false
	endif
	
	SetStage(iStage_RadioMenDead)
	
	return true
EndFunction

Bool bRadio1Moved = false

Function TryToMoveActorsForFinalScene()
	Actor kRadio1 = RadioOne.GetActorReference()
	Actor kRadio1SceneCorpse = RadioOneSceneCorpse.GetActorReference()
	ObjectReference kSceneMarker = RadioOneSceneMarker.GetRef()
	ObjectReference kRadioRef = RadioOneTalkFrom.GetRef()
	
	if( ! bRadio1Moved && kRadio1.Is3dLoaded() && ! PlayerRef.HasDetectionLOS(kRadio1))
		; Try and find a large area we can work from
		Float[] fNewPosition = kRadio1.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
		
		if(fNewPosition.Length == 3)
			kSceneMarker.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
		else
			kSceneMarker.MoveTo(kRadio1)
			kSceneMarker.MoveToNearestNavmeshLocation()
		endif
		
		kSceneMarker.SetPosition(kSceneMarker.X, kSceneMarker.Y, kSceneMarker.Z + 20.0) ; Ensure this is not in the ground
		
		; Replacing actual Radio1 with a new corpse. Due to the way death animations work, the body can sometimes end up positioned away from the origin point.
		kRadio1.Disable(false)
				
		Utility.Wait(2.0)
		
		; Move our scene corpse into place
		kRadio1SceneCorpse.SetPosition(kSceneMarker.X, kSceneMarker.Y, kSceneMarker.Z)
		kRadio1SceneCorpse.Enable(false)
		kRadio1SceneCorpse.RemoveItem(MMBackpack, -1)		
		kRadio1SceneCorpse.KillSilent()
		
		; Set it up so when Aiden speaks, it comes from the corpse of the radio man
		kRadioRef.MoveTo(kSceneMarker, afZOffset = 25.0, abMatchRotation = false)
		Utility.Wait(0.2)
		kRadioRef.SetMotionType(kRadioRef.Motion_Keyframed, false)
		
		; Setup final scene marker positions
		Float[] fRotationOffset = new Float[3]
		Float[] fOffset = new Float[3]
				
		fOffset[0] = -82.1040
		fOffset[1] = 20.4477
		fRotationOffset[2] = 80.9683
		
		MoveObjectRelativeToObject(JammerFinalSceneMarker.GetRef(), kSceneMarker, fOffset, fRotationOffset)
		
		fOffset[0] = 10.5595
		fOffset[1] = 170.0645
		fRotationOffset[2] = 185.8199
		
		MoveObjectRelativeToObject(OpheliaFinalSceneMarker.GetRef(), kSceneMarker, fOffset, fRotationOffset)
		
		fOffset[0] = 122.9249
		fOffset[1] = 75.1130
		fRotationOffset[2] = 267.1800
		
		MoveObjectRelativeToObject(MaulFinalSceneMarker.GetRef(), kSceneMarker, fOffset, fRotationOffset)
		
		fOffset[0] = 118.5439
		fOffset[1] = -79.7816
		fRotationOffset[2] = 309.0059
		
		MoveObjectRelativeToObject(RedShirtFinalSceneMarker.GetRef(), kSceneMarker, fOffset, fRotationOffset)
				
		bRadio1Moved = true
	endif
	
	
	if( ! bRadio1Moved) ; Need this to occur once before we do the rest
		return
	endif
	
	Actor kJammer = Jammer.GetActorReference()
	Actor kOphelia = Ophelia.GetActorReference()
	Actor kMaul = Maul.GetActorReference()
	Actor kRedShirt01 = RedShirt01.GetActorReference()
	
	if( ! PlayerRef.HasDetectionLOS(kSceneMarker))
		kRedShirt01.Enable(false)
		kRedShirt01.MoveTo(kSceneMarker)
		
		if( ! PlayerRef.HasDetectionLOS(kJammer))
			kJammer.MoveTo(kSceneMarker)
		endif
		
		if( ! PlayerRef.HasDetectionLOS(kOphelia))
			kOphelia.MoveTo(kSceneMarker)
		endif
		
		if( ! PlayerRef.HasDetectionLOS(kMaul))
			kMaul.MoveTo(kSceneMarker)
		endif
	endif
EndFunction