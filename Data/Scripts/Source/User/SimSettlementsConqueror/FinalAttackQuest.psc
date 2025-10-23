; ---------------------------------------------
; SimSettlementsConqueror:FinalAttackQuest.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below.
; 
; IMPORTED SCRIPT CREDIT
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:FinalAttackQuest extends Quest

; ---------------------------------------------
; Consts
; ---------------------------------------------

int iStage_Setup = 0 Const
int iStage_Setup_Complete = 10 Const
int iStage_Wave1 = 20 Const
int iStage_Wave1_Prepared = 21 Const
int iStage_Wave1_Complete = 22 Const
int iStage_Wave2 = 30 Const
int iStage_Wave2_Prepared = 31 Const
int iStage_Wave2_Complete = 32 Const
int iStage_Wave3 = 40 Const
int iStage_Wave3_Prepared = 41 Const
int iStage_Wave3_Complete = 42 Const
int iStage_Wave4 = 50 Const
int iStage_Wave4_Prepared = 51 Const
int iStage_Wave4_Complete = 52 Const
int iStage_Wave5 = 60 Const
int iStage_Wave5_Prepared = 61 Const
int iStage_Wave5_Complete = 62 Const
int iStage_Boss = 70 Const
int iStage_Boss_Complete = 71 Const
int iStage_Complete = 1000 Const

int iObjective_KillRemaining = 20 Const

Float fGroupDelayBase = 15.0 Const ; Seconds between groups

int iTimerID_NextGroup = 100 Const

; ---------------------------------------------
; Editor Properties
; ---------------------------------------------


Group Controllers
	Quest Property VertibirdDropOffQuest Auto Const Mandatory
	Quest Property VertibirdAttackQuest Auto Const Mandatory
	Quest Property VertibirdBossAttackQuest Auto Const Mandatory
	WorkshopParentScript Property WorkshopParent Auto Const Mandatory
	
	Actor Property PlayerRef Auto Const Mandatory
EndGroup


Group Aliases
	RefCollectionAlias Property AttackersAlias Auto Const Mandatory
	RefCollectionAlias Property DefendersAlias Auto Const Mandatory
	RefCollectionAlias Property CaptivesAlias Auto Const Mandatory
	RefCollectionAlias[] Property SubGroups Auto Const Mandatory
	ReferenceAlias Property MainOutpost Auto Const Mandatory
	ReferenceAlias Property AttackFront01 Auto Const Mandatory
	ReferenceAlias Property AttackFront02 Auto Const Mandatory
	ReferenceAlias Property AttackFront03 Auto Const Mandatory
EndGroup

Group Assets
	Form Property XMarker Auto Const Mandatory
	Sound Property FXProjectileArtilleryMinutemen Auto Const Mandatory
	{ See MinArtillery, sound of whistling and then explosion }
	Form Property WorkshopArtilleryStrikeProjectileShooterFar Auto Const Mandatory
	{ See MinArtillery, object that causes an artillery strike to hit on init }
	Explosion Property TeleportExplosion Auto Const Mandatory
EndGroup


Group Factions
	Faction Property CaptiveFaction Auto Const Mandatory
EndGroup

Group Globals
	GlobalVariable Property PlayerBOS_Destroyed Auto Const Mandatory
	GlobalVariable Property PlayerInstitute_Destroyed Auto Const Mandatory
	GlobalVariable Property PlayerRailroad_Destroyed Auto Const Mandatory
	GlobalVariable Property BoSPrydwenArrived Auto Const Mandatory
EndGroup


Group Units
	ActorBase Property LightUnits_Railroad Auto Const Mandatory
	ActorBase Property HeavyUnits_Railroad Auto Const Mandatory
	ActorBase Property LightUnits_Minutemen Auto Const Mandatory
	ActorBase Property HeavyUnits_Minutemen Auto Const Mandatory
	ActorBase Property LightUnits_BOS Auto Const Mandatory
	ActorBase Property HeavyUnits_BOS Auto Const Mandatory
	ActorBase Property LightUnits_Institute_Gen1 Auto Const Mandatory
	ActorBase Property LightUnits_Institute_Gen2 Auto Const Mandatory
	ActorBase Property LightUnits_Institute Auto Const Mandatory
	ActorBase Property HeavyUnits_Institute Auto Const Mandatory
	ActorBase Property LightUnits_Gunners Auto Const Mandatory
	ActorBase Property HeavyUnits_Gunners Auto Const Mandatory
