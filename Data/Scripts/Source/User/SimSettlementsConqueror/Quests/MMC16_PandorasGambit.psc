Scriptname SimSettlementsConqueror:Quests:MMC16_PandorasGambit extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions
import SimSettlementsConqueror:DataStructures


int iTimerID_QuestStartupComplete = 100 Const
Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	Keyword Property EventKeyword_LocalNPCGrabber Auto Const Mandatory
	SimSettlementsConqueror:LocalNPCGrabber[] Property LocalNPCGrabberQuests Auto Const Mandatory
	
	Quest Property MMC17 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property HoldingCellMarker Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property OpheliaHQMarker Auto Const Mandatory
	ReferenceAlias Property BlueShirtHQ Auto Const Mandatory
	ReferenceAlias Property BlueShirtHQMarker Auto Const Mandatory
	ReferenceAlias Property WPDesk Auto Const Mandatory
	
	ReferenceAlias Property McCloud Auto Const Mandatory
	ReferenceAlias Property Shelby Auto Const Mandatory
	ReferenceAlias Property Pandora Auto Const Mandatory
	
	ReferenceAlias Property MM2 Auto Const Mandatory
	ReferenceAlias Property MMEnforcer Auto Const Mandatory
	
	ReferenceAlias Property AmbushEnableMarker Auto Const Mandatory
	
	ReferenceAlias Property AmbushMarker_Jammer Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_Maul Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_McCloud Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_Pandora Auto Const Mandatory
	
	ReferenceAlias Property AmbushMarker_OpheliaNorthOrigin Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_PlayerNorthOrigin Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_ShelbyNorthOrigin Auto Const Mandatory
	
	ReferenceAlias Property AmbushMarker_OpheliaSouthOrigin Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_PlayerSouthOrigin Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_ShelbySouthOrigin Auto Const Mandatory
	
	ReferenceAlias Property AmbushMarker_OpheliaNorthDestination Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_PlayerNorthDestination Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_ShelbyNorthDestination Auto Const Mandatory
	
	ReferenceAlias Property AmbushMarker_OpheliaSouthDestination Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_PlayerSouthDestination Auto Const Mandatory
	ReferenceAlias Property AmbushMarker_ShelbySouthDestination Auto Const Mandatory
	
	ReferenceAlias Property AmbushMarker_PandoraAppearMarker Auto Const Mandatory
	
	ReferenceAlias Property FlareHelper01 Auto Const Mandatory
	ReferenceAlias Property FlareHelper02 Auto Const Mandatory
EndGroup

Group Assets
	DynamicSceneObject[] Property IntroSceneObjects Auto Const Mandatory
	Scene Property IntroSetupScene Auto Const Mandatory
	
	Form Property ConquerorWarPlannersDesk Auto Const Mandatory
	{ Need our specific model for the map }
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Keyword Property WorkshopLinkCenter Auto Const Mandatory
	
	Keyword Property FaceTarget03 Auto Const Mandatory
	Keyword Property LinkCustom03 Auto Const Mandatory
	Keyword Property AnimFlavorHandsUp Auto Const Mandatory
	
	Scene Property AmbushIntroScene Auto Const Mandatory
	
	Idle Property KillMcCloud Auto Const Mandatory
	Idle Property HitJammerWithPistol Auto Const Mandatory
	Idle Property SuplexFromBehind Auto Const Mandatory
	Weapon Property Pistol10MM Auto Const Mandatory
	
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	
	Sound Property StealthBoySound Auto Const Mandatory
	Spell Property TimeDilation Auto Const Mandatory
	Spell Property PandoraSpeedUp Auto Const Mandatory
	Spell Property SceneImmunity Auto Const Mandatory
	Perk Property ModFallingDamage Auto Const Mandatory
	Explosion Property BloodBugExplosion Auto Const Mandatory
	
	Activator Property FlareShooterForm Auto Const Mandatory
	MusicType Property DreadMusic Auto Const Mandatory
	MusicType Property StingerPandoraAppears Auto Const Mandatory
	MusicType Property PandoraCombatMusic Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_QuestRunning = 2 autoReadOnly
