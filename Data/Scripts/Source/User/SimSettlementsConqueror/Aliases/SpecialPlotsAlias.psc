Scriptname SimSettlementsConqueror:Aliases:SpecialPlotsAlias extends RefCollectionAlias

SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory

Event OnWorkshopObjectDestroyed(ObjectReference akSenderRef, ObjectReference akWorkshopRef)
	SimSettlements:SimPlot asPlot = akSenderRef as SimSettlements:SimPlot
	if(asPlot)
		OutpostManager.SpecialPlotAlias.RemoveRef(asPlot)
	endif
EndEvent