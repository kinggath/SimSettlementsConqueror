Scriptname SimSettlementsConqueror:Quests:KennelPresentEvent extends Quest

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

ReferenceAlias Property JammerMarker Auto Const Mandatory
ReferenceAlias Property OpheliaMarker Auto Const Mandatory
ReferenceAlias Property MaulMarker Auto Const Mandatory
ReferenceAlias Property Jammer Auto Const Mandatory
Scene Property KennelScene Auto Const Mandatory

Event OnQuestInit()
	ObjectReference kJammerMarker = JammerMarker.GetRef()
	ObjectReference kOpheliaMarker = OpheliaMarker.GetRef()
	ObjectReference kMaulMarker = MaulMarker.GetRef()
	Actor kJammerRef = Jammer.GetActorReference()
	
	; Try and find a large area we can work from
	Float[] fNewPosition = kJammerRef.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
	if(fNewPosition.Length == 3)
		kJammerMarker.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
	endif
	
	Float[] fEmptyRotationOffset = new Float[3]
	Float[] fMaulOffset = new Float[3]
	fMaulOffset[0] = -69.1574
	fMaulOffset[1] = 101.9054
	fMaulOffset[2] = 0.0
			
	MoveObjectRelativeToObject(kMaulMarker, kJammerMarker, fMaulOffset, fEmptyRotationOffset)
	kMaulMarker.SetAngle(0.0, 0.0, kMaulMarker.Z + kMaulMarker.GetHeadingAngle(kJammerMarker))
	
	Float[] fOpheliaOffset = new Float[3]
	fOpheliaOffset[0] = 63.6213
	fOpheliaOffset[1] = 98.5584
	fOpheliaOffset[2] = 0.0
	
	MoveObjectRelativeToObject(kOpheliaMarker, kJammerMarker, fOpheliaOffset, fEmptyRotationOffset)
	kOpheliaMarker.SetAngle(0.0, 0.0, kOpheliaMarker.Z + kOpheliaMarker.GetHeadingAngle(kJammerMarker))
	
	KennelScene.Start()	
EndEvent