int Property iStage_OpheliaAtHQ = 3 autoReadOnly
int Property iStage_IntroObjectsPrepped = 4 autoReadOnly
int Property iStage_IntroStarted = 5 autoReadOnly
int Property iStage_IntroComplete = 10 autoReadOnly
int Property iStage_AreaLoadedPrestageComplete = 15 autoReadOnly
int Property iStage_TriggerFromNorth = 20 autoReadOnly
int Property iStage_TriggerFromSouth = 21 autoReadOnly
int Property iStage_AmbushSceneStarted = 25 autoReadOnly
int Property iStage_HandsUp = 26 autoReadOnly
int Property iStage_MovePlayer = 27 autoReadOnly
int Property iStage_HitJammer = 28 autoReadOnly
int Property iStage_PandoraAppears = 30 autoReadOnly
int Property iStage_PandoraKillStreakStart = 31 autoReadOnly
int Property iStage_RadiomanCallsIn = 32 autoReadOnly
int Property iStage_PandoraLeap = 33 autoReadOnly
int Property iStage_JammerKillsMM = 34 autoReadOnly
int Property iStage_PostAmbushSceneStart = 40 autoReadOnly
int Property iStage_FireFlares = 45 autoReadOnly
int Property iStage_PostAmbushSceneEnd = 50 autoReadOnly
int Property iStage_QuestComplete = 60 autoReadOnly

; Objectives
int Property iObjective_MeetOpheliaAtHQ = 10 autoReadOnly
int Property iObjective_TrackDownJammer = 20 autoReadOnly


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
	endif
EndEvent


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj1 == Ophelia.GetRef() && akObj2 == RaidGangManager.MainOutpost && ! GetStageDone(iStage_OpheliaAtHQ))
		SetStage(iStage_OpheliaAtHQ)
	elseif(akObj1 == PlayerRef && akObj2 == RaidGangManager.MainOutpost && ! GetStageDone(iStage_IntroObjectsPrepped))
		WorkshopScript MainOutpost = RaidGangManager.MainOutpost
		
		ObjectReference kDeskRef = Game.FindClosestReferenceOfTypeFromRef(ConquerorWarPlannersDesk, MainOutpost, 5000.0)
		
		if( ! kDeskRef)
			; None found, let's place one
			kDeskRef = MainOutpost.PlaceAtMe(ConquerorWarPlannersDesk, abInitiallyDisabled = true)
			kDeskRef.SetLinkedRef(MainOutpost, WorkshopItemKeyword)
			
			; Try and find a large area we can work from
			ObjectReference kCenterPoint = MainOutpost.GetLinkedRef(WorkshopLinkCenter)
			if( ! kCenterPoint)
				kCenterPoint = MainOutpost
			endif
			
			Float[] fNewPosition = kCenterPoint.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
			
			if(fNewPosition.Length == 3)
				kDeskRef.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
			else
				kDeskRef.MoveToNearestNavmeshLocation()
			endif
			
			kDeskRef.Enable(false)			
		endif
		
		WPDesk.ForceRefTo(kDeskRef)
		StageDynamicScene(IntroSceneObjects[0].RefAlias.GetRef(), IntroSceneObjects, afSafePositionRadius = 0)
		SetStage(iStage_IntroObjectsPrepped)
	elseif(akObj1 == AmbushMarker_PandoraAppearMarker.GetRef())
		if( ! GetStageDone(iStage_AreaLoadedPrestageComplete))
			ObjectReference kMcCloudRef = McCloud.GetRef()
			kMcCloudRef.Disable()
			kMcCloudRef.MoveTo(AmbushMarker_McCloud.GetRef())
			
			ObjectReference kPandoraRef = Pandora.GetRef()
			kPandoraRef.Disable()
			kPandoraRef.MoveTo(AmbushMarker_Pandora.GetRef())
			
			Jammer.GetRef().MoveTo(AmbushMarker_Jammer.GetRef())
			Maul.GetRef().MoveTo(AmbushMarker_Maul.GetRef())
			
			KillNonMinutemenEnemies(akObj1)
			SetStage(iStage_AreaLoadedPrestageComplete)
		endif
	elseif(akObj1 == RaidGangManager.MainOutpost)
		if( ! GetStageDone(iStage_QuestComplete))
			SetStage(iStage_QuestComplete)
		endif
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
endEvent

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
	
	if(iLastStageSet == iStage_QuestRunning)
		SetObjectiveDisplayed(iObjective_MeetOpheliaAtHQ)
	elseif(iLastStageSet == iStage_IntroComplete)
		SetObjectiveCompleted(iObjective_MeetOpheliaAtHQ)
		SetObjectiveDisplayed(iObjective_TrackDownJammer)
	elseif(iLastStageSet == iStage_QuestComplete)
		CompleteAllObjectives()
	endif
