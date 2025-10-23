Scriptname SimSettlementsConqueror:Quests:MMC17_WheelsWithinWheels extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions
import SimSettlementsConqueror:DataStructures


int iTimerID_QuestStartupComplete = 100 Const
int iTimerID_DoubleCheckMinutemenDead = 101 Const

Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	Keyword Property EventKeyword_LocalNPCGrabber Auto Const Mandatory
	SimSettlementsConqueror:LocalNPCGrabber[] Property LocalNPCGrabberQuests Auto Const Mandatory
	
	Quest Property MMC18 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Pandora Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property MMPerimiterScout Auto Const Mandatory
	ReferenceAlias Property MMScout01 Auto Const Mandatory
	ReferenceAlias Property Cook Auto Const Mandatory
	ReferenceAlias Property ToiletKing Auto Const Mandatory
	ReferenceAlias Property Rook Auto Const Mandatory
	ReferenceAlias Property Skeezits Auto Const Mandatory
	RefCollectionAlias Property RedRocketMinutemen Auto Const Mandatory
	
	ReferenceAlias Property JammerIntroMarker Auto Const Mandatory
	ReferenceAlias Property PandoraIntroMarker Auto Const Mandatory
	ReferenceAlias Property OpheliaIntroMarker Auto Const Mandatory
	
	ReferenceAlias Property MinutemenEnableParent Auto Const Mandatory
	ReferenceAlias Property JammerMeetupMarker Auto Const Mandatory
	ReferenceAlias Property PandoraMeetupMarker Auto Const Mandatory
	
	ReferenceAlias Property JammerInterrogateMarker Auto Const Mandatory
	ReferenceAlias Property PandoraRRSceneMarker Auto Const Mandatory
	ReferenceAlias Property MMScout01RRSceneMarker Auto Const Mandatory
	
	ReferenceAlias Property TKEnableParent Auto Const Mandatory
	ReferenceAlias Property JammerTKSceneMarker Auto Const Mandatory
	ReferenceAlias Property PlayerTKSceneMarker Auto Const Mandatory
	ReferenceAlias Property PandoraTKSceneMarker Auto Const Mandatory
	ReferenceAlias Property CookTKSceneMarker Auto Const Mandatory
	ReferenceAlias Property ToiletKingTKSceneMarker Auto Const Mandatory
	ReferenceAlias Property RookTKSceneMarker Auto Const Mandatory
	ReferenceAlias Property SkeezitsTKSceneMarker Auto Const Mandatory
	
	ReferenceAlias Property CookHomePosition Auto Const Mandatory
EndGroup

Group Assets
	DynamicSceneObject[] Property IntroSceneObjects Auto Const Mandatory
	Keyword Property LinkCustom09 Auto Const Mandatory
	Quest Property WillieQuest01 Auto Const Mandatory
	Quest Property WillieQuest02 Auto Const Mandatory
	Quest Property WillieQuest03 Auto Const Mandatory
	Quest Property CookQuest Auto Const Mandatory
	Scene Property IntroSetupScene Auto Const Mandatory
	Scene Property MeetupScene Auto Const Mandatory
	Scene Property PostMinutemenDeadScene Auto Const Mandatory
	Scene Property TKScene Auto Const Mandatory
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	
	Projectile Property CapMineProjectile Auto Const Mandatory
	MusicType Property CombatMusic Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_QuestRunning = 2 autoReadOnly
