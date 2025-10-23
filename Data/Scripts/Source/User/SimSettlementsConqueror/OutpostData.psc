Scriptname SimSettlementsConqueror:OutpostData extends ObjectReference
{ Equivalent of DynamicDataStore, but outpost specific data used by Conqueror }

import SimSettlementsConqueror:DataStructures

Int Property iWorkshopID = -1 Auto Hidden

SpecialUnit[] Property VirtualUnits Auto Hidden ; 4.0.7
SpecialUnit[] Property SpecialUnitCounts Auto Hidden ; 4.0.7
Int[] Property iRankedSoldierCounts Auto Hidden ; 4.1.0

; Faction Data
Bool Property bPlayerOperated = true Auto Hidden ; Preparing for when we introduce AI controlled conquest
Faction Property ControllingFaction Auto Hidden
SimSettlements:FactionControlData Property ControllingFactionOverrides Auto Hidden
Faction Property VassalToFaction Auto Hidden

Bool Property bSettlersAreCaptives = false Auto Hidden ; 4.0.4

; Counters for reports and the HUD
Int Property iWarriorCount = 0 Auto Hidden
Int Property iGuardCount = 0 Auto Hidden 
Int Property iWorkerCount = 0 Auto Hidden 
Int Property iPatrolCount = 0 Auto Hidden ; Outgoing
Int Property iInboundPatrols = 0 Auto Hidden
Int Property iSupplierCount = 0 Auto Hidden
Int Property iCaptiveCount = 0 Auto Hidden
Int Property iCivilianCount = 0 Auto Hidden
Int Property iLeaderCount = 0 Auto Hidden
Int Property iRobotCount = 0 Auto Hidden
Int Property iPersonalGuardCount = 0 Auto Hidden
Int Property iWages = 0 Auto Hidden
Int Property iRations = 0 Auto Hidden
Int Property iEquipment = 0 Auto Hidden
Float Property fControlGenerated = 0.0 Auto Hidden
Float Property fMoraleGenerated = 0.0 Auto Hidden
Float Property fControlNeeds = 0.0 Auto Hidden
Int Property iMoraleBonus = 0 Auto Hidden

Float Property fLastAttackScore = 0.0 Auto Hidden ; The score for the last defense or offense from this settlement
Int Property iTotalCasualties = 0 Auto Hidden ; Used as part of Morale calculations
Int Property iTotalKills = 0 Auto Hidden ; Used as part of Morale calculations


