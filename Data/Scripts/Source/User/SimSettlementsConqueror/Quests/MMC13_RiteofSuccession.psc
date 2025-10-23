Scriptname SimSettlementsConqueror:Quests:MMC13_RiteofSuccession extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions

int iTimerID_StartAttacks = 100 Const
int iTimerID_EnableSharpshooters = 101 Const
int iTimerID_EnableRadiomen = 102 Const
int iTimerID_SendWave = 103 Const
int iTimerID_QuestStartupComplete = 104 Const
int iTimerID_CheckForDead = 105 Const

Float fTimerLength_WaveFrequency = 30.0 Const
Int iMaxSimultaneous = 15 Const

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare[] Property ReinforcementQuests Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC11_SolicitingSaugus Property MMC11 Auto Const Mandatory
	SimSettlementsConqueror:Quests:MMC12_IntoTheDepths Property MMC12 Auto Const Mandatory
	Quest Property MMC14 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Bedlam Auto Const Mandatory
	ReferenceAlias Property Bellows Auto Const Mandatory
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property Willie Auto Const Mandatory
	ReferenceAlias Property Louis Auto Const Mandatory
	ReferenceAlias Property WillieHomeRef Auto Const Mandatory
	
	ReferenceAlias[] Property SharpShooters_Dunwich Auto Const Mandatory
	ReferenceAlias[] Property SharpShooters_Saugus Auto Const Mandatory
	ReferenceAlias[] Property Radiomen_Dunwich Auto Const Mandatory
	ReferenceAlias[] Property Radiomen_Saugus Auto Const Mandatory
	ReferenceAlias[] Property SpawnPoints_Dunwich Auto Const Mandatory
	ReferenceAlias[] Property SpawnPoints_Saugus Auto Const Mandatory
	
	RefCollectionAlias Property Minutemen_Dunwich Auto Const Mandatory	
	RefCollectionAlias Property Minutemen_Saugus Auto Const Mandatory
	
	ReferenceAlias Property HolotapeAlias Auto Const Mandatory
	ReferenceAlias Property MeetingPoint_Dunwich Auto Const Mandatory
	ReferenceAlias Property MeetingPoint_Saugus Auto Const Mandatory
	ReferenceAlias Property MeetingPoint_PostBattle Auto Const Mandatory
	ReferenceAlias Property MeetingPoint_Mourning Auto Const Mandatory
	ReferenceAlias Property WillieHoldPoint_Dunwich Auto Const Mandatory
	ReferenceAlias Property WillieHoldPoint_Saugus Auto Const Mandatory
	
	ReferenceAlias Property DunwichSceneMarker_Jammer Auto Const Mandatory
	ReferenceAlias Property DunwichSceneMarker_Maul Auto Const Mandatory
	ReferenceAlias Property DunwichSceneMarker_Twin Auto Const Mandatory
	ReferenceAlias Property DunwichSceneMarker_Willie Auto Const Mandatory
	
	ReferenceAlias Property SaugusSceneMarker_Jammer Auto Const Mandatory
	ReferenceAlias Property SaugusSceneMarker_Maul Auto Const Mandatory
	ReferenceAlias Property SaugusSceneMarker_Twin Auto Const Mandatory
	ReferenceAlias Property SaugusSceneMarker_Willie Auto Const Mandatory
	
	ReferenceAlias Property DunwhichMapMarker Auto Const Mandatory
EndGroup

Group Assets
	ActorBase Property AidenMinutemanForm Auto Const Mandatory
	ActorBase Property AidenMinutemanDogForm Auto Const Mandatory
	Keyword Property LinkCustom1 Auto Const Mandatory
	{ Willie needs this for the combat override list }
	Keyword Property LinkCustom8 Auto Const Mandatory
	{ Using higher numbers since MMC11 and 12 are still running which will have links on the earlier keywords already }
	Keyword Property LinkCustom9 Auto Const Mandatory
	{ Using higher numbers since MMC11 and 12 are still running which will have links on the earlier keywords already }
	Scene Property MourningScene Auto Const Mandatory
	Scene Property PostBattleScene Auto Const Mandatory
	Scene Property GetToSaugusScene Auto Const Mandatory
	Ammo Property FlareAmmoForm Auto Const Mandatory
	Message Property UnlockMessage_Cultists Auto Const Mandatory
	Message Property UnlockMessage_Forged Auto Const Mandatory
	Form Property CultistBuildingPlan Auto Const Mandatory
	Form Property ForgedBuildingPlan Auto Const Mandatory
	Formlist Property Recreational2x2Plans Auto Const Mandatory
	Formlist Property DefaultRecreational2x2Plans Auto Const Mandatory
	MusicType Property CombatMusic Auto Const Mandatory
