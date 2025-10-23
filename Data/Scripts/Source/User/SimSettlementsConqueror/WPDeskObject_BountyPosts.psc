Scriptname SimSettlementsConqueror:WPDeskObject_BountyPosts extends SimSettlementsConqueror:WPDeskObject

SimSettlementsConqueror:Quests:BountyManager Property BountyManager Auto Hidden

int iFormID_BountyManager = 0x00007C20 Const

Event OnActivate(ObjectReference akActivatedBy)
	if(akActivatedBy == Game.GetPlayer())
		UpdateVars()
		
		BountyManager.DisplayBountyMenu(kWorkshopRef)
	endif
EndEvent


Function UpdateVars()
	Parent.UpdateVars()
	
	if( ! BountyManager)
		BountyManager = Game.GetFormFromFile(iFormID_BountyManager, "SimSettlements_XPAC_Conqueror.esp") as SimSettlementsConqueror:Quests:BountyManager
	endif
EndFunction