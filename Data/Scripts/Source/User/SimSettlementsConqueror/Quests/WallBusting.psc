Scriptname SimSettlementsConqueror:Quests:WallBusting extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:DataStructures

Group Controllers
	GlobalVariable Property Settings_SimpleObjectives Auto Const
	GlobalVariable Property CurrentVersion Auto Const
	GlobalVariable Property WallBustingRadius Auto Const
	Actor Property PlayerRef Auto Const Mandatory
	
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	
	SimSettlementsConqueror:Quests:MeetOpheliaQuest Property MeetOpheliaQuest Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property Jammer Auto Const Mandatory
	ReferenceAlias Property Ophelia Auto Const Mandatory
	ReferenceAlias Property BuiltWallAlias Auto Const Mandatory
	ReferenceAlias Property DemonstrationCharge Auto Const Mandatory
	ReferenceAlias Property PlaceChargeHere Auto Const Mandatory
	ReferenceAlias Property GatherHere Auto Const Mandatory
EndGroup

Group Assets
	Explosion Property DefaultMaterialExplosion Auto Const Mandatory
	Explosion Property DefaultFireballExplosion Auto Const Mandatory
	Form Property PlaceChargeFurniture Auto Const Mandatory
	Form Property XMarker Auto Const Mandatory
	Scene Property DemonstrationScene Auto Const Mandatory
	Weapon Property WallBusterWeaponForm Auto Const Mandatory
	
	ExplosionMaterial[] Property MaterialExplosions Auto Const Mandatory
EndGroup


Group Formlists
	Formlist Property EligibleWalls Auto Const Mandatory ; TODO: Inject more wall options from PBP and the DLC
EndGroup

Group Keywords
	Keyword Property ForceFaceKeyword Auto Const Mandatory
EndGroup


Group Messages
	Message Property TimerMenu Auto Const Mandatory
	Message Property TimerNotification Auto Const Mandatory
EndGroup


Int Property InstalledVersion = 0 Auto Hidden ; Version control

int iReward_WallBusters = 3 Const
int iBonusReward_WallBusters = 3 Const

; Timers
int iTimerID_ForceOpheliaToPlaceCharge = 101 Const

; Stages
int iInitialStage = 0 Const
int Property iStage_QuestStarted = 1 autoReadOnly
int Property iStage_WallObjectiveAcquired = 10 autoReadOnly
int Property iStage_WallBuilt = 20 autoReadOnly
int Property iStage_PlayerToldToWatch = 25 autoReadOnly
int Property iStage_ChargePlaced = 30 autoReadOnly
int Property iStage_OpheliaClearedBlastRadius = 35 autoReadOnly
int Property iStage_ChargeDetonated = 40 autoReadOnly
int Property iStage_OpheliaAndJammerFaceEachOther = 41 autoReadOnly
int Property iStage_OpheliaFacePlayer = 44 autoReadOnly
int Property iStage_InitialReward = 50 autoReadOnly

; Objectives
int Property iObjective_BuildWall = 10 autoReadOnly
int Property iObjective_WatchDemonstration = 20 autoReadOnly

int iObjective

int iLastStageSet = 0 ;Store the last set stage so that we can update objectives independently of the OnStageSet event and also repeat stage calls
bool bRecentStageChange = false

; Conditionals
Bool Property bDestroyedByWallBuster = false Auto Hidden Conditional
Float Property fWallBusterTimer = 0.0 Auto Hidden Conditional ; Default time the times wall buster's use, player will have control over this


Float fDefaultTimer = 10.0 Const
; -------------------------------------------
; Events
; -------------------------------------------

Event OnQuestInit()
	RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnWorkshopObjectPlaced")
	RegisterForRemoteEvent(RaidGangManager.MainOutpost, "OnWorkshopObjectDestroyed")
EndEvent


Event OnStageSet(int auiStageID, int auiItemID)
	Bool bSimple = false
	if(Settings_SimpleObjectives.GetValue() == 1)
		bSimple = true
	endif
	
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


Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	Actor OpheliaRef = Ophelia.GetActorReference()
	
	StartTimer(5.0, iTimerID_ForceOpheliaToPlaceCharge)
	
	UnregisterForDistanceEvents(akObj1, akObj2)
EndEvent


Event OnTimer(Int aiTimerID)
	Actor OpheliaRef = Ophelia.GetActorReference()
	if(OpheliaRef.GetSitState() < 2 && ! GetStageDone(iStage_ChargePlaced))
		ObjectReference kPlaceHereRef = PlaceChargeHere.GetRef()
		kPlaceHereRef.MoveTo(OpheliaRef)
		
		StartTimer(5.0, iTimerID_ForceOpheliaToPlaceCharge)
	endif
EndEvent


