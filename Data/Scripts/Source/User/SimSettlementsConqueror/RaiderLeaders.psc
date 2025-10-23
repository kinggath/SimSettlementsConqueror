; ---------------------------------------------
; SimSettlementsConqueror:RaiderLeaders.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:RaiderLeaders extends Quest


; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
EndGroup


Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Sarah Auto Const Mandatory
	ReferenceAlias Property Jason Auto Const Mandatory
	ReferenceAlias Property Brutus Auto Const Mandatory
	ReferenceAlias Property Torque Auto Const Mandatory
	ReferenceAlias Property Blueshirt Auto Const Mandatory
	ReferenceAlias Property QueuedLeaderForceGreet Auto Const Mandatory
EndGroup

Group Assets
	LeveledItem Property JasonSpeechCheckReward Auto Const Mandatory
	GlobalVariable Property gUnlock_BrutusLeader Auto Const Mandatory
	GlobalVariable Property gUnlock_JasonLeader Auto Const Mandatory
	GlobalVariable Property gUnlock_SarahLeader Auto Const Mandatory
	GlobalVariable Property gUnlock_TorqueLeader Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
EndGroup

Group Messages
	Message Property CommanderExplanation Auto Const Mandatory
EndGroup

Group Scenes
	Scene Property JammerSarahIntroScene Auto Const Mandatory
EndGroup


; -------------------------------------------
; Quest Stages
; -------------------------------------------

int Property iStage_Initial = 1 autoReadOnly
int Property iStage_IntroduceSarah = 5 autoReadOnly
int Property iStage_IntroduceSarahDialogueStart = 6 autoReadOnly
int Property iStage_SarahMet = 10 autoReadOnly
int Property iStage_SarahPlayerThreatened = 11 autoReadOnly
int Property iStage_SarahPlayerChoice2 = 12 autoReadOnly
int Property iStage_SarahWaiting = 15 autoReadOnly
int Property iStage_SarahRecruited = 20 autoReadOnly
int Property iStage_SarahLeftForever = 21 autoReadOnly
int Property iStage_BrutusTriggered = 25 autoReadOnly
int Property iStage_BrutusMet = 30 autoReadOnly
int Property iStage_BrutusPlayerChoice2 = 31 autoReadOnly
int Property iStage_BrutusWaiting = 35 autoReadOnly
int Property iStage_BrutusRecruited = 40 autoReadOnly
int Property iStage_BrutusLeftForever = 41 autoReadOnly
int Property iStage_JasonTriggered = 45 autoReadOnly
int Property iStage_JasonMet = 50 autoReadOnly
int Property iStage_JasonSpeechSuccess = 51 autoReadOnly
int Property iStage_JasonSpeechFailure = 52 autoReadOnly
int Property iStage_JasonWaiting = 55 autoReadOnly
int Property iStage_JasonReapproach1 = 56 autoReadOnly
int Property iStage_JasonReapproach2 = 57 autoReadOnly
int Property iStage_JasonRecruited = 60 autoReadOnly
int Property iStage_JasonLeftForever = 61 autoReadOnly
int Property iStage_TorqueTriggered = 65 autoReadOnly
int Property iStage_TorqueMet = 70 autoReadOnly
int Property iStage_TorquePlayerChoice2 = 72 autoReadOnly
int Property iStage_TorqueWaiting = 75 autoReadOnly
int Property iStage_TorqueRecruited = 80 autoReadOnly
int Property iStage_TorqueLeftForever = 81 autoReadOnly

; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; -------------------------------------------
; Vars
; -------------------------------------------

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
Bool bRecentStageChange = false

Bool bJasonSpeechRewardGiven = false
Bool bCommanderExplanationShown = false

; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	RegisterForRemoteEvent(PlayerRef, "OnPlayerLoadGame")
	
	Startup()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSenderRef)
	Startup()
EndEvent


Event OnStageSet(Int auiStageID, Int auiItemID)
	if(auiStageID >= iStage_Initial)
		iLastStageSet = auiStageID
	endif
	
	if(auiStageID == -1)
		if(auiItemID == -1)
			; Player loaded game
			Startup()
		endif
	else
		bRecentStageChange = true
		
		ConfigureObjectives()
		HandleStageChanges(auiStageID, auiItemID)
	endif
EndEvent


Event ObjectReference.OnUnload(ObjectReference akSenderRef)
	if(akSenderRef.GetLinkedRef(WorkshopItemKeyword) == None)
		; Registration only occurs for this when the player dismissed them multiple times triggering their "Left Forever" stage.
		akSenderRef.Disable()
		UnregisterForRemoteEvent(akSenderRef, "OnUnload")
	endif
EndEvent


; -------------------------------------------
; Maintenance Functions
; -------------------------------------------

Function Startup() ; 4.0.2 - Cleared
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
; Functions
; -------------------------------------------

