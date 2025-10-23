Scriptname SimSettlementsConqueror:WorkshopNPCGrabber extends Quest

RefCollectionAlias Property Captives Auto Const Mandatory
RefCollectionAlias Property Children Auto Const Mandatory
RefCollectionAlias Property Civilians Auto Const Mandatory
RefCollectionAlias Property Guards Auto Const Mandatory
RefCollectionAlias Property Leaders Auto Const Mandatory
RefCollectionAlias Property Patrols Auto Const Mandatory
RefCollectionAlias Property Robots Auto Const Mandatory
RefCollectionAlias Property Settlers Auto Const Mandatory
RefCollectionAlias Property Suppliers Auto Const Mandatory
RefCollectionAlias Property Synths Auto Const Mandatory
RefCollectionAlias Property Warriors Auto Const Mandatory
RefCollectionAlias Property Workers Auto Const Mandatory
RefCollectionAlias Property PersonalGuards Auto Const Mandatory

int Property iCallerID = 0 Auto Hidden

Event OnStoryScript(Keyword akKeyword, Location akLocation, ObjectReference akRef1, ObjectReference akRef2, int aiValue1, int aiValue2)
	iCallerID = aiValue1
EndEvent