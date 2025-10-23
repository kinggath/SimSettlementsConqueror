Scriptname SimSettlementsConqueror:WPDeskObject_RaidManagement extends SimSettlementsConqueror:WPDeskObject

Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		UpdateVars()
		
		OutpostManager.DisplayRaidMenu(kWorkshopRef)
	endif
EndEvent