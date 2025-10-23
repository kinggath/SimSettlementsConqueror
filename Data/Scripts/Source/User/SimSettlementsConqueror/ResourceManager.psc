; ---------------------------------------------
; SimSettlementsConqueror:ResourceManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:ResourceManager extends WorkshopFramework:Library:SlaveQuest Conditional

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:UtilityFunctions
import SimSettlementsConqueror:DataStructures

; -------------------------------------------
; Consts
; -------------------------------------------

int iTimerID_RegisterHUDWidgets = 101 Const
int iTimerID_HideHUD = 102 Const
int iTimerID_UnlockHUD = 103 Const

int iSettlementType_Outpost = 1 Const
int iSettlementType_Vassal = 2 Const

;
; Plot WRE Generation
;
	; Commercial Wages
Float Property fWagesPerCommercialLevel_Base = 5.0 autoReadOnly
Float Function GetWagesPerCommercialLevel(Int aiWorkshopID)
	return fWagesPerCommercialLevel_Base + (OutpostManager.GetOutpostDataStore(aiWorkshopID).iWagesPerCommercialLevelModifier as Int)
EndFunction
	; Agricultural Rations
Float Property fRationsPerAgriculturalLevel_Base = 5.0 autoReadOnly
Float Function GetRationsPerAgriculturalLevel(Int aiWorkshopID)
	return fRationsPerAgriculturalLevel_Base + (OutpostManager.GetOutpostDataStore(aiWorkshopID).iRationsPerAgriculturalLevelModifier as Int)
EndFunction
	; Industrial Equipment
Float Property fEquipmentPerIndustrialLevel_Base = 5.0 autoReadOnly
Float Function GetEquipmentPerIndustrialLevel(Int aiWorkshopID)
	return fEquipmentPerIndustrialLevel_Base + (OutpostManager.GetOutpostDataStore(aiWorkshopID).iEquipmentPerIndustrialLevelModifier as Int)
EndFunction

Float Property fVassalWagesMultiplier_Base = 0.2 autoReadOnly
Float Property fVassalRationsMultiplier_Base = 0.2 autoReadOnly
Float Property fVassalEquipmentMultiplier_Base = 0.2 autoReadOnly

Float Property fVassalProductionMultiplier_Base = 1.0 autoReadOnly
Float Function GetVassalProductionMultiplier(Int aiWorkshopID)
	return fVassalProductionMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fVassalProductionMultiplierModifier
EndFunction

Float Property fMoraleProductionBonusMultiplier_Base = 0.2 autoReadOnly ; Up to double additional production at a 5x morale bonus
Float Function GetMoraleProductionBonusMultiplier(Int aiWorkshopID)
	return fMoraleProductionBonusMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fMoraleProductionBonusMultiplierModifier
EndFunction

; Control Scoring
Float Property fMinControlNeeds = 50.0 autoReadOnly ; For settlements without plots, we still want to require some amount of control

Float Property fControlRequiredWagesMultiplier_Base = 1.0 autoReadOnly
Float Function GetControlRequiredWagesMultiplier(Int aiWorkshopID)
	return fControlRequiredWagesMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlRequiredWagesModifier
EndFunction
Float Property fControlRequiredRationsMultiplier_Base = 1.0 autoReadOnly
Float Function GetControlRequiredRationsMultiplier(Int aiWorkshopID)
	return fControlRequiredRationsMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlRequiredRationsModifier
EndFunction
Float Property fControlRequiredEquipmentMultiplier_Base = 1.0 autoReadOnly
Float Function GetControlRequiredEquipmentMultiplier(Int aiWorkshopID)
	return fControlRequiredEquipmentMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlRequiredEquipmentModifier
EndFunction

Float Property fControlProvidedSoldier_Base = 25.0 autoReadOnly
Float Function GetControlProvidedPerSoldier(Int aiWorkshopID)
	return fControlProvidedSoldier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedSoldierModifier
EndFunction
Float Property fControlProvidedWarriorMultiplier_Base = 1.0 autoReadOnly
Float Function GetControlProvidedWarriorMultiplier(Int aiWorkshopID)
	return fControlProvidedWarriorMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedWarriorMultiplierModifier
EndFunction
Float Property fControlProvidedPatrolMultiplier_Base = 1.0 autoReadOnly
Float Function GetControlProvidedPatrolMultiplier(Int aiWorkshopID)
	return fControlProvidedPatrolMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedPatrolMultiplierModifier
EndFunction
Float Property fControlProvidedWorkerMultiplier_Base = 0.0 autoReadOnly
Float Function GetControlProvidedWorkerMultiplier(Int aiWorkshopID)
	return fControlProvidedWorkerMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedWorkerMultiplierModifier
EndFunction
Float Property fControlProvidedGuardMultiplier_Base = 2.0 autoReadOnly
Float Function GetControlProvidedGuardMultiplier(Int aiWorkshopID)
	return fControlProvidedGuardMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedGuardMultiplierModifier
EndFunction
Float Property fControlProvidedRankMultiplier_Base = 0.25 autoReadOnly ; 0.25 means double at legend rank
Float Function GetControlProvidedRankMultiplier(Int aiWorkshopID)
	return fControlProvidedRankMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedRankMultiplierModifier
EndFunction
Float Property fControlProvidedLinkedPatrolBonusPerWarrior_Base = 10.0 autoReadOnly
Float Function GetControlProvidedLinkedPatrolBonusPerWarrior(Int aiWorkshopID)
	return fControlProvidedLinkedPatrolBonusPerWarrior_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedLinkedPatrolPerWarriorModifier
EndFunction

Float Property fHQProvidedWages = 50.0 autoReadOnly
Float Property fHQProvidedRations = 50.0 autoReadOnly
Float Property fHQProvidedEquipment = 50.0 autoReadOnly

; Recruit values
Int Property iWagesRequiredPerSoldier_Base = 10 autoReadOnly
Int Function GetWagesRequiredPerSoldier(Int aiWorkshopID)
	return iWagesRequiredPerSoldier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iWagesRequiredPerSoldierModifier	
EndFunction
Int Property iRationsRequiredPerSoldier_Base = 10 autoReadOnly
Int Function GetRationsRequiredPerSoldier(Int aiWorkshopID)
	return iRationsRequiredPerSoldier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iRationsRequiredPerSoldierModifier	
EndFunction
Int Property iEquipmentRequiredPerSoldier_Base = 10 autoReadOnly
Int Function GetEquipmentRequiredPerSoldier(Int aiWorkshopID)
	return iEquipmentRequiredPerSoldier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iEquipmentRequiredPerSoldierModifier	
EndFunction

; Worker values
Float Property fWorkerProductionMultiplier_Base = 1.0 autoReadOnly ; 1.0 = Double since the production is calculated as a bonus and added to the base
Float Function GetWorkerProductionMultiplier(Int aiWorkshopID)
	return fWorkerProductionMultiplier_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).fWorkerProductionMultiplierModifier
EndFunction
Int Property iWorkerProductionBonus_Base = 0 autoReadOnly 
Int Function GetWorkerProductionBonus(Int aiWorkshopID)
	; Used by leader traits to add a bonus to worker production
	return iWorkerProductionBonus_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iWorkerProductionModifier	
EndFunction


; Civilian Values
Int Property iWagesRequiredPerCivilian_Base = 0 autoReadOnly
Int Function GetWagesRequiredPerCivilian(Int aiWorkshopID)
	return iWagesRequiredPerCivilian_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iWagesRequiredPerCivilianModifier	
EndFunction
Int Property iRationsRequiredPerCivilian_Base = 10 autoReadOnly
Int Function GetRationsRequiredPerCivilian(Int aiWorkshopID)
	return iRationsRequiredPerCivilian_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iRationsRequiredPerCivilianModifier	
EndFunction
Int Property iEquipmentRequiredPerCivilian_Base = 0 autoReadOnly
Int Function GetEquipmentRequiredPerCivilian(Int aiWorkshopID)
	return iEquipmentRequiredPerCivilian_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iEquipmentRequiredPerCivilianModifier	
EndFunction

; Robot Values
Int Property iWagesRequiredPerRobot_Base = 0 autoReadOnly
Int Function GetWagesRequiredPerRobot(Int aiWorkshopID)
	return iWagesRequiredPerRobot_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iWagesRequiredPerRobotModifier	
EndFunction
Int Property iRationsRequiredPerRobot_Base = 0 autoReadOnly
Int Function GetRationsRequiredPerRobot(Int aiWorkshopID)
	return iRationsRequiredPerRobot_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iRationsRequiredPerRobotModifier	
EndFunction
Int Property iEquipmentRequiredPerRobot_Base = 20 autoReadOnly ; High equipment cost to balance lack of bed requirement
Int Function GetEquipmentRequiredPerRobot(Int aiWorkshopID)
	return iEquipmentRequiredPerRobot_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iEquipmentRequiredPerRobotModifier	
EndFunction


; Captive Values
Int Property iWagesRequiredPerCaptive_Base = 0 autoReadOnly
Int Function GetWagesRequiredPerCaptive(Int aiWorkshopID)
	return iWagesRequiredPerCaptive_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iWagesRequiredPerCaptiveModifier	
EndFunction
Int Property iRationsRequiredPerCaptive_Base = 5 autoReadOnly ; Half-Rations
Int Function GetRationsRequiredPerCaptive(Int aiWorkshopID)
	return iRationsRequiredPerCaptive_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iRationsRequiredPerCaptiveModifier	
EndFunction
Int Property iEquipmentRequiredPerCaptive_Base = 0 autoReadOnly
Int Function GetEquipmentRequiredPerCaptive(Int aiWorkshopID)
	return iEquipmentRequiredPerCaptive_Base + OutpostManager.GetOutpostDataStore(aiWorkshopID).iEquipmentRequiredPerCaptiveModifier	
EndFunction
Int Property iControlProvidedPerCaptive_Base = -20 autoReadOnly ; Extra Control Required
Int Function GetControlProvidedPerCaptive(Int aiWorkshopID)
	return iControlProvidedPerCaptive_Base + (OutpostManager.GetOutpostDataStore(aiWorkshopID).fControlProvidedCaptiveModifier as Int)	
EndFunction


String sConquerorLog = "Conqueror" Const

String Property sOutpostHUDWidget = "Conqueror_OutpostHUD.swf" autoReadOnly
String Property sFactionHUDWidget = "Conqueror_FactionHUD.swf" autoReadOnly

int Property iHUD_ShowWidget = 201 AutoReadOnly ; All widgets will share this
int Property iHUD_HideWidget = 202 AutoReadOnly ; All widgets will share this
int Property iHUD_HighlightWidget = 203 AutoReadOnly ; All widgets will share this
int Property iHUD_UnHighlightWidget = 204 AutoReadOnly ; All widgets will share this

; Indexes of the NPCClasses array - Copy of indexes from OutpostManager to reduce cross-talk
int Property iNPCType_Settler = 0 autoReadOnly
int Property iNPCType_Civilian = 1 autoReadOnly
int Property iNPCType_Children = 2 autoReadOnly
int Property iNPCType_Robot = 3 autoReadOnly
int Property iNPCType_Warrior = 4 autoReadOnly
int Property iNPCType_Worker = 5 autoReadOnly
int Property iNPCType_Guard = 6 autoReadOnly
int Property iNPCType_Captive = 7 autoReadOnly
int Property iNPCType_Patrol = 8 autoReadOnly
int Property iNPCType_Supplier = 9 autoReadOnly
int Property iNPCType_Leader = 10 autoReadOnly
int Property iNPCType_PersonalGuard = 11 autoReadOnly

; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	WorkshopFramework:MainQuest Property WSFWMain Auto Const Mandatory
	WorkshopFramework:HUDFrameworkManager Property HUDFrameworkManager Auto Const Mandatory
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlements:SimParentScript Property SimParent Auto Const Mandatory
	AutoBuilder:AutoBuildParentScript Property AutoBuildParent Auto Const Mandatory
	SimSettlementsConqueror:FactionManager Property FactionManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	HUDPreset[] Property HUDPresets Auto Const Mandatory
EndGroup

Group ActorValues
	; TODO - Implement these AVs so we can use them to apply bonuses to things
	ActorValue Property Resource_Wages Auto Const Mandatory
	ActorValue Property Resource_Rations Auto Const Mandatory
	ActorValue Property Resource_Equipment Auto Const Mandatory
	ActorValue Property Resource_ControlBonus Auto Const Mandatory
	ActorValue Property Resource_MoraleBonus Auto Const Mandatory
	; TODO - Are these population AVs of any use??
	ActorValue Property Population_Captives Auto Const Mandatory
	ActorValue Property Population_Civilians Auto Const Mandatory
	ActorValue Property Population_Patrols Auto Const Mandatory
	ActorValue Property Population_Warriors Auto Const Mandatory
	ActorValue Property Population_Workers Auto Const Mandatory
	
	ActorValue Property SafetyAV Auto Const Mandatory
	ActorValue Property HappinessAV Auto Const Mandatory
	ActorValue Property HappinessTargetAV Auto Const Mandatory
	ActorValue Property PopulationAV Auto Const Mandatory
	ActorValue Property BedAV Auto Const Mandatory
	ActorValue Property SoldierLevel Auto Const Mandatory
EndGroup

