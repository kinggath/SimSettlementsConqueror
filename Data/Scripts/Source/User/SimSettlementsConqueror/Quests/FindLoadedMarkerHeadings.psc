Scriptname SimSettlementsConqueror:Quests:FindLoadedMarkerHeadings extends Quest

ReferenceAlias Property OriginPoint Auto Const Mandatory
LocationAlias Property OriginLocation Auto Const Mandatory
ReferenceAlias Property CenterMarker Auto Const Mandatory
ReferenceAlias Property LoadedMarker01 Auto Const Mandatory
ReferenceAlias Property LoadedMarker02 Auto Const Mandatory
ReferenceAlias Property LoadedMarker03 Auto Const Mandatory
ReferenceAlias Property LoadedMarker04 Auto Const Mandatory
ReferenceAlias Property LoadedMarker05 Auto Const Mandatory


Event OnReset()
	StartTimer(15.0) ; Failsafe for autoshutdown
EndEvent


Event OnTimer(Int aiTimerID)
	Stop()
EndEvent

ObjectReference Function FindOutOfSightMarker()
	ObjectReference kOrigin = OriginPoint.GetRef()
	
	ObjectReference kCheckRef = LoadedMarker01.GetRef()
	ObjectReference kFurthestOutOfSite
	Float fDistance = 0.0
	Float fCheckDistance = 0.0
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		kFurthestOutOfSite = kCheckRef
		fDistance = kCheckRef.GetDistance(kOrigin)
	endif
	
	kCheckRef = LoadedMarker02.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	kCheckRef = LoadedMarker03.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	kCheckRef = LoadedMarker04.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	kCheckRef = LoadedMarker05.GetRef()
	
	if(kCheckRef && ( ! kOrigin || ! kOrigin.HasDirectLOS(kCheckRef)))
		fCheckDistance = kOrigin.GetDistance(kCheckRef)

		if(fCheckDistance > fDistance)
			fDistance = fCheckDistance
			kFurthestOutOfSite = kCheckRef
		endif
	endif
	
	return kFurthestOutOfSite
EndFunction