Function ConfigureObjectives()
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	if(auiStageID == iStage_IntroduceSarah)
		Actor kBlueshirt = Blueshirt.GetActorRef()
		kBlueshirt.MoveTo(RaidGangManager.MainOutpost)
		kBlueshirt.Enable()
		
		Actor kSarahRef = Sarah.GetActorRef()
		kSarahRef.Enable()
		kSarahRef.EvaluatePackage()
		
		JammerSarahIntroScene.Start()
	elseif(auiStageID == iStage_IntroduceSarahDialogueStart)
		Actor kSarahRef = Sarah.GetActorRef()
		QueuedLeaderForceGreet.ForceRefTo(kSarahRef)
		kSarahRef.MoveTo(RaidGangManager.MainOutpost)
		kSarahRef.EvaluatePackage()
	elseif(auiStageID == iStage_SarahMet)
		RegisterForRemoteEvent(Blueshirt.GetActorRef(), "OnUnload") ; No longer need blue shirt
		QueuedLeaderForceGreet.Clear()
	elseif(auiStageID == iStage_SarahRecruited)
		if( ! SoldierManager.AddActorToOutpostPlayerChoice(Sarah.GetActorRef(), false, abAutoAddToSettlement = true))
			; Player canceled - just add to HQ
			SoldierManager.AddActorToOutpost(Sarah.GetActorRef(), RaidGangManager.MainOutpost)
		endif
		
		gUnlock_SarahLeader.SetValueInt(1)
		ShowCommanderUnlock()
	elseif(auiStageID == iStage_SarahLeftForever)
		RegisterForRemoteEvent(Sarah.GetRef(), "OnUnload")
	elseif(auiStageID == iStage_BrutusTriggered)
		;  Move Brutus close to player and start forcegreet
		Brutus.TryToEnable()
		QueuedLeaderForceGreet.ForceRefTo(Brutus.GetRef())
		Brutus.GetRef().MoveTo(RaidGangManager.MainOutpost)
		Brutus.GetActorRef().EvaluatePackage()
	elseif(auiStageID == iStage_BrutusMet)
		QueuedLeaderForceGreet.Clear()
	elseif(auiStageID == iStage_BrutusRecruited)
		if( ! SoldierManager.AddActorToOutpostPlayerChoice(Brutus.GetActorRef(), false, abAutoAddToSettlement = true))
			; Player canceled - just add to HQ
			SoldierManager.AddActorToOutpost(Brutus.GetActorRef(), RaidGangManager.MainOutpost)
		endif
		
		gUnlock_BrutusLeader.SetValueInt(1)
		ShowCommanderUnlock()
	elseif(auiStageID == iStage_BrutusLeftForever)
		RegisterForRemoteEvent(Brutus.GetRef(), "OnUnload")
	elseif(auiStageID == iStage_JasonTriggered)
		; Move Jason close to player and start forcegreet
		Jason.TryToEnable()
		QueuedLeaderForceGreet.ForceRefTo(Jason.GetRef())
		Jason.GetRef().MoveTo(RaidGangManager.MainOutpost)
		Jason.GetActorRef().EvaluatePackage()
	elseif(auiStageID == iStage_JasonMet)
		QueuedLeaderForceGreet.Clear()
	elseif(auiStageID == iStage_JasonSpeechSuccess)
		if( ! GetStageDone(iStage_JasonSpeechFailure) && ! bJasonSpeechRewardGiven)
			PlayerRef.AddItem(JasonSpeechCheckReward)
			bJasonSpeechRewardGiven = true
		endif
	elseif(auiStageID == iStage_JasonRecruited)
		if( ! SoldierManager.AddActorToOutpostPlayerChoice(Jason.GetActorRef(), false, abAutoAddToSettlement = true))
			; Player canceled - just add to HQ
			SoldierManager.AddActorToOutpost(Jason.GetActorRef(), RaidGangManager.MainOutpost)
		endif
		
		gUnlock_JasonLeader.SetValueInt(1)
		ShowCommanderUnlock()
	elseif(auiStageID == iStage_JasonLeftForever)
		RegisterForRemoteEvent(Jason.GetRef(), "OnUnload")
	elseif(auiStageID == iStage_TorqueTriggered)
		; Move Torque close to player and start forcegreet
		Torque.TryToEnable()
		QueuedLeaderForceGreet.ForceRefTo(Torque.GetRef())
		Torque.GetRef().MoveTo(RaidGangManager.MainOutpost)
		Torque.GetActorRef().EvaluatePackage()
	elseif(auiStageID == iStage_TorqueMet)
		QueuedLeaderForceGreet.Clear()
	elseif(auiStageID == iStage_TorqueRecruited)
		if( ! SoldierManager.AddActorToOutpostPlayerChoice(Torque.GetActorRef(), false, abAutoAddToSettlement = true))
			; Player canceled - just add to HQ
			SoldierManager.AddActorToOutpost(Torque.GetActorRef(), RaidGangManager.MainOutpost)
		endif
		
		gUnlock_TorqueLeader.SetValueInt(1)
		ShowCommanderUnlock()
	elseif(auiStageID == iStage_TorqueLeftForever)
		RegisterForRemoteEvent(Torque.GetRef(), "OnUnload")
	endif
EndFunction


Function ShowCommanderUnlock()
	if( ! bCommanderExplanationShown)
		RaidGangManager.RaiderUnlockSound.Play(PlayerRef)
		CommanderExplanation.Show()
		bCommanderExplanationShown = true
	endif
EndFunction