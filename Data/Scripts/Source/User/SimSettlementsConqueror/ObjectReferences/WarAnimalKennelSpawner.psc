Scriptname SimSettlementsConqueror:ObjectReferences:WarAnimalKennelSpawner extends ObjectReference

SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
Keyword Property PlotLinkKeyword Auto Const Mandatory
Keyword Property WorkshopLinkGuardPost Auto Const Mandatory
Int Property iMaxAnimals = 3 Auto Const
SimSettlements:FactionUnitData[] Property AnimalTypesAllowed Auto Const Mandatory

Actor[] kSpawnedAnimals
WorkshopObjectScript kPlotRef

Event OnLoad()
	if( ! kPlotRef)
		kPlotRef = GetLinkedRef(PlotLinkKeyword) as WorkshopObjectScript
	endif
	
	if( ! kPlotRef || kPlotRef.IsDisabled())
		DeleteAnimals()
		
		return
	endif
	
	if( ! kSpawnedAnimals)
		kSpawnedAnimals = new Actor[0]
	endif
	
	SpawnAnimals()
EndEvent


Event OnUnload()
	DeleteAnimals()
EndEvent


Function SpawnAnimals()
	int iWorkshopID = kPlotRef.workshopID
	SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(iWorkshopID)
	if(thisDataStore)
		int i = 0
		int iSpawned = 0
		SimSettlements:FactionUnitData[] EligibleTypes = new SimSettlements:FactionUnitData[0]
		
		while(i < thisDataStore.SpecialUnitCounts.Length)
			if(thisDataStore.SpecialUnitCounts[i].iCount > 0 && AnimalTypesAllowed.Find(thisDataStore.SpecialUnitCounts[i].UnitData) >= 0)
				EligibleTypes.Add(thisDataStore.SpecialUnitCounts[i].UnitData)
			endif
			
			i += 1
		endWhile
		
		if(EligibleTypes.Length > 0)
			i = 0
			while(i < EligibleTypes.Length && iSpawned < iMaxAnimals)
				SpawnAnimalType(EligibleTypes[i])
				
				iSpawned += 1
							
				i += 1
			endWhile
			
			while(iSpawned < iMaxAnimals)
				SpawnAnimalType(EligibleTypes[Utility.RandomInt(0, EligibleTypes.Length - 1)])
			
				iSpawned += 1
			endWhile
		endif
	endif
EndFunction


Function SpawnAnimalType(SimSettlements:FactionUnitData aAnimalType)
	WorkshopNPCScript thisAnimal = Self.PlaceAtMe(aAnimalType.UnitForm) as WorkshopNPCScript
			
	thisAnimal.SetLinkedRef(kPlotRef)
	thisAnimal.bWork24Hours = false
	thisAnimal.bAllowCaravan = false
	thisAnimal.bAllowMove = false
	thisAnimal.bIsGuard = true
	thisAnimal.bCommandable = false
	
	kSpawnedAnimals.Add(thisAnimal)
EndFunction


Function DeleteAnimals()
	if(kSpawnedAnimals)
		int i = 0
		while(i < kSpawnedAnimals.Length)
			kSpawnedAnimals[i].SetLinkedRef(None)
			kSpawnedAnimals[i].Disable(false)
			kSpawnedAnimals[i].Delete()
			
			i += 1
		endWhile
	endif
	
	kSpawnedAnimals = None
EndFunction


Function Disable(Bool abFade = false)
	DeleteAnimals()
	
	Parent.Disable(abFade)
EndFunction