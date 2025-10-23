; ---------------------------------------------
; SimSettlementsConqueror:MMHQManager.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:MMHQManager extends WorkshopFramework:Library:SlaveQuest

import WorkshopFramework:Library:DataStructures
import SimSettlementsConqueror:DataStructures

; -------------------------------------------
; Consts
; -------------------------------------------

Float fTimerLength_RecheckTurf = 4.0 Const

Int iTimerID_RecheckTurf = 100 Const

; -------------------------------------------
; Editor Properties
; -------------------------------------------

Group Controllers
	Quest Property MMC03 Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property RaiderTurf Auto Const Mandatory
	ReferenceAlias Property EnableParent01 Auto Const Mandatory
	ReferenceAlias Property Gate01 Auto Const Mandatory
	ReferenceAlias Property Gate02 Auto Const Mandatory
	ReferenceAlias Property Gate03 Auto Const Mandatory
	ReferenceAlias Property OutsidePatrolMarkerStart Auto Const Mandatory
	ReferenceAlias Property OutsidePatrolRaider01 Auto Const Mandatory
	ReferenceAlias Property OutsidePatrolRaider02 Auto Const Mandatory
	ReferenceAlias Property OutsidePatrolRaider03 Auto Const Mandatory
	
	ReferenceAlias Property TurretPosition01 Auto Const Mandatory
	ReferenceAlias Property TurretPosition02 Auto Const Mandatory
	ReferenceAlias Property GuardPosition01 Auto Const Mandatory
	ReferenceAlias Property GuardPosition02 Auto Const Mandatory
	ReferenceAlias Property GuardPosition03 Auto Const Mandatory
	ReferenceAlias Property GuardPosition04 Auto Const Mandatory
	ReferenceAlias Property PatrolPrimitive Auto Const Mandatory
EndGroup

Group Assets
	ActorBase Property AidenMinutemanTurret Auto Const Mandatory
	ActorBase Property AidenMinuteman Auto Const Mandatory
	ActorBase Property AidenMinutemanDog Auto Const Mandatory
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	
	EncounterZone Property FensEvansWayZone Auto Const Mandatory
	
	KeywordRefLinkMap[] Property Guard01LinkMaps Auto Const Mandatory
	KeywordRefLinkMap[] Property Guard02LinkMaps Auto Const Mandatory
	KeywordRefLinkMap[] Property Guard03LinkMaps Auto Const Mandatory
	KeywordRefLinkMap[] Property Guard04LinkMaps Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property EMSystemLinkToTurf Auto Const Mandatory
	Keyword Property DMP_Patrol_WeaponOut Auto Const Mandatory
	Keyword Property DMP_Combat_HoldPreferredPosition Auto Const Mandatory
	Keyword Property DMP_Sandbox_512 Auto Const Mandatory
	Keyword Property DMP_Combat_HoldPosition_128 Auto Const Mandatory
	Keyword Property EMSystemLinkToSleep Auto Const Mandatory
	Keyword Property ActorTypeTurret Auto Const Mandatory
EndGroup

Struct KeywordRefLinkMap
	Keyword LinkKeyword
	ObjectReference LinkTo
EndStruct


; -------------------------------------------
; Vars
; -------------------------------------------

Actor kDogPatrol
Actor kMMPatroller01
Actor kMMPatroller02


; -------------------------------------------
; Events
; -------------------------------------------

Event OnTimer(int aiTimerID)
	if(aiTimerID == iTimerID_RecheckTurf)
		if(RaiderTurf.GetRef().Is3dLoaded())
			ReplaceRaiders()
		endif
	endif
EndEvent


Event ObjectReference.OnCellLoad(ObjectReference akSender)
	if(akSender == RaiderTurf.GetRef())
		Utility.Wait(2.0) ; Give the turf time to run its own OnCellLoad event
		if(MMC03.IsRunning() || MMC03.IsCompleted())
			ReplaceRaiders()
			; Rerun cell load code for the system turf so it configures the minutemen to have the same behavior as the raiders did
			(akSender as EMSystemTurfScript).OnCellLoad()
			Gate01.GetRef().Unlock()
			Gate02.GetRef().Unlock()
			Gate03.GetRef().Unlock()
		endif
	endif
