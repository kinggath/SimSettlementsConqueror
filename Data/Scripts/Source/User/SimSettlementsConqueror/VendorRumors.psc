Scriptname SimSettlementsConqueror:VendorRumors extends Quest

; Consts
int Property iStage_Slog = 101 Auto Hidden
int Property iStage_Jamaica = 102 Auto Hidden
int Property iStage_Nordhagen = 103 Auto Hidden
int Property iStage_Starlight = 104 Auto Hidden
int Property iStage_Kingsport = 105 Auto Hidden
int Property iStage_Zimonja = 106 Auto Hidden
int Property iStage_Sunshine = 107 Auto Hidden
int Property iStage_Graygarden = 108 Auto Hidden
int Property iStage_Warwick = 109 Auto Hidden


Struct ScoutStage
	WorkshopScript TargetWorkshop
	Int iStage
EndStruct

Group Controllers
	ScoutStage[] Property ScoutStages Auto Const
EndGroup


Event OnStageSet(Int auiStageID, int auiItemID)
	int iScoutIndex = ScoutStages.FindStruct("iStage", auiStageID)
	
	if(iScoutIndex >= 0)		
		ScoutStages[iScoutIndex].TargetWorkshop.myMapMarker.AddToMap(false)
	endif
EndEvent