EndGroup

; TODO:

; Before minute men waves, trigger several rounds of artillery
; To kick off BOS waves, send in Vertibirds
; Boss fight should be Vertibird piloted by BOS or Gunners. If Institute, come up with something else.
; Have Jammer ask the player if he should send runners to bring back the rest of the crew to help out, if so, all Outpost NPCs will join in, spread throughout the waves. Have Jammer shout whenever another crew arrives.

; ---------------------------------------------
; Dynamic Properties
; ---------------------------------------------

; ---------------------------------------------
; Vars
; ---------------------------------------------

int iCurrentWave = 1
int iCurrentGroup = 0

bool[] bWavePrepared

ObjectReference[] kAttackFronts
ActorBase[] LightUnits
ActorBase[] HeavyUnits

Bool bInstituteAttack = false

; ---------------------------------------------
; Events
; ---------------------------------------------

Event OnQuestInit()
	kAttackFronts = new ObjectReference[0]
	
	ObjectReference kTemp = AttackFront01.GetRef()
	
	if(kTemp)
		kAttackFronts.Add(kTemp)
	endif
	
	kTemp = AttackFront02.GetRef()
	
	if(kTemp)
		kAttackFronts.Add(kTemp)
	endif
	
	kTemp = AttackFront03.GetRef()
	
	if(kTemp)
		kAttackFronts.Add(kTemp)
	endif
	
	ConfigureDefenders()
	
	ConfigureAttackingFactions()
	
	PrepareNextWave()
	SetStage(iStage_Wave1_Prepared)
	SetStage(10)
EndEvent


Event OnTimer(Int aiTimerID)
	if(aiTimerID == iTimerID_NextGroup)
		SendNextGroup()
	endif
EndEvent


Event OnStageSet(Int aiStageID, Int aiItemID)
	if(aiStageID == iStage_Setup_Complete)
		SetStage(iStage_Wave1_Prepared)
		
		Utility.Wait(3.0)
		SetObjectiveDisplayed(10, true, true)
	elseif(aiStageID == iStage_Wave1_Prepared)
		SetStage(iStage_Wave1)
	elseif(aiStageID == iStage_Wave2_Prepared)
		SetStage(iStage_Wave2)
	elseif(aiStageID == iStage_Wave3_Prepared)
		SetStage(iStage_Wave3)
	elseif(aiStageID == iStage_Wave4_Prepared)
		SetStage(iStage_Wave4)
	elseif(aiStageID == iStage_Wave5_Prepared)
		SetStage(iStage_Wave5)
	elseif(aiStageID == iStage_Wave1 || aiStageID == iStage_Wave2 || aiStageID == iStage_Wave3 || aiStageID == iStage_Wave4 || aiStageID == iStage_Wave5)
		StartNextWave()
	elseif(aiStageID == iStage_Wave1_Complete)
		iCurrentWave = 2
		PrepareNextWave()
		Utility.Wait(fGroupDelayBase)
		SetStage(iStage_Wave2_Prepared)
	elseif(aiStageID == iStage_Wave2_Complete)
		iCurrentWave = 3
		PrepareNextWave()
		Utility.Wait(fGroupDelayBase + 10)
		SetStage(iStage_Wave3_Prepared)
	elseif(aiStageID == iStage_Wave3_Complete)
		iCurrentWave = 4
		PrepareNextWave()
		Utility.Wait(fGroupDelayBase + 20)
		SetStage(iStage_Wave4_Prepared)
	elseif(aiStageID == iStage_Wave4_Complete)
		iCurrentWave = 5
		PrepareNextWave()
		Utility.Wait(fGroupDelayBase + 30)
		SetStage(iStage_Wave5_Prepared)
	elseif(aiStageID == iStage_Wave5_Complete)
		TriggerBossFight()
	elseif(aiStageID == iStage_Boss)
		SetObjectiveDisplayed(iObjective_KillRemaining)
	elseif(aiStageID == iStage_Complete)
		CompleteAllObjectives()
		
		Utility.Wait(1.0)
		CompleteQuest()
		Utility.Wait(3.0)
		Stop()
	endif
