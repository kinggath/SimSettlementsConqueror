Scriptname SimSettlementsConqueror:WPDeskObject extends ObjectReference

int iFormID_OutpostManager = 0x000055F1 Const
int iFormID_WorkshopItemKeyword = 0x00054BA6 Const

string sConquerorPlugin = "SimSettlements_XPAC_Conqueror.esp" Const
string sFallout4Plugin = "Fallout4.esm" Const

SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Hidden

Keyword Property WorkshopItemKeyword Auto Hidden

WorkshopScript Property kWorkshopRef Auto Hidden

Event OnInit()
	UpdateVars()
EndEvent


Function Delete()
	Cleanup()
	
	Parent.Delete()
EndFunction


Function Cleanup()
	kWorkshopRef = None
EndFunction


Function UpdateVars()
	if( ! OutpostManager)
		OutpostManager = Game.GetFormFromFile(iFormID_OutpostManager, sConquerorPlugin) as SimSettlementsConqueror:OutpostManager
	endif
	
	if( ! WorkshopItemKeyword)
		WorkshopItemKeyword = Game.GetFormFromFile(iFormID_WorkshopItemKeyword, sFallout4Plugin) as Keyword
	endif
	
	if( ! kWorkshopRef)
		kWorkshopRef = GetLinkedRef(WorkshopItemKeyword) as WorkshopScript
	endif
EndFunction