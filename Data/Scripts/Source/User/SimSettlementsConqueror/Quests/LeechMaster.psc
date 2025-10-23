Scriptname SimSettlementsConqueror:Quests:LeechMaster extends Quest Conditional

Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	GlobalVariable Property gRadiantStatus Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Leech Auto Const Mandatory
	ReferenceAlias Property LeechIntroAlias Auto Const Mandatory
	ReferenceAlias[] Property GorskiEnableParents Auto Const Mandatory
	ReferenceAlias Property LeechGorskiAlias Auto Const Mandatory
	ReferenceAlias Property CoolerAlias Auto Const Mandatory
EndGroup

Group Assets
	Location Property GorskiLocation Auto Const Mandatory
	Keyword Property Event_DoctorsOrders Auto Const Mandatory
	Quest Property DoctorsOrdersQuest Auto Const Mandatory
	Formlist Property BodyPartsList Auto Const Mandatory
	LeveledItem Property CapsReward Auto Const Mandatory
	Formlist Property RizzoNotes Auto Const Mandatory
	
	MiscObject Property Caps001 Auto Const Mandatory
	
	GlobalVariable Property gMedicalCost_Low Auto Const Mandatory
	GlobalVariable Property gMedicalCost_High Auto Const Mandatory
	
	Outfit Property LeechBloodyOutfit Auto Const Mandatory
EndGroup

Group Medical
	ActorValue Property LeftAttackCondition auto const
	ActorValue Property LeftMobilityCondition auto const
	ActorValue Property PerceptionCondition auto const
	ActorValue Property RightAttackCondition auto const
	ActorValue Property RightMobilityCondition auto const
	ActorValue Property EnduranceCondition Auto const

	ActorValue Property Rads Auto const
	ActorValue Property Health Auto const
	SPELL Property CureAddictions Auto Const

	Hardcore:HC_ManagerScript Property HC_Manager const auto mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control


; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_YelledAtVault = 10 autoReadOnly
int Property iStage_PlayerDeclinedInitially = 20 autoReadOnly
int Property iStage_PlayerInvitedToHQ = 30 autoReadOnly
int Property iStage_LeechEnrouteToHQ = 40 autoReadOnly
int Property iStage_LeechAtGorski = 50 autoReadOnly
int Property iStage_SpokeAtGorski = 60 autoReadOnly
int Property iStage_FirstRadiant = 70 autoReadOnly

; Objectives

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals
int Property iLastEnabledLevel = 0 Auto Hidden Conditional
int Property iNextNote = 0 Auto Hidden Conditional
; -------------------------------------------
; Events
; -------------------------------------------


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


Event ObjectReference.OnUnload(ObjectReference akSender)
	if(akSender == Leech.GetRef())
		if(GetStageDone(iStage_LeechEnrouteToHQ) && ! GetStageDone(iStage_LeechAtGorski))
			Leech.GetRef().MoveTo(GorskiEnableParents[0].GetRef())
			
			SetStage(iStage_LeechAtGorski)
		elseif(GetStageDone(iStage_FirstRadiant))
			Leech.GetActorReference().SetOutfit(LeechBloodyOutfit)
		endif
		
		UnregisterForRemoteEvent(akSender, "OnUnload")
	endif
EndEvent


Event Quest.OnStageSet(Quest akSender, Int auiStageID, Int auiItemID)
	if(auiStageID == 1)
		gRadiantStatus.SetValue(1.0) ; Quest active
		
		RegisterForRemoteEvent(CoolerAlias.GetRef(), "OnLoad")
	elseif(auiStageID == 10)
		; Item picked up - update the lab and mark the global for dialogue settings
		if(iLastEnabledLevel < GorskiEnableParents.Length - 1)
			iLastEnabledLevel += 1
			
			GorskiEnableParents[iLastEnabledLevel].GetRef().Enable()
		endif
		
		gRadiantStatus.SetValue(2.0) ; Quest ready for turn-in
	endif
EndEvent