EndFunction

InputEnableLayer PlayerControls

Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		StartTimer(2.0, iTimerID_QuestStartupComplete)
		RegisterForDistanceLessThanEvent(PlayerRef, RaidGangManager.MainOutpost, 5000.0)
		RegisterForDistanceLessThanEvent(Ophelia.GetRef(), RaidGangManager.MainOutpost, 3000.0)
	elseif(auiStageID == iStage_QuestRunning)		
		ObjectReference kHoldingCellRef = HoldingCellMarker.GetRef()
		Jammer.GetRef().MoveTo(kHoldingCellRef)
		Maul.GetRef().MoveTo(kHoldingCellRef)
	elseif(auiStageID == iStage_IntroObjectsPrepped)
		IntroSetupScene.Start()
		BlueShirtHQ.GetRef().MoveTo(BlueShirtHQMarker.GetRef())
		Ophelia.GetRef().MoveTo(OpheliaHQMarker.GetRef())
	elseif(auiStageID == iStage_IntroStarted)
		
	elseif(auiStageID == iStage_IntroComplete)
		RegisterForDistanceLessThanEvent(AmbushMarker_PandoraAppearMarker.GetRef(), PlayerRef, 4000.0)
	elseif(auiStageID == iStage_AreaLoadedPrestageComplete)
		if(GetStageDone(iStage_TriggerFromNorth) || GetStageDone(iStage_TriggerFromSouth))
			SetStage(iStage_AmbushSceneStarted)
		endif
	elseif(auiStageID == iStage_TriggerFromNorth && ! GetStageDone(iStage_TriggerFromSouth))
		; Fade to black
		Game.FadeOutGame(true, true, 0.0, 0.25, true)
		
		; Disable player controls
		PlayerControls = InputEnableLayer.Create()
		PlayerControls.DisablePlayerControls(abMovement = true, abFighting = false, abCamSwitch = true, abLooking = true, abSneaking = true, abMenu = true, abActivate = true, abJournalTabs = true, abVATS = true, abFavorites = true, abRunning = true)
		
		
		; Link Jammer and Maul with FaceTarget03 to the south markers
		Jammer.GetRef().SetLinkedRef(AmbushMarker_OpheliaSouthOrigin.GetRef(), FaceTarget03)
		Maul.GetRef().SetLinkedRef(AmbushMarker_OpheliaSouthOrigin.GetRef(), FaceTarget03)
		
		; Move Player, Ophelia, and Shelby to north markers
		PlayerRef.TranslateToRef(AmbushMarker_PlayerNorthOrigin.GetRef(), 1000.0)
		Ophelia.GetRef().MoveTo(AmbushMarker_OpheliaNorthOrigin.GetRef())
		Shelby.GetRef().MoveTo(AmbushMarker_ShelbyNorthOrigin.GetRef())
		
		PlayerRef.SetLinkedRef(AmbushMarker_PlayerNorthDestination.GetRef(), LinkCustom03)
		Ophelia.GetRef().SetLinkedRef(AmbushMarker_OpheliaNorthDestination.GetRef(), LinkCustom03)
		Shelby.GetRef().SetLinkedRef(AmbushMarker_ShelbyNorthDestination.GetRef(), LinkCustom03)		
		
		if(GetStageDone(iStage_AreaLoadedPrestageComplete))
			SetStage(iStage_AmbushSceneStarted)
		endif
	elseif(auiStageID == iStage_TriggerFromSouth && ! GetStageDone(iStage_TriggerFromNorth))
		; Fade to black
		Game.FadeOutGame(true, true, 0.0, 0.25, true)
		
		DreadMusic.Add()
		
		; Disable player controls
		PlayerControls = InputEnableLayer.Create()
		PlayerControls.DisablePlayerControls(abMovement = true, abFighting = false, abCamSwitch = true, abLooking = true, abSneaking = true, abMenu = true, abActivate = true, abJournalTabs = true, abVATS = true, abFavorites = true, abRunning = true)
		
		; Link Jammer and Maul with LinkCustom03 to the north markers
		Jammer.GetRef().SetLinkedRef(AmbushMarker_OpheliaNorthOrigin.GetRef(), FaceTarget03)
		Maul.GetRef().SetLinkedRef(AmbushMarker_OpheliaNorthOrigin.GetRef(), FaceTarget03)
		
		; Move Player, Ophelia, and Shelby to south markers
		PlayerRef.TranslateToRef(AmbushMarker_PlayerSouthOrigin.GetRef(), 1000.0)
		Ophelia.GetRef().MoveTo(AmbushMarker_OpheliaSouthOrigin.GetRef())
		Shelby.GetRef().MoveTo(AmbushMarker_ShelbySouthOrigin.GetRef())
		
		PlayerRef.SetLinkedRef(AmbushMarker_PlayerSouthDestination.GetRef(), LinkCustom03)
		Ophelia.GetRef().SetLinkedRef(AmbushMarker_OpheliaSouthDestination.GetRef(), LinkCustom03)
		Shelby.GetRef().SetLinkedRef(AmbushMarker_ShelbySouthDestination.GetRef(), LinkCustom03)	
		
		if(GetStageDone(iStage_AreaLoadedPrestageComplete))
			SetStage(iStage_AmbushSceneStarted)
		endif
	elseif(auiStageID == iStage_AmbushSceneStarted)
		McCloud.TryToEnable()
		AmbushEnableMarker.TryToEnable()
		Shelby.TryToEnable()
		
		Game.ForceThirdPerson()
		Game.SetPlayerAIDriven(true)
		
		Game.FadeOutGame(false, true, 0.25, 0.5)
		
		AmbushIntroScene.Start()
	elseif(auiStageID == iStage_HandsUp)
		Jammer.GetActorRef().changeAnimFlavor(AnimFlavorHandsUp)
		Jammer.GetActorRef().EvaluatePackage()
		Ophelia.GetActorRef().changeAnimFlavor(AnimFlavorHandsUp)
		Ophelia.GetActorRef().EvaluatePackage()
		Maul.GetActorRef().changeAnimFlavor(AnimFlavorHandsUp)
		Maul.GetActorRef().EvaluatePackage()
		PlayerControls.DisablePlayerControls(abFighting = true)
		PlayerRef.changeAnimFlavor(AnimFlavorHandsUp)
		PlayerRef.EvaluatePackage()
	elseif(auiStageID == iStage_MovePlayer)
		PlayerRef.TranslateToRef(PlayerRef.GetLinkedRef(LinkCustom03), 400.0)
	elseif(auiStageID == iStage_HitJammer)
		MMEnforcer.GetActorRef().EquipItem(Pistol10MM, abPreventRemoval = true)
		MMEnforcer.GetActorRef().DrawWeapon()
		MMEnforcer.GetActorRef().PlayIdleWithTarget(HitJammerWithPistol, Jammer.GetActorRef())
	elseif(auiStageID == iStage_PandoraAppears)
		Pandora.TryToEnable()
		StealthBoySound.Play(AmbushMarker_PandoraAppearMarker.GetRef())
		
		
		Jammer.GetActorRef().ChangeAnimFlavor(None)
		Ophelia.GetActorRef().ChangeAnimFlavor(None)
		Maul.GetActorRef().ChangeAnimFlavor(None)
		PlayerRef.ChangeAnimFlavor(None)
		Utility.Wait(0.5)
		StingerPandoraAppears.Add()
		Utility.Wait(1.0)
		
		Pandora.GetActorRef().DrawWeapon()
		Pandora.GetActorRef().PlayIdleWithTarget(KillMcCloud, McCloud.GetActorRef())
		Utility.Wait(0.75)
		McCloud.GetActorRef().PlaceAtNode("Chest", BloodBugExplosion)
	elseif(auiStageID == iStage_PandoraKillStreakStart)
		PandoraSpeedUp.Cast(Pandora.GetActorRef())
		Pandora.GetActorRef().AddPerk(ModFallingDamage) ; This perk is required to reduce falling damage
		Pandora.GetActorRef().AddSpell(SceneImmunity)
		Pandora.GetActorRef().AddSpell(PandoraSpeedUp)
		TimeDilation.Cast(PlayerRef)
		ActorValue HealthAV = Game.GetHealthAV()
		Jammer.GetActorRef().SetValue(HealthAV, Jammer.GetActorRef().GetBaseValue(HealthAV))
		Jammer.GetActorRef().EvaluatePackage()
		
		Utility.Wait(0.5)
		StingerPandoraAppears.Remove()
		PandoraCombatMusic.Add()
	elseif(auiStageID == iStage_RadiomanCallsIn)
		Pandora.GetRef().MoveTo(AmbushMarker_PandoraAppearMarker.GetRef()) ; Move her close
	elseif(auiStageID == iStage_PandoraLeap)
		Pandora.GetRef().MoveTo(Pandora.GetRef(), afZOffset = 400.0)
		Utility.Wait(0.3)
		Pandora.GetRef().SplineTranslateToRef(MM2.GetRef(), 1.3, 300.0)
	elseif(auiStageID == iStage_JammerKillsMM)
		Utility.Wait(0.5)
		PlayerRef.DispelSpell(TimeDilation)
		Utility.Wait(3.0)
		Jammer.GetActorRef().PlayIdleWithTarget(SuplexFromBehind, MMEnforcer.GetActorRef())
		
		Pandora.GetActorRef().ResetHealthAndLimbs()
		Pandora.GetActorRef().EvaluatePackage()
		PandoraCombatMusic.Remove()
		DreadMusic.Remove()
		Utility.Wait(4.0)
		Pandora.GetActorRef().EvaluatePackage()
		Pandora.GetActorRef().StopCombat()
		PlayerControls.EnablePlayerControls()
		PlayerControls.Delete()
		Game.SetPlayerAIDriven(false)
		Game.StopDialogueCamera(abSwitchingTo1stP = true)
		Game.ForceFirstPerson()
	elseif(auiStageID == iStage_FireFlares)
		FlareHelper01.GetRef().PlaceAtMe(FlareShooterForm)
		Utility.Wait(1.5)
		FlareHelper02.GetRef().PlaceAtMe(FlareShooterForm)
	elseif(auiStageID == iStage_PostAmbushSceneEnd)
		Shelby.GetRef().SetLinkedRef(None, LinkCustom03)
		Ophelia.GetRef().SetLinkedRef(None, LinkCustom03)
		PlayerRef.SetLinkedRef(None, LinkCustom03)
		Jammer.GetRef().SetLinkedRef(None, FaceTarget03)
		Maul.GetRef().SetLinkedRef(None, FaceTarget03)
		
		CompleteQuest()
		
		RegisterForDistanceLessThanEvent(RaidGangManager.MainOutpost, PlayerRef, 4000.0)
	elseif(auiStageID == iStage_QuestComplete)		
		WorkshopScript MainOutpost = RaidGangManager.MainOutpost
			
		Ophelia.GetRef().MoveTo(MainOutpost)
		Jammer.GetRef().MoveTo(MainOutpost)
		Maul.GetRef().MoveTo(MainOutpost)
		
		RaidGangManager.PandoraAlias.ForceRefTo(Pandora.GetRef())
		RaidGangManager.SoldierManager.AddActorToOutpost(Pandora.GetActorRef(), MainOutpost)
		
		Pandora.GetRef().MoveTo(MainOutpost)
		
		MMC17.Start()
		
		Stop()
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