; ---------------------------------------------
; SimSettlementsConqueror:MaintenanceQuest.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:MaintenanceQuest extends Quest
{ Script to handle starting up other quests, and doing other things to manage the mod }


import WorkshopFramework:Library:UtilityFunctions
import WorkshopFramework:Library:DataStructures

; -------------------------------------------
; Consts
; -------------------------------------------

float fTimerLength_RetryStartQuests = 5.0 Const

int iTimerID_RetryStartQuests = 100 Const

Float fMinimumRequiredWSFWVersion = 31.0 Const
Int iMinimumRequiredSSVersion = 40209 Const

; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	GlobalVariable Property CurrentVersion Auto Const
	GlobalVariable Property LiteMode Auto Const Mandatory
	GlobalVariable Property WSFW_Version Auto Const Mandatory
	GlobalVariable Property SS_Version Auto Const Mandatory
	
	Quest[] Property StartupQuests Auto Const
	Actor Property PlayerRef Auto Const
EndGroup

Group Assets
	UniversalForm[] Property DLCMeats Auto Const
EndGroup

Group Formlists
	Formlist Property LureMeatFormlist Auto Const
EndGroup

Group Messages
	Message Property Warning_LiteMode Auto Const Mandatory
	Message Property Warning_WorkshopFrameworkUpgrade Auto Const Mandatory
	Message Property Warning_SimSettlementsUpgrade Auto Const Mandatory
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

Int Property InstalledVersion = 0 Auto Hidden ; Version control


; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	QuestEventFallbackCode()
	
	Startup()
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_RetryStartQuests)
		StartQuests()
	endif
EndEvent


Event Actor.OnPlayerLoadGame(Actor akActorRef)
	Startup()
EndEvent


; -------------------------------------------
; Functions
; -------------------------------------------

Function Startup()
	QuestEventFallbackCode()
	CheckVersions()
	
	if(InstalledVersion < CurrentVersion.GetValueInt())
		if(InstalledVersion > 0)
			InstallModChanges()
		else
			InstalledVersion = CurrentVersion.GetValueInt()
		endif
	endif
EndFunction


Function QuestEventFallbackCode()
	RegisterForRemoteEvent(PlayerRef, "OnPlayerLoadGame")
	StartQuests()
EndFunction

Function CheckVersions()
	if(LiteMode.GetValue() > 0)
		Warning_LiteMode.Show()
	endif
	
	if(WSFW_Version.GetValue() < fMinimumRequiredWSFWVersion)
		Warning_WorkshopFrameworkUpgrade.Show()
	endif
	
	if(Math.Ceiling(SS_Version.GetValue()*10000) < iMinimumRequiredSSVersion)
		Warning_SimSettlementsUpgrade.Show()
	endif
EndFunction


Function StartQuests()
	int i = 0
	int iRunning = 0
	while(i < StartupQuests.Length)
		if( ! StartupQuests[i].IsRunning() && ! StartupQuests[i].IsStarting())
			if(StartupQuests[i].Start())
				iRunning += 1
			endif
		else
			iRunning += 1
		endif
		
		i += 1
	endWhile
	
	if(iRunning < StartupQuests.Length)
		StartTimer(fTimerLength_RetryStartQuests, iTimerID_RetryStartQuests)
	endif
EndFunction


Function InstallModChanges()
	; Once complete, flag our version as up to date
	if(InstalledVersion < 8)
		Quest CPStarterQuest = Game.GetFormFromFile(0x00001735, "SimSettlements_XPAC_Conqueror.esp") as Quest
		if(CPStarterQuest)
			CPStarterQuest.RegisterForRemoteEvent(PlayerRef, "OnPlayerLoadGame")
			
			if(CPStarterQuest as SimSettlementsConqueror:CityPlanStarter)
				(CPStarterQuest as SimSettlementsConqueror:CityPlanStarter).Startup()
			endif
		endif
	endif
	
	
	InstalledVersion = CurrentVersion.GetValueInt()
EndFunction


Function IntegrateDLC()
	; Meat for Lure system
	int i = 0
	while(i < DLCMeats.Length)
		if(Game.IsPluginInstalled(DLCMeats[i].sPluginName))
			LureMeatFormlist.AddForm(GetUniversalForm(DLCMeats[i]))
		endif
		
		i += 1
	endWhile
EndFunction