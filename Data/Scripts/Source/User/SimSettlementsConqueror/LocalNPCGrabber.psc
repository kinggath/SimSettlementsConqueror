Scriptname SimSettlementsConqueror:LocalNPCGrabber extends Quest

RefCollectionAlias Property FoundActors Auto Const Mandatory

int Property iCallerID = 0 Auto Hidden

Event OnStoryScript(Keyword akKeyword, Location akLocation, ObjectReference akRef1, ObjectReference akRef2, int aiValue1, int aiValue2)
	iCallerID = aiValue1
EndEvent