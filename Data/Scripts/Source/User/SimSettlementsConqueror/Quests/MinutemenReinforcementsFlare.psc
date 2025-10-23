Scriptname SimSettlementsConqueror:Quests:MinutemenReinforcementsFlare extends Quest

ReferenceAlias Property Shooter Auto Const Mandatory
ReferenceAlias Property ShootAt Auto Const Mandatory
LocationAlias Property OriginLocation Auto Const Mandatory
ReferenceAlias Property CenterMarker Auto Const Mandatory
ReferenceAlias Property LoadedMarker01 Auto Const Mandatory
ReferenceAlias Property LoadedMarker02 Auto Const Mandatory
ReferenceAlias Property LoadedMarker03 Auto Const Mandatory
ReferenceAlias Property LoadedMarker04 Auto Const Mandatory
ReferenceAlias Property LoadedMarker05 Auto Const Mandatory
RefCollectionAlias Property Reinforcements Auto Const Mandatory
WorkshopFramework:AssaultManager Property AssaultManager Auto Const Mandatory

ActorBase Property LvlMinutemen Auto Const Mandatory
ActorBase Property LvlMinutemenDog Auto Const Mandatory
Float fShootAtHeight = 1500.0 Const
int iMinReinforcments = 3 Const
int iMaxReinforcments = 6 Const
int iStage_FlareFired = 5 Const
int iStage_MinutemenGenerated = 6 Const

Event OnReset()
	StartTimer(30.0) ; Failsafe for autoshutdown
	
	; Setup ShootAtMarker
	ShootAt.GetRef().MoveTo(Shooter.GetRef(), afZOffset = fShootAtHeight)
EndEvent


Event OnTimer(Int aiTimerID)
	Stop()
EndEvent


Event OnStageSet(Int auiStageID, int auiItemID)
	if(auiStageID == iStage_FlareFired)
		Actor kShooterRef = Shooter.GetActorReference()
		ObjectReference kSpawnAt = FindOutOfSightMarker()
		
		if( ! kSpawnAt)
			kSpawnAt = ShootAt.GetRef()
			kSpawnAt.MoveTo(kSpawnAt, afZOffset = (-1 * fShootAtHeight))
		endif
		
		int iSpawnCount = Utility.RandomInt(iMinReinforcments, iMaxReinforcments)
		int i = 0
		Bool bBossSpawned = false
		while(i < iSpawnCount)
			int iDifficulty = 3 ; Boss
			if( ! bBossSpawned)
				bBossSpawned = true
			else
				iDifficulty = Utility.RandomInt(1, 2) ; 1= Medium, 2= Hard
			endif
			
			Actor kEnemyRef = kSpawnAt.PlaceActorAtMe(LvlMinutemen, iDifficulty)
			Reinforcements.AddRef(kEnemyRef)
			
			i += 1
		endWhile
		
		if(Utility.RandomInt(0, 1) == 1) ; 50% chance to add a dog
			Actor kEnemyRef = kSpawnAt.PlaceActorAtMe(LvlMinutemenDog, 2)
			Reinforcements.AddRef(kEnemyRef)
			iSpawnCount += 1
		endif
		
		; If these are part of an assault, add them to the appropriate aliases
		int j = 0
		bool bAssaultFound = false
		while(j < AssaultManager.DefaultAssaultQuests.Length && ! bAssaultFound)
			WorkshopFramework:AssaultSettlement asAssault = AssaultManager.DefaultAssaultQuests[j] as WorkshopFramework:AssaultSettlement
			
			if(asAssault && asAssault.Attackers.Find(kShooterRef) >= 0)
				bAssaultFound = true
				
				asAssault.SpawnedAttackersAlias.AddRefCollection(Reinforcements)
				asAssault.Attackers.AddRefCollection(Reinforcements)
				asAssault.AttackerFactionAlias.AddRefCollection(Reinforcements)
				asAssault.KillToComplete.AddRefCollection(Reinforcements)
			endif
			
			
			j += 1
		endWhile
		
		Reinforcements.EvaluateAll()
		Reinforcements.StartCombatAll(Game.GetPlayer() as Actor)
		
		SetStage(iStage_MinutemenGenerated)
		
		; Refresh the timer to end in 2 minutes
		StartTimer(120.0)
	endif
EndEvent


ObjectReference Function FindOutOfSightMarker()
	ObjectReference kOrigin = Shooter.GetRef()
	
	ObjectReference kCheckRef = LoadedMarker01.GetRef()
	ObjectReference kFurthestOutOfSite
	Float fDistance = 0.0
	Float fCheckDistance = 0.0
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		kFurthestOutOfSite = kCheckRef
		fDistance = kCheckRef.GetDistance(kOrigin)
	endif
	
	kCheckRef = LoadedMarker02.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	kCheckRef = LoadedMarker03.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	kCheckRef = LoadedMarker04.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	kCheckRef = LoadedMarker05.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	return kFurthestOutOfSite
EndFunction