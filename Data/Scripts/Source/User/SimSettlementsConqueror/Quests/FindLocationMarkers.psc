Scriptname SimSettlementsConqueror:Quests:FindLocationMarkers extends Quest

ReferenceAlias Property OriginPoint Auto Const Mandatory
LocationAlias Property OriginLocation Auto Const Mandatory
ReferenceAlias Property CenterMarker Auto Const Mandatory
ReferenceAlias Property EdgeMarker01 Auto Const Mandatory
ReferenceAlias Property EdgeMarker02 Auto Const Mandatory
ReferenceAlias Property EdgeMarker03 Auto Const Mandatory
ReferenceAlias Property EdgeMarker04 Auto Const Mandatory
ReferenceAlias Property MapMarker Auto Const Mandatory

int Property iCallerID = 0 Auto Hidden

Event OnStoryScript(Keyword akKeyword, Location akLocation, ObjectReference akRef1, ObjectReference akRef2, int aiValue1, int aiValue2)
	iCallerID = aiValue1
EndEvent

Event OnReset()
	StartTimer(15.0) ; Failsafe for autoshutdown
EndEvent


Event OnTimer(Int aiTimerID)
	Stop()
EndEvent