Event ObjectReference.OnWorkshopObjectPlaced(ObjectReference akSender, ObjectReference akBuiltRef)
	if( ! GetStageDone(iStage_ChargeDetonated) && EligibleWalls.HasForm(akBuiltRef.GetBaseObject()))
		BuiltWallAlias.ForceRefTo(akBuiltRef)
		
		if(GetStageDone(iStage_WallBuilt))
			; Player likely built a new wall before turning in the objective - or had previously scrapped the wall, so we need to make sure the new piece triggers the objective completion
			SetObjectiveCompleted(iObjective_BuildWall)
			RunDemonstrationScene()
		else
			SetStage(iStage_WallBuilt)
		endif
	endif
EndEvent


Event ObjectReference.OnWorkshopObjectDestroyed(ObjectReference akSender, ObjectReference akDestroyedRef)
	if( ! GetStageDone(iStage_ChargeDetonated) && akDestroyedRef == BuiltWallAlias.GetRef() && ! bDestroyedByWallBuster)
		SetObjectiveCompleted(iObjective_BuildWall, false)
		SetObjectiveDisplayed(iObjective_BuildWall, true, true)
		DemonstrationScene.Stop()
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
	Bool bSimple = false
	if(Settings_SimpleObjectives.GetValue() == 1)
		bSimple = true
	endif
	
	if(bSimpleSwap) 
		; Player changed the SimpleObjective setting, so we need to swap all of the objectives
		; SetObjectiveDisplayed false on all hard and simple objectives, the checks after this block will turn on the appropriate ones
	endif
	
	if(iLastStageSet == iStage_WallObjectiveAcquired)
		SetObjectiveDisplayed(iObjective_BuildWall)
	elseif(iLastStageSet == iStage_WallBuilt)		
		SetObjectiveCompleted(iObjective_BuildWall)
	elseif(iLastStageSet == iStage_PlayerToldToWatch)
		SetObjectiveDisplayed(iObjective_WatchDemonstration)
	elseif(iLastStageSet == iStage_ChargeDetonated)
		SetObjectiveCompleted(iObjective_WatchDemonstration)
	endif
EndFunction


Function HandleStageChanges(int auiStageID, int auiItemID)
	; Do non-objective related stage handling here
	
	if(auiStageID == iStage_WallBuilt)
		RunDemonstrationScene()
	elseif(auiStageID == iStage_PlayerToldToWatch)
		RegisterForDistanceLessThanEvent(Ophelia.GetRef(), BuiltWallAlias.GetRef(), 200)
	elseif(auiStageID == iStage_OpheliaClearedBlastRadius)
		SimSettlementsConqueror:ObjectReferences:WallBusterCharge kChargeRef = DemonstrationCharge.GetRef() as SimSettlementsConqueror:ObjectReferences:WallBusterCharge
		
		if(kChargeRef)
			kChargeRef.Disable(false)
			kChargeRef.MoveTo(kChargeRef, 0.0, 0.0, 50.0)
			; Ensure the built wall is a target
			ObjectReference[] kTargetRefs = new ObjectReference[0]
			kTargetRefs.Add(BuiltWallAlias.GetRef())
			kChargeRef.TargetsFound(kTargetRefs)
			kChargeRef.StartDetonateTimer(0.1)
			Utility.Wait(0.2)
			BuiltWallAlias.GetRef().Disable(false) ; Make sure this doesn't get left behind if it's too far from the charge
			Utility.Wait(5.0) ; Enough time for the detonation and a most of the explosion to subside
			SetStage(iStage_ChargeDetonated)
		endif
	elseif(auiStageID == iStage_ChargeDetonated)
		Game.StartDialogueCameraOrCenterOnTarget(Ophelia.GetRef())
	elseif(auiStageID == iStage_OpheliaAndJammerFaceEachOther)
		ObjectReference JammerRef = Jammer.GetRef()
		ObjectReference OpheliaRef = Ophelia.GetRef()
		
		JammerRef.SetLinkedRef(OpheliaRef, ForceFaceKeyword)
		OpheliaRef.SetLinkedRef(JammerRef, ForceFaceKeyword)
	elseif(auiStageID == iStage_OpheliaFacePlayer)
		Ophelia.GetRef().SetLinkedRef(PlayerRef, ForceFaceKeyword)
	elseif(auiStageID == iStage_InitialReward)
		if(fWallBusterTimer == 0.0) ; Setup default timer for player use
			fWallBusterTimer = fDefaultTimer
		endif
		
		Utility.Wait(1.0)
		
		PlayerRef.AddItem(WallBusterWeaponForm, iReward_WallBusters)
		
		if(MeetOpheliaQuest.GetStageDone(MeetOpheliaQuest.iStage_CollectedMentats))
			Utility.Wait(1.0)
			PlayerRef.AddItem(WallBusterWeaponForm, iBonusReward_WallBusters)
		endif
		
		CompleteAllObjectives()
		CompleteQuest()
		
		RaidGangManager.SetStage(RaidGangManager.iStage_UnlockWallBusters)
		
		UnregisterForRemoteEvent(RaidGangManager.MainOutpost, "OnWorkshopObjectPlaced")
		UnregisterForRemoteEvent(RaidGangManager.MainOutpost, "OnWorkshopObjectDestroyed")
		
		PlaceChargeHere.Clear()
		BuiltWallAlias.Clear()
		GatherHere.Clear()
		DemonstrationCharge.Clear()
		
		Jammer.GetRef().SetLinkedRef(None, ForceFaceKeyword)
		Ophelia.GetRef().SetLinkedRef(None, ForceFaceKeyword)
	endif
