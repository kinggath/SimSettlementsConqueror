ScriptName SimSettlementsConqueror:Quests:DrugsForDrumlin extends Quest conditional

;-- Properties --------------------------------------
Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	Actor Property PlayerRef Auto Const mandatory
	simsettlementsconqueror:raidgangmanager Property RaidGangManager Auto Const mandatory
	Quest Property DialogueDrumlinDiner Auto Const mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Wolfgang Auto Const mandatory
EndGroup

int Property InstalledVersion = 0 Auto hidden
int Property iStage_QuestReceived = 1 AutoReadOnly
int Property iStage_PlayerSpokeToWolfgang = 10 AutoReadOnly
int Property iStage_PlayerAgreedToHelpWolfgang = 15 AutoReadOnly
int Property iStage_PlayerHelpedWolfgang = 20 AutoReadOnly
int Property iStage_PlayerKilledWolfgang = 25 AutoReadOnly
int Property iStage_FailedQuest = 900 AutoReadOnly
int Property iStage_CompleteQuest = 1000 AutoReadOnly

int Property iObjective_SpeakToWolfgang = 10 AutoReadOnly
int Property iObjective_EvictTrudy = 20 AutoReadOnly
int Property iObjective_ReportBackToJammer = 30 AutoReadOnly

bool Property bPlayerReceivedQuestFromJammer = False Auto conditional hidden

;-- Variables ---------------------------------------
bool bRecentStageChange = False
int iLastStageSet = 0
int iInitialStage = 0 Const

;-- Functions ---------------------------------------

Event Quest.OnStageSet(Quest akSender, int auiStageID, int auiItemID)
	If(akSender == DialogueDrumlinDiner)
		If(auiStageID == 30)
			SetStage(iStage_PlayerSpokeToWolfgang)
		ElseIf(auiStageID == 70)
			SetStage(iStage_PlayerAgreedToHelpWolfgang)
		ElseIf(auiStageID == 1000)
			SetStage(iStage_PlayerHelpedWolfgang)
		ElseIf(auiStageID == 50 || auiStageID == 100 || auiStageID == 300 || auiStageID == 2000 || auiStageID == 2100 || auiStageID == 3000 || auiStageID == 6000 || auiStageID == 6100)
			If(!bPlayerReceivedQuestFromJammer)
				SetStage(iStage_FailedQuest)
			ElseIf(auiStageID == 300 && !GetStageDone(iStage_FailedQuest))
				SetStage(iStage_PlayerKilledWolfgang)
			EndIf
		EndIf
	EndIf
EndEvent

Function ConfigureObjectives(bool bSimpleSwap)
	bool bSimple = False
	If(Settings_SimpleObjectives.GetValue() == 1 as float)
		bSimple = True
	EndIf
	
	If(bSimpleSwap)
		
	EndIf
	
	If(iLastStageSet == iStage_QuestReceived)
		SetObjectiveDisplayed(iObjective_SpeakToWolfgang, True, False)
	ElseIf(iLastStageSet == iStage_PlayerSpokeToWolfgang)
		SetObjectiveCompleted(iObjective_SpeakToWolfgang, True)
	ElseIf(iLastStageSet == iStage_PlayerAgreedToHelpWolfgang)
		SetObjectiveDisplayed(iObjective_EvictTrudy, True, False)
	ElseIf(iLastStageSet == iStage_PlayerHelpedWolfgang)
		If(IsObjectiveDisplayed(iObjective_EvictTrudy))
			SetObjectiveCompleted(iObjective_EvictTrudy, True)
		EndIf
		
		SetObjectiveDisplayed(iObjective_ReportBackToJammer, True, False)
	ElseIf(iLastStageSet == iStage_PlayerKilledWolfgang)
		If(IsObjectiveDisplayed(iObjective_SpeakToWolfgang))
			SetObjectiveFailed(iObjective_SpeakToWolfgang, True)
		EndIf
		If(IsObjectiveDisplayed(iObjective_EvictTrudy))
			SetObjectiveFailed(iObjective_EvictTrudy, True)
		EndIf
		SetObjectiveDisplayed(iObjective_ReportBackToJammer, True, False)
	EndIf
EndFunction

Event Actor.OnDeath(Actor akSender, Actor akKiller)
	If(akSender == Wolfgang.GetActorReference())
		If(!GetStageDone(iStage_FailedQuest) && bPlayerReceivedQuestFromJammer)
			SetStage(iStage_PlayerKilledWolfgang)
		Else
			SetStage(iStage_FailedQuest)
		EndIf
	EndIf
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
	bool bSimple = False
	If(Settings_SimpleObjectives.GetValue() == 1 as float)
		bSimple = True
	EndIf
	
	If(auiStageID >= iInitialStage)
		iLastStageSet = auiStageID
	EndIf
	
	If(auiStageID == -1)
		If(auiItemID == -3)
			ConfigureObjectives(True)
		ElseIf(auiItemID == -1)
			Startup()
		EndIf
	Else
		bRecentStageChange = True
		UpdateAliases()
		ConfigureObjectives(False)
		HandleStageChanges(auiStageID, auiItemID)
	EndIf
EndEvent

Function HandleStageChanges(int auiStageID, int auiItemID)
	If(auiStageID == iStage_QuestReceived)
		If(DialogueDrumlinDiner.GetStageDone(300) || Wolfgang.GetActorReference().IsDead())
			SetObjectiveFailed(iObjective_SpeakToWolfgang, True)
			SetStage(iStage_PlayerKilledWolfgang)
		ElseIf(DialogueDrumlinDiner.GetStageDone(1000))
			SetObjectiveCompleted(iObjective_SpeakToWolfgang, True)
			SetStage(iStage_PlayerHelpedWolfgang)
		Else
			RegisterForRemoteEvent(Wolfgang.GetActorReference(), "OnDeath")
			RegisterForRemoteEvent(DialogueDrumlinDiner, "OnStageSet")
		EndIf
	ElseIf(auiStageID == iStage_CompleteQuest)
		CompleteAllObjectives()
		CompleteQuest()
	EndIf
EndFunction

Function UpdateAliases()
	If(iLastStageSet == iInitialStage)
		
	EndIf
EndFunction

Function InstallModChanges()
	InstalledVersion = CurrentVersion.GetValueInt()
EndFunction

Function Startup()
	If (InstalledVersion < CurrentVersion.GetValueInt())
		If (InstalledVersion > 0)
			InstallModChanges()
		Else
			InstalledVersion = CurrentVersion.GetValueInt()
		EndIf
	EndIf
EndFunction

Event OnQuestShutdown()
	UnregisterForAllEvents()
EndEvent