EndEvent

; -------------------------------------------
; Functions
; -------------------------------------------

Function HandleQuestInit()
	ResetHQZone()
	RegisterForRemoteEvent(RaiderTurf.GetRef(), "OnCellLoad")
EndFunction


Function ResetHQZone()
	FensEvansWayZone.Reset()
EndFunction

Function Patch409Fix()
	TurretPosition01.ForceRefTo(Game.GetFormFromFile(0x0000F681, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
	TurretPosition02.ForceRefTo(Game.GetFormFromFile(0x0000F682, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
	GuardPosition01.ForceRefTo(Game.GetFormFromFile(0x0000F684, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
	GuardPosition02.ForceRefTo(Game.GetFormFromFile(0x0000F685, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
	GuardPosition03.ForceRefTo(Game.GetFormFromFile(0x0000F686, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
	GuardPosition04.ForceRefTo(Game.GetFormFromFile(0x0000F687, "SimSettlements_XPAC_Conqueror.esp") as ObjectReference)
	PatrolPrimitive.ForceRefTo(Game.GetFormFromFile(0x001BBF2F, "Fallout4.esm") as ObjectReference)
EndFunction

Function ReplaceRaiders()
	EMSystemTurfScript kTurfRef = RaiderTurf.GetRef() as EMSystemTurfScript
	
	Actor[] kLinkedRefs = kTurfRef.GetActorsLinkedToMe(EMSystemLinkToTurf, None)
	int i = 0
	
	if(kLinkedRefs.Length == 0)
		StartTimer(fTimerLength_RecheckTurf, iTimerID_RecheckTurf)
	else
		while(i < kLinkedRefs.Length)
			if( ! kLinkedRefs[i].IsDisabled())
				if( ! kLinkedRefs[i].IsInFaction(AidenMinutemenFaction))
					kLinkedRefs[i].Disable()
					
					ActorBase PlaceMe = AidenMinuteman
					if(kLinkedRefs[i].HasKeyword(ActorTypeTurret))
						PlaceMe = AidenMinutemanTurret
					endif
					
					Actor kReplacement = kLinkedRefs[i].PlaceAtMe(PlaceMe, abDeleteWhenAble = false) as Actor
					if(kReplacement)
						kReplacement.SetLinkedRef(kTurfRef, EMSystemLinkToTurf)
						
						ObjectReference kPrimitive = kLinkedRefs[i].GetLinkedRef(DMP_Combat_HoldPreferredPosition)
						if(kPrimitive)
							kReplacement.SetLinkedRef(kPrimitive, DMP_Combat_HoldPreferredPosition)
						endif
						
						kPrimitive = kLinkedRefs[i].GetLinkedRef(DMP_Sandbox_512)
						if(kPrimitive)
							kReplacement.SetLinkedRef(kPrimitive, DMP_Sandbox_512)
						endif
						
						kPrimitive = kLinkedRefs[i].GetLinkedRef(DMP_Combat_HoldPosition_128)
						if(kPrimitive)
							kReplacement.SetLinkedRef(kPrimitive, DMP_Combat_HoldPosition_128)
						endif
						
						kPrimitive = kLinkedRefs[i].GetLinkedRef(EMSystemLinkToSleep)
						if(kPrimitive)
							kReplacement.SetLinkedRef(kPrimitive, EMSystemLinkToSleep)
						endif
					endif
				endif
			endif
			
			i += 1
		endWhile
		
		if(OutsidePatrolRaider01.GetRef().IsEnabled())
			OutsidePatrolRaider01.GetRef().Disable(false)
		endif
		
		if(OutsidePatrolRaider02.GetRef().IsEnabled())
			OutsidePatrolRaider02.GetRef().Disable(false)
		endif
		
		if(OutsidePatrolRaider03.GetRef().IsEnabled())
			OutsidePatrolRaider03.GetRef().Disable(false)
		endif
		
		if( ! kDogPatrol || kDogPatrol.IsDead())
			kDogPatrol = OutsidePatrolMarkerStart.GetRef().PlaceAtMe(AidenMinutemanDog, abDeleteWhenAble = false) as Actor
		endif
		
		if( ! kMMPatroller01 || kMMPatroller01.IsDead())
			kMMPatroller01 = kDogPatrol.PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false) as Actor
			kMMPatroller01.SetLinkedRef(kDogPatrol, DMP_Patrol_WeaponOut)
		endif
		
		if( ! kMMPatroller02 || kMMPatroller02.IsDead())
			kMMPatroller02 = kDogPatrol.PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false) as Actor
			kMMPatroller02.SetLinkedRef(kDogPatrol, DMP_Patrol_WeaponOut)
		endif
		
		ObjectReference kPackagePrimitive = OutsidePatrolRaider02.GetRef().GetLinkedRef(DMP_Combat_HoldPosition_128)
		if(kPackagePrimitive)
			kMMPatroller01.SetLinkedRef(kPackagePrimitive, DMP_Combat_HoldPosition_128)
			kMMPatroller02.SetLinkedRef(kPackagePrimitive, DMP_Combat_HoldPosition_128)
		endif
	endif
EndFunction


Function ForceRespawnMinutemen()
	EMSystemTurfScript kTurfRef = RaiderTurf.GetRef() as EMSystemTurfScript
	
	if( ! kDogPatrol || kDogPatrol.IsDead())
		kDogPatrol = OutsidePatrolMarkerStart.GetRef().PlaceAtMe(AidenMinutemanDog, abDeleteWhenAble = false) as Actor
	endif
	
	if( ! kMMPatroller01 || kMMPatroller01.IsDead())
		kMMPatroller01 = kDogPatrol.PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false) as Actor
		kMMPatroller01.SetLinkedRef(kDogPatrol, DMP_Patrol_WeaponOut)
	endif
	
	if( ! kMMPatroller02 || kMMPatroller02.IsDead())
		kMMPatroller02 = kDogPatrol.PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false) as Actor
		kMMPatroller02.SetLinkedRef(kDogPatrol, DMP_Patrol_WeaponOut)
	endif
	
	ObjectReference kPackagePrimitive = PatrolPrimitive.GetRef()
	if(kPackagePrimitive)
		kMMPatroller01.SetLinkedRef(kPackagePrimitive, DMP_Combat_HoldPosition_128)
		kMMPatroller02.SetLinkedRef(kPackagePrimitive, DMP_Combat_HoldPosition_128)
	endif
	
	ObjectReference kTurretRef01 = TurretPosition01.GetRef().PlaceAtMe(AidenMinutemanTurret, abDeleteWhenAble = false)
	kTurretRef01.SetLinkedRef(kTurfRef, EMSystemLinkToTurf)
	
	ObjectReference kTurretRef02 = TurretPosition02.GetRef().PlaceAtMe(AidenMinutemanTurret, abDeleteWhenAble = false)
	kTurretRef02.SetLinkedRef(kTurfRef, EMSystemLinkToTurf)
	
	ObjectReference kGuard01 = GuardPosition01.GetRef().PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false)
	int i = 0
	while(i < Guard01LinkMaps.Length)
		kGuard01.SetLinkedRef(Guard01LinkMaps[i].LinkTo, Guard01LinkMaps[i].LinkKeyword)
		
		i += 1
	endWhile
	
	ObjectReference kGuard02 = GuardPosition02.GetRef().PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false)
	i = 0
	while(i < Guard02LinkMaps.Length)
		kGuard02.SetLinkedRef(Guard02LinkMaps[i].LinkTo, Guard02LinkMaps[i].LinkKeyword)
		
		i += 1
	endWhile
	
	ObjectReference kGuard03 = GuardPosition03.GetRef().PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false)
	i = 0
	while(i < Guard03LinkMaps.Length)
		kGuard03.SetLinkedRef(Guard03LinkMaps[i].LinkTo, Guard03LinkMaps[i].LinkKeyword)
		
		i += 1
	endWhile
	
	ObjectReference kGuard04 = GuardPosition04.GetRef().PlaceAtMe(AidenMinuteman, abDeleteWhenAble = false)
	i = 0
	while(i < Guard04LinkMaps.Length)
		kGuard04.SetLinkedRef(Guard04LinkMaps[i].LinkTo, Guard04LinkMaps[i].LinkKeyword)
		
		i += 1
	endWhile	
EndFunction