Group Aliases
	LocationAlias Property SettlementLocationNameAlias Auto Const Mandatory
	ReferenceAlias Property FactionNameAlias Auto Const Mandatory
	{ Linked to OutpostManager's version }
	ReferenceAlias Property SettlementReportFactionNameAlias Auto Const Mandatory
	ReferenceAlias Property SettlementReportAlias Auto Const Mandatory
	{ Holds the spawned book record for showing settlement reports }
	ReferenceAlias Property ScoutReportAlias Auto Const Mandatory
	{ Holds the spawned book record for showing scout reports }
	
	ReferenceAlias Property SettlementLeaderNameAlias Auto Const Mandatory
EndGroup

Group Assets
	Book Property SettlementReportForm Auto Const Mandatory
	Book Property ScoutReportForm Auto Const Mandatory
	Form Property LabelForm_MainBase Auto Const Mandatory
	Form Property LabelForm_Outpost Auto Const Mandatory
	Form Property LabelForm_Settlement Auto Const Mandatory
	Form Property LabelForm_Vassal Auto Const Mandatory
EndGroup

Group Globals
	GlobalVariable Property Setting_WidgetNudgeIncrement Auto Const Mandatory
	GlobalVariable Property Setting_WidgetNudgeScaleIncrement Auto Const Mandatory
	GlobalVariable Property Setting_HUDDisplay Auto Const Mandatory
EndGroup

Group InstanceGlobals
	GlobalVariable Property Instance_SettlementReport_ControlPercent Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_MoralePercent Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Wages Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Rations Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Equipment Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Captives Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Children Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Civilians Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Guards Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Leaders Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Patrols Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_PatrolsInbound Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Robots Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Settlers Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Suppliers Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Warriors Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Workers Auto Const Mandatory
	GlobalVariable Property Instance_SettlementReport_Turrets Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property PlotType_Agricultural Auto Const Mandatory
	Keyword Property PlotType_Commercial Auto Const Mandatory
	Keyword Property PlotType_Industrial Auto Const Mandatory
	Keyword Property PlotType_Martial Auto Const Mandatory
	Keyword Property PlotType_Recreational Auto Const Mandatory
	Keyword Property PlotType_Residential Auto Const Mandatory
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	Keyword Property SpecialUnitKeyword Auto Const Mandatory
	Keyword Property LinkPatrolEnd Auto Const Mandatory
	Keyword Property LinkPatrolStart Auto Const Mandatory	
	Keyword Property ConquerorMechanicsOutpostKeyword Auto Const Mandatory
	Keyword Property ConquerorMechanicsVassalKeyword Auto Const Mandatory
	Keyword Property SleepFurnitureKeyword Auto Const Mandatory
	Keyword Property WorkshopLinkCenter Auto Const Mandatory
	Keyword Property ActorTypeTurret Auto Const Mandatory
EndGroup

Group LocRefTypes
	LocationRefType Property CemeteryL1 Auto Const Mandatory
	LocationRefType Property CemeteryL2 Auto Const Mandatory
	LocationRefType Property CemeteryL3 Auto Const Mandatory
	LocationRefType Property PrisonL1 Auto Const Mandatory
	LocationRefType Property PrisonL2 Auto Const Mandatory
	LocationRefType Property PrisonL3 Auto Const Mandatory
EndGroup

Group Messages
	Message Property HUDMessage_OutpostHUD_ChangeSettlement Auto Const Mandatory
	Message Property HUDMessage_FactionHUD_ChangeSettlement Auto Const Mandatory	
	Message Property HUDMessage_OutpostHUD_UpdateData Auto Const Mandatory
	Message Property HUDMessage_FactionHUD_UpdateData Auto Const Mandatory
	
	Message Property WagesExplanation Auto Const Mandatory
	Message Property RationsExplanation Auto Const Mandatory
	Message Property EquipmentExplanation Auto Const Mandatory
EndGroup


; -------------------------------------------
; Dynamic Properties
; -------------------------------------------

Float Property fOutpostHUDWidgetX = 320.0 Auto Hidden
Float Property fOutpostHUDWidgetY = 650.0 Auto Hidden
Float Property fOutpostHUDScale = 1.0 Auto Hidden

Float Property fFactionHUDWidgetX = 657.0 Auto Hidden
Float Property fFactionHUDWidgetY = 650.0 Auto Hidden
Float Property fFactionHUDScale = 1.0 Auto Hidden

Int Property iCurrentHUDPresetIndex = 0 Auto Hidden Conditional
Float Property fScaleOverride = 0.0 Auto Hidden Conditional

; -------------------------------------------
; Vars
; -------------------------------------------

Bool Property bExplanationShown_Wages = false Auto Hidden
Bool Property bExplanationShown_Rations = false Auto Hidden
Bool Property bExplanationShown_Equipment = false Auto Hidden

; HUDFramework
Bool bOutpostHUDDisplayed = false Conditional
Bool bFactionHUDDisplayed = false Conditional
Bool bHUDLoaded = false Conditional

Bool bHUDLock = false ; Prevent delayed ExitSettlement events from hiding the hud immediately after its displayed
Bool bOutpostRecalculateBlock = false
Bool bFactionRecalculateBlock = false

WorkshopScript kCurrentWorkshop

AutoBuilder:DynamicDataStore[] DataStorePointers

; -----------------------------------
; States
; -----------------------------------

State NoHud
	Function UpdateOutpostHUD(WorkshopScript akWorkshopRef = None)
	EndFunction
	
	Function ShowOutpostHUD(WorkshopScript akWorkshopRef)
	EndFunction
	
	Function HideOutpostHUD()
	EndFunction
	
	Function UpdateFactionHUD(WorkshopScript akWorkshopRef = None)
	EndFunction
	
	Function ShowFactionHUD(WorkshopScript akWorkshopRef)
	EndFunction
	
	Function HideFactionHUD()
	EndFunction
EndState

; -------------------------------------------
; Events
; -------------------------------------------

Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_RegisterHUDWidgets)
		RegisterHUDWidgets()
	elseif(aiTimerID == iTimerID_HideHUD)
		if( ! ShouldShowHUD())
			HideOutpostHUD()
			HideFactionHUD()
		endif
	elseif(aiTimerID == iTimerID_UnlockHUD)
		bHUDLock = false
	endif
EndEvent


Event WorkshopFramework:MainQuest.PlayerEnteredSettlement(WorkshopFramework:MainQuest akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = currentWorkshop
	akArgs[1] = lastWorkshop
	akArgs[2] = bLastSettlementUnloaded ; If lastWorkshop == currentWorkshop && bLastSettlementUnloaded - it means the player traveled far enough to unload the last settlement, but never visited a new one in between
	/;
	WorkshopScript enteredSettlement = akArgs[0] as WorkshopScript
	if(enteredSettlement != None)
		SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(enteredSettlement.GetWorkshopID())
		
		kCurrentWorkshop = enteredSettlement
		if(thisDataStore && thisDataStore.bPlayerOperated)
			if(enteredSettlement.HasKeyword(ConquerorMechanicsOutpostKeyword) || enteredSettlement.HasKeyword(ConquerorMechanicsVassalKeyword))
				;Debug.Notification("PlayerEnteredSettlement")
				bHUDLock = true
				StartTimer(2.0, iTimerID_UnlockHUD)
				CancelTimer(iTimerID_HideHUD)
				
				if(PlayerRef.IsInPowerArmor())
					HUDFrameworkManager.ShowHUDWidgetsInWorkshopMode()
				endif
				
				ShowOutpostHUD(enteredSettlement)
				ShowFactionHUD(enteredSettlement)
				
				Utility.Wait(2.0)
				
				if(akArgs[0] as ObjectReference != akArgs[1] as ObjectReference)
					; Recalculate all data and update
					if(ShouldShowHUD())
						ForceUpdateHUD(enteredSettlement)
					else
						; Just recalculate the data in case player displays the hud
						RecalculateFactionData(OutpostManager.GetFactionControlData(enteredSettlement))
						RecalculateOutpostData(enteredSettlement)
					endif
				else
					; Just use our stored data and update the UI
					UpdateFactionHUD()
					UpdateOutpostHUD()
				endif		
			else
				HideOutpostHUD()
				HideFactionHUD()
			endif
		endif
	endif
EndEvent


Event WorkshopFramework:MainQuest.PlayerExitedSettlement(WorkshopFramework:MainQuest akSenderRef, Var[] akArgs)
	;/
	akArgs[0] = lastWorkshop
	akArgs[1] = bLastSettlementLoaded ; bLastSettlementLoaded == true, there's a chance the player is still hanging out near the settlement edge so might be worth waiting some number of seconds in case another PlayerEnteredSettlement event fires before acting
	/;
	WorkshopScript exitedSettlement = akArgs[0] as WorkshopScript
	
	if( ! ShouldShowHUD())
		StartTimer(2.0, iTimerID_HideHUD)
	endif
EndEvent


Event ObjectReference.OnWorkshopObjectPlaced(ObjectReference akSender, ObjectReference akBuiltRef)
	if(akBuiltRef.HasKeyword(SleepFurnitureKeyword))
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akSender as WorkshopScript)
		
		if(thisFactionDataStore)
			thisFactionDataStore.iBedsTotal += 1
			
			UpdateFactionHUD()
		endif
	endif
EndEvent

Event ObjectReference.OnWorkshopObjectDestroyed(ObjectReference akSender, ObjectReference akDestroyedRef)
	if(akDestroyedRef as SimSettlements:SimPlot)
		AdjustPlotGeneratedResources(akDestroyedRef as SimSettlements:SimPlot, 0, (akDestroyedRef as SimSettlements:SimPlot).CurrentLevel)
	elseif(akDestroyedRef.HasKeyword(SleepFurnitureKeyword))
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akSender as WorkshopScript)
		
		if(thisFactionDataStore)
			thisFactionDataStore.iBedsTotal -= 1
			
			UpdateFactionHUD()
		endif
	endif
EndEvent


Event AutoBuilder:AutoBuildParentScript.OnPlotLevelChanged(AutoBuilder:AutoBuildParentScript akSender, Var[] akArgs)
	; 0 = PlotRef, 1 = previous level, 2 = next level, 3 = isBuildingComplete
	SimSettlements:SimPlot akPlotRef = akArgs[0] as SimSettlements:SimPlot
	
	if(akPlotRef)
		int iPreviousLevel = akArgs[1] as Int
		int iCurrentLevel = akArgs[2] as Int
		
		AdjustPlotGeneratedResources(akPlotRef, iCurrentLevel, iPreviousLevel)
	endif
EndEvent


Event WorkshopParentScript.WorkshopEnterMenu(WorkshopParentScript akSenderRef, Var[] akArgs)
	;/
	kargs[0] = None ; This appears to be a design decision so they could send the same sets of args to the tutorial quest
	kargs[1] = workshopRef
	kargs[2] = bEnteredWorkshopMode ; Added with our version of scripts
	/;
	
	WorkshopScript thisWorkshop = akArgs[1] as WorkshopScript
	if(thisWorkshop)
		SimSettlementsConqueror:OutpostData DataStore = OutpostManager.GetOutpostDataStore(thisWorkshop.GetWorkshopID())
		
		Bool bEntered = akArgs[2] as Bool
		if(thisWorkshop && DataStore && DataStore.bPlayerOperated && (thisWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword) || thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword)))
			Bool bShouldShow = ShouldShowHUD()
			
			if(bEntered && bShouldShow)
				ForceUpdateHUD(akArgs[1] as WorkshopScript)
			elseif( ! bShouldShow)
				HideFactionHUD()
				HideOutpostHUD()
			endif
		endif
	endif
EndEvent


; -------------------------------------------
; Event Handlers
; -------------------------------------------

Function HandleQuestInit()
	Parent.HandleQuestInit()
	
	QuestEventFallbackCode()
EndFunction

Function HandleGameLoaded()
	Parent.HandleGameLoaded()
	
	bHUDLoaded = false
	
	QuestEventFallbackCode()
	
	SetupSettlementReportAlias()
	SetupScoutReportAlias()
EndFunction

Function QuestEventFallbackCode()
	RegisterForCustomEvent(WSFWMain, "PlayerEnteredSettlement")
	RegisterForCustomEvent(WSFWMain, "PlayerExitedSettlement")
	RegisterForCustomEvent(AutoBuildParent, "OnPlotLevelChanged")
	RegisterForCustomEvent(WorkshopParent, "WorkshopEnterMenu")
	RegisterHUDWidgets()
	RegisterForWorkshopEvents()
EndFunction


Function RegisterForWorkshopEvents()
	WorkshopScript[] Workshops = WorkshopParent.Workshops
	
	int i = 0
	while(i < Workshops.Length)
		if(Workshops[i] == None)
			ModTraceCustom(sConquerorLog, "[ResourceManager] Failed to register for events from workshops array index " + i + ", game reports it has a None entry.")
		else
			RegisterForRemoteEvent(Workshops[i], "OnWorkshopObjectPlaced")
			RegisterForRemoteEvent(Workshops[i], "OnWorkshopObjectDestroyed")
		endif
		
		i += 1
	endWhile
EndFunction

; -------------------------------------------
; Functions
; -------------------------------------------


Float Function GetControlProvided(Int aiClassIndex, Int aiWorkshopID, Int aiLevel = -1, SimSettlements:FactionUnitData aSpecialUnitData = None)
	Float fBaseControl = GetControlProvidedPerSoldier(aiWorkshopID)
	if(aiLevel >= 0)
		fBaseControl *= 1 + (GetControlProvidedRankMultiplier(aiWorkshopID) * aiLevel)
	elseif(aSpecialUnitData != None && aSpecialUnitData.iControlModifier != -1)
		fBaseControl += aSpecialUnitData.iControlModifier
	endif
	
	if(aiClassIndex == iNPCType_Guard)
		return fBaseControl * GetControlProvidedGuardMultiplier(aiWorkshopID)
	elseif(aiClassIndex == iNPCType_Patrol)
		return fBaseControl * GetControlProvidedPatrolMultiplier(aiWorkshopID)
	elseif(aiClassIndex == iNPCType_Warrior)
		return fBaseControl * GetControlProvidedWarriorMultiplier(aiWorkshopID)
	elseif(aiClassIndex == iNPCType_Worker)
		return fBaseControl * GetControlProvidedWorkerMultiplier(aiWorkshopID)
	elseif(aiClassIndex == iNPCType_Captive)
		return GetControlProvidedPerCaptive(aiWorkshopID)
	else
		return 0.0	
	endif
EndFunction


Function HUD_WidgetLoaded(string asWidget)
	bHUDLoaded = true
	
	Debug.Trace("HUDToggle: Conqueror HUD Framework Widget " + asWidget + " successfully loaded!")
EndFunction


Function RegisterHUDWidgets()
	; Register HUDFramework widgets - use WorkshopFramework
	HUDFrameworkManager.RegisterWidget(Self as ScriptObject, sFactionHUDWidget, fFactionHUDWidgetX, fFactionHUDWidgetY, false, false)
	HUDFrameworkManager.RegisterWidget(Self as ScriptObject, sOutpostHUDWidget, fOutpostHUDWidgetX, fOutpostHUDWidgetY, false, false)
	
	bHUDLoaded = true
	
	WorkshopScript nearestWorkshop = WorkshopFramework:WSFW_API.GetNearestWorkshop(PlayerRef)
	; Sanity check to nearestWorkshop
	if(nearestWorkshop && PlayerRef.IsWithinBuildableArea(nearestWorkshop) && (nearestWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword) || nearestWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword)))
		Utility.Wait(6.0) ; Give the hud a moment to fade in
		
		ShowOutpostHUD(nearestWorkshop)
		ShowFactionHUD(nearestWorkshop)
		
		ForceUpdateHUD(nearestWorkshop)
	endif
EndFunction


