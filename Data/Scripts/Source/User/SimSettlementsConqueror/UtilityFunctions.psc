Scriptname SimSettlementsConqueror:UtilityFunctions Hidden Const

import SimSettlementsConqueror:DataStructures
import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

Function StageDynamicScene(ObjectReference akCenterPoint, DynamicSceneObject[] aSceneObjects, Float afSafePositionRadius = 0.0, Bool abEnableObjects = true) global
	
	if(afSafePositionRadius > 0)
		; Try and find a large area we can work from
		Float[] fNewPosition = akCenterPoint.GetSafePosition(aSearchRadius = -1, aSafeRadius = afSafePositionRadius)
		
		if(fNewPosition.Length == 3)
			akCenterPoint.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
		else
			akCenterPoint.MoveToNearestNavmeshLocation()
		endif
	endif

	int i = 0
	
	while(i < aSceneObjects.Length)
		ObjectReference kRef = aSceneObjects[i].RefAlias.GetRef()
		
		if(kRef != None)
			if(aSceneObjects[i].fScale != 1.0 && aSceneObjects[i].fScale > 0)
				kRef.SetScale(aSceneObjects[i].fScale)
			endif
			
			Float[] fRotationOffset = new Float[3]
			Float[] fOffset = new Float[3]
			
			fOffset[0] = aSceneObjects[i].fOffsetX
			fOffset[1] = aSceneObjects[i].fOffsetY
			fOffset[2] = aSceneObjects[i].fOffsetZ
			
			fRotationOffset[0] = aSceneObjects[i].fAngleX
			fRotationOffset[1] = aSceneObjects[i].fAngleY
			fRotationOffset[2] = aSceneObjects[i].fAngleZ
			
			if(fOffset[0] != 0 || fOffset[1] != 0 || fOffset[2] != 0 || fRotationOffset[0] != 0 || fRotationOffset[1] != 0 || fRotationOffset[2] != 0)
				MoveObjectRelativeToObject(kRef, akCenterPoint, fOffset, fRotationOffset)
			endif			
			
			if(abEnableObjects)
				kRef.Enable(false)
			endif
		endif
		
		i += 1
	endWhile
EndFunction


Function MoveBehindPlayer(ObjectReference akRefToMove, Bool abMoveToNavmesh = true) global
	Float[] fRotationOffset = new Float[3]
	Float[] fOffset = new Float[3]
	
	fOffset[1] = -128.0
	
	MoveObjectRelativeToObject(akRefToMove, Game.GetPlayer(), fOffset, fRotationOffset)
	
	if(abMoveToNavmesh)
		akRefToMove.MoveToNearestNavmeshLocation()
	endif
EndFunction


Function MoveWhenPlayerWontSee(ObjectReference akRefToMove, ObjectReference akMoveTo, Bool abMoveToNavmesh = true) global
	Actor kPlayerRef = Game.GetPlayer()
	
	if( ! kPlayerRef.HasDetectionLOS(akRefToMove) && ! kPlayerRef.HasDetectionLOS(akMoveTo))
		akRefToMove.MoveTo(akMoveTo)
		
		if(abMoveToNavmesh)
			akRefToMove.MoveToNearestNavmeshLocation()
		endif
	else
		; TODO: Setup helper quest that can accept this, stash the refs in an alias, and link them together in some way with a keyword flag for movetonavmesh
	endif
EndFunction