EndEvent

; ---------------------------------------------
; Functions
; ---------------------------------------------

Function ConfigureDefenders()
	DefendersAlias.AddRef(PlayerRef)
	
	ObjectReference[] kActors = WorkshopParent.GetWorkshopActors(MainOutpost.GetRef() as WorkshopScript)
	
	int i = 0
	while(i < kActors.Length)
		if((kActors[i] as Actor).IsInFaction(CaptiveFaction))
			CaptivesAlias.AddRef(kActors[i])
		else
			DefendersAlias.AddRef(kActors[i])
		endif
		
		i += 1
	endWhile
EndFunction


Function AttackerKilled()
	int i = 0
	int iDead = 0
	int iTotalCount = AttackersAlias.GetCount()
	while(i < iTotalCount)
		Actor thisActor = AttackersAlias.GetAt(i) as Actor
		if(thisActor.IsDead())
			iDead += 1
		endif
		
		i += 1
	endWhile
	
	if(iDead >= iTotalCount)
		if( ! GetStageDone(iStage_Wave1_Complete) && GetStageDone(iStage_Wave1))
			SetStage(iStage_Wave1_Complete)
		elseif( ! GetStageDone(iStage_Wave2_Complete) && GetStageDone(iStage_Wave2))
			SetStage(iStage_Wave2_Complete)
		elseif( ! GetStageDone(iStage_Wave3_Complete) && GetStageDone(iStage_Wave3))
			SetStage(iStage_Wave3_Complete)
		elseif( ! GetStageDone(iStage_Wave4_Complete) && GetStageDone(iStage_Wave4))
			SetStage(iStage_Wave4_Complete)
		elseif( ! GetStageDone(iStage_Wave5_Complete) && GetStageDone(iStage_Wave5))
			SetStage(iStage_Wave5_Complete)
		elseif( ! GetStageDone(iStage_Boss_Complete) && GetStageDone(iStage_Boss))
			SetStage(iStage_Boss_Complete)
		endif
	endif
EndFunction


