Scriptname SimSettlementsConqueror:Quests:RaucousReconnoitering extends Quest Conditional

int iTimerID_SpeakerInterference = 100 Const
int iTimerID_CombatCheck = 101 Const
int iTimerID_AidenShouts = 102 Const
float fTimerLength_SpeakerInterference = 180.0 Const


Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:MMHQManager Property MMHQManager Auto Const Mandatory
	
	Quest Property MsNannyQuest Auto Const Mandatory
	Quest Property MMC04 Auto Const Mandatory
	Quest Property MMC06 Auto Const Mandatory
	
	Scene Property InitialTravelScene Auto Const Mandatory
	Scene Property AidenScene Auto Const Mandatory
	Scene Property OutsideMMHQScene Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property MsNanny Auto Const Mandatory
	ReferenceAlias Property Aiden Auto Const Mandatory
	ReferenceAlias Property AidenBodyDouble Auto Const Mandatory
	ReferenceAlias Property AidenCorpseEnabler Auto Const Mandatory
	ReferenceAlias Property Jammer Auto Const Mandatory	
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property AidenRadio Auto Const Mandatory
	ReferenceAlias Property AidenHostage Auto Const Mandatory
	ReferenceAlias Property JammerHoldHostage Auto Const Mandatory
	ReferenceAlias Property JammerStart Auto Const Mandatory
	ReferenceAlias Property OpheliaStart Auto Const Mandatory
	ReferenceAlias Property JammerCulDeSac Auto Const Mandatory
	ReferenceAlias Property OpheliaCulDeSac Auto Const Mandatory
	ReferenceAlias Property FlareWatch Auto Const Mandatory
	ReferenceAlias Property FlarePositionHelper Auto Const Mandatory
	ReferenceAlias[] Property Generators Auto Const Mandatory
	ReferenceAlias Property LoopingSpawnParent Auto Const Mandatory
	ReferenceAlias[] Property Responders Auto Const Mandatory
	ReferenceAlias Property Speaker01 Auto Const Mandatory
	ReferenceAlias Property Speaker02 Auto Const Mandatory
	ReferenceAlias Property Speaker03 Auto Const Mandatory
	CommentPoint[] Property CommentStages Auto Const Mandatory
EndGroup

Group Assets
	ActorValue Property Paralysis Auto Const Mandatory
	Form Property FlareActivator Auto Const Mandatory
	MusicType Property CombatMusic Auto Const Mandatory
	Outfit Property AidenOutfit Auto Const Mandatory
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	Faction Property PlayerGangFaction Auto Const Mandatory
	Faction Property PlayerFaction Auto Const Mandatory
	Keyword Property AidenMinutemanKeyword Auto Const Mandatory
	Sound Property FeedbackSound Auto Const Mandatory
	Keyword Property AidenShoutTopic Auto Const Mandatory
	Scene Property AidenAnnouncementScene Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


Struct CommentPoint
	ReferenceAlias CommentAlias
	Float fDistance
	Int iSetStage
EndStruct

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_WaitingForPlayer = 10 autoReadOnly
int Property iStage_PlayerJoined = 20 autoReadOnly
int Property iStage_MMHQFound = 60 autoReadOnly
int Property iStage_FireFlare = 80 autoReadOnly
int Property iStage_ActivatedDevice = 90 autoReadOnly
int Property iStage_SabotageObjective = 95 autoReadOnly
int Property iStage_DeviceExpired = 100 autoReadOnly
int Property iStage_GeneratorsDestroyed = 110 autoReadOnly
int Property iStage_CombatOver = 115 autoReadOnly
int Property iStage_ReachedAiden = 120 autoReadOnly
int Property iStage_AidenDealtWith = 130 autoReadOnly
int Property iStage_JammerReturningHome = 140 autoReadOnly
int Property iStage_JammerHome = 145 autoReadOnly
int Property iStage_SpokeToJammerAtHome = 150 autoReadOnly
int Property iStage_QuestComplete = 160 autoReadOnly