EndGroup

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_StartBattle = 10 autoReadOnly
int Property iStage_SharpshootersEnabled = 15 autoReadOnly
int Property iStage_SharpshootersDead = 20 autoReadOnly
int Property iStage_RadiomenEnabled = 25 autoReadOnly
int Property iStage_RadiomenDead = 30 autoReadOnly
int Property iStage_LieutenantDead = 40 autoReadOnly
int Property iStage_RemainingMinutemenDead = 50 autoReadOnly
int Property iStage_HolotapeFound = 55 autoReadOnly
int Property iStage_PostBattleSceneStart = 60 autoReadOnly
int Property iStage_TurnInHolotapes = 65 autoReadOnly
int Property iStage_PostBattleSceneFinished = 70 autoReadOnly
int Property iStage_TwinAtFinalMark = 75 autoReadOnly
int Property iStage_TwinConversationStart = 80 autoReadOnly
int Property iStage_TwinConversationComplete = 90 autoReadOnly
int Property iStage_QuestComplete = 100 autoReadOnly

; Objectives
int Property iObjective_DefendDunwich = 10 autoReadOnly
int Property iObjective_DefendSaugus = 11 autoReadOnly
int Property iObjective_KillSharpshooters = 30 autoReadOnly
int Property iObjective_KillRadiomen = 40 autoReadOnly
int Property iObjective_KillRemaining = 50 autoReadOnly
int Property iObjective_FindHolotape = 60 autoReadOnly
int Property iObjective_CheckWithJammer = 70 autoReadOnly
int Property iObjective_MeetBedlam = 80 autoReadOnly
int Property iObjective_MeetBellows = 81 autoReadOnly
int Property iObjective_SpeakToJammer = 90 autoReadOnly

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

bool bDefendingDunwich = true
Bool bRemoveDeadBlock = false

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


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_QuestStartupComplete)
		if(IsRunning())
			if( ! bDefendingDunwich)
				GetToSaugusScene.Start()
			endif
			
			MoveWillieIntoPosition()
		else
			StartTimer(2.0, iTimerID_QuestStartupComplete)
		endif
	elseif(aiTimerID == iTimerID_SendWave)
		TryToSendWave()
	elseif(aiTimerID == iTimerID_CheckForDead)
		CheckForMinutemenDead(abNavmeshCheck = GetStageDone(iStage_RadiomenDead))
	elseif(aiTimerID == iTimerID_StartAttacks)
		if(bDefendingDunwich)
			if(PlayerRef.GetDistance(DunwhichMapMarker.GetRef()) < 6000.0)
				SetStage(iStage_StartBattle)
			else
				RegisterForDistanceLessThanEvent(DunwhichMapMarker.GetRef(), PlayerRef, 6000.0)	
			endif
		else
			if(PlayerRef.GetDistance(DunwhichMapMarker.GetRef()) > 10000.0)
				SetStage(iStage_StartBattle)
			else
				RegisterForDistanceGreaterThanEvent(DunwhichMapMarker.GetRef(), PlayerRef, 10000.0)	
			endif
		endif
	elseif(aiTimerID == iTimerID_EnableSharpshooters)
		int i = 0
		if(bDefendingDunwich)
			while(i < SharpShooters_Dunwich.Length)
				SharpShooters_Dunwich[i].TryToEnable()
				RegisterForRemoteEvent(SharpShooters_Dunwich[i].GetActorRef(), "OnDeath")
				
				i += 1
			endWhile
		else
			while(i < SharpShooters_Saugus.Length)
				SharpShooters_Saugus[i].TryToEnable()
				RegisterForRemoteEvent(SharpShooters_Saugus[i].GetActorRef(), "OnDeath")
				
				i += 1
			endWhile
		endif
		
		SetStage(iStage_SharpshootersEnabled)
	elseif(aiTimerID == iTimerID_EnableRadiomen)		
		int i = 0
		if(bDefendingDunwich)
			while(i < Radiomen_Dunwich.Length)
				Radiomen_Dunwich[i].TryToEnable()
				RegisterForRemoteEvent(Radiomen_Dunwich[i].GetActorRef(), "OnDeath")
				
				i += 1
			endWhile
		else
			while(i < Radiomen_Saugus.Length)
				Radiomen_Saugus[i].TryToEnable()
				RegisterForRemoteEvent(Radiomen_Saugus[i].GetActorRef(), "OnDeath")
				
				i += 1
			endWhile
		endif
		
		SetStage(iStage_RadiomenEnabled)
	endif
