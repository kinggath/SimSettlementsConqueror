Scriptname SimSettlementsConqueror:WarPlannersDesk extends WorkshopObjectScript

Import AutoBuilder:CobbLibraryRotations
Import AutoBuilder:AutoBuildStructures
Import KGHelpers:KGHelperStructures

Group DeskConfig
	StageItemSpawn[] Property DeskStuff Auto Const
	{ Objects to spawn on the desk }
EndGroup

SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Hidden
SimSettlements:CityPlanManager Property CityPlanManager Auto Hidden
Keyword Property WorkshopStackedItemParentKEYWORD Auto Hidden
Keyword Property PreventTSExport Auto Hidden
Keyword Property WorkshopItemKeyword Auto Hidden
Keyword Property CityPlanSpawnKeyword Auto Hidden
Keyword Property WorkshopType02Vassal Auto Hidden

int iFormID_OutpostManager = 0x000055F1 Const
int iFormID_WorkshopStackedItemParentKEYWORD = 0x001C5EDD Const
int iFormID_PreventTSExportKeyword = 0x00247F26 Const
int iFormID_WorkshopItemKeyword = 0x00054BA6 Const
int iFormID_CityPlanSpawnKeyword = 0x0000F35D Const
int iFormID_CityPlanManager = 0x0000BA69 Const
int iFormID_WorkshopType02VassalKeyword = 0x00249FDA Const

ObjectReference[] Property SpawnedDeskStuff Auto Hidden
Bool Property bPlayerAssignedManually = false Auto Hidden
Bool bUpdateNeeded = false
Bool bActivationBlocked = false
Bool bOutpostWarningShown = false
Bool bBuiltByPlayer = false

Int UpdateSpawnsTimerID = 0 Const


Event OnInit()
	SpawnedDeskStuff = new ObjectReference[0]
	bUpdateNeeded = true
	UpdateVars()
	Parent.OnInit()
	bBuiltByPlayer = WorkshopFramework:WSFW_API.IsPlayerInWorkshopMode() && ! HasKeyword(CityPlanSpawnKeyword)
EndEvent

Event OnLoad()
	if(IsDisabled())
		return
	endif
	
	UpdateVars()
	
	WorkshopScript thisWorkshop = GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	if( ! thisWorkshop)
		Utility.Wait(2.0)
		OnLoad()
		return
	endif
	
	if(bUpdateNeeded)
		UpdateSpawns()
		bUpdateNeeded = false	
	endif
	
	if(thisWorkshop.OwnedByPlayer || thisWorkshop.HasKeyword(WorkshopType02Vassal) || ! HasKeyword(CityPlanSpawnKeyword))
		if(bActivationBlocked)
			UnBlockFromPlayer()
		endif
	
		if(HasKeyword(CityPlanSpawnKeyword))
			bBuiltByPlayer = false
		endif
		
		if(bBuiltByPlayer && OutpostManager && ! bOutpostWarningShown)
			SimSettlementsConqueror:FactionData thisFactionDataStore = OutpostManager.FactionManager.GetFactionDataSToreFromWorkshop(thisWorkshop)
			
			if( ! thisFactionDataStore.MainOutpost)
				int iConfirm = OutpostManager.OutpostRequiredMenu.Show()
				
				if(iConfirm == 1 && thisWorkshop != None)
					OutpostManager.DisplayConvertToOutpostMenu(thisWorkshop)
					
					
					if(thisFactionDataStore.MainOutpost == thisWorkshop)
						OutpostManager.OutpostRecruitmentExplanation.Show()
					endif
				endif
			elseif( ! thisWorkshop.HasKeyword(OutpostManager.OutpostKeyword))
				OutpostManager.OutpostRequiredWarning.Show()
			endif
			
			bOutpostWarningShown = true
		endif
		
		; TODO: Setup War Planner's Desk tracking in Conqueror - SimParent.MessageManager.CityPlannersDesks.AddRef(Self)
	else
		BlockFromPlayer()
	endif
	
	Parent.OnLoad()
EndEvent

Event OnTimer(Int aiTimerID)
	if(aiTimerID == UpdateSpawnsTimerID)
		UpdateSpawns()
	endif
EndEvent

Event OnWorkshopObjectDestroyed(ObjectReference akReference)
	DeleteSpawns()	
	
	Parent.OnWorkshopObjectDestroyed(akReference)
EndEvent

Event OnWorkshopObjectGrabbed(ObjectReference akReference) 
	DeleteSpawns()
	
	Parent.OnWorkshopObjectGrabbed(akReference) 
EndEvent