int Property iStage_IntroStarted = 5 autoReadOnly
int Property iStage_IntroComplete = 10 autoReadOnly
int Property iStage_PlayerAtMeetingPoint = 20 autoReadOnly
int Property iStage_MeetupScene = 30 autoReadOnly
int Property iStage_ChaseScene = 40 autoReadOnly
int Property iStage_MinutemenKilled = 50 autoReadOnly
int Property iStage_JammerAtRRSceneMarker = 60 autoReadOnly
int Property iStage_RRScene = 70 autoReadOnly
int Property iStage_TeleportInPandora = 75 autoReadOnly
int Property iStage_ScoutExecuted = 76 autoReadOnly
int Property iStage_ContinuePostRRScene = 77 autoReadOnly
int Property iStage_PlayerAgrees = 80 autoReadOnly
int Property iStage_PlayerDeclines = 81 autoReadOnly
int Property iStage_JPWalkingScene = 85 autoReadOnly
int Property iStage_TKLoaded = 90 autoReadOnly
int Property iStage_TKScene = 100 autoReadOnly
int Property iStage_QuestComplete = 110 autoReadOnly

; Objectives
int Property iObjective_Meetup = 10 autoReadOnly
int Property iObjective_KillMinutemen = 20 autoReadOnly
int Property iObjective_SpeakToJammer = 30 autoReadOnly
int Property iObjective_MeetToiletKing = 40 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------
Event OnQuestInit()

EndEvent


Event OnStageSet(int auiStageID, int auiItemID)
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

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_QuestStartupComplete)
		if(IsRunning())
			SetStage(iStage_QuestRunning)
		else
			StartTimer(2.0, iTimerID_QuestStartupComplete)
		endif
	elseif(aiTimerID == iTimerID_DoubleCheckMinutemenDead)
		CheckForAllMinutemenDead()
	endif
EndEvent

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == JammerInterrogateMarker.GetRef())
		KillNonMinutemenEnemies(akObj1)
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
endEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == JammerMeetupMarker.GetRef())
		if(! GetStageDone(iStage_PlayerAtMeetingPoint))
			SetStage(iStage_PlayerAtMeetingPoint)
		endif
	elseif(akSender == ToiletKing.GetRef())
		SetStage(iStage_TKLoaded)
		
		ObjectReference[] CapMines = ToiletKing.GetRef().FindAllReferencesOfType(CapMineProjectile, 5000.0)
		
		int i = 0
		while(i < CapMines.Length)
			CapMines[i].Disable(false)
			
			i += 1
		endWhile
	elseif(akSender == RaidGangManager.MainOutpost)
		if(GetStageDone(iStage_PlayerDeclines) && ! GetStageDone(iStage_QuestComplete))
			SetStage(iStage_QuestComplete) ; Player skipped TK scene
		endif
		
		Jammer.GetRef().MoveTo(RaidGangManager.MainOutpost)
		Pandora.GetRef().MoveTo(RaidGangManager.MainOutpost)
		
		Cook.GetRef().MoveTo(CookHomePosition.GetRef())
		
		if( ! CookQuest.GetStageDone(40))
			Cook.GetRef().Disable()
		endif
		
		MMC18.Start()
		
		Stop()
	endif
