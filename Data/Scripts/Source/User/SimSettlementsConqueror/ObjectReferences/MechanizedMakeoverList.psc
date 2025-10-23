Scriptname SimSettlementsConqueror:ObjectReferences:MechanizedMakeoverList extends ObjectReference Const

Quest Property MechanizedMakeover Auto Const Mandatory
Int iNoteReadStage = 20 Const

Event OnRead()
	MechanizedMakeover.SetStage(iNoteReadStage)
EndEvent