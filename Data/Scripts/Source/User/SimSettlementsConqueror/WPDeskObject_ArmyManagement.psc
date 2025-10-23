Scriptname SimSettlementsConqueror:WPDeskObject_ArmyManagement extends SimSettlementsConqueror:WPDeskObject

Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		UpdateVars()
		
		OutpostManager.DisplayArmyManagementMenu(kWorkshopRef)
	endif
EndEvent