EndEvent


Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	if(auiStageID == 6 && RaidGangManager.ReinforcementQuests.Find(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare) >= 0)
		RedRocketMinutemen.AddRefCollection((akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements)
	endif
EndEvent

Event OnLostLOS(ObjectReference akViewer, ObjectReference akTarget)
	if(akViewer == PlayerRef && akTarget == Jammer.GetRef())
		Jammer.GetRef().MoveTo(JammerIntroMarker.GetRef())
		UnregisterForLOS(akViewer, akTarget)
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
	
	if(iLastStageSet == iStage_IntroComplete)
		SetObjectiveDisplayed(iObjective_Meetup)
	elseif(iLastStageSet == iStage_MeetupScene)
		SetObjectiveCompleted(iObjective_Meetup)
	elseif(iLastStageSet == iStage_ChaseScene)
		SetObjectiveDisplayed(iObjective_KillMinutemen)
	elseif(iLastStageSet == iStage_MinutemenKilled)
		SetObjectiveCompleted(iObjective_KillMinutemen)
	elseif(iLastStageSet == iStage_JammerAtRRSceneMarker)
		SetObjectiveDisplayed(iObjective_SpeakToJammer)
	elseif(iLastStageSet == iStage_TeleportInPandora)
		SetObjectiveCompleted(iObjective_SpeakToJammer)
	elseif(iLastStageSet == iStage_PlayerAgrees)
		SetObjectiveDisplayed(iObjective_MeetToiletKing)
	elseif(iLastStageSet == iStage_QuestComplete)
		CompleteAllObjectives()
	endif
EndFunction

InputEnableLayer PlayerControls
Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		StartTimer(2.0, iTimerID_QuestStartupComplete)
	elseif(auiStageID == iStage_QuestRunning)
		; Silently fail willie side quests and TODO: prevent them from showing up on the bounty board now
		WillieQuest01.Stop()
		WillieQuest02.Stop()
		WillieQuest03.Stop()
		
		StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 400.0)
		
		IntroSetupScene.Start()
		RegisterForDetectionLOSLost(PlayerRef, Jammer.GetActorRef())
	elseif(auiStageID == iStage_IntroStarted)
		; Teleport Pandora and Ophelia into place
		Pandora.GetRef().MoveTo(PandoraIntroMarker.GetRef())
		Ophelia.GetRef().MoveTo(OpheliaIntroMarker.GetRef())
	elseif(auiStageID == iStage_IntroComplete)
		Game.StopDialogueCamera()
		RegisterForRemoteEvent(JammerMeetupMarker.GetRef(), "OnLoad")	
		RegisterForDistanceLessThanEvent(JammerInterrogateMarker.GetRef(), PlayerRef, 7500.0)
		MinutemenEnableParent.TryToEnable()
	elseif(auiStageID == iStage_PlayerAtMeetingPoint)
		; teleport Jammer/Pandora into place
		Jammer.GetRef().MoveTo(JammerMeetupMarker.GetRef())
		Pandora.GetRef().MoveTo(PandoraMeetupMarker.GetRef())
		MeetupScene.Start()
		
		MinutemenEnableParent.TryToEnable()
		ObjectReference[] kLinked = MinutemenEnableParent.GetRef().GetLinkedRefChildren(LinkCustom09)
		
		RedRocketMinutemen.AddArray(kLinked)
	elseif(auiStageID == iStage_MeetupScene)	
		; enable scouts
		MMPerimiterScout.TryToEnable()
		RedRocketMinutemen.AddRef(MMPerimiterScout.GetRef()) ; Add perimeter scout to kill monitor alias
		
		; Double-check to confirm we didn't miss any
		ObjectReference[] kLinked = MinutemenEnableParent.GetRef().GetLinkedRefChildren(LinkCustom09)
		RedRocketMinutemen.AddArray(kLinked)
		
		CheckForAllMinutemenDead() ; Start loop
		
		MMScout01.TryToEnable()
		
		int i = 0
		while(i < RaidGangManager.ReinforcementQuests.Length)
			RegisterForRemoteEvent(RaidGangManager.ReinforcementQuests[i], "OnStageSet")
			
			i += 1
		endWhile
	elseif(auiStageID == iStage_ChaseScene)
		CombatMusic.Add()
		Game.StopDialogueCamera()
		
		RaidGangManager.SetJammerTeammate()
	elseif(auiStageID == iStage_MinutemenKilled)
		CombatMusic.Remove()
		RaidGangManager.SetJammerTeammate(false, abForceTravelHomeIfNotTeammate = false)
		; All dead - start next scene
		PostMinutemenDeadScene.Start()
	elseif(auiStageID == iStage_TeleportInPandora)
		Pandora.GetRef().MoveTo(PandoraRRSceneMarker.GetRef())
		MMScout01.GetRef().MoveTo(MMScout01RRSceneMarker.GetRef())
		MMScout01.GetActorRef().SnapIntoInteraction(MMScout01RRSceneMarker.GetRef())
	elseif(auiStageID == iStage_ScoutExecuted)
		Utility.Wait(2.0) ; Scene timer is breaking our scene somehow - using this plus another stage as a hack
		SetStage(iStage_ContinuePostRRScene)
	elseif(auiStageID == iStage_PlayerAgrees || auiStageID == iStage_PlayerDeclines)
		Game.StopDialogueCamera()
		TKEnableParent.TryToEnable()
		ToiletKing.TryToEnable()
		Rook.TryToEnable()
		Skeezits.TryToEnable()		
		
		RegisterForRemoteEvent(ToiletKing.GetRef(), "OnLoad")
		
		if(auiStageID == iStage_PlayerDeclines)
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnLoad")
		endif
	elseif(auiStageID == iStage_TKLoaded)
		Game.FadeOutGame(true, true, 0.0, 0.0, true)
		
		PlayerControls = InputEnableLayer.Create()
		PlayerControls.DisablePlayerControls(abMovement = true, abFighting = true, abCamSwitch = true, abLooking = true, abSneaking = true, abMenu = true, abActivate = true, abJournalTabs = true, abVATS = true, abFavorites = true, abRunning = true) 
		
		PlayerRef.MoveTo(PlayerTKSceneMarker.GetRef())
		Pandora.GetRef().MoveTo(PandoraTKSceneMarker.GetRef())
		Jammer.GetRef().MoveTo(JammerTKSceneMarker.GetRef())
		
		ToiletKing.GetRef().MoveTo(ToiletKingTKSceneMarker.GetRef())
		Cook.TryToEnable()
		Cook.GetRef().MoveTo(CookTKSceneMarker.GetRef())
		Rook.GetRef().MoveTo(RookTKSceneMarker.GetRef())
		Skeezits.GetRef().MoveTo(SkeezitsTKSceneMarker.GetRef())
		
		Game.ForceThirdPerson()
		Game.SetPlayerAIDriven(true)
		TKScene.Start()
		Game.FadeOutGame(false, true, 0.25, 0.5)
	elseif(auiStageID == iStage_QuestComplete)
		Jammer.GetActorRef().EvaluatePackage()
		Pandora.GetActorRef().EvaluatePackage()
		
		PlayerControls.EnablePlayerControls()
		PlayerControls.Delete()
		Game.ForceFirstPerson()
		Game.SetPlayerAIDriven(false)
		
		if( ! GetStageDone(iStage_PlayerDeclines))
			RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnLoad")
		endif
		
		CompleteQuest()		
	endif
