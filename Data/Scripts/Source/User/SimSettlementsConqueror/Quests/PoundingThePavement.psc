Scriptname SimSettlementsConqueror:Quests:PoundingThePavement extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:RecruitableRaidersManager Property RecruitableRaidersManager Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory	
	ReferenceAlias Property Maul Auto Const Mandatory
	ReferenceAlias Property HoldingCellMarker Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property DisableEnemy01 Auto Const Mandatory
	ReferenceAlias Property DisableEnemy02 Auto Const Mandatory
	ReferenceAlias[] Property Recruitables Auto Const Mandatory
	ReferenceAlias Property RecruitableLeader Auto Const Mandatory
	RefCollectionAlias Property PotentialRecruits Auto Const Mandatory
EndGroup


Group Assets
	Keyword Property EventKeyword_RecruitableRaiders Auto Const Mandatory ; TODO - Trigger several of these so we can mark them on the map to teach the player the mechanic
	
	Faction Property PlayerGangFaction Auto Const Mandatory
	ActorValue Property RecruitmentTypeAV Auto Const Mandatory
	GlobalVariable Property RecruitedCounter Auto Const Mandatory
	Keyword Property GangLinkKeyword Auto Const Mandatory
	Faction Property WorkshopNoPackages Auto Const Mandatory
	Outfit Property MaulOutfit Auto Const Mandatory
	Armor Property MaulHelmet Auto Const Mandatory
	Armor Property MaulBracers Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_IntroConvoStarted = 10 autoReadOnly
int Property iStage_FirstObjectiveReceived = 20 autoReadOnly
int Property iStage_KilledFirstGroup = 29 autoReadOnly
int Property iStage_RecruitedFirstGroup = 30 autoReadOnly
int Property iStage_SecondObjectiveReceived = 40 autoReadOnly
int Property iStage_RecruitedAdditionalGuys = 50 autoReadOnly
int Property iStage_QuestComplete = 60 autoReadOnly

; Objectives
int Property iObjective_RecruitSmallGang = 10 autoReadOnly
int Property iObjective_FindDifferentSmallGang = 15 autoReadOnly
int Property iObjective_RecruitAdditionalGangs = 20 autoReadOnly
int Property iObjective_ReturnToJammer = 30 autoReadOnly


int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	RegisterForCustomEvent(RecruitableRaidersManager, "RaiderRecruited")
		
	int i = 0
	while(i < Recruitables.Length)
		RegisterForHitEvent(Recruitables[i].GetActorReference(), PlayerRef)
		RegisterForRemoteEvent(Recruitables[i].GetActorReference(), "OnDeath")
		
		i += 1
	endWhile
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


Event SimSettlementsConqueror:RecruitableRaidersManager.RaiderRecruited(SimSettlementsConqueror:RecruitableRaidersManager akSender, Var[] akArgs)
	; akArgs[0] = recruit; akArgs[1] = workshopLocation
	Actor kRecruitedRef = akArgs[0] as Actor
	
	if(kRecruitedRef == RecruitableLeader.GetRef())
		SetStage(iStage_RecruitedFirstGroup)
	elseif(GetStageDone(iStage_SecondObjectiveReceived))
		int i = 0
		bool bFromFirstGroup = false
		while(i < Recruitables.Length)
			if(Recruitables[i].GetActorReference() == kRecruitedRef)
				bFromFirstGroup = true
			endif
			
			i += 1
		endWhile
		
		if( ! bFromFirstGroup)
			ModObjectiveGlobal(1.0, RecruitedCounter, iObjective_RecruitAdditionalGangs, afTargetValue = 5)
			
			if(RecruitedCounter.GetValue() >= 5)
				SetStage(iStage_RecruitedAdditionalGuys)
				
				UnregisterForCustomEvent(akSender, "RaiderRecruited")
			endif
		endif
	endif
EndEvent


Event Actor.OnDeath(Actor akSender, Actor akKiller)
	UnregisterForRemoteEvent(akSender, "OnDeath")
	
	SetStage(iStage_KilledFirstGroup)	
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
	
	if(iLastStageSet == iStage_FirstObjectiveReceived)
		SetObjectiveDisplayed(iObjective_RecruitSmallGang, true)
	elseif(iLastStageSet == iStage_KilledFirstGroup)
		SetObjectiveFailed(iObjective_RecruitSmallGang, true)
		SetObjectiveDisplayed(iObjective_FindDifferentSmallGang, true)
	elseif(iLastStageSet == iStage_RecruitedFirstGroup)
		if( ! IsObjectiveFailed(iObjective_RecruitSmallGang))
			SetObjectiveCompleted(iObjective_RecruitSmallGang)
		endif
		
		if(IsObjectiveDisplayed(iObjective_FindDifferentSmallGang))
			SetObjectiveCompleted(iObjective_FindDifferentSmallGang)
		endif
		
		SetObjectiveDisplayed(iObjective_RecruitAdditionalGangs, true)
	elseif(iLastStageSet == iStage_RecruitedAdditionalGuys)
		SetObjectiveCompleted(iObjective_RecruitAdditionalGangs)
		SetObjectiveDisplayed(iObjective_ReturnToJammer, true)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		Maul.GetActorReference().SetOutfit(MaulOutfit)
		
		if(Maul.GetActorReference().GetItemCount(MaulHelmet) < 1)
			Maul.GetActorReference().AddItem(MaulHelmet)
			Maul.GetActorReference().EquipItem(MaulHelmet)
		endif
	elseif(auiStageID == iStage_FirstObjectiveReceived)
		Maul.GetRef().MoveTo(HoldingCellMarker.GetRef())
		Maul.GetActorReference().AddToFaction(WorkshopNoPackages)
		
		RaidGangManager.SetStage(RaidGangManager.iStage_UnlockKingpin)
		
		EnableParent01.GetRef().Enable()
		DisableEnemy01.GetRef().Disable(false)
		DisableEnemy02.GetRef().Disable(false)
		
		RecruitableLeader.GetActorReference().SetValue(RecruitmentTypeAV, Utility.RandomInt(1, 5) as Float)
		
		int i = 0
		while(i < Recruitables.Length)
			Recruitables[i].GetActorReference().RemoveFromFaction(PlayerGangFaction) ; If player kills them, we don't want the rest of the player's gang to turn on them
			
			if(Recruitables[i].GetActorReference() != RecruitableLeader.GetRef())
				Recruitables[i].GetActorReference().SetLinkedRef(RecruitableLeader.GetRef(), GangLinkKeyword)
			endif
		
			i += 1
		endWhile
	elseif(auiStageID == iStage_KilledFirstGroup)
		; Fire a recruitment event and mark the location on the player's map
		EventKeyword_RecruitableRaiders.SendStoryEventAndWait(akRef1 = PlayerRef)
	elseif(auiStageID == iStage_RecruitedFirstGroup)
		; Fire several recruitment events and mark the locations on the player's map
		if(EventKeyword_RecruitableRaiders.SendStoryEventAndWait(akRef1 = PlayerRef))
			if(EventKeyword_RecruitableRaiders.SendStoryEventAndWait(akRef1 = PlayerRef))
				if(EventKeyword_RecruitableRaiders.SendStoryEventAndWait(akRef1 = PlayerRef))
					if(EventKeyword_RecruitableRaiders.SendStoryEventAndWait(akRef1 = PlayerRef))
			
					endif
				endif
			endif
		endif
		
		SetStage(iStage_SecondObjectiveReceived)
	elseif(auiStageID == iStage_QuestComplete)
		CompleteAllObjectives()
		CompleteQuest()
		
		Stop()
	endif
EndFunction