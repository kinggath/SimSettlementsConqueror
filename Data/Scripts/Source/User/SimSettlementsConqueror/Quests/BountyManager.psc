; ---------------------------------------------
; SimSettlementsConqueror:Quests:BountyManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:Quests:BountyManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions


; -------------------------------------------
; Consts
; -------------------------------------------

Float fBaseTimeBetweenBounties = 1.0 Const ; Time in game days before another bounty becomes available
Float fTimerLength_BountyCheck = 3.0 Const ; Check every 3 hours
Float fLastTimerStart_BountyCheck = 0.0 ; Intentionally not const - using to track that timer is correctly run
Int Property iTimerID_BountyCheck = 100 autoReadOnly

; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
EndGroup

Group Formlists
	Formlist Property DefaultBounties Auto Const Mandatory
	{ Bounties added by Conqueror }
	Formlist Property BountyPool Auto Const Mandatory
	Formlist Property IncompleteBounties Auto Const Mandatory
	Formlist Property AcceptedBounties Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property PriorityBountyKeyword Auto Const Mandatory
EndGroup

Group Messages
	Message Property NoBountiesAvailable Auto Const Mandatory
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

Float Property fLastBountyGiven = 0.0 Auto Hidden

Int Property iAvailableBounties = 0 Auto Hidden Conditional
Bool Property bRecentBountyGiven = false Auto Hidden Conditional

Form[] Property ForceQueuedBounties Auto Hidden

; -------------------------------------------
; Events
; -------------------------------------------

Event OnTimerGameTime(Int aiTimerID)
	if(aiTimerID == iTimerID_BountyCheck)
		CalculateAvailableBounties()
		
		StartBountyCheckTimer()
	endif
EndEvent

; -------------------------------------------
; Maintenance Functions
; -------------------------------------------

Function HandleQuestInit()
	Parent.HandleQuestInit()
EndFunction

Function HandleGameLoaded()
	Parent.HandleGameLoaded()
	
	CleanFormlist(BountyPool)
	CleanFormlist(IncompleteBounties)
	CleanFormlist(AcceptedBounties)
	
	AddDefaultList()	
	CalculateAvailableBounties()
	
	StartBountyCheckTimer()
EndFunction

Function HandleInstallModChanges()
	; Handle changes
EndFunction


; -------------------------------------------
; Functions
; -------------------------------------------

Function StartBountyCheckTimer()
	fLastTimerStart_BountyCheck = Utility.GetCurrentGameTime()
	StartTimerGameTime(fTimerLength_BountyCheck, iTimerID_BountyCheck)
EndFunction

Function AddDefaultList()
	int i = 0
	while(i < DefaultBounties.GetSize())
		Form thisBounty = DefaultBounties.GetAt(i)
		
		if( ! BountyPool.HasForm(thisBounty))
			BountyPool.AddForm(thisBounty)
		endif
		
		i += 1
	endWhile
EndFunction

Float Function GetNextBountyTime()
	return fBaseTimeBetweenBounties
EndFunction


Bool Function HasNextBountyTimePassed()
	if(fLastBountyGiven == 0.0 || Utility.GetCurrentGameTime() > fLastBountyGiven + GetNextBountyTime())
		bRecentBountyGiven = false
		return true
	endif
	
	bRecentBountyGiven = true
	
	return false
EndFunction


Function DisplayBountyMenu(WorkshopScript akWorkshopRef)
	; For initial introduction we'll trigger a book to activate, or display a "No Bounties Available" message
	Bool bBountyAvailable = false
		
	if(OutpostManager.bScoutingReportAvailable)
		OutpostManager.ShowScoutingReport()
		return
	endif
	
	if(iAvailableBounties > 0 && (HasNextBountyTimePassed() || IsPriorityBountyAvailable(akWorkshopRef)))
		if(TryToGiveBounty(akWorkshopRef))
			fLastBountyGiven = Utility.GetCurrentGameTime()
			bBountyAvailable = true
		endif
	endif
	
	if( ! bBountyAvailable)
		NoBountiesAvailable.Show()
	endif
