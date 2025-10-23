Scriptname SimSettlementsConqueror:FactionData extends ObjectReference
{ Equivalent of DynamicDataStore, but faction specific data used by Conqueror. }

import SimSettlementsConqueror:DataStructures

; This file will allow us to track the player's overall progress and resources with a particular faction
; We can also use this in phase 3 to track non-player faction status

SimSettlements:FactionControlData Property FactionControlDataForm Auto Hidden

ObjectReference Property kFactionNameHolderRef Auto Hidden
Bool Property bFactionNameHolderIsTemporary = true Auto Hidden 
Bool Property bIsPlayerControlledFactionGroup = true Auto Hidden ; Future-proofing for Phase 3 mechanics

Int Property iRecruitmentResources = 0 Auto Hidden
Bool Property bAttackOnMainBaseInProgress = false Auto Hidden
Float Property fLastAttackOnMainBase = 0.0 Auto Hidden ; 4.2.8

WorkshopScript Property MainOutpost Auto Hidden
WorkshopScript[] Property Outposts Auto Hidden
WorkshopScript[] Property Vassals Auto Hidden

SpecialUnit[] Property QueuedUnits Auto Hidden

SpecialUnit[] Property SpecialUnitCounts Auto Hidden ; 4.0.7
SpecialUnit[] Property VirtualUnits Auto Hidden ; 4.0.7
Int[] Property iRankedSoldierCounts Auto Hidden
Int Property iWarriorCount = 0 Auto Hidden ; Used for quickly checking if an assault can be started, and for reports
Int Property iGuardCount = 0 Auto Hidden 
Int Property iWorkerCount = 0 Auto Hidden 
Int Property iPatrolCount = 0 Auto Hidden
Int Property iSupplierCount = 0 Auto Hidden
Int Property iCaptiveCount = 0 Auto Hidden
Int Property iCivilianCount = 0 Auto Hidden
Int Property iLeaderCount = 0 Auto Hidden
Int Property iRobotCount = 0 Auto Hidden
Int Property iPersonalGuardCount = 0 Auto Hidden

Int Property iBedsUsed = 0 Auto Hidden
Int Property iBedsTotal = 0 Auto Hidden

Int Property iNeeds_Equipment = 0 Auto Hidden
Int Property iNeeds_Rations = 0 Auto Hidden
Int Property iNeeds_Wages = 0 Auto Hidden

Int Property iProduction_Equipment = 0 Auto Hidden
Int Property iProduction_Rations = 0 Auto Hidden
Int Property iProduction_Wages = 0 Auto Hidden

Float Property fFactionEstablishedTimestamp = 0.0 Auto Hidden ; Time the player first started taking over settlements with this faction