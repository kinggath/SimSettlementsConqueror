Scriptname SimSettlementsConqueror:WPDeskObject_OutpostManagement extends SimSettlementsConqueror:WPDeskObject

Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		UpdateVars()
		
		if( ! kWorkshopRef)
			kWorkshopRef = WorkshopFramework:WSFW_API.GetNearestWorkshop(Self)
		endif
		
		OutpostManager.DisplayOutpostManagementMenu(kWorkshopRef)
	endif
EndEvent