Event OnWorkshopObjectMoved(ObjectReference akReference) 
	UpdateSpawns()
	
	Parent.OnWorkshopObjectMoved(akReference) 
EndEvent

Event OnRelease()
	; We're using this on any object that spawns other items so we can trigger it remotely without having to cast the object as a specific form
	UpdateSpawns()
EndEvent


; TODO: Only necessary with a terminal - test it with our map idles to see if this is necessary
Event Actor.OnGetUp(Actor akActorRef, ObjectReference akFurniture)
    if (akActorRef == Game.GetPlayer())
        Game.ForceFirstPerson()
		
		UnRegisterForRemoteEvent(Game.GetPlayer(), "OnGetUp")
    endif
endEvent


Event OnActivate(ObjectReference akActionRef)
	Parent.OnActivate(akActionRef)
	
	RegisterForRemoteEvent(Game.GetPlayer(), "OnGetUp")
EndEvent


;;;;;;;;;;;;;;;;;; ActivatedByWorkshopActor ;;;;;;;;;;;;;;;;;;;;;;;;; 

Function ActivatedByWorkshopActor(WorkshopNPCScript workshopNPC)
	if(workshopNPC && workshopNPC.IsDoingFavor()) ; Override to allow current companion to be assigned to this
		if(bAllowPlayerAssignment)
			bPlayerAssignedManually = true
			; turn off favor state
			workshopNPC.setDoingFavor(false, false) ; going back to using normal command mode for now
			; unregister for distance event
			workshopNPC.UnregisterForDistanceEvents(workshopNPC, WorkshopParent.GetWorkshop(workshopID))
			; assign this NPC
			workshopNPC.SayCustom(WorkshopParent.WorkshopParentAssignConfirmTopicType)
			WorkshopParent.AssignActorToObjectPUBLIC(workshopNPC, self)
			workshopNPC.EvaluatePackage()
		endif
	endif
endFunction


;;;;;;;;;;;;;;;;;; Override AssignActor ;;;;;;;;;;;;;;;;;

function AssignActor(WorkshopNPCScript newActor = None)
	if(newActor)
		; Confirm actor is an eligible leader
		Bool bEligible = false
		
		SimSettlements:LeaderCard thisCard = CityPlanManager.GetLeaderCard(newActor)
		
		if(thisCard)
			if(CityPlanManager.isLeaderAssignable(thisCard) == None)
				bEligible = true
			endif
		endif
		
		if(bEligible)
			SetActorRefOwner(newActor, true)
			
			; Only follow through with AssignLeader if called locally - otherwise we can end up in infinite loops when the desk is assigned to the leader if another reassignment is in progress still
			if(bPlayerAssignedManually && newActor != (CityPlanManager.AutoBuildParent.WorkshopDataStore[workshopID] as AutoBuilder:DynamicDataStore).kLeader) ; Don't reassign if already leader or player will receive another pop-up and possibly trigger another city build
				CityPlanManager.AssignLeader(thisCard, workshopID)
			endif
		elseif(bPlayerAssignedManually)
			CityPlanManager.MessageNPC.ForceRefTo(newActor)
			CityPlanManager.NotALeaderMessage.Show()
		endif
	else
		SetActorRefOwner(none)
		SetActorOwner(Game.GetPlayer().GetActorBase())
	endif
	
	bPlayerAssignedManually = false
endFunction


Function BlockFromPlayer()
	bActivationBlocked = true
	
	Self.BlockActivation(true, true)
	
	int i = 0
	while(i < SpawnedDeskStuff.Length)
		SpawnedDeskStuff[i].BlockActivation(true, true)

		i += 1
	endWhile
EndFunction


Function UnBlockFromPlayer()
	Self.BlockActivation(false, false)
	
	int i = 0
	while(i < SpawnedDeskStuff.Length)
		SpawnedDeskStuff[i].BlockActivation(false, false)

		i += 1
	endWhile
	
	bActivationBlocked = false
EndFunction