EndEvent


Event OnLostLOS(ObjectReference akViewer, ObjectReference akTarget)
	MoveWillieIntoPosition()
	
	UnregisterForLOS(akViewer, akTarget)
EndEvent

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj2 == PlayerRef)
		SetStage(iStage_StartBattle)
	elseif(akObj1 == Bedlam.GetRef() || akObj1 == Bellows.GetRef())
		SetStage(iStage_TwinAtFinalMark)
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
EndEvent

Event OnDistanceGreaterThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	if(akObj2 == PlayerRef)
		SetStage(iStage_StartBattle)
	endif
	
	UnregisterForDistanceEvents(akObj1, akObj2)
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	CheckForMinutemenDead()
	
	if(akSender == Louis.GetActorRef())
		SetStage(iStage_LieutenantDead)
	elseif(GetStageDone(iStage_SharpshootersEnabled) && ! GetStageDone(iStage_SharpshootersDead))
		int i = 0
		Bool bAllDead = true
		
		if(bDefendingDunwich)
			while(i < SharpShooters_Dunwich.Length && bAllDead) 
				Actor thisActor = SharpShooters_Dunwich[i].GetActorRef()
				
				if(thisActor && ! thisActor.IsDead())
					bAllDead = false
				endif
				
				i += 1
			endWhile
		else
			while(i < SharpShooters_Saugus.Length)
				Actor thisActor = SharpShooters_Saugus[i].GetActorRef()
				
				if(thisActor && ! thisActor.IsDead())
					bAllDead = false
				endif
				
				i += 1
			endWhile
		endif
		
		if(bAllDead)
			SetStage(iStage_SharpshootersDead)
		endif
	elseif(GetStageDone(iStage_RadiomenEnabled) && ! GetStageDone(iStage_RadiomenDead))
		int i = 0
		Bool bAllDead = true
		
		if(bDefendingDunwich)
			while(i < Radiomen_Dunwich.Length && bAllDead) 
				if( ! Radiomen_Dunwich[i].GetActorRef().IsDead())
					bAllDead = false
				endif
				
				i += 1
			endWhile
		else
			while(i < Radiomen_Saugus.Length)
				if( ! Radiomen_Saugus[i].GetActorRef().IsDead())
					bAllDead = false
				endif
				
				i += 1
			endWhile
		endif
		
		if(bAllDead)
			SetStage(iStage_RadiomenDead)
		endif
	endif
