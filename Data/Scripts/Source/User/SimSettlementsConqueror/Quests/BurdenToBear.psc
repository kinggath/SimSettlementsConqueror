Scriptname SimSettlementsConqueror:Quests:BurdenToBear extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare[] Property ReinforcementQuests Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property YaoGuai Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property MaulStartPoint Auto Const Mandatory
	ReferenceAlias Property OpheliaWaitAt Auto Const Mandatory
	ReferenceAlias Property OpheliaPathFinish Auto Const Mandatory
	ReferenceAlias Property MaulPathFinish Auto Const Mandatory
	ReferenceAlias Property BloodMarker01 Auto Const Mandatory
	ReferenceAlias Property BloodMarker02 Auto Const Mandatory
	ReferenceAlias Property CommentMarker03 Auto Const Mandatory
	ReferenceAlias Property RadioMan Auto Const Mandatory
	
	RefCollectionAlias Property MinutemenSquad Auto Const Mandatory
	ReferenceAlias Property MainOutpost Auto Const Mandatory
EndGroup

Group Assets
	Scene Property OpheliaInvestigateScene Auto Const Mandatory
	Scene Property FoundMaulScene Auto Const Mandatory
	Scene Property StartAttackScene Auto Const Mandatory
	Scene Property FightFinishedScene Auto Const Mandatory
	Scene Property FightFinishedKennelScene Auto Const Mandatory
	Scene Property FightFinishedNoKennelScene Auto Const Mandatory
	Scene Property FightFinishedFinalLineScene Auto Const Mandatory
	
	ActorBase Property AidenMinutemen Auto Const Mandatory
	SimSettlements:FactionUnitData Property WarBearUnit Auto Const Mandatory
	Ammo Property FlareAmmoForm Auto Const Mandatory
	Faction Property WorkshopNoPackages Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_OpheliaJammerConversationStarted = 10 autoReadOnly
int Property iStage_FirstObjective = 20 autoReadOnly
int Property iStage_MetOphelia = 30 autoReadOnly
int Property iStage_OpheliaStartedPath = 40 autoReadOnly
int Property iStage_OpheliaReachedSpot01 = 50 autoReadOnly
int Property iStage_OpheliaReachedSpot02 = 60 autoReadOnly
int Property iStage_OpheliaReachedSpot03 = 61 autoReadOnly
int Property iStage_MaulStartedPath = 70 autoReadOnly
int Property iStage_OpheliaEndedPath = 80 autoReadOnly
int Property iStage_MaulEndedPath = 90 autoReadOnly
int Property iStage_MinutemenStartedPath = 100 autoReadOnly
int Property iStage_OpheliaMaulConversation = 110 autoReadOnly
int Property iStage_OpheliaMaulTakeCover = 115 autoReadOnly
int Property iStage_MinutemenFinishedPath = 120 autoReadOnly
int Property iStage_AttackStarted = 130 autoReadOnly
int Property iStage_AttackFinished = 140 autoReadOnly
int Property iStage_OpheliaFinalConversationStarted = 150 autoReadOnly
int Property iStage_OpheliaFinalConversationFinished = 160 autoReadOnly
int Property iStage_QuestComplete = 170 autoReadOnly

; Objectives
int Property iObjective_MeetOphelia = 10 autoReadOnly
int Property iObjective_TravelWithOphelia = 20 autoReadOnly
int Property iObjective_GetToCover = 30 autoReadOnly
int Property iObjective_TakeOutMinutemen = 40 autoReadOnly
int Property iObjective_CheckWithOphelia = 50 autoReadOnly

int iAction_MakeOpheliaAndMaulTeammates = 22

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false


Bool Property bMainBaseHasKennel = false Auto Hidden Conditional


; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	int i = 0
	while(i < ReinforcementQuests.Length)
		RegisterForRemoteEvent(ReinforcementQuests[i], "OnStageSet")
		
		i += 1
	endWhile
	
	RegisterForRemoteEvent(FoundMaulScene, "OnAction")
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
	if(GetStageDone(iStage_OpheliaFinalConversationFinished))
		WorkshopScript kMainOutpost = MainOutpost.GetRef() as WorkshopScript
		WorkshopNPCScript kBestFriendRef = YaoGuai.GetActorReference() as WorkshopNPCScript
		Actor kMaulRef = Maul.GetActorReference()
		
		Ophelia.GetRef().MoveTo(kMainOutpost)
		kMaulRef.MoveTo(kMainOutpost)
		
		if(bMainBaseHasKennel)
			OutpostManager.AddActorToOutpost(kBestFriendRef, kMainOutpost)
			kBestFriendRef.MoveTo(kMainOutpost)
			ObjectReference[] kMaulAssignments = kMainOutpost.GetWorkshopOwnedObjects(kMaulRef)
			int i = 0
			while(i < kMaulAssignments.Length)
				if(kMaulAssignments[i] as SimSettlements:SimPlot)
					kBestFriendRef.SetLinkedRef(kMaulAssignments[i], RaidGangManager.WorkshopLinkGuard)
				endif
				
				i += 1
			endWhile
			
			kBestFriendRef.AddToFaction(RaidGangManager.PlayerGangFaction)
			SoldierManager.RegisterAsSpecialUnit(kBestFriendRef, WarBearUnit, kMainOutpost)
		else
			kBestFriendRef.Disable()
			
			SoldierManager.TryToRecruitSpecialUnit(RaidGangManager.SS_RaiderGangControlData, WarBearUnit, kMainOutpost)
		endif
		
		SetStage(iStage_QuestComplete)
	else
		Actor kOphelia = Ophelia.GetActorReference()
		kOphelia.MoveTo(OpheliaWaitAt.GetRef())
		UnregisterForRemoteEvent(kOphelia, "OnUnload")
	endif