EndFunction


Bool Function TryToGiveBounty(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return false
	endif
	
	if(ForceQueuedBounties.Length > 0)
		if(GiveBounty(ForceQueuedBounties[0] as SimSettlementsConqueror:ObjectReferences:BountyPost))
			if(ForceQueuedBounties.Length == 1)
				ForceQueuedBounties = new Form[0]
			else
				ForceQueuedBounties.Remove(0)
			endif
			
			return true
		endif
	endif
	
	SimSettlements:FactionControlData ControllingFactionData = OutpostManager.GetFactionControlData(akWorkshopRef)
	SimSettlementsConqueror:ObjectReferences:BountyPost[] EligibleBounties = new SimSettlementsConqueror:ObjectReferences:BountyPost[0]
	
	int i = 0
	while(i < IncompleteBounties.GetSize())
		SimSettlementsConqueror:ObjectReferences:BountyPost thisPost = IncompleteBounties.GetAt(i) as SimSettlementsConqueror:ObjectReferences:BountyPost
		
		if(IsBountyEligible(thisPost, akWorkshopRef, ControllingFactionData))
			if(thisPost.HasKeyword(PriorityBountyKeyword))
				if(GiveBounty(thisPost))
					return true
				endif
			endif
			
			EligibleBounties.Add(thisPost)
		endif
		
		i += 1
	endWhile
	
	if(EligibleBounties.Length > 0)
		SimSettlementsConqueror:ObjectReferences:BountyPost SelectedBounty = EligibleBounties[Utility.RandomInt(0, EligibleBounties.Length - 1)]
		
		return GiveBounty(SelectedBounty)
	endif
	
	return false
EndFunction


Bool Function GiveBounty(SimSettlementsConqueror:ObjectReferences:BountyPost aBounty)
	ObjectReference kReadableRef = PlayerRef.PlaceAtMe(aBounty)
		
	if(kReadableRef)
		aBounty.PlayerReadBounty()
		kReadableRef.Activate(PlayerRef)
		AcceptedBounties.AddForm(aBounty)
		IncompleteBounties.RemoveAddedForm(aBounty)
		
		bRecentBountyGiven = true
		
		return true
	endif
	
	return false
EndFunction


Function CalculateAvailableBounties(Bool abQuickCheck = false)
	Formlist ListToCheck = BountyPool
	iAvailableBounties = 0
	
	if(abQuickCheck)
		ListToCheck = IncompleteBounties
	endif
		
		
	int i = AcceptedBounties.GetSize()
	while(i > 0)
		; Check for repeatables that aren't running
		int iIndex = i - 1
		SimSettlementsConqueror:ObjectReferences:BountyPost thisPost = AcceptedBounties.GetAt(iIndex) as SimSettlementsConqueror:ObjectReferences:BountyPost
		
		if(thisPost && thisPost.QuestToStart != None && thisPost.bRepeatable && ! thisPost.QuestToStart.IsRunning())
			AcceptedBounties.RemoveAddedForm(thisPost)
		endif
		
		i -= 1
	endWhile
	
	i = 0
	while(i < ListToCheck.GetSize())
		SimSettlementsConqueror:ObjectReferences:BountyPost thisPost = ListToCheck.GetAt(i) as SimSettlementsConqueror:ObjectReferences:BountyPost
		
		if(thisPost && IsBountyEligible(thisPost))
			if(AcceptedBounties.HasForm(thisPost))
				IncompleteBounties.RemoveAddedForm(thisPost) ; Make sure this bounty isn't in Incomplete as well
			else
				iAvailableBounties += 1
				IncompleteBounties.AddForm(thisPost)
			endif			
		endif	
		
		i += 1
	endWhile
EndFunction


Bool Function IsPriorityBountyAvailable(WorkshopScript akWorkshopRef)
	SimSettlements:FactionControlData ControllingFactionData = OutpostManager.GetFactionControlData(akWorkshopRef)
	
	int i = 0
	while(i < IncompleteBounties.GetSize())
		SimSettlementsConqueror:ObjectReferences:BountyPost thisPost = IncompleteBounties.GetAt(i) as SimSettlementsConqueror:ObjectReferences:BountyPost
		
		if(thisPost && IsBountyEligible(thisPost, akWorkshopRef, ControllingFactionData) && thisPost.HasKeyword(PriorityBountyKeyword))
			return true
		endif
		
		i += 1
	endWhile
	
	return false
EndFunction


Bool Function IsBountyEligible(SimSettlementsConqueror:ObjectReferences:BountyPost akBounty, WorkshopScript akWorkshopRef = None, SimSettlements:FactionControlData aFactionControlData = None)
	bool bIsEligible = true
	
	;Debug.Trace(">>>>>>>>>>>>> Testing bounty: " + akBounty)
	if(PlayerRef.GetLevel() < akBounty.iMinPlayerLevel)
		bIsEligible = false
	endif
	
	if(akBounty.QuestToStart)
		if(akBounty.QuestToStart.IsRunning() && (akBounty.iJumpToStage == 0 || akBounty.QuestToStart.GetStageDone(akBounty.iJumpToStage)))
			;Debug.Trace(">>>>>>>>>>>>> Bounty quest is already running or is past requested stage.")
			bIsEligible = false
		endif
		
		if(akBounty.QuestToStart.IsCompleted() && ! akBounty.bRepeatable)
			;Debug.Trace(">>>>>>>>>>>>> Bounty quest is already completed.")
			bIsEligible = false
		endif
	endif
	
	if(bIsEligible && akBounty.GlobalRequirements && akBounty.GlobalRequirements.Length > 0)
		int j = 0
		while(j < akBounty.GlobalRequirements.Length && bIsEligible)
			if( ! CheckGlobalVariableSet(akBounty.GlobalRequirements[j]))
				;Debug.Trace(">>>>>>>>>>>>> Bounty failed global check: " + akBounty.GlobalRequirements[j])
				bIsEligible = false
			endif
			
			j += 1
		endWhile
	endif
	
	if(bIsEligible && akBounty.QuestRequirements && akBounty.QuestRequirements.Length > 0)
		int j = 0
		while(j < akBounty.QuestRequirements.Length && bIsEligible)
			if( ! CheckQuestStageSet(akBounty.QuestRequirements[j]))
				;Debug.Trace(">>>>>>>>>>>>> Bounty failed quest check: " + akBounty.QuestRequirements[j])
				bIsEligible = false
			endif
			
			j += 1
		endWhile
	endif
	
	if(bIsEligible && (akWorkshopRef != None || aFactionControlData != None))
		if(aFactionControlData == None)
			aFactionControlData = OutpostManager.GetFactionControlData(akWorkshopRef)
		endif
		
		if(akBounty.FactionForm != None && aFactionControlData.FactionForm != None && akBounty.FactionForm != aFactionControlData.FactionForm)
			bIsEligible = false
		elseif(akBounty.bAnyConqueror || akBounty.bAnyLiberator)
			if(akBounty.bAnyConqueror && aFactionControlData.iFactionType == OutpostManager.iFactionType_Conqueror)
				; Good to go
			elseif(akBounty.bAnyLiberator && aFactionControlData.iFactionType == OutpostManager.iFactionType_Liberator)
				; Good to go
			else
				bIsEligible = false
			endif
		endif
	endif
	
	return bIsEligible
EndFunction


Function ForceQueueBounty(Form aBounty)
	if( ! ForceQueuedBounties || ForceQueuedBounties.Length == 0)
		ForceQueuedBounties = new Form[0]
	endif
	
	ForceQueuedBounties.Add(aBounty)
EndFunction