Function SetupSettlementReportAlias()
	if( ! SettlementReportAlias.GetRef())
		ObjectReference akReport = PlayerRef.PlaceAtMe(SettlementReportForm, 1, true, false)
		if(akReport)
			akReport.AddKeyword(FactionManager.PreventTSExport)
			akReport.SetPosition(0.0, 0.0, -100000.0)
			SettlementReportAlias.ForceRefTo(akReport)
		endif
	endif
EndFunction


Function SetupScoutReportAlias()
	if( ! ScoutReportAlias.GetRef())
		ObjectReference akReport = PlayerRef.PlaceAtMe(ScoutReportForm, 1, true, false)
		if(akReport)
			akReport.AddKeyword(FactionManager.PreventTSExport)
			akReport.SetPosition(0.0, 0.0, -100000.0)
			ScoutReportAlias.ForceRefTo(akReport)
		endif
	endif
EndFunction

Function UpdateSettlementReportGlobals(WorkshopScript akWorkshopRef = None)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		return
	endif
	
	SimSettlementsConqueror:OutpostData thisOutpostDataStore = OutpostManager.GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	; Control
	Float fControlPercentage = 1.0
	if(thisOutpostDataStore.fControlNeeds > 0)
		fControlPercentage = thisOutpostDataStore.fControlGenerated/thisOutpostDataStore.fControlNeeds
	endif
	Instance_SettlementReport_ControlPercent.SetValueInt(Math.Floor(Math.Min(100, Math.Floor(fControlPercentage*100))))
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_ControlPercent)
	; Morale
	Instance_SettlementReport_MoralePercent.SetValueInt(Math.Floor(Math.Min(100, Math.Floor(thisOutpostDataStore.fMoraleGenerated))))
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_MoralePercent)
	; WRE
	Instance_SettlementReport_Wages.SetValueInt(thisOutpostDataStore.iWages)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Wages)
	Instance_SettlementReport_Rations.SetValueInt(thisOutpostDataStore.iRations)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Rations)
	Instance_SettlementReport_Equipment.SetValueInt(thisOutpostDataStore.iEquipment)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Equipment)
	; Roles
	Instance_SettlementReport_Captives.SetValueInt(thisOutpostDataStore.iCaptiveCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Captives)
	Instance_SettlementReport_Civilians.SetValueInt(thisOutpostDataStore.iCivilianCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Civilians)
	Instance_SettlementReport_Guards.SetValueInt(thisOutpostDataStore.iGuardCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Guards)
	Instance_SettlementReport_Leaders.SetValueInt(thisOutpostDataStore.iLeaderCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Leaders)
	Instance_SettlementReport_Patrols.SetValueInt(thisOutpostDataStore.iPatrolCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Patrols)
	Instance_SettlementReport_PatrolsInbound.SetValueInt(thisOutpostDataStore.iInboundPatrols)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_PatrolsInbound)
	Instance_SettlementReport_Suppliers.SetValueInt(thisOutpostDataStore.iSupplierCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Suppliers)
	Instance_SettlementReport_Warriors.SetValueInt(thisOutpostDataStore.iWarriorCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Warriors)
	Instance_SettlementReport_Workers.SetValueInt(thisOutpostDataStore.iWorkerCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Workers)
	
	; Turret Count
	ObjectReference[] kTurretRefs = akWorkshopRef.GetWorkshopResourceObjects(SafetyAV)
	int i = 0
	int iTurretCount = 0
	while(i < kTurretRefs.Length)
		if(kTurretRefs[i].HasKeyword(ActorTypeTurret))
			iTurretCount += 1
		endif
		
		i += 1
	endWhile
	
	Instance_SettlementReport_Turrets.SetValueInt(iTurretCount)
	UpdateCurrentInstanceGlobal(Instance_SettlementReport_Turrets)
EndFunction