Function ConfigureAttackingFactions()
	; Look at the factions the player is enemies/allies with
	; Based on that info pick one of the below sets to be the attackers
	
	; Minutemen + Gunners + RR
	; Minutemen + Gunners + BOS
	; Minutemen + Gunners
	; Institute
	
	Bool bUseBOS = PlayerBOS_Destroyed.GetValue() == 0.0
	Bool bUseRailroad = PlayerRailroad_Destroyed.GetValue() == 0.0
	Bool bUseInstitute = PlayerInstitute_Destroyed.GetValue() == 0.0
	Bool bUseMinutemen = true
	Bool bUseGunners = true
	
	if( ! BoSPrydwenArrived.GetValue() == 0.0)
		bUseBOS = false
		bUseRailroad = false
		bUseInstitute = false
	elseif(bUseInstitute && ! bUseBOS && ! bUseRailroad)
		; Player sided with Institute - have it try and cleanse the players Raider dealings
		bUseMinutemen = false
		bUseGunners = false
	elseif(bUseBOS)
		; Prefer BOS over railroad because it makes for a more interesting attack via Vertibirds
		bUseRailroad = false
		bUseInstitute = false
	elseif(bUseRailroad)
		bUseBOS = false
		bUseInstitute = false
	endif
	
	
	; TODO: Implement more factions later - after we get our chapters sorted. For now, we're just doing Minutemen and Gunners
	bUseMinutemen = true
	bUseGunners = true
	bUseRailroad = false
	bUseInstitute = false
	bUseBOS = false
	
	
		
	; Setup an entry for each of the 5 waves
	LightUnits = new ActorBase[5]
	HeavyUnits = new ActorBase[5]
	
	if(bUseInstitute)
		LightUnits[0] = LightUnits_Institute_Gen1
		LightUnits[1] = LightUnits_Institute_Gen1
		LightUnits[2] = LightUnits_Institute_Gen2
		LightUnits[3] = LightUnits_Institute_Gen2
		LightUnits[4] = LightUnits_Institute
		
		HeavyUnits[0] = HeavyUnits_Institute
		HeavyUnits[1] = HeavyUnits_Institute
		HeavyUnits[2] = HeavyUnits_Institute
		HeavyUnits[3] = HeavyUnits_Institute
		HeavyUnits[4] = HeavyUnits_Institute
		
		bInstituteAttack = true
	else
		; Wave 1
		LightUnits[0] = LightUnits_Gunners
		HeavyUnits[0] = HeavyUnits_Gunners
		
		; Wave 2
		LightUnits[1] = LightUnits_Minutemen
		HeavyUnits[1] = HeavyUnits_Minutemen

		; Wave 3
		if(bUseBOS)
			LightUnits[2] = LightUnits_BOS
			HeavyUnits[2] = HeavyUnits_BOS
		elseif(bUseRailroad)
			LightUnits[2] = LightUnits_Railroad
			HeavyUnits[2] = HeavyUnits_Railroad
		else
			LightUnits[2] = LightUnits_Minutemen
			HeavyUnits[2] = HeavyUnits_Minutemen
		endif
		
		; Wave 4
		LightUnits[1] = LightUnits_Minutemen
		HeavyUnits[1] = HeavyUnits_Minutemen
		
		; Wave 5
		if(bUseBOS)
			LightUnits[4] = LightUnits_BOS
			HeavyUnits[4] = HeavyUnits_BOS
		elseif(bUseRailroad)
			LightUnits[4] = LightUnits_Railroad
			HeavyUnits[4] = HeavyUnits_Railroad
		else
			LightUnits[4] = LightUnits_Minutemen
			HeavyUnits[4] = HeavyUnits_Minutemen
		endif
	endif
EndFunction


Function PrepareNextWave()
	if( ! bWavePrepared || bWavePrepared.Length == 0)
		bWavePrepared = new Bool[10]
	endif
	
	if(bWavePrepared.Length >= iCurrentWave && bWavePrepared[iCurrentWave - 1])
		return
	else
		bWavePrepared[iCurrentWave - 1] = true
	endif
	
	; Setup next batch of attackers
	int iLightAttackerCount = 12 + ((iCurrentWave - 1) * 5)
	int iHeavyAttackerCount = 3 + ((iCurrentWave - 1) * 2)
	
	int i = 0
	int iSubGroup = 0
	while(i < iLightAttackerCount)
		PrepAttacker(LightUnits[iCurrentWave - 1], iSubGroup)
		
		iSubGroup += 1
		if(iSubGroup > SubGroups.Length - 1)
			iSubGroup = 0
		endif
		
		i += 1 
	endWhile	
	
	i = 0
	iSubGroup = 0
	while(i < iHeavyAttackerCount)
		PrepAttacker(HeavyUnits[iCurrentWave - 1], iSubGroup)
		
		iSubGroup += 1
		if(iSubGroup > SubGroups.Length - 1)
			iSubGroup = 0
		endif
		
		i += 1 
	endWhile	
	
	; Cleanup Attackers alias (remove corpses)
	i = 0
	int iCount = AttackersAlias.GetCount()
	int iIndex = 0
	while(i < iCount)
		Actor thisActor = AttackersAlias.GetAt(iIndex) as Actor
		
		if(thisActor.IsDead())
			AttackersAlias.RemoveRef(thisActor)
			
			iIndex -= 1
		endif
		
		iIndex += 1
		i += 1
	endWhile
EndFunction