Function UpdateSpawns()
	if( ! is3dLoaded())
		bUpdateNeeded = true
		return
	endif
	
	DeleteSpawns()
	
	int i = 0
	WorkshopScript thisWorkshop = GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	
	while(i < DeskStuff.Length && ! IsDisabled())
		ObjectReference spawn = PlaceAtMe(DeskStuff[i].FormToSpawn, 1, false, true)
		spawn.AddKeyword(PreventTSExport)
		
		if(spawn)
			Float[] pfPositionOffset = new Float[3]
			Float[] pfRotationOffset = new Float[3]
			
			pfPositionOffset[0] = DeskStuff[i].fOffsetX
			pfPositionOffset[1] = DeskStuff[i].fOffsetY
			pfPositionOffset[2] = DeskStuff[i].fOffsetZ
			pfRotationOffset[0] = DeskStuff[i].fRotationX
			pfRotationOffset[1] = DeskStuff[i].fRotationY
			pfRotationOffset[2] = DeskStuff[i].fRotationZ
			
			if(spawn is Actor)
				spawn.enable(false) ; Actors can't be positioned until enabled
			endif
			
			MoveObjectRelativeToObject(spawn, Self, pfPositionOffset, pfRotationOffset)
			
			if(DeskStuff[i].fScale > 0)
				spawn.SetScale(DeskStuff[i].fScale)
			endif
			
			spawn.enable(false) ; Disabling fade - started with version 3.0 there are a substantial number of items on the desk where waiting for the fade becomes annoying
			
			SpawnedDeskStuff.Add(spawn)				
			
			; Link spawn to desk so it moves with it
			spawn.SetLinkedRef(Self, WorkshopStackedItemParentKEYWORD)
			
			; Link to workshop so it functions like a normal object
			if(thisWorkshop && ! DeskStuff[i].FormToSpawn as Static)
				spawn.SetLinkedRef(thisWorkshop, WorkshopItemKeyword) ; This is handled at engine level for objects built in workshop mode - so we have to do it manually to ensure the items work as expected in workshop mode
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function DeleteSpawns()
	int i = 0
	while(i < SpawnedDeskStuff.Length)
		SpawnedDeskStuff[i].SetLinkedRef(None, WorkshopStackedItemParentKEYWORD)
		SpawnedDeskStuff[i].Disable()
		SpawnedDeskStuff[i].Delete()

		i += 1
	endWhile
	
	SpawnedDeskStuff = new ObjectReference[0]
	
	; Double check that objects weren't left behind
	ObjectReference[] Linked = GetLinkedRefChildren(WorkshopStackedItemParentKEYWORD)
	i = 0
	while(i < Linked.Length)
		Linked[i].SetLinkedRef(None, WorkshopStackedItemParentKEYWORD)
		Linked[i].Disable()
		Linked[i].Delete()
		
		i += 1
	endWhile
EndFunction


Function Disable(Bool abFade = false)
	DeleteSpawns()
	;/ TODO
	SimParent.MessageManager.CityPlannersDesks.RemoveRef(Self)
	if(SimParent.MessageManager.NearestCityPlannersDesk.GetRef() == Self)
		SimParent.MessageManager.NearestCityPlannersDesk.Clear()
	endif
	/;
	
	Parent.Disable(abFade)
EndFunction


Function Enable(Bool abFade = false)
	UpdateSpawns()
	
	Parent.Enable(abFade)
EndFunction


Function Delete()
	DeleteSpawns()
	; TODO: SimParent.MessageManager.CityPlannersDesks.RemoveRef(Self)
	
	Parent.Delete()
EndFunction


Function UpdateVars()
	if( ! OutpostManager)
		OutpostManager = Game.GetFormFromFile(iFormID_OutpostManager, "SimSettlements_XPAC_Conqueror.esp") as SimSettlementsConqueror:OutpostManager
	endif
	
	if( ! CityPlanManager)
		CityPlanManager = Game.GetFormFromFile(iFormID_CityPlanManager, "SimSettlements.esm") as SimSettlements:CityPlanManager		
	endif
	
	if( ! CityPlanSpawnKeyword)
		CityPlanSpawnKeyword = Game.GetFormFromFile(iFormID_CityPlanSpawnKeyword, "SimSettlements.esm") as Keyword
	endif
	
	if( ! WorkshopStackedItemParentKEYWORD)
		WorkshopStackedItemParentKEYWORD = Game.GetFormFromFile(iFormID_WorkshopStackedItemParentKEYWORD, "Fallout4.esm") as Keyword
	endif
	
	if( ! PreventTSExport)
		PreventTSExport = Game.GetFormFromFile(iFormID_PreventTSExportKeyword, "Fallout4.esm") as Keyword
	endif

	if( ! WorkshopItemKeyword)
		WorkshopItemKeyword = Game.GetFormFromFile(iFormID_WorkshopItemKeyword, "Fallout4.esm") as Keyword
	endif
	
	if( ! WorkshopType02Vassal)
		WorkshopType02Vassal = Game.GetFormFromFile(iFormID_WorkshopType02VassalKeyword, "Fallout4.esm") as Keyword
	endif	
EndFunction