; Objectives
int Property iObjective_MeetJammerAndOphelia = 10 autoReadOnly
int Property iObjective_SearchForMMHQ = 20 autoReadOnly
int Property iObjective_DestroyGenerators = 30 autoReadOnly
int Property iObjective_SpeakToJammer = 40 autoReadOnly
int Property iObjective_SpeakToJammerAtHQ = 50 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals
int Property iDestroyedGenerators = 0 Auto Hidden Conditional
int Property iRandomShout = 0 Auto Hidden Conditional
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

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_SpeakerInterference)
		if( ! GetStageDone(iStage_CombatOver) || ! GetStageDone(iStage_GeneratorsDestroyed))
			AidenAnnouncementScene.ForceStart()
		endif
		
		SetStage(iStage_DeviceExpired)
	elseif(aiTimerID == iTimerID_AidenShouts)
		if( ! GetStageDone(iStage_CombatOver))
			if(GetStageDone(iStage_DeviceExpired))
				iRandomShout = Utility.RandomInt(0, 3)
				AidenAnnouncementScene.ForceStart()
			else
				FeedbackSound.Play(Speaker01.GetRef())
				FeedbackSound.Play(Speaker02.GetRef())
				FeedbackSound.Play(Speaker03.GetRef())
				
				Aiden.GetActorReference().SayCustom(AidenShoutTopic)
			endif
			
			StartTimer(Utility.RandomFloat(10.0, 20.0), iTimerID_AidenShouts)
		endif
	elseif(aiTimerID == iTimerID_CombatCheck)
		if( ! PlayerRef.HasDetectionLOS(Jammer.GetRef()))
			Jammer.GetRef().MoveTo(JammerHoldHostage.GetRef())
			Aiden.GetActorReference().SnapIntoInteraction(AidenHostage.GetRef())
		endif
		
		if((PlayerRef.GetCombatState() == 0 && Jammer.GetActorReference().GetCombatState() == 0) || ! AreMinutemenInRange()) 
			SetStage(iStage_CombatOver)
		else
			StartTimer(3.0, iTimerID_CombatCheck)
		endif
	endif
EndEvent

Event OnQuestShutdown()
	UnregisterForAllEvents()
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == AidenRadio.GetRef())
		Utility.Wait(5.0)
		
		ObjectReference[] kAidenMM = AidenRadio.GetRef().FindAllReferencesWithKeyword(AidenMinutemanKeyword, 3000.0)
		if(kAidenMM.Length < 10)
			MMHQManager.ForceRespawnMinutemen()
		endif
		
		UnregisterForRemoteEvent(akSender, "OnLoad")
	endif
EndEvent

Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Jammer.GetRef())
		if(GetStageDone(iStage_QuestStarted) && ! GetStageDone(iStage_WaitingForPlayer))
			akSender.MoveTo(JammerStart.GetRef())
			Ophelia.GetRef().MoveTo(OpheliaStart.GetRef())
			
			UnregisterForRemoteEvent(akSender, "OnUnload")
		elseif(GetStageDone(iStage_JammerReturningHome))
			Jammer.GetRef().MoveTo(RaidGangManager.MainOutpost)
			Ophelia.GetRef().MoveTo(RaidGangManager.MainOutpost)
			
			UnregisterForRemoteEvent(akSender, "OnUnload")
		endif
	elseif(akSender == AidenCorpseEnabler.GetRef() && IsCompleted())
		akSender.Disable() ; We'll bring him back later
		UnregisterForRemoteEvent(akSender, "OnUnload")
	endif
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
	KnockoutAiden()
EndEvent


Event ObjectReference.OnDestructionStageChanged(ObjectReference akSender, int aiOldStage, int aiCurrentStage)
	if(aiCurrentStage >= 1)
		iDestroyedGenerators += 1
	endif
	
	if(iDestroyedGenerators >= Generators.Length)
		SetStage(iStage_GeneratorsDestroyed)
	endif
EndEvent


Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
	if(akSender == Jammer.GetRef() && akNewLoc == RaidGangManager.MainOutpost.myLocation)
		SetStage(iStage_JammerHome)
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	int i = CommentStages.Length - 1
	bool bFoundPoint = false
	while(i >= 0)
		if( ! bFoundPoint)
			ObjectReference kCheckRef = CommentStages[i].CommentAlias.GetRef()
			
			if(akObj1 == kCheckRef || akObj2 == kCheckRef)
				bFoundPoint = true
			endif
		endif
		
		if(bFoundPoint) ; Make sure we set all stages before this in the comment chain so our scene proceeds
			SetStage(CommentStages[i].iSetStage)
		endif
	
		i -= 1
	endWhile
	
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