Function PrepAttacker(ActorBase akAttackingUnit, Int aiSubGroupIndex)
	Actor kAttacker = None
	if(iCurrentWave == 1)
		; All from one front
		kAttacker = kAttackFronts[0].PlaceAtMe(akAttackingUnit, abInitiallyDisabled = true) as Actor
	elseif(iCurrentWave == 2)
		; Split to two fronts
		int iFrontIndex = 0
		if(kAttackFronts.Length >= 2)
			iFrontIndex = aiSubGroupIndex
			
			if(aiSubGroupIndex == 2)
				iFrontIndex = Utility.RandomInt(0, 1)
			endif
		endif
		
		kAttacker = kAttackFronts[iFrontIndex].PlaceAtMe(akAttackingUnit, abInitiallyDisabled = true) as Actor
	elseif(iCurrentWave >= 3)
		; Split to all fronts
		int iFrontIndex = 0
		if(kAttackFronts.Length >= 3)
			iFrontIndex = aiSubGroupIndex
		elseif(kAttackFronts.Length >= 2)
			iFrontIndex = aiSubGroupIndex
			
			if(aiSubGroupIndex == 2)
				iFrontIndex = Utility.RandomInt(0, 1)
			endif
		endif
		
		kAttacker = kAttackFronts[iFrontIndex].PlaceAtMe(akAttackingUnit, abInitiallyDisabled = true) as Actor
	endif
	
	
	SubGroups[aiSubGroupIndex].AddRef(kAttacker)
	AttackersAlias.AddRef(kAttacker)
EndFunction


Function StartNextWave()
	iCurrentGroup = 0
	SendNextGroup()
EndFunction


Function SendNextGroup()
	AttackersAlias.AddRefCollection(SubGroups[iCurrentGroup])
		
	if(bInstituteAttack && iCurrentGroup == 0 && (iCurrentWave == 2 || iCurrentWave == 5))
		; Institute - teleport in one group
		int i = 0
		ObjectReference kOutpostRef = MainOutpost.GetRef()
		ObjectReference kSpawnAt = kOutpostRef.PlaceAtMe(XMarker)
		while(i < SubGroups[iCurrentGroup].GetCount())
			ObjectReference kThisRef = SubGroups[iCurrentGroup].GetAt(i)
			
			kSpawnAt.MoveTo(kOutpostRef, Utility.RandomFloat(-500.0, 500.0), Utility.RandomFloat(-500.0, 500.0), 0.0)
			kSpawnAt.MoveToNearestNavMeshLocation()
			kSpawnAt.PlaceAtMe(TeleportExplosion)
			
			kThisRef.MoveTo(kSpawnAt)
			kThisRef.Enable(false)
			
			i += 1
		endWhile
	else
		SubGroups[iCurrentGroup].EnableAll(false)
	endif
	
	SubGroups[iCurrentGroup].EvaluateAll()
	SubGroups[iCurrentGroup].RemoveAll()
	
	iCurrentGroup += 1
	
	if(iCurrentGroup > SubGroups.Length - 1)
		iCurrentGroup = 0
	else
		; Stagger subgroups within wave
		StartTimer(fGroupDelayBase + ((iCurrentWave - 1) * 15), iTimerID_NextGroup)
	endif
EndFunction


Function TriggerArtilleryBarrage(Int iBarrageCount = 5)
	; TODO
	; Grab random raider
	; Place XMarker
	; Move second XMarker to the first
	int i = 0
	while(i < iBarrageCount)
		; Randomize location slightly of second
		
		; Fire
		
		; Pause briefly
		i += 1
	endWhile
EndFunction

Function PlaceArtilleryExplosion(ObjectReference akTargetRef)
	FXProjectileArtilleryMinutemen.Play(akTargetRef)
	ObjectReference myFiringMarker = akTargetRef.PlaceAtMe(WorkshopArtilleryStrikeProjectileShooterFar)
	myFiringMarker.Delete()
EndFunction


Function TriggerVertibirdDropOff()
EndFunction


Function TriggerVertibirdAttack()
EndFunction


Function TriggerBossFight()
	; TODO - We'll try and enhance this before launch, but may have to go back and add things later - have some serious bugs to attend to!
	SetStage(iStage_Complete)
EndFunction