Function ViewSettlementReport(WorkshopScript akWorkshopRef)
	ObjectReference kReportRef = SettlementReportAlias.GetRef()
	
	if(kReportRef)
		kReportRef.AddTextReplacementData("SettlementName", akWorkshopRef.myLocation)
		
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
		
		Form SettlementTypeLabel = LabelForm_Settlement
		Form SettlementLeaderLabel
		if(thisFactionDataStore != None)
			if(thisFactionDataStore.MainOutpost == akWorkshopRef)
				SettlementTypeLabel = LabelForm_MainBase
			elseif(akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword))
				SettlementTypeLabel = LabelForm_Outpost
			elseif(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
				SettlementTypeLabel = LabelForm_Vassal
			endif
			
			SettlementReportFactionNameAlias.ForceRefTo(thisFactionDataStore.kFactionNameHolderRef)
		else
			SettlementReportFactionNameAlias.ForceRefTo(OutpostManager.NAPlaceholderName.GetRef())
		endif
		
		Actor kLeaderRef = OutpostManager.CityPlanManager.GetSettlementLeader(akWorkshopRef)
		if(kLeaderRef)
			SettlementLeaderNameAlias.ForceRefTo(kLeaderRef)
		else
			SettlementLeaderNameAlias.ForceRefTo(OutpostManager.NAPlaceholderName.GetRef())
		endif
		
		kReportRef.AddTextReplacementData("SettlementType", SettlementTypeLabel)
		
		UpdateSettlementReportGlobals(akWorkshopRef)
		
		kReportRef.Activate(PlayerRef)
	endif
EndFunction


Function ViewScoutReport(WorkshopScript akWorkshopRef)
	ObjectReference kReportRef = ScoutReportAlias.GetRef()
	
	if(kReportRef)
		kReportRef.AddTextReplacementData("SettlementName", akWorkshopRef.myLocation)
		
		SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
		
		Form SettlementTypeLabel = LabelForm_Settlement
		Form SettlementLeaderLabel
		if(thisFactionDataStore != None)
			if(thisFactionDataStore.MainOutpost == akWorkshopRef)
				SettlementTypeLabel = LabelForm_MainBase
			elseif(akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword))
				SettlementTypeLabel = LabelForm_Outpost
			elseif(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
				SettlementTypeLabel = LabelForm_Vassal
			endif
			
			SettlementReportFactionNameAlias.ForceRefTo(thisFactionDataStore.kFactionNameHolderRef)
		else
			SettlementReportFactionNameAlias.ForceRefTo(OutpostManager.NAPlaceholderName.GetRef())
		endif
		
		Actor kLeaderRef = OutpostManager.CityPlanManager.GetSettlementLeader(akWorkshopRef)
		if(kLeaderRef)
			SettlementLeaderNameAlias.ForceRefTo(kLeaderRef)
		else
			SettlementLeaderNameAlias.ForceRefTo(OutpostManager.NAPlaceholderName.GetRef())
		endif
		
		kReportRef.AddTextReplacementData("SettlementType", SettlementTypeLabel)
		
		UpdateSettlementReportGlobals(akWorkshopRef)
		
		kReportRef.Activate(PlayerRef)
	endif
EndFunction



Function ForceUpdateHUD(WorkshopScript akWorkshopRef = None)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		return
	endif
	
	RecalculateOutpostData(akWorkshopRef)
	UpdateOutpostHUD(akWorkshopRef)
	RecalculateFactionData(OutpostManager.GetFactionControlData(akWorkshopRef))
	UpdateFactionHUD()
EndFunction


Function UpdateHUD(WorkshopScript akWorkshopRef = None)
	if( ! akWorkshopRef)
		akWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
	endif
	
	if( ! akWorkshopRef)
		return
	endif
	
	UpdateOutpostHUD(akWorkshopRef)
	UpdateFactionHUD(akWorkshopRef)
EndFunction


Function RecalculateOutpostData(WorkshopScript akWorkshopRef)
	if( ! akWorkshopRef)
		return
	endif
	
	if(bOutpostRecalculateBlock)
		return
	endif
	
	bOutpostRecalculateBlock = true
	
	Bool bIsVassal = akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword)
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	Float fCurrentOutpost_ControlGenerated = 0
	Float fCurrentOutpost_MoraleGenerated = 0
	Float fCurrentOutpost_ControlNeeds = 0
	Float fCurrentOutpost_ControlPercentage = 1.0
	Float fCurrentOutpost_MoralePercentage = 1.0
	Float fWorkerProductionMultiplier = GetWorkerProductionMultiplier(iWorkshopID)
	Int iCurrentOutpost_MoraleBonus = 0
	Int iCurrentOutpost_Warriors = 0
	Int iCurrentOutpost_Patrols = 0
	Int iCurrentOutpost_Workers = 0
	Int iCurrentOutpost_Guards = 0
	Int iCurrentOutpost_Civilians = 0
	Int iCurrentOutpost_Suppliers = 0
	Int iCurrentOutpost_Leaders = 0
	Int iCurrentOutpost_Captives = 0
	Int iCurrentOutpost_Robots = 0
	Int iCurrentOutpost_PersonalGuards = 0
	
	int[] iRankedSoldierCounts = new Int[SoldierManager.iMaxSoldierLevel + 1]
	
	
	SimSettlementsConqueror:OutpostData thisOutpostDataStore = OutpostManager.GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	SimSettlements:FactionControlData thisFactionControl = thisOutpostDataStore.ControllingFactionOverrides
	
	Float fControlModifier = thisOutpostDataStore.fControlModifier
	if(fControlModifier > 0)
		fCurrentOutpost_ControlGenerated += fControlModifier
	elseif(fControlModifier < 0)
		fCurrentOutpost_ControlNeeds += -1 * fControlModifier
	endif
	
	if(thisFactionControl == None)
		bOutpostRecalculateBlock = false
		return
	endif
	
	; Find NPCs
	Actor[] kNPCRefs = SoldierManager.GetWorkshopActors(akWorkshopRef)
	NPCClass[] NPCClasses = SoldierManager.NPCClasses
	int iWorkerBonus_Wages = 0
	int iWorkerBonus_Rations = 0
	int iWorkerBonus_Equipment = 0
	int iGuardSubtract_Wages = 0
	int iGuardSubtract_Rations = 0
	int iGuardSubtract_Equipment = 0
	int iPopulation = akWorkshopRef.GetBaseValue(PopulationAV) as Int
	
	int i = 0
	while(i < kNPCRefs.Length)
		if(kNPCRefs[i] != None)
			bool bClassFound = false
			int j = 0
			while(j < NPCClasses.Length && ! bClassFound)
				if(kNPCRefs[i].HasKeyword(NPCClasses[j].ClassKeyword))
					bClassFound = true
					int iLevel = -1
					bool bIsSpecialUnit = kNPCRefs[i].HasKeyword(SpecialUnitKeyword)
					
					if( ! bIsSpecialUnit)
						iLevel = kNPCRefs[i].GetValue(SoldierLevel) as Int
					endif
					
					Float fControlValue = GetControlProvided(j, iWorkshopID, iLevel, GetFactionUnitData(kNPCRefs[i], thisFactionControl))
					
					; ModTraceCustom(sConquerorLog, kNPCRefs[i] + " >>>>>> Control Provided: " + fControlValue)
					
					fCurrentOutpost_ControlGenerated += fControlValue
					
					if(j == iNPCType_Settler || j == iNPCType_Civilian || j == iNPCType_Children)
						iCurrentOutpost_Civilians += 1
					elseif(j == iNPCType_Robot)
						iCurrentOutpost_Robots += 1
					elseif(j == iNPCType_Supplier)
						iCurrentOutpost_Suppliers += 1
					elseif(j == iNPCType_Leader)
						iCurrentOutpost_Leaders += 1
					elseif(j == iNPCType_Captive)
						iCurrentOutpost_Captives += 1
					elseif(j == iNPCType_Warrior)
						iCurrentOutpost_Warriors += 1
						
						if(iLevel >= 0)
							iRankedSoldierCounts[iLevel] += 1
						endif
					elseif(j == iNPCType_Worker)
						iCurrentOutpost_Workers += 1
					elseif(j == iNPCType_Guard)
						iCurrentOutpost_Guards += 1
					elseif(j == iNPCType_Patrol)
						iCurrentOutpost_Patrols += 1
					elseif(j == iNPCType_PersonalGuard)
						iCurrentOutpost_PersonalGuards += 1
					endif
					
					
					if(j == iNPCType_Worker || j == iNPCType_Captive || j == iNPCType_Guard || j == iNPCType_PersonalGuard)
						ObjectReference[] OwnedRefs = akWorkshopRef.GetWorkshopOwnedObjects(kNPCRefs[i])
						
						if(OwnedRefs.Length > 0)
							int iOwnedIndex = 0
							while(iOwnedIndex < OwnedRefs.Length)
								SimSettlements:SimPlot asPlot = OwnedRefs[iOwnedIndex] as SimSettlements:SimPlot
								if(asPlot)
									int iProduced = 0
									if(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Agricultural)
										iProduced = Math.Ceiling((asPlot.CurrentLevel+1) * GetRationsPerAgriculturalLevel(iWorkshopID))
										
										if(j == iNPCType_Worker || j == iNPCType_Captive)
											iWorkerBonus_Rations += Math.Ceiling(iProduced * fWorkerProductionMultiplier)
										elseif(j == iNPCType_Guard || j == iNPCType_PersonalGuard)
											iGuardSubtract_Rations -= iProduced
										endif										
									elseif(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Commercial)
										iProduced = Math.Ceiling((asPlot.CurrentLevel+1) * GetWagesPerCommercialLevel(iWorkshopID))
										
										if(j == iNPCType_Worker || j == iNPCType_Captive)
											iWorkerBonus_Wages += Math.Ceiling(iProduced * fWorkerProductionMultiplier)
										elseif(j == iNPCType_Guard || j == iNPCType_PersonalGuard)
											iGuardSubtract_Wages -= iProduced
										endif
									elseif(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Industrial)
										iProduced = Math.Ceiling((asPlot.CurrentLevel+1) * GetEquipmentPerIndustrialLevel(iWorkshopID))
										
										if(j == iNPCType_Worker || j == iNPCType_Captive)
											iWorkerBonus_Equipment += Math.Ceiling(iProduced * fWorkerProductionMultiplier)
										elseif(j == iNPCType_Guard || j == iNPCType_PersonalGuard)
											iGuardSubtract_Equipment -= iProduced
										endif
									endif
								endif
								
								iOwnedIndex += 1
							endWhile
						endif
					endif
				endif				
				
				j += 1
			endWhile		
			
			if( ! bClassFound)
				; Unknown class found - assume civilian
				iCurrentOutpost_Civilians += 1
			endif
		endif
		
		i += 1
	endWhile
	
	if(iPopulation > kNPCRefs.Length)
		iCurrentOutpost_Civilians += iPopulation - kNPCRefs.Length
	endif	
	
	; Finally grab all linked patrols to add their control (Patrols provide control benefit to both settlements)
	ObjectReference[] kPatrols
	ObjectReference kCenter = akWorkshopRef.GetLinkedRef(WorkshopLinkCenter)
	if(kCenter != None)
		kPatrols = kCenter.GetLinkedRefChildren(LinkPatrolEnd)
	else
		kPatrols = akWorkshopRef.GetLinkedRefChildren(LinkPatrolEnd)
	endif
	
	WorkshopScript[] kLinkedOutposts = new WorkshopScript[0]
	i = 0
	int iInboundPatrols = 0
	int iLinkedWarriorsInRange = 0
	Bool bCountRobotsTowardsPatrolBenefits = thisOutpostDataStore.bCountRobotsTowardsPatrolBenefits
	while(i < kPatrols.Length)
		iInboundPatrols += 1 
		
		WorkshopScript kOriginWorkshop = SoldierManager.GetLinkedPatrolWorkshop(kPatrols[i] as Actor)
		int iOriginWorkshopID = kOriginWorkshop.GetWorkshopID()
		if(kOriginWorkshop && kLinkedOutposts.Find(kOriginWorkshop) < 0)
			kLinkedOutposts.Add(kOriginWorkshop)
			
			if(kOriginWorkshop.GetDistance(akWorkshopRef) < OutpostManager.fBaseOutpostReach)
				SimSettlementsConqueror:OutpostData linkedDataStore = OutpostManager.GetOutpostDataStore(iOriginWorkshopID)
				if(linkedDataStore)
					iLinkedWarriorsInRange += linkedDataStore.iWarriorCount
					
					if(bCountRobotsTowardsPatrolBenefits)
						iLinkedWarriorsInRange += linkedDataStore.iRobotCount
					endif
				endif
			endif
		endif
		
		Float fControlValue = GetControlProvided(iNPCType_Patrol, iOriginWorkshopID, kPatrols[i].GetValue(SoldierLevel) as Int, GetFactionUnitData(kPatrols[i] as Actor, thisFactionControl))
		
		fCurrentOutpost_ControlGenerated += fControlValue + (iLinkedWarriorsInRange * GetControlProvidedLinkedPatrolBonusPerWarrior(iOriginWorkshopID))
		
		i += 1
	endWhile
	
	; Check for leader buff based on distance
	if(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
		i = 0
		SimSettlementsConqueror:OutpostData[] DataRefs = OutpostManager.OutpostDataStores
		while(i < DataRefs.Length)
			if(DataRefs[i].fVassalsWithinRangeControlModifier != 0 && akWorkshopRef.GetDistance(WorkshopParent.GetWorkshop(DataRefs[i].iWorkshopID)) < OutpostManager.fBaseOutpostReach)
				fCurrentOutpost_ControlGenerated += DataRefs[i].fVassalsWithinRangeControlModifier
			endif
			
			i += 1
		endWhile	
	endif

	
	if(fCurrentOutpost_ControlGenerated < fCurrentOutpost_ControlNeeds)
		fCurrentOutpost_ControlPercentage = fCurrentOutpost_ControlGenerated/fCurrentOutpost_ControlNeeds
	endif
	
	if(fCurrentOutpost_ControlPercentage < 0)
		fCurrentOutpost_ControlPercentage = 0.0
	endif
	
	; Update Morale Score
	fCurrentOutpost_MoraleGenerated = CalculateMoraleGenerated(akWorkshopRef)
		
	; Determine Morale Bonus
	iCurrentOutpost_MoraleBonus += CalculateMoraleBonuses(akWorkshopRef)
	
		; Convert to percentage for HUD Display
	if(fCurrentOutpost_MoraleGenerated >= 100)
		fCurrentOutpost_MoralePercentage = 1.0
	endif
	
	if(fCurrentOutpost_MoraleGenerated < 100)
		fCurrentOutpost_MoralePercentage = fCurrentOutpost_MoraleGenerated/100
		
		if(iCurrentOutpost_MoraleBonus > 0)
			iCurrentOutpost_MoraleBonus = 0 ; No bonuses while baseline Morale isn't full
		endif
	endif
	
	if(fCurrentOutpost_MoralePercentage <= 0)
		fCurrentOutpost_MoralePercentage = 0.0
	endif
	
	; Check for Longfellow buff
	if(thisOutpostDataStore.bLegendOfTheFog && IsInFarHarbor(akWorkshopRef))
		fCurrentOutpost_MoralePercentage = 1
		iCurrentOutpost_MoraleBonus = 5
	endif
	
	
	; Update our outpost data with the morale score so we can correctly calculate our resource generation
	thisOutpostDataStore.fMoraleGenerated = fCurrentOutpost_MoraleGenerated	
	thisOutpostDataStore.iMoraleBonus = iCurrentOutpost_MoraleBonus
	
	; Calculate Control Needs Score
	int iWages = GetWages(akWorkshopRef) + iWorkerBonus_Wages
	int iRations = GetRations(akWorkshopRef) + iWorkerBonus_Rations
	int iEquipment = GetEquipment(akWorkshopRef) + iWorkerBonus_Equipment
	
	if(iCurrentOutpost_Warriors == 0 && iCurrentOutpost_Guards == 0 && thisOutpostDataStore.fNoCombatUnitProductionBoost > 0)
		Float fNoCombatUnitBoostPool = (iCurrentOutpost_Civilians + iCurrentOutpost_Captives + iCurrentOutpost_Workers) * thisOutpostDataStore.fNoCombatUnitProductionBoost
		
		; Divide up the boost based on the existing production - this will be close enough a calculation and avoid retouching a lot of ObjectRefs
		Int iTotalProduction = iWages + iRations + iEquipment
		iWages += (fNoCombatUnitBoostPool * (iWages as Float/iTotalProduction as Float)) as Int
		iRations += (fNoCombatUnitBoostPool * (iRations as Float/iTotalProduction as Float)) as Int
		iEquipment += (fNoCombatUnitBoostPool * (iEquipment as Float/iTotalProduction as Float)) as Int
	endif
	
	
	fCurrentOutpost_ControlNeeds = (iWages * GetControlRequiredWagesMultiplier(iWorkshopID)) + (iRations * GetControlRequiredRationsMultiplier(iWorkshopID)) + (iEquipment * GetControlRequiredEquipmentMultiplier(iWorkshopID))
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(thisFactionControl)
	
	if(akWorkshopRef == thisFactionDataStore.MainOutpost)
		iWages += fHQProvidedWages as Int
		iRations += fHQProvidedRations as Int
		iEquipment += fHQProvidedEquipment as Int
	endif
	
	;Debug.MessageBox("Wages: " + iWages + ", Rations: " + iRations + ", Equipment: " + iEquipment + ", ControlNeeds: " + fCurrentOutpost_ControlNeeds)
	; Update remainder of our outpost data
	thisOutpostDataStore.iInboundPatrols = iInboundPatrols
	thisOutpostDataStore.iWages = iWages
	thisOutpostDataStore.iRations = iRations
	thisOutpostDataStore.iEquipment = iEquipment
	thisOutpostDataStore.iWarriorCount = iCurrentOutpost_Warriors
	thisOutpostDataStore.iGuardCount = iCurrentOutpost_Guards
	thisOutpostDataStore.iWorkerCount = iCurrentOutpost_Workers
	thisOutpostDataStore.iPatrolCount = iCurrentOutpost_Patrols
	thisOutpostDataStore.iSupplierCount = iCurrentOutpost_Suppliers
	thisOutpostDataStore.iCaptiveCount = iCurrentOutpost_Captives
	thisOutpostDataStore.iCivilianCount = iCurrentOutpost_Civilians
	thisOutpostDataStore.iLeaderCount = iCurrentOutpost_Leaders
	thisOutpostDataStore.iPersonalGuardCount = iCurrentOutpost_PersonalGuards
	thisOutpostDataStore.fControlGenerated = fCurrentOutpost_ControlGenerated
	thisOutpostDataStore.fControlNeeds = Math.Min(fMinControlNeeds, fCurrentOutpost_ControlNeeds)
	
	if( ! thisOutpostDataStore.iRankedSoldierCounts || thisOutpostDataStore.iRankedSoldierCounts.Length < iRankedSoldierCounts.Length)
		thisOutpostDataStore.iRankedSoldierCounts = new Int[iRankedSoldierCounts.Length]
	endif
	
	i = 0
	while(i < iRankedSoldierCounts.Length)
		thisOutpostDataStore.iRankedSoldierCounts[i] = iRankedSoldierCounts[i]
		
		i += 1
	endWhile
		
	bOutpostRecalculateBlock = false
EndFunction


Function RecalculateFactionData(SimSettlements:FactionControlData aFactionControl)
	if( ! aFactionControl)
		return
	endif
	
	if(bFactionRecalculateBlock)
		return
	endif
	
	bFactionRecalculateBlock = true
	
	; Update our DataStorePointers to make sure it's pointing to the correct data array
	DataStorePointers = AutoBuildParent.WorkshopDataStore
	
	Int iCurrentFaction_RecruitmentResources = 0
	Int iCurrentFaction_UsedBeds = 0
	Int iCurrentFaction_TotalBeds = 0
		; HQ Provides a minimum amount to ensure the player can always have enough basic soldiers to run an attack
	Float fCurrentFaction_Wages = fHQProvidedWages
	Float fCurrentFaction_Rations = fHQProvidedRations
	Float fCurrentFaction_Equipment = fHQProvidedEquipment
	
	Float fCurrentFaction_NeedsWages = 0.0
	Float fCurrentFaction_NeedsRations = 0.0
	Float fCurrentFaction_NeedsEquipment = 0.0
	
	Int iCurrentFaction_Warriors = 0
	Int iCurrentFaction_Workers = 0
	Int iCurrentFaction_Guards = 0
	Int iCurrentFaction_Patrols = 0
	Int iCurrentFaction_Civilians = 0
	Int iCurrentFaction_Leaders = 0
	Int iCurrentFaction_Captives = 0
	Int iCurrentFaction_Robots = 0
	Int iCurrentFaction_PersonalGuards = 0
	
	int iCurrentFaction_SpecialUnitWarriors = 0
	int iCurrentFaction_SpecialUnitWorkers = 0
	int iCurrentFaction_SpecialUnitGuards = 0
	int iCurrentFaction_SpecialUnitPatrols = 0
	int iCurrentFaction_SpecialUnitPersonalGuards = 0
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStore(aFactionControl)
	
	WorkshopScript[] FactionOutposts = thisFactionDataStore.Outposts
	WorkshopScript[] FactionVassals = thisFactionDataStore.Vassals
	
	NPCClass[] NPCClasses = SoldierManager.NPCClasses
	Int[] iRankedSoldierCounts = new Int[SoldierManager.iMaxSoldierLevel + 1]
	
	int i = 0
	while(i < FactionOutposts.Length)
		int iWorkshopID = FactionOutposts[i].GetWorkshopID()
		int iWagesPer = GetWagesRequiredPerSoldier(iWorkshopID)
		int iRationsPer = GetRationsRequiredPerSoldier(iWorkshopID)
		int iEquipmentPer = GetEquipmentRequiredPerSoldier(iWorkshopID)
		
		Float fWorkerProductionMultiplier = GetWorkerProductionMultiplier(iWorkshopID)
		int iCurrentSettlement_Warriors = 0
		int iCurrentSettlement_Workers = 0
		int iCurrentSettlement_Guards = 0
		int iCurrentSettlement_Patrols = 0
		int iCurrentSettlement_Captives = 0
		int iCurrentSettlement_Civilians = 0
		int iCurrentSettlement_Leaders = 0
		int iCurrentSettlement_Robots = 0
		int iCurrentSettlement_PersonalGuards = 0
		
		SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
		
		if(thisDataStore && thisDataStore.ControllingFactionOverrides == aFactionControl)
			iCurrentFaction_UsedBeds += FactionOutposts[i].GetBaseValue(PopulationAV) as Int + OutpostManager.GetVirtualPopulation(FactionOutposts[i])
			iCurrentFaction_TotalBeds += GetTotalBeds(FactionOutposts[i])
			
			; Check actors in the outpost
			Actor[] kNPCRefs = SoldierManager.GetWorkshopActors(FactionOutposts[i])
			int iWorkerProductionBonus = GetWorkerProductionBonus(iWorkshopID)
			int iWorkerBonus_Wages = 0
			int iWorkerBonus_Rations = 0
			int iWorkerBonus_Equipment = 0
				
			int j = 0
			while(j < kNPCRefs.Length)
				bool bClassFound = false
				
				int k = 0
				while(k < NPCClasses.Length && ! bClassFound)
					if(kNPCRefs[j].HasKeyword(NPCClasses[k].ClassKeyword))
						bClassFound = true
												
						if(k == iNPCType_Settler || k == iNPCType_Civilian || k == iNPCType_Children)
							iCurrentFaction_Civilians += 1
							iCurrentSettlement_Civilians += 1
						elseif(k == iNPCType_Robot)
							iCurrentFaction_Robots += 1
							iCurrentSettlement_Robots += 1
						elseif(k == iNPCType_Captive)
							iCurrentFaction_Captives += 1
							iCurrentSettlement_Captives += 1
							
							ObjectReference[] OwnedRefs = FactionOutposts[i].GetWorkshopOwnedObjects(kNPCRefs[j])
						
							if(OwnedRefs.Length > 0)
								int iOwnedIndex = 0
								while(iOwnedIndex < OwnedRefs.Length)
									SimSettlements:SimPlot asPlot = OwnedRefs[iOwnedIndex] as SimSettlements:SimPlot
									if(asPlot)
										if(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Agricultural)
											iWorkerBonus_Rations += Math.Ceiling(((asPlot.CurrentLevel+1) * GetRationsPerAgriculturalLevel(iWorkshopID)) * fWorkerProductionMultiplier) + iWorkerProductionBonus
										elseif(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Commercial)
											iWorkerBonus_Wages += Math.Ceiling(((asPlot.CurrentLevel+1) * GetWagesPerCommercialLevel(iWorkshopID)) * fWorkerProductionMultiplier) + iWorkerProductionBonus
										elseif(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Industrial)
											iWorkerBonus_Equipment += Math.Ceiling(((asPlot.CurrentLevel+1) * GetEquipmentPerIndustrialLevel(iWorkshopID)) * fWorkerProductionMultiplier) + iWorkerProductionBonus
										endif
									endif
									
									iOwnedIndex += 1
								endWhile
							endif		
						elseif(k == iNPCType_Warrior)
							iCurrentFaction_Warriors += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitWarriors += 1
							else
								int iLevel = kNPCRefs[j].GetValue(SoldierLevel) as Int
								iRankedSoldierCounts[iLevel] += 1
								
								iCurrentSettlement_Warriors += 1
							endif
						elseif(k == iNPCType_Worker)
							iCurrentFaction_Workers += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitWorkers += 1
							else
								iCurrentSettlement_Workers += 1
							endif
							
							; TODO - Test that this actually returns correct data - there's a chance this doesn't work remotely, in which case we'll need to use the last known data from the OutpostDatastore instead for this outpost
							ObjectReference[] OwnedRefs = FactionOutposts[i].GetWorkshopOwnedObjects(kNPCRefs[j])
						
							if(OwnedRefs.Length > 0)
								int iOwnedIndex = 0
								while(iOwnedIndex < OwnedRefs.Length)
									SimSettlements:SimPlot asPlot = OwnedRefs[iOwnedIndex] as SimSettlements:SimPlot
									if(asPlot)
										if(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Agricultural)
											iWorkerBonus_Rations += Math.Ceiling(((asPlot.CurrentLevel+1) * GetRationsPerAgriculturalLevel(iWorkshopID)) * fWorkerProductionMultiplier) + iWorkerProductionBonus
										elseif(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Commercial)
											iWorkerBonus_Wages += Math.Ceiling(((asPlot.CurrentLevel+1) * GetWagesPerCommercialLevel(iWorkshopID)) * fWorkerProductionMultiplier) + iWorkerProductionBonus
										elseif(GetBasePlotType(asPlot.PlotTypeKeyword) == PlotType_Industrial)
											iWorkerBonus_Equipment += Math.Ceiling(((asPlot.CurrentLevel+1) * GetEquipmentPerIndustrialLevel(iWorkshopID)) * fWorkerProductionMultiplier) + iWorkerProductionBonus
										endif
									endif
									
									iOwnedIndex += 1
								endWhile
							endif							
						elseif(k == iNPCType_Guard)
							iCurrentFaction_Guards += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitGuards += 1
							else
								iCurrentSettlement_Guards += 1
							endif
						elseif(k == iNPCType_Patrol)
							iCurrentFaction_Patrols += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitPatrols += 1
							else
								iCurrentSettlement_Patrols += 1
							endif
						elseif(k == iNPCType_Leader)
							iCurrentFaction_Leaders += 1
							iCurrentSettlement_Leaders += 1
						elseif(k == iNPCType_PersonalGuard)
							iCurrentFaction_PersonalGuards += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitPersonalGuards += 1
							else
								iCurrentSettlement_PersonalGuards += 1
							endif
						endif
					endif
					
					k += 1
				endWhile
				
				if( ! bClassFound)
					; Unknown class found - assume civilian
					iCurrentFaction_Civilians += 1
				endif
				
				j += 1
			endWhile
			
			; Check special units (which will include Virtual units)
			j = 0
			while(j < thisDataStore.SpecialUnitCounts.Length)
				int iSpecialWagesPer = iWagesPer
				int iSpecialRationsPer = iRationsPer
				int iSpecialEquipmentPer = iEquipmentPer
				if(thisDataStore.SpecialUnitCounts[j].UnitData.iWagesRequired != -1)
					iSpecialWagesPer = thisDataStore.SpecialUnitCounts[j].UnitData.iWagesRequired
				endif
				
				if(thisDataStore.SpecialUnitCounts[j].UnitData.iRationsRequired != -1)
					iSpecialRationsPer = thisDataStore.SpecialUnitCounts[j].UnitData.iRationsRequired
				endif
				
				if(thisDataStore.SpecialUnitCounts[j].UnitData.iEquipmentRequired != -1)
					iSpecialEquipmentPer = thisDataStore.SpecialUnitCounts[j].UnitData.iEquipmentRequired
				endif
				
				fCurrentFaction_NeedsWages += thisDataStore.SpecialUnitCounts[j].iCount * iSpecialWagesPer
				fCurrentFaction_NeedsRations += thisDataStore.SpecialUnitCounts[j].iCount * iSpecialRationsPer
				fCurrentFaction_NeedsEquipment += thisDataStore.SpecialUnitCounts[j].iCount * iSpecialEquipmentPer
				
				j += 1
			endWhile

			int iOutpostWages = GetWages(FactionOutposts[i])
			int iOutpostRations = GetRations(FactionOutposts[i])
			int iOutpostEquipment = GetEquipment(FactionOutposts[i])
			
			fCurrentFaction_Wages += iOutpostWages + iWorkerBonus_Wages
			fCurrentFaction_Rations += iOutpostRations + iWorkerBonus_Rations
			fCurrentFaction_Equipment += iOutpostEquipment + iWorkerBonus_Equipment
			
				; Wages
			fCurrentFaction_NeedsWages += iCurrentSettlement_Warriors * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Workers  * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Guards * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Patrols * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Captives * GetWagesRequiredPerCaptive(iWorkshopID)
			fCurrentFaction_NeedsWages += iCurrentSettlement_Civilians * GetWagesRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsWages += iCurrentSettlement_Robots * GetWagesRequiredPerRobot(iWorkshopID)
			fCurrentFaction_NeedsWages += iCurrentSettlement_PersonalGuards * iWagesPer
			
				; Rations
			fCurrentFaction_NeedsRations += iCurrentSettlement_Warriors * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Workers * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Guards * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Patrols * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Captives * GetRationsRequiredPerCaptive(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_Civilians * GetRationsRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_Robots * GetRationsRequiredPerRobot(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_Leaders * GetRationsRequiredPerCivilian(iWorkshopID) 
			; For now, leaders only require rations, and we'll use the civilian rate
			fCurrentFaction_NeedsRations += iCurrentSettlement_PersonalGuards * iRationsPer
			
				; Equipment | Workers require none
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_Warriors * iEquipmentPer
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_Guards * iEquipmentPer
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_Patrols * iEquipmentPer
			fCurrentFaction_NeedsEquipment += iCurrentFaction_Captives * GetEquipmentRequiredPerCaptive(iWorkshopID)
			fCurrentFaction_NeedsEquipment += iCurrentFaction_Civilians * GetEquipmentRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsEquipment += iCurrentFaction_Robots * GetEquipmentRequiredPerRobot(iWorkshopID)
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_PersonalGuards * iEquipmentPer
			
			;Debug.Trace("WRE Report " + FactionOutposts[i] + ": iCurrentSettlement_Warriors=" + iCurrentSettlement_Warriors + ", iCurrentSettlement_Workers=" + iCurrentSettlement_Workers + ", iCurrentSettlement_Guards=" + iCurrentSettlement_Guards + ", iCurrentSettlement_Patrols=" + iCurrentSettlement_Patrols + ", iCurrentSettlement_Captives=" + iCurrentSettlement_Captives + ", iCurrentSettlement_Robots=" + iCurrentSettlement_Robots + ", iCurrentSettlement_PersonalGuards=" + iCurrentSettlement_PersonalGuards + ", iWagesPer=" + iWagesPer + ", iRationsPer=" + iRationsPer + ", iEquipmentPer=" + iEquipmentPer)
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < FactionVassals.Length)
		;
		; IMPORTANT: While the code below appears to be the same as the Outpost loop, it is slightly different!
		;
		int iWorkshopID = FactionVassals[i].GetWorkshopID()
		int iWagesPer = GetWagesRequiredPerSoldier(iWorkshopID)
		int iRationsPer = GetRationsRequiredPerSoldier(iWorkshopID)
		int iEquipmentPer = GetEquipmentRequiredPerSoldier(iWorkshopID)
		Float fWorkerProductionMultiplier = GetWorkerProductionMultiplier(iWorkshopID)
		int iCurrentSettlement_Warriors = 0
		int iCurrentSettlement_Workers = 0
		int iCurrentSettlement_Guards = 0
		int iCurrentSettlement_Patrols = 0
		int iCurrentSettlement_Captives = 0
		int iCurrentSettlement_Civilians = 0
		int iCurrentSettlement_Robots = 0
		int iCurrentSettlement_Leaders = 0
		int iCurrentSettlement_PersonalGuards = 0
		
		SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
		
		if(thisDataStore && thisDataStore.ControllingFactionOverrides == aFactionControl)
			fCurrentFaction_Wages += GetWages(FactionVassals[i])
			fCurrentFaction_Rations += GetRations(FactionVassals[i])
			fCurrentFaction_Equipment += GetEquipment(FactionVassals[i])
			
			; Check actors in the outpost
			Actor[] kNPCRefs = SoldierManager.GetWorkshopActors(FactionVassals[i])
			
			int j = 0
			while(j < kNPCRefs.Length)
				bool bClassFound = false
				int k = 0
				while(k < NPCClasses.Length && ! bClassFound)
					if(kNPCRefs[j].HasKeyword(NPCClasses[k].ClassKeyword))
						bClassFound = true
												
						if(k == iNPCType_Settler || k == iNPCType_Civilian || k == iNPCType_Children)
							iCurrentFaction_Civilians += 1
							iCurrentSettlement_Civilians += 1
						elseif(k == iNPCType_Robot)
							iCurrentFaction_Robots += 1
							iCurrentSettlement_Robots += 1
						elseif(k == iNPCType_Captive)
							iCurrentFaction_Captives += 1
							iCurrentSettlement_Captives += 1
						elseif(k == iNPCType_Warrior)
							iCurrentFaction_Warriors += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitWarriors += 1
							else
								int iLevel = kNPCRefs[j].GetValue(SoldierLevel) as Int
								iRankedSoldierCounts[iLevel] += 1
								
								iCurrentSettlement_Warriors += 1
							endif
						elseif(k == iNPCType_Worker)
							iCurrentFaction_Workers += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitWorkers += 1
							else
								iCurrentSettlement_Workers += 1
							endif
						elseif(k == iNPCType_Guard)
							iCurrentFaction_Guards += 1
							
							bool bUsesBed = true
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitGuards += 1
								
								SimSettlements:FactionUnitData SpecialUnitData = GetFactionUnitData(kNPCRefs[j])
								
								if( ! SpecialUnitData.bRequiresBed)
									bUsesBed = false
								endif
							else
								iCurrentSettlement_Guards += 1
							endif
							
							if(bUsesBed)
								; Count used beds for Vassal guards manually as they won't register due to having population AV stripped while occupying a Vassal
								iCurrentFaction_UsedBeds += 1
							endif
						elseif(k == iNPCType_Patrol)
							iCurrentFaction_Patrols += 1
							
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitPatrols += 1
							else
								iCurrentSettlement_Patrols += 1
							endif
						elseif(k == iNPCType_Leader)
							iCurrentSettlement_Leaders += 1
							iCurrentFaction_Leaders += 1
						elseif(k == iNPCType_PersonalGuard)
							iCurrentFaction_PersonalGuards += 1
							
							bool bUsesBed = true
							if(kNPCRefs[j].HasKeyword(SpecialUnitKeyword))
								iCurrentFaction_SpecialUnitPersonalGuards += 1
								
								SimSettlements:FactionUnitData SpecialUnitData = GetFactionUnitData(kNPCRefs[j])
								
								if( ! SpecialUnitData.bRequiresBed)
									bUsesBed = false
								endif
							else
								iCurrentSettlement_PersonalGuards += 1
							endif
							
							if(bUsesBed)
								; Count used beds for Vassal guards manually as they won't register due to having population AV stripped while occupying a Vassal
								iCurrentFaction_UsedBeds += 1
							endif
						endif
					endif
					
					k += 1
				endWhile
								
				if( ! bClassFound)
					; Unknown class found - assume civilian
					iCurrentFaction_Civilians += 1
					iCurrentSettlement_Civilians += 1
				endif
				
				j += 1
			endWhile
			
			; Check special units (which will include Virtual units)
			j = 0
			while(j < thisDataStore.SpecialUnitCounts.Length)		
				int iSpecialWagesPer = iWagesPer
				int iSpecialRationsPer = iRationsPer
				int iSpecialEquipmentPer = iEquipmentPer
				
				if(thisDataStore.SpecialUnitCounts[j].UnitData.iWagesRequired != -1)
					iSpecialWagesPer = thisDataStore.SpecialUnitCounts[j].UnitData.iWagesRequired
				endif
				
				if(thisDataStore.SpecialUnitCounts[j].UnitData.iRationsRequired != -1)
					iSpecialRationsPer = thisDataStore.SpecialUnitCounts[j].UnitData.iRationsRequired
				endif
				
				if(thisDataStore.SpecialUnitCounts[j].UnitData.iEquipmentRequired != -1)
					iSpecialEquipmentPer = thisDataStore.SpecialUnitCounts[j].UnitData.iEquipmentRequired
				endif
								
				fCurrentFaction_NeedsWages += thisDataStore.SpecialUnitCounts[j].iCount * iSpecialWagesPer
				fCurrentFaction_NeedsRations += thisDataStore.SpecialUnitCounts[j].iCount * iSpecialRationsPer
				fCurrentFaction_NeedsEquipment += thisDataStore.SpecialUnitCounts[j].iCount * iSpecialEquipmentPer
				
				j += 1
			endWhile
			
				; Wages
			fCurrentFaction_NeedsWages += iCurrentSettlement_Warriors * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Workers  * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Guards * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Patrols * iWagesPer
			fCurrentFaction_NeedsWages += iCurrentSettlement_Captives * GetWagesRequiredPerCaptive(iWorkshopID)
			fCurrentFaction_NeedsWages += iCurrentSettlement_Civilians * GetWagesRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsWages += iCurrentSettlement_Robots * GetWagesRequiredPerRobot(iWorkshopID)
			fCurrentFaction_NeedsWages += iCurrentSettlement_PersonalGuards * iWagesPer
			
				; Rations
			fCurrentFaction_NeedsRations += iCurrentSettlement_Warriors * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Workers * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Guards * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Patrols * iRationsPer
			fCurrentFaction_NeedsRations += iCurrentSettlement_Captives * GetRationsRequiredPerCaptive(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_Civilians * GetRationsRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_Robots * GetRationsRequiredPerRobot(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_Leaders * GetRationsRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsRations += iCurrentSettlement_PersonalGuards * iRationsPer
			
				; Equipment | Workers require none
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_Warriors * iEquipmentPer
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_Guards * iEquipmentPer
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_Patrols * iEquipmentPer
			fCurrentFaction_NeedsEquipment += iCurrentFaction_Captives * GetEquipmentRequiredPerCaptive(iWorkshopID)
			fCurrentFaction_NeedsEquipment += iCurrentFaction_Civilians * GetEquipmentRequiredPerCivilian(iWorkshopID)
			fCurrentFaction_NeedsEquipment += iCurrentFaction_Robots * GetEquipmentRequiredPerRobot(iWorkshopID)
			fCurrentFaction_NeedsEquipment += iCurrentSettlement_PersonalGuards * iEquipmentPer
		endif
		
		i += 1
	endWhile
		
	
	; Update our faction data
	thisFactionDataStore.iNeeds_Equipment = fCurrentFaction_NeedsEquipment as Int
	thisFactionDataStore.iNeeds_Rations = fCurrentFaction_NeedsRations as Int
	thisFactionDataStore.iNeeds_Wages = fCurrentFaction_NeedsWages as Int
	thisFactionDataStore.iBedsUsed = iCurrentFaction_UsedBeds
	thisFactionDataStore.iBedsTotal = iCurrentFaction_TotalBeds
	thisFactionDataStore.iProduction_Wages = fCurrentFaction_Wages as Int
	thisFactionDataStore.iProduction_Rations = fCurrentFaction_Rations as Int
	thisFactionDataStore.iProduction_Equipment = fCurrentFaction_Equipment as Int
	thisFactionDataStore.iWarriorCount = iCurrentFaction_Warriors
	thisFactionDataStore.iWorkerCount = iCurrentFaction_Workers
	thisFactionDataStore.iGuardCount = iCurrentFaction_Guards
	thisFactionDataStore.iPatrolCount = iCurrentFaction_Patrols	
	thisFactionDataStore.iCaptiveCount = iCurrentFaction_Captives
	thisFactionDataStore.iCivilianCount = iCurrentFaction_Civilians
	thisFactionDataStore.iLeaderCount = iCurrentFaction_Leaders
	thisFactionDataStore.iPersonalGuardCount = iCurrentFaction_PersonalGuards
	
	if( ! thisFactionDataStore.iRankedSoldierCounts || thisFactionDataStore.iRankedSoldierCounts.Length < iRankedSoldierCounts.Length)
		thisFactionDataStore.iRankedSoldierCounts = new Int[SoldierManager.iMaxSoldierLevel + 1]
	endif
	
	i = 0
	while(i < iRankedSoldierCounts.Length)		
		thisFactionDataStore.iRankedSoldierCounts[i] = iRankedSoldierCounts[i]
		
		i += 1
	endWhile
	
	if(thisFactionDataStore.bIsPlayerControlledFactionGroup)
		if( ! bExplanationShown_Wages && thisFactionDataStore.iNeeds_Wages > thisFactionDataStore.iProduction_Wages)
			bExplanationShown_Wages = true
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			
			WagesExplanation.Show()
		endif
		
		if( ! bExplanationShown_Rations && thisFactionDataStore.iNeeds_Wages > thisFactionDataStore.iProduction_Wages)
			bExplanationShown_Rations = true
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			
			RationsExplanation.Show()
		endif
		
		if( ! bExplanationShown_Equipment && thisFactionDataStore.iNeeds_Wages > thisFactionDataStore.iProduction_Wages)
			bExplanationShown_Equipment = true
			OutpostManager.ConquerorUnlockSound.Play(PlayerRef)
			
			EquipmentExplanation.Show()
		endif
	endif
	
	ModTraceCustom(sConquerorLog, "[ResourceManager] Wages = " + fCurrentFaction_NeedsWages + "/" + fCurrentFaction_Wages + ", Equipment = " + fCurrentFaction_NeedsEquipment + "/" + fCurrentFaction_Equipment + ", Rations = " + fCurrentFaction_NeedsRations + "/" + fCurrentFaction_Rations)
	
	bFactionRecalculateBlock = false
EndFunction


Int Function GetTotalBeds(WorkshopScript akWorkshopRef)
	Int iBedCount = akWorkshopRef.GetBaseValue(BedAV) as Int
	Int iTotalBeds = iBedCount
	Int iL0ResidentialPlots = 0
	int iCPSupported = 0
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	; Check for Residential plots at L0
	int i = 0
	
	while(i < DataStorePointers[iWorkshopID].ActivePlotCounts.Length)
		if(DataStorePointers[iWorkshopID].PlotCounts[i].PlotTypeKeyword == PlotType_Residential && DataStorePointers[iWorkshopID].PlotCounts[i].iLevel == 0)
			iL0ResidentialPlots += DataStorePointers[iWorkshopID].PlotCounts[i].iCount
		endif
		
		i += 1
	endWhile
	
	iTotalBeds += iL0ResidentialPlots
			
	; Check for CP, in which case we should also check ahead for unbuilt plots and beds
	if(DataStorePointers[iWorkshopID].SettlementPlan != None)
		iCPSupported = DataStorePointers[iWorkshopID].iSupportedSettlers
		
		if(iCPSupported > iTotalBeds)
			iTotalBeds = iCPSupported
		endif
	endif	
	
	;ModTraceCustom(sConquerorLog, "GetTotalBeds results for " + akWorkshopRef + " Residential L0 - " + iL0ResidentialPlots + ", Beds - " + iBedCount + ", City Plan Supported: " + iCPSupported + ", Returning Total: " + iTotalBeds)
	
	return iTotalBeds
EndFunction


Bool Function IsInFarHarbor(ObjectReference akObjectRef)
	if( ! Game.IsPluginInstalled("DLCCoast.esm"))
		return false
	endif
	
	Worldspace thisWorldspace = akObjectRef.GetWorldspace()
	if(thisWorldspace == Game.GetFormFromFile(0x00000B0F, "DLCCoast.esm") as Worldspace)
		return true
	endif	
	
	return false
EndFunction


Int Function GetWages(WorkshopScript akWorkshopRef)
	; Get Commercial plot count from PlotCounters
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	Float fPerLevel = GetWagesPerCommercialLevel(iWorkshopID)
	Float fCalculatedWages = 0.0
	
	int i = 0
	while(i < DataStorePointers[iWorkshopID].ActivePlotCounts.Length)
		if(GetBasePlotType(DataStorePointers[iWorkshopID].ActivePlotCounts[i].PlotTypeKeyword) == PlotType_Commercial)
			fCalculatedWages += DataStorePointers[iWorkshopID].ActivePlotCounts[i].iCount * (DataStorePointers[iWorkshopID].ActivePlotCounts[i].iLevel+1) * fPerLevel
		endif
		
		i += 1
	endWhile	
	
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	
	; Add modifier
	fCalculatedWages += thisDataStore.iWagesModifier
	
	Float fMultiplier = 1.0 + (Math.Min(thisDataStore.iMoraleBonus, 5) * GetMoraleProductionBonusMultiplier(iWorkshopID))
	if(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
		fMultiplier += fVassalWagesMultiplier_Base + GetVassalProductionMultiplier(iWorkshopID)
	endif
	
	return Math.Floor(fCalculatedWages * fMultiplier)
EndFunction


Int Function GetRations(WorkshopScript akWorkshopRef)
	; Get Agricultural plot count from PlotCounters
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	Float fPerLevel = GetRationsPerAgriculturalLevel(iWorkshopID)
	Float fCalculatedRations = 0.0
	
	int i = 0
	while(i < DataStorePointers[iWorkshopID].ActivePlotCounts.Length)
		if(GetBasePlotType(DataStorePointers[iWorkshopID].ActivePlotCounts[i].PlotTypeKeyword) == PlotType_Agricultural)
			fCalculatedRations += DataStorePointers[iWorkshopID].ActivePlotCounts[i].iCount * (DataStorePointers[iWorkshopID].ActivePlotCounts[i].iLevel+1) * fPerLevel
		endif
		
		i += 1
	endWhile
	
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	
	; Add modifier
	fCalculatedRations += thisDataStore.iRationsModifier
	
	Float fMultiplier = 1.0 + (Math.Min(thisDataStore.iMoraleBonus, 5) * GetMoraleProductionBonusMultiplier(iWorkshopID))
	if(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
		fMultiplier += fVassalRationsMultiplier_Base + GetVassalProductionMultiplier(iWorkshopID)
	endif
	
	return Math.Floor(fCalculatedRations * fMultiplier)
EndFunction


Int Function GetEquipment(WorkshopScript akWorkshopRef)
	; Get Industrial plot count from PlotCounters
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	Float fPerLevel = GetEquipmentPerIndustrialLevel(iWorkshopID)
	Float fCalculatedEquipment = 0.0
	
	int i = 0
	while(i < DataStorePointers[iWorkshopID].ActivePlotCounts.Length)
		if(GetBasePlotType(DataStorePointers[iWorkshopID].ActivePlotCounts[i].PlotTypeKeyword) == PlotType_Industrial)
			fCalculatedEquipment += DataStorePointers[iWorkshopID].ActivePlotCounts[i].iCount * (DataStorePointers[iWorkshopID].ActivePlotCounts[i].iLevel+1) * fPerLevel
		endif
		
		i += 1
	endWhile
	
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	
	; Add modifier
	fCalculatedEquipment += thisDataStore.iEquipmentModifier
	
	Float fMultiplier = 1.0 + (Math.Min(thisDataStore.iMoraleBonus, 5) * GetMoraleProductionBonusMultiplier(iWorkshopID))
	if(akWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
		fMultiplier += fVassalEquipmentMultiplier_Base + GetVassalProductionMultiplier(iWorkshopID)
	endif
	
	Int iPostMultiplier = Math.Floor(fCalculatedEquipment * fMultiplier)
	
	return iPostMultiplier
EndFunction


Float Function CalculateMoraleGenerated(WorkshopScript akWorkshopRef)
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	
	; Math.Min(100 because we want this to count the same as happiness, multiplying by 50 to get 1/2 the ratio on a 100 point scale, effectively this means the player should keep the ratio at least 2 to 1 in order to gain max morale
	
	Float fHappinessTarget = akWorkshopRef.GetValue(HappinessTargetAV)
	
	Float fMoraleScore = fHappinessTarget ; Happiness applied to baseline morale score - this gives some wiggle room to break free of ratio requirements
	
	if(akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword))
		; 1/4 of warrior ratio (ie. more warriors = more morale)
		int iWarriorCount = thisDataStore.iWarriorCount
		int iNonWarriors = thisDataStore.GetPopulation() - iWarriorCount
		
		if(iNonWarriors > 0)
			fMoraleScore += Math.Min(100, 50 * (iWarriorCount/iNonWarriors)) 
		else
			fMoraleScore += 100
		endif
	else
		; 1/4 of civilian ratio (ie. more civilians = more morale)
		int iCivilianCount = thisDataStore.iCivilianCount
		int iNonCivilians = thisDataStore.GetPopulation() - iCivilianCount
		
		if(iNonCivilians > 0)
			fMoraleScore += Math.Min(100, 50 * (iCivilianCount/iNonCivilians)) 
		else
			fMoraleScore += 100
		endif
	endif	
	
	; Add any modifier provided by things like the leader
	fMoraleScore += thisDataStore.fMoraleModifier as Int
	
	return fMoraleScore
EndFunction


Int Function CalculateMoraleBonuses(WorkshopScript akWorkshopRef)
	int iBonus = 0
	
	int iWorkshopID = akWorkshopRef.GetWorkshopID()

	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	Location thisLocation = akWorkshopRef.myLocation
	
	int iCountedCasualties = thisDataStore.iTotalCasualties
		
	; Check for Cemetery
	if(thisLocation.HasRefType(CemeteryL3))
		iCountedCasualties = Math.Floor(iCountedCasualties * 0.33)
	elseif(thisLocation.HasRefType(CemeteryL2))
		iCountedCasualties = Math.Floor(iCountedCasualties * 0.5)
	elseif(thisLocation.HasRefType(CemeteryL1))
		iCountedCasualties = Math.Floor(iCountedCasualties * 0.75)
	endif
		
	if(akWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword))
		; Outpost bonus based on high KD ratio and great attack scores
		Float kdRatioIsh = thisDataStore.iTotalKills as Float
		
		if(thisDataStore.iTotalKills > 0 && iCountedCasualties > 0)
			kdRatioIsh = thisDataStore.iTotalKills as Float/iCountedCasualties as Float
		endif
		
		if(thisDataStore.fLastAttackScore >= 0)
			iBonus += Math.Floor(Math.Max(thisDataStore.fLastAttackScore, Math.Max(3, Math.sqrt(kdRatioIsh)))) ; High kd ratio can keep boost at a 3, to get 4 or 5 requires last attack to be great
		else
			; < 0 = Penalty - Reduce penalty to the inverse of our kdRatio
			iBonus += Math.Floor(thisDataStore.fLastAttackScore * (1/Math.sqrt(kdRatioIsh))) 
		endif
	else
		; Vassal bonus based on having both happiness and ratio in a great spot
		iBonus = Math.Floor((CalculateMoraleGenerated(akWorkshopRef)/200) * 5)
	endif
	
	return iBonus
EndFunction


Function UpdateOutpostHUD(WorkshopScript akWorkshopRef = None)
	; Update HUD Data
	Bool bWorkshopChanged = false
	if(akWorkshopRef == None)
		if(kCurrentWorkshop == None)
			WorkshopScript kWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
			
			if(kWorkshopRef != None)
				if(kWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword) || kWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
					kCurrentWorkshop = kWorkshopRef
					
					bWorkshopChanged = true
				endif
			endif
		endif
		
		if(kCurrentWorkshop == None)
			HideOutpostHUD()
			
			return
		else
			akWorkshopRef = kCurrentWorkshop
			bWorkshopChanged = true
		endif
	elseif(kCurrentWorkshop != akWorkshopRef || ! bOutpostHUDDisplayed)
		kCurrentWorkshop = akWorkshopRef
		bWorkshopChanged = true
	endif
	
	; Grab variables from OutpostDataStore
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(akWorkshopRef.GetWorkshopID())
	
	Float fControlGenerated = thisDataStore.fControlGenerated
	Float fControlNeeds = thisDataStore.fControlNeeds
	Float fMoraleGenerated = thisDataStore.fMoraleGenerated
	Float fCurrentOutpost_ControlPercentage = 0.0
	Float fCurrentOutpost_MoralePercentage = 0.0
	
	if(fControlGenerated >= fControlNeeds)
		fCurrentOutpost_ControlPercentage = 1.0
	else
		fCurrentOutpost_ControlPercentage = fControlGenerated/fControlNeeds
	endif
	
	if(fMoraleGenerated >= 100)
		fCurrentOutpost_MoralePercentage = 1.0
	elseif(fMoraleGenerated < 0)
		fCurrentOutpost_MoralePercentage = 0.0
	else
		fCurrentOutpost_MoralePercentage = fMoraleGenerated/100
	endif

	int iCurrentOutpost_MoraleBonus = thisDataStore.iMoraleBonus
	int iCurrentOutpost_Warriors = thisDataStore.iWarriorCount
	if(iCurrentOutpost_Warriors < 0)
		iCurrentOutpost_Warriors = 0
	endif
	int iCurrentOutpost_Guards = thisDataStore.iGuardCount
	if(iCurrentOutpost_Guards < 0)
		iCurrentOutpost_Guards = 0
	endif
	int iCurrentOutpost_Patrols = thisDataStore.iPatrolCount
	if(iCurrentOutpost_Patrols < 0)
		iCurrentOutpost_Patrols = 0
	endif
	int iCurrentOutpost_Workers = thisDataStore.iWorkerCount
	if(iCurrentOutpost_Workers < 0)
		iCurrentOutpost_Workers = 0
	endif
	int iCurrentOutpost_Civilians = thisDataStore.iCivilianCount + thisDataStore.iRobotCount
	if(iCurrentOutpost_Civilians < 0)
		iCurrentOutpost_Civilians = 0
	endif
	int iCurrentOutpost_Leaders = thisDataStore.iLeaderCount
	if(iCurrentOutpost_Leaders < 0)
		iCurrentOutpost_Leaders = 0
	endif
	int iCurrentOutpost_Suppliers = thisDataStore.iSupplierCount
	if(iCurrentOutpost_Suppliers < 0)
		iCurrentOutpost_Suppliers = 0
	endif
	int iCurrentOutpost_Captives = thisDataStore.iCaptiveCount
	if(iCurrentOutpost_Captives < 0)
		iCurrentOutpost_Captives = 0
	endif
	
	if(bWorkshopChanged)
		ShowOutpostHUD(akWorkshopRef)
		Utility.Wait(1.0)
	endif
		
	; Update HUD		
	HUDFrameworkManager.SendCustomMessage(HUDMessage_OutpostHUD_UpdateData, fCurrentOutpost_ControlPercentage, fCurrentOutpost_MoralePercentage, iCurrentOutpost_MoraleBonus as Float, iCurrentOutpost_Warriors as Float, (iCurrentOutpost_Guards + iCurrentOutpost_Patrols) as Float, iCurrentOutpost_Workers as Float, (iCurrentOutpost_Civilians + iCurrentOutpost_Leaders + iCurrentOutpost_Suppliers) as Float, iCurrentOutpost_Captives as Float)
EndFunction


Function ShowOutpostHUD(WorkshopScript akWorkshopRef)
	if( ! ShouldShowHUD())
		return
	endif
	
	if( ! akWorkshopRef)
		return
	endif
	
	if( ! HUDFrameworkManager.IsWidgetLoaded(sOutpostHUDWidget))
		ModTraceCustom(sConquerorLog, "[Conqueror] Loading hud widget " + sOutpostHUDWidget + ".")
		HUDFrameworkManager.LoadWidget(sOutpostHUDWidget)
		Utility.Wait(1.0) ; Give it a moment to load
	endif
	
	bOutpostHUDDisplayed = true
	kCurrentWorkshop = akWorkshopRef
	SettlementLocationNameAlias.ForceLocationTo(kCurrentWorkshop.GetCurrentLocation())
	
	int iSettlementType = iSettlementType_Outpost
	if(kCurrentWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword))
		iSettlementType = iSettlementType_Vassal
	endif
		
	HUDFrameworkManager.SendCustomMessage(HUDMessage_OutpostHUD_ChangeSettlement, iSettlementType as Float)
	HUDFrameworkManager.SetWidgetPosition(sOutpostHUDWidget, fOutpostHUDWidgetX, fOutpostHUDWidgetY)
	HUDFrameworkManager.SetWidgetScale(sOutpostHUDWidget, fOutpostHUDScale, fOutpostHUDScale)
EndFunction


Function HideOutpostHUD()
	if(bHUDLock)
		return
	endif
	
	bOutpostHUDDisplayed = false
	
	if(HUDFrameworkManager.IsWidgetLoaded(sOutpostHUDWidget))
		HUDFrameworkManager.SendMessage(sOutpostHUDWidget, iHUD_HideWidget)
	endif
EndFunction



Function UpdateFactionHUD(WorkshopScript akWorkshopRef = None)
	; Update HUD Data
	Bool bWorkshopChanged = false
	if(akWorkshopRef == None)
		if(kCurrentWorkshop == None)
			WorkshopScript kWorkshopRef = WorkshopParent.GetWorkshopFromLocation(PlayerRef.GetCurrentLocation())
			
			if(kWorkshopRef != None)
				if(kWorkshopRef.HasKeyword(ConquerorMechanicsOutpostKeyword) || kWorkshopRef.HasKeyword(ConquerorMechanicsVassalKeyword))
					kCurrentWorkshop = kWorkshopRef
					
					bWorkshopChanged = true
				endif
			endif
		endif
		
		if(kCurrentWorkshop == None)
			HideFactionHUD()
			
			return
		else
			akWorkshopRef = kCurrentWorkshop
			bWorkshopChanged = true
		endif
	elseif(kCurrentWorkshop != akWorkshopRef || ! bFactionHUDDisplayed)
		kCurrentWorkshop = akWorkshopRef
		bWorkshopChanged = true
	endif	
	
	; Grab variables from FactionControlDataStore
	SimSettlementsConqueror:FactionData thisDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
	
	if(thisDataStore == None)
		return
	endif
	
	int iCurrentFaction_Warriors = thisDataStore.iWarriorCount
	int iCurrentFaction_RecruitmentResources = thisDataStore.iRecruitmentResources
	int iCurrentFaction_UsedBeds = thisDataStore.iBedsUsed
	int iCurrentFaction_TotalBeds = thisDataStore.iBedsTotal
	
	int iProduction_Wages = thisDataStore.iProduction_Wages
	int iProduction_Equipment = thisDataStore.iProduction_Equipment
	int iProduction_Rations = thisDataStore.iProduction_Rations
	int iNeeds_Wages = thisDataStore.iNeeds_Wages
	int iNeeds_Equipment = thisDataStore.iNeeds_Equipment
	int iNeeds_Rations = thisDataStore.iNeeds_Rations
	
	Float fCurrentFaction_Wages = 0
	Float fCurrentFaction_Equipment = 0
	Float fCurrentFaction_Rations = 0
	
	if(iProduction_Wages <= 0)
		fCurrentFaction_Wages = -1 * iNeeds_Wages as Float
	elseif(iProduction_Wages > iNeeds_Wages)
		fCurrentFaction_Wages = (iProduction_Wages - iNeeds_Wages) as Float
	else
		fCurrentFaction_Wages = iProduction_Wages as Float/iNeeds_Wages as Float
	endif
	
	if(iProduction_Equipment <= 0)
		fCurrentFaction_Equipment = -1 * iNeeds_Equipment as Float
	elseif(iProduction_Equipment > iNeeds_Equipment)
		fCurrentFaction_Equipment = (iProduction_Equipment - iNeeds_Equipment) as Float
	else
		fCurrentFaction_Equipment = iProduction_Equipment as Float/iNeeds_Equipment as Float
	endif
	
	if(iProduction_Rations <= 0)
		fCurrentFaction_Rations = -1 * iNeeds_Rations as Float
	elseif(iProduction_Rations > iNeeds_Rations)
		fCurrentFaction_Rations = (iProduction_Rations - iNeeds_Rations) as Float
	else
		fCurrentFaction_Rations = iProduction_Rations as Float/iNeeds_Rations as Float
	endif
	
	if( ! bFactionHUDDisplayed || bWorkshopChanged)
		ShowFactionHUD(kCurrentWorkshop)
	endif	
		
	; Update HUD		
	HUDFrameworkManager.SendCustomMessage(HUDMessage_FactionHUD_UpdateData, iCurrentFaction_RecruitmentResources as Float, iCurrentFaction_UsedBeds as Float, iCurrentFaction_TotalBeds as Float, iCurrentFaction_Warriors as Float, fCurrentFaction_Wages, fCurrentFaction_Rations, fCurrentFaction_Equipment)
EndFunction


Function ShowFactionHUD(WorkshopScript akWorkshopRef)
	if( ! ShouldShowHUD() || ! akWorkshopRef)
		return
	endif	
	
	if( ! HUDFrameworkManager.IsWidgetLoaded(sFactionHUDWidget))
		ModTraceCustom(sConquerorLog, "[Conqueror] Loading hud widget " + sFactionHUDWidget + ".")
		HUDFrameworkManager.LoadWidget(sFactionHUDWidget)
		Utility.Wait(1.0) ; Give it a moment to load
	endif
	
	bFactionHUDDisplayed = true
	kCurrentWorkshop = akWorkshopRef
	
	OutpostManager.ConfigureFactionNameAlias(kCurrentWorkshop)	
	
	SimSettlements:FactionControlData thisFactionControl = OutpostManager.GetFactionControlData(kCurrentWorkshop)
		
	int iFactionType = 1
	
	if(thisFactionControl)
		iFactionType = thisFactionControl.iFactionType
	endif
		
	HUDFrameworkManager.SendCustomMessage(HUDMessage_FactionHUD_ChangeSettlement, iFactionType as Float)
	HUDFrameworkManager.SetWidgetPosition(sFactionHUDWidget, fFactionHUDWidgetX, fFactionHUDWidgetY)
	HUDFrameworkManager.SetWidgetScale(sFactionHUDWidget, fFactionHUDScale, fFactionHUDScale)
EndFunction


Function HideFactionHUD()
	if(bHUDLock)
		return
	endif
	
	bFactionHUDDisplayed = false
	
	if(HUDFrameworkManager.IsWidgetLoaded(sFactionHUDWidget))
		HUDFrameworkManager.SendMessage(sFactionHUDWidget, iHUD_HideWidget)
	endif
EndFunction


Function AdjustPlotGeneratedResources(SimSettlements:SimPlot akPlotRef, Int aiCurrentLevel, Int aiPreviousLevel = 0)
	WorkshopScript thisWorkshop = akPlotRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if(thisWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword) || thisWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword))
		int iWorkshopID = thisWorkshop.GetWorkshopID()
		int iWagesChange = 0
		int iEquipmentChange = 0
		int iRationsChange = 0
		int iTotalBedsChange = 0
		
		if(akPlotRef.PlotTypeKeyword == PlotType_Residential)
			; This doesn't account for multi-bed plots, but those are rare so we'll allow for those updates to require the player triggering a full recalculation
			if(aiPreviousLevel == 0)
				iTotalBedsChange += 1
			elseif(aiCurrentLevel == 0)
				iTotalBedsChange -= 1
			endif
		elseif(GetBasePlotType(akPlotRef.PlotTypeKeyword) == PlotType_Commercial)
			iWagesChange = Math.Floor(GetWagesPerCommercialLevel(iWorkshopID) * (aiCurrentLevel - aiPreviousLevel))
		elseif(GetBasePlotType(akPlotRef.PlotTypeKeyword) == PlotType_Industrial)
			iEquipmentChange = Math.Floor(GetEquipmentPerIndustrialLevel(iWorkshopID) * (aiCurrentLevel - aiPreviousLevel))
		elseif(GetBasePlotType(akPlotRef.PlotTypeKeyword) == PlotType_Agricultural)
			iRationsChange = Math.Floor(GetRationsPerAgriculturalLevel(iWorkshopID) * (aiCurrentLevel - aiPreviousLevel))
		endif
		
		if(iWagesChange != 0 || iEquipmentChange != 0 || iRationsChange != 0 || iTotalBedsChange != 0)
			; Update Faction Data
			SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
			SimSettlementsConqueror:FactionData thisFactionDataStore

			if(thisDataStore.ControllingFactionOverrides != None)
				thisFactionDataStore = FactionManager.GetFactionDataStore(thisDataStore.ControllingFactionOverrides)
			else
				return
			endif
			
			if(iTotalBedsChange != 0)
				thisFactionDataStore.iBedsTotal += iTotalBedsChange
			endif
			
			if(iWagesChange != 0 || iEquipmentChange != 0 || iRationsChange != 0)
				thisFactionDataStore.iProduction_Equipment += iEquipmentChange
				thisFactionDataStore.iProduction_Rations += iRationsChange
				thisFactionDataStore.iProduction_Wages += iWagesChange
				
				; Update Outpost specifics
				thisDataStore.iEquipment += iEquipmentChange
				thisDataStore.iRations += iRationsChange
				thisDataStore.iWages += iWagesChange
				thisDataStore.fControlNeeds += (iEquipmentChange * GetControlRequiredEquipmentMultiplier(iWorkshopID)) + (iRationsChange * GetControlRequiredRationsMultiplier(iWorkshopID)) + (iWagesChange * GetControlRequiredWagesMultiplier(iWorkshopID))
			endif
		endif		
	endif
	
	if(bFactionHUDDisplayed)
		UpdateFactionHUD()
	endif
EndFunction


Bool Function ShouldShowHUD()
	int iSetting = Setting_HUDDisplay.GetValueInt()
	
	if(iSetting == 0)
		return false
	endif
	
	if(kCurrentWorkshop && PlayerRef.IsWithinBuildableArea(kCurrentWorkshop) && (kCurrentWorkshop.HasKeyword(ConquerorMechanicsOutpostKeyword) || kCurrentWorkshop.HasKeyword(ConquerorMechanicsVassalKeyword)))
		if(iSetting == 1)
			return true
		elseif(iSetting == 2)
			if(WorkshopFramework:WSFW_API.IsPlayerInWorkshopMode())
				return true
			else
				return false
			endif
		endif
	endif
	
	return false
EndFunction


SimSettlements:FactionUnitData Function GetFactionUnitData(Actor akActorRef, SimSettlements:FactionControlData aFactionControlData = None)
	if( ! akActorRef)
		return None
	endif
	
	if( ! aFactionControlData)
		int iWorkshopID = (akActorRef as WorkshopNPCScript).GetWorkshopID()
		
		if(iWorkshopID < 0)
			return None
		endif
		
		WorkshopScript thisWorkshop = WorkshopParent.GetWorkshop(iWorkshopID)
		
		aFactionControlData = OutpostManager.GetFactionControlData(thisWorkshop)
	endif
	
	ActorBase ActorBaseForm = akActorRef.GetActorBase()
		
	int i = 0
	while(i < aFactionControlData.SpecialUnits.Length)
		if(akActorRef.HasKeyword(aFactionControlData.SpecialUnits[i].UnitKeyword) || (ActorBaseForm && ActorBaseForm == aFactionControlData.SpecialUnits[i].UnitForm))
			return aFactionControlData.SpecialUnits[i]
		endif
		
		i += 1
	endWhile
	
	return None
EndFunction

Keyword[] AgriculturalTypes
Keyword[] CommercialTypes
Keyword[] IndustrialTypes
Keyword[] MartialTypes
Keyword[] RecreationalTypes
Keyword[] ResidentialTypes

Function CopyPlotTypeKeywords()
	if(AgriculturalTypes == None)
		AgriculturalTypes = SimParent.AgriculturalTypes
	endif
	
	if(CommercialTypes == None)
		CommercialTypes = SimParent.CommercialTypes
	endif
	
	if(IndustrialTypes == None)
		IndustrialTypes = SimParent.IndustrialTypes
	endif
	
	if(MartialTypes == None)
		MartialTypes = SimParent.MartialTypes
	endif
	
	if(RecreationalTypes == None)
		RecreationalTypes = SimParent.RecreationalTypes
	endif
	
	if(ResidentialTypes == None)
		ResidentialTypes = SimParent.ResidentialTypes
	endif
EndFunction

Keyword Function GetBasePlotType(Keyword aPlotTypeKeyword)
	CopyPlotTypeKeywords()
	
	Keyword BaseType = None
	
	if(AgriculturalTypes.Find(aPlotTypeKeyword) > -1)
		BaseType = PlotType_Agricultural
	elseif(CommercialTypes.Find(aPlotTypeKeyword) > -1)
		BaseType = PlotType_Commercial
	elseif(IndustrialTypes.Find(aPlotTypeKeyword) > -1)
		BaseType = PlotType_Industrial
	elseif(MartialTypes.Find(aPlotTypeKeyword) > -1)
		BaseType = PlotType_Martial
	elseif(RecreationalTypes.Find(aPlotTypeKeyword) > -1)
		BaseType = PlotType_Recreational
	elseif(ResidentialTypes.Find(aPlotTypeKeyword) > -1)
		BaseType = PlotType_Residential
	else
		BaseType = aPlotTypeKeyword
	endif
	
	return BaseType
EndFunction


Function MCMChangeHUDPreset(int aiIndex = -1)
	Utility.Wait(0.1)
	ChangeHUDPreset(aiIndex)
EndFunction

Function MCMUpdateHUDDisplay()
	Utility.Wait(0.1)
	UpdateHUDDisplay()
EndFunction

Function ChangeHUDScale(Float fNewScale = 1.0)
	fScaleOverride = fNewScale
	
	if(fNewScale == 0.0)
		; Reset to default
		fNewScale = 1.0
	endif
	
	fOutpostHUDScale = fNewScale
	fFactionHUDScale = fNewScale
	
	HUDFrameworkManager.SetWidgetScale(sFactionHUDWidget, fFactionHUDScale, fFactionHUDScale)
	HUDFrameworkManager.SetWidgetScale(sOutpostHUDWidget, fOutpostHUDScale, fOutpostHUDScale)
EndFunction


Function ChangeHUDPreset(int aiIndex = -1)
	if(aiIndex < 0 || aiIndex >= HUDPresets.Length)
		aiIndex = 0
	endif
	
	iCurrentHUDPresetIndex = aiIndex
	
	fFactionHUDWidgetX = HUDPresets[iCurrentHUDPresetIndex].fFactionHUDX
	fFactionHUDWidgetY = HUDPresets[iCurrentHUDPresetIndex].fFactionHUDY
	fFactionHUDScale = HUDPresets[iCurrentHUDPresetIndex].fFactionHUDScale
	
	HUDFrameworkManager.SetWidgetPosition(sFactionHUDWidget, fFactionHUDWidgetX, fFactionHUDWidgetY)
	Utility.Wait(1.0)
	HUDFrameworkManager.SetWidgetScale(sFactionHUDWidget, fFactionHUDScale, fFactionHUDScale)
	
	fOutpostHUDWidgetX = HUDPresets[iCurrentHUDPresetIndex].fOutpostHUDX
	fOutpostHUDWidgetY = HUDPresets[iCurrentHUDPresetIndex].fOutpostHUDY
	fOutpostHUDScale = HUDPresets[iCurrentHUDPresetIndex].fOutpostHUDScale
	
	Utility.Wait(1.0)
	HUDFrameworkManager.SetWidgetPosition(sOutpostHUDWidget, fOutpostHUDWidgetX, fOutpostHUDWidgetY)
	Utility.Wait(1.0)
	HUDFrameworkManager.SetWidgetScale(sOutpostHUDWidget, fOutpostHUDScale, fOutpostHUDScale)	
EndFunction


Function UpdateHUDDisplay()
	Bool bShouldShow = ShouldShowHUD()
			
	if(bShouldShow)
		if( ! bOutpostHUDDisplayed)
			ShowFactionHUD(kCurrentWorkshop)
			Utility.Wait(1.0)
		endif		
		
		UpdateFactionHUD(kCurrentWorkshop)
		
		
		if( ! bFactionHUDDisplayed)
			ShowOutpostHUD(kCurrentWorkshop)
			Utility.Wait(1.0)
		endif
		
		UpdateOutpostHUD(kCurrentWorkshop)
	else
		HideFactionHUD()
		HideOutpostHUD()
	endif
EndFunction



String sActiveHUDPiece

Function ResetWidgetPositionAndScale()
	Float fX = HUDPresets[0].fFactionHUDX
	Float fY = HUDPresets[0].fFactionHUDY
	Float fScale = HUDPresets[0].fFactionHUDScale
	if(sActiveHUDPiece == sOutpostHUDWidget)
		fX = HUDPresets[0].fOutpostHUDX
		fY = HUDPresets[0].fOutpostHUDY
		fScale = HUDPresets[0].fOutpostHUDScale
		
		fFactionHUDWidgetX = fX
		fFactionHUDWidgetY = fY
		fFactionHUDScale = fScale
	else
		fFactionHUDWidgetX = fX
		fFactionHUDWidgetY = fY
		fFactionHUDScale = fScale
	endif
	
	HUDFrameworkManager.SetWidgetPosition(sActiveHUDPiece, fX, fY)
	HUDFrameworkManager.SetWidgetScale(sActiveHUDPiece, fScale, fScale)
EndFunction

; TODO - Move this active HUD Piece system to HUDFrameworkManager - would be useful for all elements from any mod. We'll need a way to ensure every HUD piece can be highlighted, likely with a SWF module for WSFW that can pass commands through to the other registered pieces (we want to learn this anyway for the sake of loading dynamic icons faction packs register in the future)
Function MCMCycleActiveHUDPieces()
	if(sActiveHUDPiece == "")
		sActiveHUDPiece = sFactionHUDWidget
	elseif(sActiveHUDPiece == sFactionHUDWidget)
		sActiveHUDPiece = sOutpostHUDWidget
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		sActiveHUDPiece = "" ; Last activation will unhighlight all
	endif
	
	UnhighlightInactiveHUDPieces()
	
	if(sActiveHUDPiece != "")
		Utility.Wait(0.2)
		HighlightActiveHUDPiece()
	endif
EndFunction


Function HighlightActiveHUDPiece(Bool abAddHighlight = true)
	if(abAddHighlight)
		HUDFrameworkManager.SendMessage(sActiveHUDPiece, iHUD_HighlightWidget)
	else
		HUDFrameworkManager.SendMessage(sActiveHUDPiece, iHUD_UnHighlightWidget)
	endif
EndFunction


Function UnhighlightInactiveHUDPieces()
	if(sActiveHUDPiece != sFactionHUDWidget)
		HUDFrameworkManager.SendMessage(sFactionHUDWidget, iHUD_UnHighlightWidget)
	endif
	
	if(sActiveHUDPiece != sOutpostHUDWidget)
		Utility.Wait(0.2)
		HUDFrameworkManager.SendMessage(sOutpostHUDWidget, iHUD_UnHighlightWidget)
	endif
EndFunction


Function MCMNudgeActiveHUDPieceUp()
	if(sActiveHUDPiece == "")
		MCMCycleActiveHUDPieces()
	endif
	
	Float fIncrement = Setting_WidgetNudgeIncrement.GetValue()
	HUDFrameworkManager.NudgeWidget(sActiveHUDPiece, 0, fIncrement)
	
	if(sActiveHUDPiece == sFactionHUDWidget)
		fFactionHUDWidgetY -= fIncrement
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		fOutpostHUDWidgetY -= fIncrement
	endif
EndFunction


Function MCMNudgeActiveHUDPieceDown()
	if(sActiveHUDPiece == "")
		MCMCycleActiveHUDPieces()
	endif
	
	Float fIncrement = Setting_WidgetNudgeIncrement.GetValue()
	HUDFrameworkManager.NudgeWidget(sActiveHUDPiece, 2, fIncrement)
	
	if(sActiveHUDPiece == sFactionHUDWidget)
		fFactionHUDWidgetY += fIncrement
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		fOutpostHUDWidgetY += fIncrement
	endif
EndFunction


Function MCMNudgeActiveHUDPieceLeft()
	if(sActiveHUDPiece == "")
		MCMCycleActiveHUDPieces()
	endif
	
	Float fIncrement = Setting_WidgetNudgeIncrement.GetValue()
	HUDFrameworkManager.NudgeWidget(sActiveHUDPiece, 3, fIncrement)
	
	if(sActiveHUDPiece == sFactionHUDWidget)
		fFactionHUDWidgetX -= fIncrement
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		fOutpostHUDWidgetX -= fIncrement
	endif
EndFunction


Function MCMNudgeActiveHUDPieceRight()
	if(sActiveHUDPiece == "")
		MCMCycleActiveHUDPieces()
	endif
	
	Float fIncrement = Setting_WidgetNudgeIncrement.GetValue()
	HUDFrameworkManager.NudgeWidget(sActiveHUDPiece, 1, fIncrement)
	
	if(sActiveHUDPiece == sFactionHUDWidget)
		fFactionHUDWidgetX += fIncrement
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		fOutpostHUDWidgetX += fIncrement
	endif
EndFunction


Function MCMScaleActiveHUDPieceUp()
	if(sActiveHUDPiece == "")
		MCMCycleActiveHUDPieces()
	endif
	
	Float fIncrement = Setting_WidgetNudgeScaleIncrement.GetValue()
	HUDFrameworkManager.NudgeWidgetScale(sActiveHUDPiece, fIncrement)
	
	if(sActiveHUDPiece == sFactionHUDWidget)
		fFactionHUDScale += fIncrement
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		fOutpostHUDScale += fIncrement
	endif
EndFunction


Function MCMScaleActiveHUDPieceDown()
	if(sActiveHUDPiece == "")
		MCMCycleActiveHUDPieces()
	endif
	
	Float fIncrement = Setting_WidgetNudgeScaleIncrement.GetValue()
	HUDFrameworkManager.NudgeWidgetScale(sActiveHUDPiece, -1 * fIncrement)
	
	if(sActiveHUDPiece == sFactionHUDWidget)
		fFactionHUDScale -= fIncrement
	elseif(sActiveHUDPiece == sOutpostHUDWidget)
		fOutpostHUDScale -= fIncrement
	endif
EndFunction


Function MCMForceHideHUD()
	HideFactionHUD()
	HideOutpostHUD()
EndFunction


Function DumpAllResourceData(WorkshopScript akWorkshopRef)
	OutpostManager.DumpOutpostDataStore(akWorkshopRef)
	FactionManager.DumpFactionDataStore(OutpostManager.GetFactionControlData(akWorkshopRef))
	
	SimSettlementsConqueror:FactionData thisFactionDataStore = FactionManager.GetFactionDataStoreFromWorkshop(akWorkshopRef)
	
	ModTraceCustom(sConquerorLog, "============= Starting Plot Count Dumps =============")
	int i = 0
	while(i < thisFactionDataStore.Outposts.Length)
		DumpPlotCounters(thisFactionDataStore.Outposts[i])
		i += 1
	endWhile	
	
	i = 0
	while(i < thisFactionDataStore.Vassals.Length)
		DumpPlotCounters(thisFactionDataStore.Vassals[i])
		i += 1
	endWhile	
	
	ModTraceCustom(sConquerorLog, "============= Finished Plot Count Dumps =============")
EndFunction


Function DumpPlotCounters(WorkshopScript akWorkshopRef)
	int iWorkshopID = akWorkshopRef.GetWorkshopID()
	DataStorePointers = AutoBuildParent.WorkshopDataStore
	
	ModTraceCustom(sConquerorLog, "]]]]]]] Plot counts: " + akWorkshopRef)
	
	int i = 0
	while(i < DataStorePointers[iWorkshopID].PlotCounts.Length)
		ModTraceCustom(sConquerorLog, "]]]]]]]" + DataStorePointers[iWorkshopID].PlotCounts[i].PlotTypeKeyword + " L" + DataStorePointers[iWorkshopID].PlotCounts[i].iLevel + ": " + DataStorePointers[iWorkshopID].PlotCounts[i].iCount)
			
		i += 1
	endWhile
	
	ModTraceCustom(sConquerorLog, "]]]]]]] Active Plot counts: " + akWorkshopRef)
	i = 0
	while(i < DataStorePointers[iWorkshopID].ActivePlotCounts.Length)
		ModTraceCustom(sConquerorLog, "]]]]]]]" + DataStorePointers[iWorkshopID].ActivePlotCounts[i].PlotTypeKeyword + " L" + DataStorePointers[iWorkshopID].ActivePlotCounts[i].iLevel + ": " + DataStorePointers[iWorkshopID].ActivePlotCounts[i].iCount)
			
		i += 1
	endWhile
EndFunction


Function DumpLocationRefTypes(ObjectReference akObjectRef)
	LocationRefType[] RefTypes = akObjectRef.GetLocRefTypes()
	
	ModTraceCustom(sConquerorLog, "]]]]]] Found " + RefTypes.Length + " location ref types for " + akObjectRef)
	int i = 0
	while(i < RefTypes.Length)
		ModTraceCustom(sConquerorLog, "]]]]]]]]]]] " + RefTypes[i])
		
		i += 1
	endWhile
EndFunction