Function TestAttack()
	InitialTravelScene.Stop()
	SetStage(iStage_WaitingForPlayer)
	SetStage(iStage_PlayerJoined)
	PlayerRef.MoveTo(JammerCulDeSac.GetRef())
	Jammer.GetRef().MoveTo(JammerCulDeSac.GetRef())
	Ophelia.GetRef().MoveTo(OpheliaCulDeSac.GetRef())
	
	Utility.Wait(3.0)
	OutsideMMHQScene.Start()
EndFunction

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
		SetObjectiveDisplayed(iObjective_MeetJammerAndOphelia, true)
	elseif(iLastStageSet == iStage_PlayerJoined)
		SetObjectiveCompleted(iObjective_MeetJammerAndOphelia)
		SetObjectiveDisplayed(iObjective_SearchForMMHQ)
	elseif(iLastStageSet == iStage_MMHQFound)
		SetObjectiveCompleted(iObjective_SearchForMMHQ)
	elseif(iLastStageSet == iStage_SabotageObjective)
		SetObjectiveDisplayed(iObjective_DestroyGenerators)
	elseif(iLastStageSet == iStage_GeneratorsDestroyed)
		SetObjectiveCompleted(iObjective_DestroyGenerators)
	elseif(iLastStageSet == iStage_CombatOver)
		SetObjectiveDisplayed(iObjective_SpeakToJammer)
	elseif(iLastStageSet == iStage_JammerReturningHome)
		SetObjectiveDisplayed(iObjective_SpeakToJammer, false)
		SetObjectiveDisplayed(iObjective_SpeakToJammerAtHQ)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		if( ! MMHQManager.IsRunning())
			MMHQManager.Start()
		endif
		
		MMHQManager.ResetHQZone()
		
		MMHQManager.EnableParent01.GetRef().Enable()
		LoopingSpawnParent.GetRef().Enable()
		MsNanny.TryToEnable()
		Aiden.GetRef().MoveTo(AidenRadio.GetRef())
		MsNannyQuest.Start()

		RegisterForRemoteEvent(Jammer.GetRef(), "OnUnload")
		
		int i = 0
		while(i < Generators.Length)
			RegisterForRemoteEvent(Generators[i].GetRef(), "OnDestructionStageChanged")
			
			i += 1
		endWhile
		
		; Make them neutral until after the player triggers the sequence
		AidenMinutemenFaction.SetEnemy(PlayerGangFaction, true, true)
		AidenMinutemenFaction.SetEnemy(PlayerFaction, true, true)
		
		RegisterForRemoteEvent(AidenRadio.GetRef(), "OnLoad")
		
		Actor kJammerRef = Jammer.GetActorReference()
		
		i = 0
		while(i < CommentStages.Length)
			RegisterForDistanceLessThanEvent(CommentStages[i].CommentAlias.GetRef(), kJammerRef, CommentStages[i].fDistance)
			
			i += 1
		endWhile
	elseif(auiStageID == iStage_FireFlare)
		FlarePositionHelper.GetRef().PlaceAtMe(FlareActivator)
		Utility.Wait(4.0)
		Game.StartDialogueCameraOrCenterOnTarget(FlareWatch.GetRef())
	elseif(auiStageID == iStage_ActivatedDevice)
		FeedbackSound.Play(Jammer.GetRef())
		Actor kAidenRef = Aiden.GetActorReference()
		kAidenRef.Enable() 
		kAidenRef.SetOutfit(AidenOutfit)
		AidenBodyDouble.GetActorReference().SetOutfit(AidenOutfit)
		int i = 0
		while(i < Generators.Length)
			RegisterForRemoteEvent(Generators[i].GetRef(), "OnDestructionStageChanged")
			
			i += 1
		endWhile
		
		i = 0
		while(i < Responders.Length)
			Responders[i].GetActorReference().EvaluatePackage()
			
			i += 1
		endWhile
		
		StartTimer(fTimerLength_SpeakerInterference, iTimerID_SpeakerInterference)
		RaidGangManager.SetJammerTeammate()
		CombatMusic.Add()
		
		Utility.Wait(5.0)
		
		; Switch to enemy
		kAidenRef.RemoveFromFaction(PlayerGangFaction)
		AidenMinutemenFaction.SetEnemy(PlayerGangFaction, false, false)
		AidenMinutemenFaction.SetEnemy(PlayerFaction, false, false)
		
		; Start Aiden shouting loop
		StartTimer(5.0, iTimerID_AidenShouts)
	elseif(auiStageID == iStage_GeneratorsDestroyed)
		RaidGangManager.SetJammerTeammate(false, false, false, false)
		SetStage(iStage_DeviceExpired)
		
		if(PlayerRef.GetCombatState() == 0 && Jammer.GetActorReference().GetCombatState() == 0)
			SetStage(iStage_CombatOver)
		else			
			StartTimer(3.0, iTimerID_CombatCheck)
		endif		
	elseif(auiStageID == iStage_CombatOver)
		CombatMusic.Remove()
		
		if(AidenAnnouncementScene.IsPlaying())
			FeedbackSound.Play(Speaker01.GetRef())
			FeedbackSound.Play(Speaker02.GetRef())
			FeedbackSound.Play(Speaker03.GetRef())
			AidenAnnouncementScene.Stop()
		endif
		
		Aiden.GetActorReference().SnapIntoInteraction(AidenHostage.GetRef())
		Jammer.GetRef().MoveTo(JammerHoldHostage.GetRef())
		Aiden.GetActorReference().RemoveFromFaction(AidenMinutemenFaction)
		Aiden.GetActorReference().AddToFaction(PlayerFaction)
		AidenScene.Start()
	elseif(auiStageID == iStage_ReachedAiden)
		Aiden.GetActorReference().SnapIntoInteraction(AidenHostage.GetRef())
		RegisterForHitEvent(Aiden, Jammer)
	elseif(auiStageID == iStage_JammerReturningHome)
		Aiden.GetActorReference().AddToFaction(AidenMinutemenFaction)
		Aiden.GetActorReference().RemoveFromFaction(PlayerFaction)
		LoopingSpawnParent.GetRef().Disable()
		RegisterForRemoteEvent(Jammer.GetRef(), "OnUnload")
		RegisterForRemoteEvent(AidenCorpseEnabler.GetRef(), "OnUnload")
		RegisterForRemoteEvent(Jammer.GetActorReference(), "OnLocationChange")
	elseif(auiStageID == iStage_QuestComplete)
		MMC04.Start()
		MMC06.Start()		
		
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction


Bool Function AreMinutemenInRange()
	ObjectReference[] kMinutemen = PlayerRef.FindAllReferencesWithKeyword(AidenMinutemanKeyword, 3000.0)
	
	int iFoundMinutemen = kMinutemen.Length
	
	; Exclude those responding to the flares
	int i = 0
	while(i < kMinutemen.Length)
		if((kMinutemen[i] as Actor).IsDead())
			iFoundMinutemen -= 1
		else
			int j = 0
			while(j < Responders.Length)
				if(Responders[j].GetRef() == kMinutemen[i])
					iFoundMinutemen -= 1
				endif
				
				j += 1
			endWhile
		endif
		
		i += 1
	endWhile
		
	if(iFoundMinutemen > 1) ; Aiden counts as 1		
		return true
	endif
	
	return false
EndFunction


Function KnockoutAiden()
	Actor AidenRef = Aiden.GetActorReference()
	AidenRef.Disable(false)
	AidenCorpseEnabler.GetRef().Enable(false)
	;/ Not using below as it looks wonky from the sitting position, but we can use it in the future for knock-out code
	AidenRef.SetValue(Paralysis, 1.0)
	AidenRef.SetNotShowOnStealthMeter(True)
	AidenRef.SetUnconscious(True)
	If (AidenRef.GetValue(LeftMobilityCondition) < 1 && AidenRef.GetValue(RightMobilityCondition) < 1)
		If (Utility.RandomInt(0, 1))
			AidenRef.RestoreValue(LeftMobilityCondition, 15 - AidenRef.GetValue(LeftMobilityCondition))
		Else
			AidenRef.RestoreValue(RightMobilityCondition, 15 - AidenRef.GetValue(RightMobilityCondition))
		EndIf
		AidenRef.AttemptAnimationSetSwitch()
	EndIf
	
	Jammer.GetRef().PushActorAway(AidenRef, 0.1)
	/;
EndFunction