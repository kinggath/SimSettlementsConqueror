Scriptname SimSettlementsConqueror:DataStructures Hidden Const


Struct ActiveAssault
	; Attack controlled by the player 
	bool bRaidSlotAvailable = true
	int iReserveID = -1
	int iCaptureType = -1
	int iRaidResult = -1
	SimSettlements:FactionControlData AttackingFactionData = None
	SimSettlements:FactionControlData DefendingFactionData = None
	Location RaidTargetLocation = None
	WorkshopScript kTargetWorkshopRef = None
	WorkshopScript kOriginWorkshopRef = None
	RefCollectionAlias RaidingParty = None
	RefCollectionAlias DefendingNPCs = None
	
	bool bPlayerLeading = false ; Open up possibility of player sent assaults that run autonomously
	bool bRaidConfigured = false
	bool bRaidCanceled = false
	bool bRaidStarted = false
	bool bRaidCompleted = false
	bool bRaidingPartyWaitingToReturnHome = false
	bool bReinforcementsSpawned = false ; 4.1.5 - Support for reinforcements feature
	
	float fAttackerForceValue = 0.0
	int iStartingAttackers = 0
	float fDefenderForceValue = 0.0
	int iStartingDefenders = 0
EndStruct


Struct ActiveRaid
	; Attack against the player's controlled settlements 
	bool bRaidSlotAvailable = true
	int iReserveID = -1
	int iCaptureType = -1 ; Placeholder for when we implement control system
	int iRaidResult = -1
	SimSettlements:FactionControlData AttackingFactionData = None
	SimSettlements:FactionControlData DefendingFactionData = None
	WorkshopScript kTargetWorkshopRef = None
	bool bRaidConfigured = false
	bool bRaidStarted = false
	bool bRaidCompleted = false
	float fTimeQueued = 0.0
	RefCollectionAlias DefendingNPCs = None
	
	float fAttackerForceValue = 0.0
	int iStartingAttackers = 0
	float fDefenderForceValue = 0.0
	int iStartingDefenders = 0
EndStruct


Struct NPCClass
	LocationRefType ClassRefType
	Keyword ClassKeyword
	ReferenceAlias ClassName
EndStruct


Struct ExplosionMaterial
	Formlist EligibleObjects
	ActorValue HasActorValue
	Explosion MaterialType
EndStruct


Struct SpecialBuilding
	Keyword PlotTypeOverrideKeyword
	LocationRefType L1RefType
	LocationRefType L2RefType
	LocationRefType L3RefType
	RefCollectionAlias AttackerBonusAliasL1
	RefCollectionAlias AttackerBonusAliasL2
	RefCollectionAlias AttackerBonusAliasL3
EndStruct


Struct SpecialUnit
	SimSettlements:FactionUnitData UnitData = None
	Int iCount = 0
	; TODO - We need to track this or else the special unit menu will show unavailable NPCs
	; Will require us to augment tons of functions
	; Int iWarriorCount = 0
EndStruct


Struct SpecialUnitMap
	SimSettlements:FactionUnitData UnitData
	Formlist MatchingUnits
	Race MatchingRace
EndStruct



Struct HUDPreset
	Float fOutpostHUDX
	Float fOutpostHUDY
	Float fOutpostHUDScale
	Float fFactionHUDX
	Float fFactionHUDY
	Float fFactionHUDScale
EndStruct


Struct DynamicSceneObject
	ReferenceAlias RefAlias
	Float fScale = 1.0
	Float fOffsetX = 0.0
	Float fOffsetY = 0.0
	Float fOffsetZ = 0.0
	Float fAngleX = 0.0
	Float fAngleY = 0.0
	Float fAngleZ = 0.0
EndStruct


Struct GlobalTracking
	int iObjective
	GlobalVariable gGlobal
	RefCollectionAlias rCollection
	int iRole
EndStruct