EndFunction


Explosion Function GetMaterialExplosion(ObjectReference akDetonatedObject)
	Explosion thisExplosion = DefaultMaterialExplosion
	
	int i = 0
	bool bExplosionFound = false
	while(i < MaterialExplosions.Length && ! bExplosionFound)
		if(MaterialExplosions[i].EligibleObjects.HasForm(akDetonatedObject.GetBaseObject()) || akDetonatedObject.GetValue(MaterialExplosions[i].HasActorValue))
			thisExplosion = MaterialExplosions[i].MaterialType
			bExplosionFound = true
		endif
	
		i += 1
	endWhile
	
	return thisExplosion
EndFunction


Function RunDemonstrationScene()
	ObjectReference kBuiltRef = BuiltWallAlias.GetRef()
	ObjectReference kPlaceHereRef = PlaceChargeHere.GetRef()
	ObjectReference kGatherHereRef = GatherHere.GetRef()
	
	if( ! kBuiltRef || kBuiltRef.IsDisabled())
		return
	endif
	
	if( ! kPlaceHereRef)
		kPlaceHereRef = kBuiltRef.PlaceAtMe(PlaceChargeFurniture)
		
		PlaceChargeHere.ForceRefTo(kPlaceHereRef)
	endif
	
	if( ! kGatherHereRef)
		kGatherHereRef = kBuiltRef.PlaceAtMe(XMarker)
		
		GatherHere.ForceRefTo(kGatherHereRef)
	endif
	
	kPlaceHereRef.MoveTo(kBuiltRef)
	kPlaceHereRef.MoveToNearestNavmeshLocation()
	kGatherHereRef.MoveTo(kBuiltRef)
	kGatherHereRef.MoveToNearestNavmeshLocation()
	
	Actor kOpheliaRef = Ophelia.GetActorReference()
	
	; Position furniture marker
	MoveToLOSPosition(kPlaceHereRef, kBuiltRef, PlayerRef, 32.0, 128.0)
	
		; Face the wall
	kPlaceHereRef.SetAngle(0.0, 0.0, kPlaceHereRef.GetAngleZ() + kPlaceHereRef.GetHeadingAngle(kBuiltRef))
	
	; Position Gather marker - Start by trying the 4 cardinal directions 
	MoveToLOSPosition(kGatherHereRef, kBuiltRef, kBuiltRef, 1000.0, 1500.0)
	
	; Face the wall
	kGatherHereRef.SetAngle(0.0, 0.0, kGatherHereRef.GetAngleZ() + kGatherHereRef.GetHeadingAngle(kBuiltRef))
	DemonstrationScene.Start()
EndFunction


Function MoveToLOSPosition(ObjectReference akMoveRef, ObjectReference akMoveFromRef, ObjectReference akHasLOSRef, Float fMinDistance, Float fMaxDistance, Bool abOnNavMesh = true)
	Int iPoints = 16 ; Number of points around a circle to try
	Int iRads = 5 ; Number of distances around a circle to try
	Float fAngleIncrements = 360 / iPoints 
	Float fCenterX = akMoveFromRef.X
	Float fCenterY = akMoveFromRef.Y
	Float fZ = akMoveRef.Z
	
	Float fRadiusIncrements = Math.Floor((fMaxDistance - fMinDistance)/iRads)
	
	Bool bPositionFound = false
	
	int i = 0
	while(i <= iRads && ! bPositionFound)
		int j = 0
		while(j < iPoints)
			Float fAngle = fAngleIncrements * j
			
			Float fX = fCenterX + ((fMinDistance + (fRadiusIncrements*i)) * Math.Cos(fAngle))
			Float fY = fCenterY + ((fMinDistance + (fRadiusIncrements*i)) * Math.Sin(fAngle))
			
			akMoveRef.SetPosition(fX, fY, fZ)
			if(abOnNavMesh)
				akMoveRef.MoveToNearestNavmeshLocation()
			endif
			
			if(akMoveRef.HasDirectLOS(akHasLOSRef) && akMoveRef.GetDistance(akMoveFromRef) >= fMinDistance && akMoveRef.GetDistance(akMoveFromRef) <= fMaxDistance)
				bPositionFound = true
			endif
			
			j += 1
		endWhile
		
		if(fMinDistance == fMaxDistance) ; No need to test additional points
			bPositionFound = true
		endif
		
		i += 1
	endWhile
EndFunction