Event ObjectReference.OnLoad(ObjectReference akSender)
	if(akSender == CoolerAlias.GetRef())
		akSender.MoveToNearestNavmeshLocation()
		
		UnregisterForRemoteEvent(akSender, "OnLoad")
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
	if(bSimpleSwap) 
		; Player changed the SimpleObjective setting, so we need to swap all of the objectives
		; SetObjectiveDisplayed false on all hard and simple objectives, the checks after this block will turn on the appropriate ones
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_QuestStarted)
		Leech.GetActorReference().Enable()
	elseif(auiStageID == iStage_PlayerInvitedToHQ)
		Actor kLeechRef = Leech.GetActorReference()
		
		GorskiEnableParents[0].GetRef().Enable()
		
		LeechGorskiAlias.ForceRefTo(kLeechRef)
		kLeechRef.SetPersistLoc(GorskiLocation)
		kLeechRef.ClearFromOldLocations()
		kLeechRef.EvaluatePackage()
		
		; Clear from intro alias so she no longer sandboxes near V81
		LeechIntroAlias.Clear()
		
		RegisterForRemoteEvent(kLeechRef, "OnUnload")
		SetStage(iStage_LeechEnrouteToHQ)
	elseif(auiStageID == iStage_FirstRadiant)
		RegisterForRemoteEvent(Leech.GetRef(), "OnUnload")
		
		StartRadiant()
	endif
EndFunction


Function StartRadiant()
	RegisterForRemoteEvent(DoctorsOrdersQuest, "OnStageSet")
	
	if( ! DoctorsOrdersQuest.IsRunning())
		if(iNextNote < RizzoNotes.GetSize() - 1)
			PlayerRef.AddItem(RizzoNotes.GetAt(iNextNote))
			iNextNote += 1
		else
			PlayerRef.AddItem(RizzoNotes.GetAt(Utility.RandomInt(0, RizzoNotes.GetSize())))
		endif
		
		Event_DoctorsOrders.SendStoryEvent()
	endif
EndFunction


Function TurnInRadiant()
	PlayerRef.RemoveItem(BodyPartsList, -1)
	PlayerRef.AddItem(CapsReward)
	DoctorsOrdersQuest.CompleteAllObjectives()
	DoctorsOrdersQuest.CompleteQuest()
	DoctorsOrdersQuest.Stop()
	gRadiantStatus.SetValue(0.0) ; Quest no longer running
EndFunction


Function HealPlayer()
	Float fHealth = PlayerRef.GetValue(Health)
	Float fMaxHealth = PlayerRef.GetBaseValue(Health)
	if(fHealth/fMaxHealth >= 0.4)
		if(PlayerRef.GetItemCount(Caps001) >= gMedicalCost_Low.GetValueInt())
			PlayerRef.RemoveItem(Caps001, gMedicalCost_Low.GetValueInt())
		else
			return
		endif
	else
		if(PlayerRef.GetItemCount(Caps001) >= gMedicalCost_High.GetValueInt())
			PlayerRef.RemoveItem(Caps001, gMedicalCost_High.GetValueInt())
		else
			return
		endif
	endif
	
	StartMedical(Leech.GetActorReference(), 0) ; Heal injuries
EndFunction



Function HealInjuries(Actor myPatient)
	myPatient.RestoreValue(Health, 9999)
	myPatient.RestoreValue(LeftAttackCondition, 9999)
	myPatient.RestoreValue(LeftMobilityCondition, 9999)
	myPatient.RestoreValue(PerceptionCondition, 9999)
	myPatient.RestoreValue(RightAttackCondition, 9999)
	myPatient.RestoreValue(RightMobilityCondition, 99999)
	myPatient.RestoreValue(EnduranceCondition, 9999)

	;for new survival - curing diseases
	if myPatient == Game.GetPlayer()
		HC_Manager.ClearDisease()
	endif
EndFunction

Function HealRadiation(Actor myPatient)
	int RadsToHeal = (mypatient.GetValue(Rads) as int)
	mypatient.RestoreValue(Rads, RadsToHeal)
EndFunction

Function HealAddiction(Actor myPatient)
	CureAddictions.Cast(myPatient, myPatient)
EndFunction


Function StartMedical(Actor myDoctor, Int myProcedure)
	InputEnableLayer myLayer = InputEnableLayer.Create()
	Actor myPlayer = Game.GetPlayer()
	
	myLayer.DisablePlayerControls()
	Utility.Wait(2.0)
	Game.FadeOutGame(True, True, 0.0, 3.0, True)
	Utility.Wait(4.0)
	Game.FadeOutGame(False, True, 0.0, 3.0)
	Utility.Wait(1.0)
	
	;Run cure functions
	If myProcedure == 0
		HealInjuries(myPlayer)
	ElseIf myProcedure == 1
		HealRadiation(myPlayer)
	ElseIf myProcedure == 2
		HealAddiction(myPlayer)
	EndIf
	
	;InputEnableLayer clears when the function ends, but let's clear it just in case
	myLayer=None
EndFunction