EndFunction



Function CheckForAllMinutemenDead()
	Bool bAllDead = true
	int iCount = RedRocketMinutemen.GetCount()
	if(iCount > 0)
		int i = 0
		while(i < iCount && bAllDead)
			Actor kActorRef = RedRocketMinutemen.GetAt(i) as Actor
			
			if( ! kActorRef.IsDead())
				RegisterForRemoteEvent(kActorRef, "OnDeath")
				
				bAllDead = false
			endif
			
			i += 1
		endWhile
		
		if(bAllDead)
			SetStage(iStage_MinutemenKilled)
		else
			StartTimer(10.0, iTimerID_DoubleCheckMinutemenDead)
		endif
	endif
EndFunction


Function KillNonMinutemenEnemies(ObjectReference akNearRef)
	int iCallerID = Utility.RandomInt(0, 1000000)
	if(EventKeyword_LocalNPCGrabber.SendStoryEventAndWait(akNearRef.GetCurrentLocation(), aiValue1 = iCallerID))	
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
				
				if( ! thisActor.IsDisabled() && ! thisActor.GetLeveledActorBase().IsUnique() && ! thisActor.IsInFaction(AidenMinutemenFaction) && thisActor != PlayerRef && thisActor.GetFactionReaction(PlayerRef) <= 1 && thisActor.GetDistance(akNearRef) < 5000.0)
					thisActor.KillSilent()
				endif
				
				i += 1
			endWhile
			
			; Finished with quest
			GrabberQuest.Stop()
		endif
	endif	
EndFunction