; 4.1.5 - Hold modifiers for things like leader traits
Float Property fXPRateModifier = 0.0 Auto Hidden
Int Property iWagesPerCommercialLevelModifier = 0 Auto Hidden
Int Property iRationsPerAgriculturalLevelModifier = 0 Auto Hidden
Int Property iEquipmentPerIndustrialLevelModifier = 0 Auto Hidden
Int Property iWagesModifier = 0 Auto Hidden
Int Property iRationsModifier = 0 Auto Hidden
Int Property iEquipmentModifier = 0 Auto Hidden
Int Property iWagesRequiredPerSoldierModifier = 0 Auto Hidden
Int Property iRationsRequiredPerSoldierModifier = 0 Auto Hidden
Int Property iEquipmentRequiredPerSoldierModifier = 0 Auto Hidden
Int Property iWagesRequiredPerCivilianModifier = 0 Auto Hidden
Int Property iRationsRequiredPerCivilianModifier = 0 Auto Hidden
Int Property iEquipmentRequiredPerCivilianModifier = 0 Auto Hidden
Int Property iWagesRequiredPerCaptiveModifier = 0 Auto Hidden
Int Property iRationsRequiredPerCaptiveModifier = 0 Auto Hidden
Int Property iEquipmentRequiredPerCaptiveModifier = 0 Auto Hidden
Int Property iWagesRequiredPerRobotModifier = 0 Auto Hidden
Int Property iRationsRequiredPerRobotModifier = 0 Auto Hidden
Int Property iEquipmentRequiredPerRobotModifier = 0 Auto Hidden
Float Property fControlRequiredWagesModifier = 0.0 Auto Hidden
Float Property fControlRequiredRationsModifier = 0.0 Auto Hidden
Float Property fControlRequiredEquipmentModifier = 0.0 Auto Hidden
Float Property fControlProvidedSoldierModifier = 0.0 Auto Hidden
Float Property fControlProvidedCaptiveModifier = 0.0 Auto Hidden
Float Property fControlProvidedWarriorMultiplierModifier = 0.0 Auto Hidden
Float Property fControlProvidedPatrolMultiplierModifier = 0.0 Auto Hidden
Float Property fControlProvidedWorkerMultiplierModifier = 0.0 Auto Hidden
Float Property fControlProvidedGuardMultiplierModifier = 0.0 Auto Hidden
Float Property fControlProvidedRankMultiplierModifier = 0.0 Auto Hidden
Float Property fControlProvidedLinkedPatrolPerWarriorModifier = 0.0 Auto Hidden
Float Property fControlModifier = 0.0 Auto Hidden
Float Property fMoraleModifier = 0.0 Auto Hidden
Float Property fMaxTimeToDefendRaidModifier = 0.0 Auto Hidden
Float Property fWorkerProductionMultiplierModifier = 0.0 Auto Hidden
Int Property iWorkerProductionModifier = 0 Auto Hidden
Bool Property bLeaderPreventsHostileTakeover = false Auto Hidden
Int Property iMaxAssaultSoldierCountModifier = 0 Auto Hidden
Int Property iRaidAttackerCountModifier = 0 Auto Hidden
Int Property iAssaultDefenderCountModifier = 0 Auto Hidden
Float Property fMinTimeBetweenRaidsModifier = 0.0 Auto Hidden
Faction Property ReinforcementsFaction Auto Hidden
Float Property fMoraleProductionBonusMultiplierModifier = 0.0 Auto Hidden
Bool Property bLeaderProvidedMeleeDamageBuff = false Auto Hidden
Bool Property bTrackTurrets = false Auto Hidden
ActorBase Property RaidSupportUnit Auto Hidden
ActorBase Property AssaultSupportUnit Auto Hidden
Float Property fConscriptionChance = 0.0 Auto Hidden
Bool Property bLegendOfTheFog = false Auto Hidden
Bool Property bCountRobotsTowardsPatrolBenefits = false Auto Hidden
Float Property fNoCombatUnitProductionBoost = 0.0 Auto Hidden
Bool Property bRandomizeRecruits = false Auto Hidden
Float Property fPerCivilianXPModifier = 0.0 Auto Hidden
Bool Property bLeaderGoesOnAssaults = false Auto Hidden
Bool Property bAllowAssaultingUnscoutedLocations = false Auto Hidden
Int Property iMaxRankFromTrainingModifier = 0 Auto Hidden
Float Property fVassalsWithinRangeControlModifier = 0.0 Auto Hidden
Float Property fVassalProductionMultiplierModifier = 0.0 Auto Hidden
Float Property fFieldHospitalBonus = 0.0 Auto Hidden
Float Property fBattlefieldScavengerBonusChance = 0.0 Auto Hidden
Float Property fTrainingYardBonus = 0.0 Auto Hidden
Int Property iPrisonCountMaxModifier = 0 Auto Hidden
Bool Property bMessHallBuff = false Auto Hidden

Int Function GetPopulation()
	return iWarriorCount + iGuardCount + iWorkerCount + iPatrolCount + iSupplierCount + iCaptiveCount + iCivilianCount + iLeaderCount + iRobotCount
EndFunction


; 4.1.0 - OBSOLETE - These were moved to the FactionData stores or eliminated
Int Property iRecruitmentResources = 0 Auto Hidden 
SpecialUnit[] Property QueuedUnits Auto Hidden ; 4.0.7
Int[] Property iRankedWarriorCounts Auto Hidden ; Replaced with iRankedSoldierCounts
ObjectReference Property kFactionNameHolderRef Auto Hidden ; 4.1.0 OBSOLETE - Now handled by FactionData
Bool Property bFactionNameHolderIsTemporary = true Auto Hidden ; 4.1.0 OBSOLETE - Now handled by FactionData