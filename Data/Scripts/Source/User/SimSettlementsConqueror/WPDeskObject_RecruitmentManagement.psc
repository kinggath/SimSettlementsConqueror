Scriptname SimSettlementsConqueror:WPDeskObject_RecruitmentManagement extends SimSettlementsConqueror:WPDeskObject

Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		UpdateVars()
		
		OutpostManager.DisplayRecruitmentMenu(kWorkshopRef)
	endif
EndEvent