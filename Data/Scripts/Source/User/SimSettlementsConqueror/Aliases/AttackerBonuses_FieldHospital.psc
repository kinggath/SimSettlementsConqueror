Scriptname SimSettlementsConqueror:Aliases:AttackerBonuses_FieldHospital extends RefCollectionAlias Const

SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
Keyword Property WorkshopItemKeyword Auto Const Mandatory
Float Property fSavedChance = 0.1 Auto Const


Float fFieldSurgeonBonus = 0.1 Const


Event OnEnterBleedout(ObjectReference akSenderRef)
	Actor asActor = akSenderRef as Actor
	
	Float fCalculatedSaveChance = fSavedChance
	
	; Special bonus from raider questline
	Quest FieldSurgeonUnlockQuest = Game.GetFormFromFile(0x00006E33, "SimSettlements_XPAC_Conqueror.esp") as Quest
	if(FieldSurgeonUnlockQuest && FieldSurgeonUnlockQuest.IsCompleted())
		fCalculatedSaveChance += fFieldSurgeonBonus
	endif
	
	WorkshopScript thisWorkshop = asActor.GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	if(thisWorkshop)
		SimSettlementsConqueror:OutpostData thisDataStore = OutpostManager.GetOutpostDataStore(thisWorkshop.GetWorkshopID())
		
		if(thisDataStore)
			fCalculatedSaveChance += thisDataStore.fFieldHospitalBonus
		endif
	endif
	
	if(Utility.RandomFloat() <= fCalculatedSaveChance)
		asActor.SetNoBleedoutRecovery(true)
		asActor.AddKeyword(SoldierManager.PlayerCanStimpakSoldierKeyword)
	elseif(asActor.GetValue(SoldierManager.SoldierLevel) < 5)
		; Field hospital couldn't save them - don't do this for soldiers of rank 5 or greater as they are flagged essential
		SoldierManager.UpdateProtectedStatus(asActor, true)
	endif
EndEvent