EndEvent


Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	if(auiStageID == 6 && ReinforcementQuests.Find(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare) >= 0)
		Actor akShooter = (akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Shooter.GetActorReference()
		
		if(akShooter == RadioMan.GetActorReference())
			Utility.Wait(3.0) ; Give the reinforcements quest time to generate the NPCs
			
			if(GetStageDone(iStage_AttackFinished))
				; Attack already ended - let's just disable these guys
				(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements.DisableAll(false)
			else
				MinutemenSquad.AddRefCollection((akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements)
				
				; Restock the radio man so they can keep calling for more reinforcements
				akShooter.AddItem(FlareAmmoForm)
				
				int i = 0
				while(i < MinutemenSquad.GetCount())
					Actor thisMM = MinutemenSquad.GetAt(i) as Actor
					
					if(thisMM && ! thisMM.IsDead())
						RegisterForRemoteEvent(thisMM, "OnDeath")
					endif
					
					i += 1
				endWhile
			endif
		endif
	endif
EndEvent



Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	ObjectReference kBloodMarker01 = BloodMarker01.GetRef()
	ObjectReference kBloodMarker02 = BloodMarker02.GetRef()
	ObjectReference kCommentMarker03 = CommentMarker03.GetRef()
	ObjectReference kOpheliaPathFinish = OpheliaPathFinish.GetRef()
	ObjectReference kMaulPathFinish = MaulPathFinish.GetRef()
	ObjectReference kRadioMan = RadioMan.GetRef()
	
	if(akObj1 == kBloodMarker01 || akObj2 == kBloodMarker01)
		SetStage(iStage_OpheliaReachedSpot01)
	elseif(akObj1 == kBloodMarker02 || akObj2 == kBloodMarker02)
		SetStage(iStage_OpheliaReachedSpot01) ; Make sure this is passed as well to avoid Ophelia's scene getting stuck
		SetStage(iStage_OpheliaReachedSpot02) 
	elseif(akObj1 == kCommentMarker03 || akObj2 == kCommentMarker03)
		SetStage(iStage_OpheliaReachedSpot01) ; Make sure this is passed as well to avoid Ophelia's scene getting stuck
		SetStage(iStage_OpheliaReachedSpot02)
		SetStage(iStage_OpheliaReachedSpot03)
	elseif(akObj1 == kOpheliaPathFinish || akObj2 == kOpheliaPathFinish)
		SetStage(iStage_OpheliaEndedPath)
	elseif(akObj1 == kMaulPathFinish || akObj2 == kMaulPathFinish)
		SetStage(iStage_MaulEndedPath)
	elseif(akObj1 == kRadioMan || akObj2 == kRadioMan)
		SetStage(iStage_MinutemenFinishedPath)
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	CheckForMinutemenDead()
	
	UnregisterForRemoteEvent(akSender, "OnDeath")
EndEvent


Event Actor.OnCombatStateChanged(Actor akSender, Actor akTarget, int aeCombatState)
	if(GetStageDone(iStage_AttackFinished))
		; Watching for Ophelia and Maul to end up in combat before the final dialogue scene completes
		if( ! FightFinishedScene.IsPlaying() && ! FightFinishedKennelScene.IsPlaying() && ! FightFinishedNoKennelScene.IsPlaying() && ! FightFinishedFinalLineScene.IsPlaying() && ! FightFinishedFinalLineScene.IsActionComplete(7))
			FightFinishedScene.ForceStart()
		endif
	else
		if(MinutemenSquad.Find(akTarget) >= 0)
			SetStage(iStage_AttackStarted)
		endif
		
		if(GetStageDone(iStage_AttackStarted))
			UnregisterForRemoteEvent(akSender, "OnCombatStateChanged")
		endif
	endif
EndEvent


Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(akSender == FoundMaulScene && auiActionID == iAction_MakeOpheliaAndMaulTeammates)
		RaidGangManager.SetMaulTeammate(abAllowFavor = false)
		RaidGangManager.SetOpheliaTeammate(abAllowFavor = false)
		
		YaoGuai.GetActorReference().SetPlayerTeammate(true, false, true)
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
	
	if(iLastStageSet == iStage_FirstObjective)
		SetObjectiveDisplayed(iObjective_MeetOphelia, true)
	elseif(iLastStageSet == iStage_MetOphelia)
		SetObjectiveCompleted(iObjective_MeetOphelia)
	elseif(iLastStageSet == iStage_OpheliaStartedPath)
		SetObjectiveDisplayed(iObjective_TravelWithOphelia, true)
	elseif(iLastStageSet == iStage_OpheliaMaulConversation)
		SetObjectiveCompleted(iObjective_TravelWithOphelia)
	elseif(iLastStageSet == iStage_OpheliaMaulTakeCover)
		SetObjectiveDisplayed(iObjective_GetToCover, true)
	elseif(iLastStageSet == iStage_AttackStarted)
		SetObjectiveCompleted(iObjective_GetToCover)
		SetObjectiveDisplayed(iObjective_TakeOutMinutemen, true)
	elseif(iLastStageSet == iStage_AttackFinished)
		SetObjectiveCompleted(iObjective_TakeOutMinutemen)
		SetObjectiveDisplayed(iObjective_CheckWithOphelia, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		Actor kOphelia = Ophelia.GetActorReference()
		
		RegisterForRemoteEvent(kOphelia, "OnUnload")
		RegisterForDistanceLessThanEvent(BloodMarker01.GetRef(), kOphelia, 100.0)
		RegisterForDistanceLessThanEvent(BloodMarker02.GetRef(), kOphelia, 100.0)
		RegisterForDistanceLessThanEvent(CommentMarker03.GetRef(), kOphelia, 100.0)
		RegisterForDistanceLessThanEvent(OpheliaPathFinish.GetRef(), kOphelia, 300.0)		
	elseif(auiStageID == iStage_FirstObjective)
		EnableParent01.GetRef().Enable()
	elseif(auiStageID == iStage_OpheliaStartedPath)
		ObjectReference kMaulStartPoint = MaulStartPoint.GetRef()
		Actor kMaul = Maul.GetActorReference()
		Actor kBestFriendRef = YaoGuai.GetActorReference()
		
		RegisterForDistanceLessThanEvent(MaulPathFinish.GetRef(), kMaul, 300.0)
		
		kMaul.MoveTo(kMaulStartPoint)
		kBestFriendRef.MoveTo(kMaulStartPoint)
		kBestFriendRef.Enable()
		
		kMaul.EvaluatePackage()
		kBestFriendRef.EvaluatePackage()
		
		; Check for kennel for the sake of the final scene
		bMainBaseHasKennel = RaidGangManager.MainBaseHasBuildingPlan(RaidGangManager.iPlanType_Kennel)
	elseif(auiStageID == iStage_MaulEndedPath || auiStageID == iStage_OpheliaEndedPath)
		if( ! GetStageDone(iStage_OpheliaMaulConversation) && GetStageDone(iStage_MaulEndedPath) && GetStageDone(iStage_OpheliaEndedPath))
			; This should have started already from conditions in Ophelia's scene, but if not - we'll force it to start here
			OpheliaInvestigateScene.Stop()
			FoundMaulScene.Start()
		endif
	elseif(auiStageID == iStage_OpheliaMaulConversation)
		Utility.Wait(35.0)
		
		ObjectReference kSpawnPoint = MaulStartPoint.GetRef()
		
		Actor kRadioMan = RadioMan.GetActorReference()
		
		RegisterForRemoteEvent(kRadioMan, "OnDeath")
		
		MinutemenSquad.AddRef(kRadioMan)
		
		; Send minutemen in two squads
		int i = 0
		while(i < 5)
			Actor kMinuteman = kSpawnPoint.PlaceActorAtMe(AidenMinutemen, 2)
			
			MinutemenSquad.AddRef(kMinuteman)
			
			i += 1
		endWhile
		
		MinutemenSquad.EvaluateAll()
		
		Utility.Wait(4.0)
		
		; Second squad		
		i = 0
		while(i < 5)
			Actor kMinuteman = kSpawnPoint.PlaceActorAtMe(AidenMinutemen, 2)
		
			MinutemenSquad.AddRef(kMinuteman)
			
			i += 1
		endWhile
		
		kRadioMan.Enable()
		MinutemenSquad.EvaluateAll()
		
		i = 0
		while(i < MinutemenSquad.GetCount())
			Actor thisMM = MinutemenSquad.GetAt(i) as Actor
			
			RegisterForRemoteEvent(thisMM, "OnDeath")
			
			i += 1
		endWhile
		
		RegisterForDistanceLessThanEvent(kRadioMan, MaulPathFinish.GetRef(), 500.0)
		RegisterForRemoteEvent(Ophelia.GetActorReference(), "OnCombatStateChanged")
		RegisterForRemoteEvent(Maul.GetActorReference(), "OnCombatStateChanged")
		RegisterForRemoteEvent(YaoGuai.GetActorReference(), "OnCombatStateChanged")
	elseif((auiStageID == iStage_MinutemenFinishedPath || auiStageID == iStage_AttackStarted) && ! StartAttackScene.IsActionComplete(2))
		StartAttackScene.Start()
	elseif(auiStageID == iStage_AttackFinished)
		RaidGangManager.SetMaulTeammate(false)
		RaidGangManager.SetOpheliaTeammate(false)
		
		YaoGuai.GetActorReference().SetPlayerTeammate(false)
		
		FightFinishedScene.Start()
		
		RegisterForRemoteEvent(Maul.GetActorReference(), "OnCombatStateChanged")
		RegisterForRemoteEvent(Ophelia.GetActorReference(), "OnCombatStateChanged")
	elseif(auiStageID == iStage_OpheliaFinalConversationFinished)
		Maul.GetActorReference().RemoveFromFaction(WorkshopNoPackages)
		CompleteAllObjectives()
		CompleteQuest()
		
		RegisterForRemoteEvent(Ophelia.GetRef(), "OnUnload")
	elseif(auiStageID == iStage_QuestComplete)
		Stop()
	endif
EndFunction


Function CheckForMinutemenDead()
	bool bAllDead = true
	int i = 0
	int iDead = 0
	while(i < MinutemenSquad.GetCount())
		Actor thisActor = MinutemenSquad.GetAt(i) as Actor
		
		if(thisActor && ! thisActor.IsDead())
			bAllDead = false
		else
			iDead += 1
		endif
		
		i += 1
	endWhile
	
	if(bAllDead)
		SetStage(iStage_AttackFinished)
	endif
EndFunction