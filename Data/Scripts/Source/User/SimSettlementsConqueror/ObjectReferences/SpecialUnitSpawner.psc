Scriptname SimSettlementsConqueror:ObjectReferences:SpecialUnitSpawner extends ObjectReference

import KGHelpers:KGHelperStructures

SimSettlements:FactionUnitData Property SpecialUnitDataForm Auto Const
{ Fill out this if inside your faction pack }
ExternalForm Property SpecialUnitData_External Auto Const
{ Fill out this to reference an external faction pack }
Float Property fSpawnFrequency = 3.0 Auto Const


SimSettlementsConqueror:SoldierManager SoldierManager
WorkshopParentScript WorkshopParent

Event OnInit()
	StartTimerGameTime(fSpawnFrequency)
	
	SoldierManager = Game.GetFormFromFile(0x0001EC48, "SimSettlements_XPAC_Conqueror.esp") as SimSettlementsConqueror:SoldierManager
	WorkshopParent = Game.GetFormFromFile(0x0002058E, "Fallout4.esm") as WorkshopParentScript
EndEvent


Event OnTimerGameTime(Int aiTimerID)
	if( ! IsDisabled())
		TryToSpawn()
		
		StartTimerGameTime(fSpawnFrequency)
	endif
EndEvent


Function TryToSpawn()
	Location thisLocation = GetCurrentLocation()
	WorkshopScript thisWorkshop = WorkshopParent.GetWorkshopFromLocation(thisLocation)
	
	if(thisWorkshop && thisWorkshop.HasKeyword(SoldierManager.ConquerorMechanicsOutpostKeyword))
		SimSettlements:FactionUnitData UnitDataForm = SpecialUnitDataForm
		
		if(UnitDataForm == None && SpecialUnitData_External != None)
			UnitDataForm = Game.GetFormFromFile(SpecialUnitData_External.iFormID, SpecialUnitData_External.sPlugin) as SimSettlements:FactionUnitData
		endif
		
		if(UnitDataForm == None)
			return
		endif
		
		SimSettlementsConqueror:FactionData FactionDataRef = SoldierManager.FactionManager.GetFactionDataStore(UnitDataForm.FactionControlData)
		
		if(SoldierManager.HasEnoughResourcesToRecruit(FactionDataRef, UnitDataForm))
			SoldierManager.TryToRecruitSpecialUnit(UnitDataForm.FactionControlData, UnitDataForm, thisWorkshop)
		endif
	endif
EndFunction
