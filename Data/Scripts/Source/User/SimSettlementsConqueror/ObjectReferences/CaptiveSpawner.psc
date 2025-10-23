Scriptname SimSettlementsConqueror:ObjectReferences:CaptiveSpawner extends ObjectReference

SimSettlementsConqueror:OutpostManager OutpostManager
Keyword PlotSpawnedKeyword
Keyword PlotSpawnedMultistageKeyword
Keyword WorkshopItemKeyword
Keyword CaptiveFurnitureKeyword
Keyword SleepFurnitureKeyword
Keyword AnimFemaleKeyword
Keyword WeaponTypeKeyword
Keyword WorkshopLinkHomeKeyword

Bool bIsDeleted = false
ObjectReference kPlotRef
Actor kCaptiveRef

Event OnInit()
	OutpostManager = Game.GetFormFromFile(0x000055F1, "SimSettlements_XPAC_Conqueror.esp") as SimSettlementsConqueror:OutpostManager
	CaptiveFurnitureKeyword = Game.GetFormFromFile(0x00024835, "SimSettlements_XPAC_Conqueror.esp") as Keyword
	
	PlotSpawnedKeyword = Game.GetFormFromFile(0x000039D4, "SimSettlements.esm") as Keyword
	PlotSpawnedMultistageKeyword = Game.GetFormFromFile(0x0001A1AA, "SimSettlements.esm") as Keyword
	
	WorkshopItemKeyword = Game.GetFormFromFile(0x00054BA6, "Fallout4.esm") as Keyword
	SleepFurnitureKeyword = Game.GetFormFromFile(0x00021B18, "Fallout4.esm") as Keyword
	AnimFemaleKeyword = Game.GetFormFromFile(0x00084486, "Fallout4.esm") as Keyword
	WeaponTypeKeyword = Game.GetFormFromFile(0x000F4AEA, "Fallout4.esm") as Keyword
	WorkshopLinkHomeKeyword = Game.GetFormFromFile(0x0002058F, "Fallout4.esm") as Keyword
EndEvent

Event OnLoad()
	if(IsDisabled())
		return
	endif
	
	if(( ! kCaptiveRef || kCaptiveRef.IsDead() || ! kPlotRef) && ! bIsDeleted)
		Utility.Wait(2.0) ; Give plot time to link this
		kPlotRef = GetLinkedRef(PlotSpawnedKeyword)
		if( ! kPlotRef)
			; Try multistage link
			kPlotRef = GetLinkedRef(PlotSpawnedMultistageKeyword)
		endif
		
		if( ! kPlotRef)
			; Something went wrong
			SelfDestruct()
			return
		endif
		
		if( ! kCaptiveRef || kCaptiveRef.IsDead())
			if(kCaptiveRef.IsDead())
				ClearActor()
			endif
			
			WorkshopScript thisWorkshop = kPlotRef.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
			
			if(thisWorkshop)
				SimSettlements:FactionControlData SettlementControlData = OutpostManager.GetFactionControlData(thisWorkshop)
				SimSettlements:FactionControlData EnemyFactionData
				if(SettlementControlData != None)
					EnemyFactionData = OutpostManager.PickEnemyFactionForAttack(SettlementControlData, thisWorkshop)
				endif
				
				if(EnemyFactionData != None)
					ActorBase SpawnAsCaptive = EnemyFactionData.LightAttackerForm
					if(EnemyFactionData.LightAttackerForm == None)
						SpawnAsCaptive = EnemyFactionData.LightGuardForms[0]
					endif
					
					if(SpawnAsCaptive != None)
						kCaptiveRef = PlaceAtMe(SpawnAsCaptive, abInitiallyDisabled = true) as Actor
						
						if(kCaptiveRef != None)
							kCaptiveRef.SetLinkedRef(Self, WorkshopLinkHomeKeyword)
							kCaptiveRef.RemoveFromAllFactions()
							OutpostManager.CaptiveNameAlias.ApplyToRef(kCaptiveRef)
							kCaptiveRef.RemoveItem(WeaponTypeKeyword, -1)
							kCaptiveRef.Enable(false)
							kCaptiveRef.MoveTo(Self)
							AssignNearbyObjects()					
							
							kCaptiveRef.EvaluatePackage()
						endif
					endif
				endif
			endif
		endif
	else
		kCaptiveRef.MoveTo(Self)		
	endif
EndEvent


Function AssignNearbyObjects()
	ObjectReference[] CaptiveFurniture = Self.FindAllReferencesWithKeyword(CaptiveFurnitureKeyword, 500.0)
	int i = 0
	Bool bBedFound = false
	Bool bJobFound = false
	Bool bIsFemale = (kCaptiveRef.GetLeveledActorBase().GetSex() == 1)
	
	while(i < CaptiveFurniture.Length && ! bJobFound && ! bBedFound)
		if( ! CaptiveFurniture[i].IsDisabled())
			Actor kCurrentOwner = CaptiveFurniture[i].GetActorRefOwner()
			
			if(kCurrentOwner == None || kCurrentOwner.IsDead())
				if(CaptiveFurniture[i].HasKeyword(SleepFurnitureKeyword))
					if( ! bBedFound)
						CaptiveFurniture[i].SetActorRefOwner(kCaptiveRef, true)
						bBedFound = true
					endif
				elseif( ! bJobFound)
					if( ! CaptiveFurniture[i].HasKeyword(AnimFemaleKeyword) || bIsFemale)
						CaptiveFurniture[i].SetActorRefOwner(kCaptiveRef, true)
						bJobFound = true
					endif
				endif
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function ClearActor()
	ObjectReference[] CaptiveFurniture = Self.FindAllReferencesWithKeyword(CaptiveFurnitureKeyword, 500.0)
	int i = 0
	while(i < CaptiveFurniture.Length)
		if(kCaptiveRef.IsOwner(CaptiveFurniture[i]))
			CaptiveFurniture[i].SetActorRefOwner(None)
		endif
		
		i += 1
	endWhile
	kCaptiveRef.SetLinkedRef(None, WorkshopLinkHomeKeyword)
	kCaptiveRef.Disable(false)
	OutpostManager.CaptiveNameAlias.RemoveFromRef(kCaptiveRef)
	kCaptiveRef.Delete()	
	kCaptiveRef = None
EndFunction


Function SelfDestruct()
	Self.Disable(false)
	Self.Delete()
EndFunction


Function Delete()
	Cleanup()
	bIsDeleted = true
	
	Parent.Delete()
EndFunction


Function Cleanup()
	kPlotRef = None	
	ClearActor()
EndFunction