EndEvent


Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	if(auiStageID == 5 && ReinforcementQuests.Find(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare) >= 0)
		Actor akShooter = (akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Shooter.GetActorReference()
		
		Utility.Wait(3.0) ; Give the reinforcements quest time to generate the NPCs
			
		if(GetStageDone(iStage_RemainingMinutemenDead))
			; Attack already ended - let's just disable these guys
			(akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements.DisableAll(false)
		else
			; Restock the radio man so they can keep calling for more reinforcements
			akShooter.AddItem(FlareAmmoForm)
			
			if(bDefendingDunwich)
				Minutemen_Dunwich.AddRefCollection((akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements)
				
				int i = 0
				while(i < Minutemen_Dunwich.GetCount())
					Actor thisMM = Minutemen_Dunwich.GetAt(i) as Actor
					
					if(thisMM && ! thisMM.IsDead())
						RegisterForRemoteEvent(thisMM, "OnDeath")
					endif
					
					i += 1
				endWhile
			else
				Minutemen_Saugus.AddRefCollection((akSender as SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare).Reinforcements)
				
				int i = 0
				while(i < Minutemen_Saugus.GetCount())
					Actor thisMM = Minutemen_Saugus.GetAt(i) as Actor
					
					if(thisMM && ! thisMM.IsDead())
						RegisterForRemoteEvent(thisMM, "OnDeath")
					endif
					
					i += 1
				endWhile
			endif
		endif
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(GetStageDone(iStage_QuestComplete) && ! MeetingPoint_Dunwich.GetRef().Is3dLoaded() && ! MeetingPoint_Saugus.GetRef().Is3dLoaded())
		; TODO - "Ressurect" all members of the surviving gang
		Jammer.GetActorRef().SwitchToPowerArmor(None)
		MMC12.JammersPowerArmor.GetRef().MoveTo(RaidGangManager.MainOutpost, -500.0, 500.0)
		Jammer.GetActorRef().MoveTo(RaidGangManager.MainOutpost)
		Maul.GetActorRef().MoveTo(RaidGangManager.MainOutpost)
		RegisterForRemoteEvent(MMC12.JammersPowerArmor.GetRef(), "OnLoad")
		
		MMC11.Stop()
		MMC12.Stop()
	endif
EndEvent

Event ObjectReference.OnLoad(ObjectReference akSender)
	MMC12.JammersPowerArmor.GetRef().MoveToNearestNavmeshLocation()
	Stop()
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
	
	; Make sure we know which side we're defending
	if(MMC12.GetStageDone(110))
		bDefendingDunwich = false
	endif
	
		
	if(bSimpleSwap) 
		; Player changed the SimpleObjective setting, so we need to swap all of the objectives
		; SetObjectiveDisplayed false on all hard and simple objectives, the checks after this block will turn on the appropriate ones
	endif
	
	if(iLastStageSet == iStage_QuestStarted)
		if(bDefendingDunwich)
			SetObjectiveDisplayed(iObjective_DefendDunwich)
		else
			SetObjectiveDisplayed(iObjective_DefendSaugus)
		endif
	elseif(iLastStageSet == iStage_SharpshootersEnabled)
		SetObjectiveDisplayed(iObjective_KillSharpshooters)
	elseif(iLastStageSet == iStage_SharpshootersDead)
		SetObjectiveCompleted(iObjective_KillSharpshooters)
	elseif(iLastStageSet == iStage_RadiomenEnabled)
		SetObjectiveDisplayed(iObjective_KillRadiomen)
	elseif(iLastStageSet == iStage_RadiomenDead)
		SetObjectiveCompleted(iObjective_KillRadiomen)
		SetObjectiveDisplayed(iObjective_KillRemaining)
	elseif(iLastStageSet == iStage_HolotapeFound)
		if(IsObjectiveDisplayed(iObjective_FindHolotape))
			SetObjectiveCompleted(iObjective_FindHolotape)
		endif
		
		if(GetStageDone(iStage_RemainingMinutemenDead))
			SetObjectiveDisplayed(iObjective_CheckWithJammer)
		endif
	elseif(iLastStageSet == iStage_RemainingMinutemenDead)
		SetObjectiveCompleted(iObjective_KillRemaining)
		
		if(GetStageDone(iStage_HolotapeFound))
			SetObjectiveDisplayed(iObjective_CheckWithJammer)
		else
			SetObjectiveDisplayed(iObjective_FindHolotape)
		endif
	elseif(iLastStageSet == iStage_PostBattleSceneStart)
		SetObjectiveCompleted(iObjective_CheckWithJammer)
	elseif(iLastStageSet == iStage_PostBattleSceneFinished)
		if(bDefendingDunwich)
			SetObjectiveDisplayed(iObjective_MeetBedlam)
		else
			SetObjectiveDisplayed(iObjective_MeetBellows)
		endif
	elseif(iLastStageSet == iStage_TwinConversationComplete)
		if(bDefendingDunwich)
			SetObjectiveCompleted(iObjective_MeetBedlam)
		else
			SetObjectiveCompleted(iObjective_MeetBellows)
		endif
		
		SetObjectiveDisplayed(iObjective_SpeakToJammer)
	elseif(iLastStageSet == iStage_QuestComplete)
		CompleteAllObjectives()
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		RegisterForRemoteEvent(Louis.GetActorRef(), "OnDeath")
		
		int i = 0
		while(i < ReinforcementQuests.Length)
			RegisterForRemoteEvent(ReinforcementQuests[i], "OnStageSet")
			
			i += 1
		endWhile
		
		Actor kWillieRef = Willie.GetActorRef()
		
		; TODO - Create new replacement actors for any of the dead members of the defending gang
		
		if(bDefendingDunwich)
			MeetingPoint_PostBattle.ForceRefTo(MeetingPoint_Dunwich.GetRef())
			MeetingPoint_Mourning.ForceRefTo(MeetingPoint_Saugus.GetRef())
			kWillieRef.SetLinkedRef(WillieHoldPoint_Dunwich.GetRef(), LinkCustom1)
			RaidGangManager.SetJammerTeammate()
			RaidGangManager.SetMaulTeammate()
			StartTimer(10.0, iTimerID_StartAttacks)
		else
			MeetingPoint_PostBattle.ForceRefTo(MeetingPoint_Saugus.GetRef())
			MeetingPoint_Mourning.ForceRefTo(MeetingPoint_Dunwich.GetRef())
			
			; Arrange for everyone to travel
			Jammer.GetRef().SetLinkedRef(MeetingPoint_Saugus.GetRef(), LinkCustom8)
			Maul.GetRef().SetLinkedRef(MeetingPoint_Saugus.GetRef(), LinkCustom8)
			kWillieRef.SetLinkedRef(WillieHoldPoint_Saugus.GetRef(), LinkCustom8)
			kWillieRef.SetLinkedRef(WillieHoldPoint_Saugus.GetRef(), LinkCustom1)
			StartTimer(50.0, iTimerID_StartAttacks)
		endif
		
		CombatMusic.Add()
		
		StartTimer(2.0, iTimerID_QuestStartupComplete)
	elseif(auiStageID == iStage_StartBattle)
		RaidGangManager.SetJammerTeammate()
		RaidGangManager.SetMaulTeammate()
		
		GetToSaugusScene.Stop()
		
		Jammer.GetRef().SetLinkedRef(None, LinkCustom8)
		Maul.GetRef().SetLinkedRef(None, LinkCustom8)
			
		TryToSendWave()		
		
		StartTimer(30.0, iTimerID_EnableSharpshooters)
	elseif(auiStageID == iStage_SharpshootersEnabled)
		TryToSendWave()
	elseif(auiStageID == iStage_SharpshootersDead)
		StartTimer(30.0, iTimerID_EnableRadiomen)
		CheckForMinutemenDead() ; Make sure the minutemen dead timer is running
	elseif(auiStageID == iStage_RadiomenEnabled)
		TryToSendWave()
	elseif(auiStageID == iStage_LieutenantDead)
		TryToSendWave()
	elseif(auiStageID == iStage_RemainingMinutemenDead)
		CombatMusic.Remove()
		MoveWillieIntoPosition()
		
		; Kill off everyone at the other site		
		if(bDefendingDunwich)
			Bedlam.GetActorRef().SetLinkedRef(DunwichSceneMarker_Twin.GetRef(), LinkCustom8)
			
			ObjectReference kMeetingPoint = MeetingPoint_Saugus.GetRef()
			Bellows.GetActorRef().MoveTo(kMeetingPoint)
			Bellows.GetActorRef().KillEssential()
			
			RefCollectionAlias BellowsGang = MMC11.BellowsGangAlias
			int i = 0
			while(i < BellowsGang.GetCount())
				Actor thisActor = BellowsGang.GetAt(i) as Actor
				
				thisActor.KillSilent()
				
				i += 1
			endWhile
			
			i = 0
			while(i < Minutemen_Saugus.GetCount())
				Actor thisActor = Minutemen_Saugus.GetAt(i) as Actor
				thisActor.MoveTo(kMeetingPoint, Utility.RandomInt(-500, 500) as Float, Utility.RandomInt(-500, 500) as Float)
				thisActor.KillSilent()
				
				i += 1
			endWhile
		else
			Bellows.GetActorRef().SetLinkedRef(SaugusSceneMarker_Twin.GetRef(), LinkCustom8)
			
			ObjectReference kMeetingPoint = MeetingPoint_Dunwich.GetRef()
			Bedlam.GetActorRef().MoveTo(kMeetingPoint)
			Bedlam.GetActorRef().KillEssential()
			
			RefCollectionAlias BedlamsGang = MMC12.BedlamGangAlias
			int i = 0
			while(i < BedlamsGang.GetCount())
				Actor thisActor = BedlamsGang.GetAt(i) as Actor
				
				thisActor.KillSilent()
				
				i += 1
			endWhile
			
			i = 0
			while(i < Minutemen_Dunwich.GetCount())
				Actor thisActor = Minutemen_Dunwich.GetAt(i) as Actor
				thisActor.MoveTo(kMeetingPoint, Utility.RandomInt(-500, 500) as Float, Utility.RandomInt(-500, 500) as Float)
				thisActor.KillSilent()
				
				i += 1
			endWhile
		endif
		
		Willie.GetRef().SetLinkedRef(WillieHomeRef.GetRef(), LinkCustom9)
		
		if(bDefendingDunwich)
			Willie.GetRef().SetLinkedRef(DunwichSceneMarker_Willie.GetRef(), LinkCustom8)
			Jammer.GetRef().SetLinkedRef(DunwichSceneMarker_Jammer.GetRef(), LinkCustom8)
			Maul.GetRef().SetLinkedRef(DunwichSceneMarker_Maul.GetRef(), LinkCustom8)
		else
			Willie.GetRef().SetLinkedRef(SaugusSceneMarker_Willie.GetRef(), LinkCustom8)
			Jammer.GetRef().SetLinkedRef(SaugusSceneMarker_Jammer.GetRef(), LinkCustom8)
			Maul.GetRef().SetLinkedRef(SaugusSceneMarker_Maul.GetRef(), LinkCustom8)
		endif
		
		RaidGangManager.SetJammerTeammate(false)
		RaidGangManager.SetMaulTeammate(false)
		
		PostBattleScene.Start()
	elseif(auiStageID == iStage_PostBattleSceneStart)
		; Travel to other location
		ObjectReference kMeetingRef = MeetingPoint_Mourning.GetRef()
		
		if(bDefendingDunwich)
			Bedlam.GetRef().SetLinkedRef(kMeetingRef, LinkCustom8)
			RegisterForDistanceLessThanEvent(Bedlam.GetRef(), kMeetingRef, 400.0)
			
			Jammer.GetRef().SetLinkedRef(SaugusSceneMarker_Jammer.GetRef(), LinkCustom8)
			Maul.GetRef().SetLinkedRef(SaugusSceneMarker_Maul.GetRef(), LinkCustom8)
		else
			Bellows.GetRef().SetLinkedRef(kMeetingRef, LinkCustom8)
			RegisterForDistanceLessThanEvent(Bellows.GetRef(), kMeetingRef, 400.0)			
			
			Jammer.GetRef().SetLinkedRef(DunwichSceneMarker_Jammer.GetRef(), LinkCustom8)
			Maul.GetRef().SetLinkedRef(DunwichSceneMarker_Maul.GetRef(), LinkCustom8)
		endif
	elseif(auiStageID == iStage_TurnInHolotapes)
		PlayerRef.RemoveItem(MMC11.HolotapeAlias.GetRef(), akOtherContainer = Jammer.GetRef())
		PlayerRef.RemoveItem(HolotapeAlias.GetRef(), akOtherContainer = Jammer.GetRef())
	elseif(auiStageID == iStage_PostBattleSceneFinished)
		PostBattleScene.Stop()
		MourningScene.Start()		
		MoveWillieIntoPosition()
	elseif(auiStageID == iStage_TwinConversationComplete)
		if(Maul.GetRef().GetDistance(PlayerRef) > 750.0)
			MoveBehindPlayer(Maul.GetRef(), abMoveToNavmesh = true)
		endif
		
		Utility.Wait(0.5)
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		
		Bellows.GetRef().SetLinkedRef(None, LinkCustom8)
		Bedlam.GetRef().SetLinkedRef(None, LinkCustom8)
		
		if(bDefendingDunwich)
			DefaultRecreational2x2Plans.AddForm(CultistBuildingPlan)
			Recreational2x2Plans.AddForm(CultistBuildingPlan)
			UnlockMessage_Cultists.Show()
		else			
			DefaultRecreational2x2Plans.AddForm(ForgedBuildingPlan)
			Recreational2x2Plans.AddForm(ForgedBuildingPlan)
			UnlockMessage_Forged.Show()
		endif
	elseif(auiStageID == iStage_QuestComplete)
		CompleteQuest()
		
		Willie.GetRef().SetLinkedRef(None, LinkCustom1)
		Jammer.GetRef().SetLinkedRef(None, LinkCustom1)
		Maul.GetRef().SetLinkedRef(None, LinkCustom1)
		Jammer.GetRef().SetLinkedRef(None, LinkCustom8)
		Maul.GetRef().SetLinkedRef(None, LinkCustom8)
		MourningScene.Stop()
		RaidGangManager.ForceTravelHome.RemoveRef(Maul.GetRef()) ; Make sure they aren't in this or removing them from WorkshopNoPackages will cause problems with ForceTravelHome
		RaidGangManager.ForceTravelHome.RemoveRef(Jammer.GetRef()) ; Make sure they aren't in this or removing them from WorkshopNoPackages will cause problems with ForceTravelHome
		Jammer.GetActorRef().RemoveFromFaction(MMC12.WorkshopNoPackages)
		Maul.GetActorRef().RemoveFromFaction(MMC12.WorkshopNoPackages)
		
		RaidGangManager.SetJammerTeammate(false, abForceTravelHomeIfNotTeammate = true)
		RaidGangManager.SetMaulTeammate(false, abForceTravelHomeIfNotTeammate = true)
		
		RegisterForRemoteEvent(MeetingPoint_Dunwich.GetRef(), "OnUnload")
		RegisterForRemoteEvent(MeetingPoint_Saugus.GetRef(), "OnUnload")
		
		; Disable Minutemen spawns so they don't keep coming back
		MMC12.MinutemenInteriorEnableParent.TryToDisable()
		MMC12.MinutemenExteriorEnableParent.TryToDisable()
		
		MMC14.Start()
	endif
EndFunction


Function MoveWillieIntoPosition()
	Actor kWillieRef = Willie.GetActorRef()
	
	if(PlayerRef.HasDetectionLOS(kWillieRef))
		RegisterForDetectionLOSLost(PlayerRef, kWillieRef)
	else	
		if(GetStageDone(iStage_PostBattleSceneFinished))
			kWillieRef.MoveTo(WillieHomeRef.GetRef())
		elseif(GetStageDone(iStage_RemainingMinutemenDead))
			kWillieRef.MoveTo(MeetingPoint_PostBattle.GetRef())
		else
			if(bDefendingDunwich)
				kWillieRef.MoveTo(WillieHoldPoint_Dunwich.GetRef())
			else
				kWillieRef.MoveTo(WillieHoldPoint_Saugus.GetRef())
			endif
		endif
	endif
EndFunction



Function CheckForMinutemenDead(Bool abNavmeshCheck = false)
	RemoveDead(abNavmeshCheck)
	
	if(GetStageDone(iStage_LieutenantDead) && GetStageDone(iStage_RadiomenDead))
		if(bDefendingDunwich)
			if(Minutemen_Dunwich.GetCount() <= 1)
				SetStage(iStage_RemainingMinutemenDead)
			endif
		else
			if(Minutemen_Saugus.GetCount() <= 1)
				SetStage(iStage_RemainingMinutemenDead)
			endif
		endif
	endif
	
	if( ! GetStageDone(iStage_RemainingMinutemenDead))
		StartTimer(5.0, iTimerID_CheckForDead)
	endif
EndFunction


Function RemoveDead(Bool abNavmeshCheck = false)
	if(bRemoveDeadBlock)
		return
	endif
	
	bRemoveDeadBlock = true
	
	Actor kLouisRef = Louis.GetActorRef()
	int iCount = Minutemen_Dunwich.GetCount() - 1
	while(iCount >= 0)
		Actor thisActor = Minutemen_Dunwich.GetAt(iCount) as Actor
		
		if(thisActor.IsDead())
			if(thisActor != kLouisRef)
				Minutemen_Dunwich.RemoveRef(thisActor)
			endif
		elseif(abNavmeshCheck && ! PlayerRef.HasDetectionLOS(thisActor))
			; Let's ensure enemies don't end up under the world
			thisActor.MoveTo(SpawnPoints_Dunwich[Utility.RandomInt(0, SpawnPoints_Dunwich.Length - 1)].GetRef())
		endif
		
		iCount -= 1
	endWhile
	
	iCount = Minutemen_Saugus.GetCount() - 1
	while(iCount >= 0)
		Actor thisActor = Minutemen_Saugus.GetAt(iCount) as Actor
		
		if(thisActor.IsDead())
			if(thisActor != kLouisRef)
				Minutemen_Saugus.RemoveRef(thisActor)
			endif
		elseif(abNavmeshCheck && ! PlayerRef.HasDetectionLOS(thisActor))
			; Let's ensure enemies don't end up under the world
			thisActor.MoveTo(SpawnPoints_Saugus[Utility.RandomInt(0, SpawnPoints_Saugus.Length - 1)].GetRef())
		endif
		
		iCount -= 1
	endWhile
	
	bRemoveDeadBlock = false
EndFunction


Function TryToSendWave()
	if(iCurrentWave >= 3)
		Actor kLouisRef = Louis.GetActorRef()
		
		if( ! kLouisRef.IsDead() && ! PlayerRef.HasDetectionLOS(kLouisRef))
			if(bDefendingDunwich)			
				Minutemen_Dunwich.AddRef(kLouisRef)
				kLouisRef.MoveTo(SpawnPoints_Dunwich[0].GetRef())
			else
				Minutemen_Saugus.AddRef(kLouisRef)
				kLouisRef.MoveTo(SpawnPoints_Saugus[0].GetRef())
			endif		
		endif
	endif
	
	; Stop sending waves
	if(GetStageDone(iStage_RadiomenDead) && Louis.GetActorRef().IsDead())
		return
	endif
	
	RemoveDead()
	
	if(bDefendingDunwich)
		if(Minutemen_Dunwich.GetCount() < iMaxSimultaneous)
			SendWave(abSendToDunwich = true)
		endif
		
		; Only send wave to other location if the player is killing enemies there (or if they have both locations loaded due to settings - either way, only send a small number at a time)
		if(Minutemen_Saugus.GetCount() < 5)
			SendWave(abSendToDunwich = false)
		endif
	else
		if(Minutemen_Saugus.GetCount() < iMaxSimultaneous)
			SendWave(abSendToDunwich = false)
		endif
		
		; Only send wave to other location if the player is killing enemies there (or if they have both locations loaded due to settings - either way, only send a small number at a time)
		if(Minutemen_Dunwich.GetCount() < 5)
			SendWave(abSendToDunwich = true)
		endif
	endif
	
	StartTimer(fTimerLength_WaveFrequency, iTimerID_SendWave)
EndFunction

Int iCurrentWave = 0
Int iLastIndex = -1
Function SendWave(Bool abSendToDunwich)
	ObjectReference kSpawnPoint = None
	iCurrentWave += 1
	iLastIndex += 1
	if(abSendToDunwich)
		if(iLastIndex >= SpawnPoints_Dunwich.Length)
			iLastIndex = 0
		endif
		
		kSpawnPoint = SpawnPoints_Dunwich[iLastIndex].GetRef()
	else
		if(iLastIndex >= SpawnPoints_Saugus.Length)
			iLastIndex = 0
		endif
		
		kSpawnPoint = SpawnPoints_Saugus[iLastIndex].GetRef()
	endif
	
	int i = 0
	int iCount = Utility.RandomInt(5, 8)
	ObjectReference[] SpawnedMM = new ObjectReference[0]
	while(i < iCount)
		ObjectReference thisActor = kSpawnPoint.PlaceAtMe(AidenMinutemanForm, abInitiallyDisabled = true)
		if(thisActor)
			SpawnedMM.Add(thisActor)
		endif
		
		i += 1
	endWhile
	
	if(Utility.RandomInt(0,1) == 0)
		ObjectReference thisActor = kSpawnPoint.PlaceAtMe(AidenMinutemanDogForm, abInitiallyDisabled = true)
		if(thisActor)
			SpawnedMM.Add(thisActor)
		endif
	endif
	
	if(abSendToDunwich)
		Minutemen_Dunwich.AddArray(SpawnedMM)
		Minutemen_Dunwich.EnableAll(false)
		Minutemen_Dunwich.EvaluateAll()
	else
		Minutemen_Saugus.AddArray(SpawnedMM)
		Minutemen_Saugus.EnableAll(false)
		Minutemen_Saugus.EvaluateAll()
	endif
EndFunction