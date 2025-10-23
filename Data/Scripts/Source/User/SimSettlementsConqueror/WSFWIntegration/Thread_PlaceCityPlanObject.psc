; ---------------------------------------------
; SimSettlementsConqueror:WSFWIntegration:Thread_PlaceCityPlanObject.psc.psc - by kinggath
; ---------------------------------------------
; Reusage Rights ------------------------------
; You are free to use this script or portions of it in your own mods, provided you give me credit in your description and maintain this section of comments in any released source code (which includes the IMPORTED SCRIPT CREDIT section to give credit to anyone in the associated Import scripts below).
; 
; Warning !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
; Do not directly recompile this script for redistribution without first renaming it to avoid compatibility issues with the mod this came from.
; 
; IMPORTED SCRIPT CREDITS
; N/A
; ---------------------------------------------

Scriptname SimSettlementsConqueror:WSFWIntegration:Thread_PlaceCityPlanObject extends WorkshopFramework:Library:ObjectRefs:Thread

import WorkshopFramework:Library:DataStructures
import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

; -
; Consts
; -


; - 
; Editor Properties
; -

Group ActorValues
	ActorValue Property PowerRequired Auto Const Mandatory
	{ Autofill }
	ActorValue Property PowerGenerated Auto Const Mandatory
	{ Autofill }
	ActorValue Property WorkshopResourceObject Auto Const Mandatory
	{ Autofill }
	ActorValue Property PositionXAV Auto Const
	ActorValue Property PositionYAV Auto Const
	ActorValue Property PositionZAV Auto Const
	ActorValue Property RotationXAV Auto Const
	ActorValue Property RotationYAV Auto Const
	ActorValue Property RotationZAV Auto Const
EndGroup

Group Aliases
	RefCollectionAlias Property NewWorkshopObjects Auto Const Mandatory
	{ On CityPlanStarter }
	RefCollectionAlias Property PowerAnimationQueue Auto Const Mandatory
	{ On CityPlanStarter }
	RefCollectionAlias Property WPMObjects Auto Const Mandatory
	{ On CityPlanStarter }
	RefCollectionAlias Property Doors Auto Const Mandatory
	{ On CityPlanStarter }
EndGroup

Group Assets
	Form Property PositionHelper Auto Const Mandatory
	{ XMarker object for temporary positioning }
	Formlist Property SkipPowerActivation Auto Const Mandatory
EndGroup

Group Keywords
	Keyword Property WorkshopCanBePowered Auto Const Mandatory
	{ Autofill }
	Keyword Property WorkshopItemKeyword Auto Const Mandatory
	{ Autofill }
	Keyword Property WorkshopRadioObject Auto Const Mandatory
	{ Autofill }
	Keyword Property WorkshopStartPoweredOn Auto Const Mandatory
	Keyword Property ForceStaticKeyword Auto Const Mandatory
	{ Keyword to tag objects so we can monitor for their onload event }
	Keyword Property WPMObjectKeyword Auto Const Mandatory
	
	Keyword Property PlotKeyword Auto Const Mandatory
	Keyword Property CityPlanPlotKeyword  Auto Const Mandatory
EndGroup

; -
; Properties
; -

; We are turning off bAutoDestroy so our batch event manager can grab the result ref
ObjectReference Property kResult Auto Hidden
Bool Property bAwaitingOnLoadEvent = false Auto Hidden

ObjectReference Property kPositionRelativeTo Auto Hidden
WorkshopScript Property kWorkshopRef Auto Hidden
ObjectReference Property kSpawnAt Auto Hidden
ObjectReference Property kTargetWorldSpaceRef Auto Hidden
Form Property SpawnMe Auto Hidden
Float Property fPosX = 0.0 Auto Hidden
Float Property fPosY = 0.0 Auto Hidden
Float Property fPosZ = 0.0 Auto Hidden 
Float Property fAngleX = 0.0 Auto Hidden 
Float Property fAngleY = 0.0 Auto Hidden 
Float Property fAngleZ = 0.0 Auto Hidden 
Float Property fScale = 0.0 Auto Hidden
Bool Property bFadeIn = false Auto Hidden ; 1.0.5 - Adding option to allow fading these items in instead of popping them in
Bool Property bStartEnabled = true Auto Hidden
Bool Property bForceStatic = false Auto Hidden ; 1.0.5 - Default to false
Bool Property bFauxPowered = false Auto Hidden ; 1.0.5 - Default to false
Bool Property bSelfDestructThreadAfterOnLoad = true Auto Hidden ; 1.0.5 - Added option to prevent the self destruct
ActorValueSet[] Property TagAVs Auto Hidden
Keyword[] Property TagKeywords Auto Hidden
LinkToMe[] Property LinkedRefs Auto Hidden
SimSettlements:SimBuildingPlan Property BuildingPlan Auto Hidden
SimSettlements:SimBuildingPlan Property SubPlan Auto Hidden
SimSettlements:SimBuildingPlanSkin Property BuildingPlanSkin Auto Hidden
SimSettlements:SimStory Property VIPStory Auto Hidden
Int Property iForcePlotLevel = 0 Auto Hidden

Int Property iBatchID = -1 Auto Hidden ; 1.0.5 - Used for tagging a group of threads
; -
; Events
; -

Event ObjectReference.OnLoad(ObjectReference akSenderRef)
	if(akSenderRef.HasKeyword(ForceStaticKeyword))
		akSenderRef.SetMotionType(akSenderRef.Motion_Keyframed)
		
		if(akSenderRef as WorkshopObjectActorScript) ; Turret
			; The turret is meant to be decorative
			(akSenderRef as Actor).SetUnconscious(true)
		endif
	endif
	
	if(akSenderRef as Actor)
		akSenderRef.SetAngle(fAngleX, fAngleY, fAngleZ)
		akSenderRef.SetPosition(fPosX, fPosY, fPosZ)
		
		if(fScale != 1.0 && fScale != 0)
			akSenderRef.SetScale(fScale)
		endif
	endif
	

	UnregisterForAllEvents()
	
	if(bSelfDestructThreadAfterOnLoad) ; Added means of disabling this self-destruction
		SelfDestruct()
	endif
EndEvent

; - 
; Functions 
; -

Function AddTagAVSet(ActorValue aAV, Float afValue)
	ActorValueSet newSet = new ActorValueSet
	
	newSet.AVForm = aAV
	newSet.fValue = afValue
	
	if( ! TagAVs)
		TagAVs = new ActorValueSet[0]
	endif
	
	TagAVs.Add(newSet)
EndFunction

Function AddTagKeyword(Keyword aKeyword)
	if( ! TagKeywords)
		TagKeywords = new Keyword[0]
	endif
	
	TagKeywords.Add(aKeyword)
EndFunction

Function AddLinkedRef(ObjectReference akLinkToMe, Keyword akLinkWithKeyword = None)
	LinkToMe newLink = new LinkToMe
	
	newLink.kLinkToMe = akLinkToMe
	newLink.LinkWith = akLinkWithKeyword
	
	if( ! LinkedRefs)
		LinkedRefs = new LinkToMe[0]
	endif
	
	LinkedRefs.Add(newLink)
EndFunction

	
Function ReleaseObjectReferences()
	kResult = None
	kSpawnAt = None
	LinkedRefs = None
	kWorkshopRef = None
	kPositionRelativeTo = None
	kTargetWorldSpaceRef = None
EndFunction


Function RunCode()
	bAutoDestroy = false
	kResult = None
	; Place temporary object at player
	ObjectReference kTempPositionHelper = kSpawnAt.PlaceAtMe(PositionHelper, abInitiallyDisabled = true)
	
	if(kTempPositionHelper)
		if(kPositionRelativeTo != None)
			; Calculate position
			Float[] fPosition = new Float[3]
			Float[] fAngle = new Float[3]
			Float[] fPosOffset = new Float[3]
			Float[] fAngleOffset = new Float[3]
			Float[] fNew3dData = new Float[6]
					
			fPosition[0] = kPositionRelativeTo.X
			fPosition[1] = kPositionRelativeTo.Y
			fPosition[2] = kPositionRelativeTo.Z
			fAngle[0] = kPositionRelativeTo.GetAngleX()
			fAngle[1] = kPositionRelativeTo.GetAngleY()
			fAngle[2] = kPositionRelativeTo.GetAngleZ()
	
			fPosOffset[0] = fPosX
			fPosOffset[1] = fPosY
			fPosOffset[2] = fPosZ
			fAngleOffset[0] = fAngleX
			fAngleOffset[1] = fAngleY
			fAngleOffset[2] = fAngleZ
			
			fNew3dData = GetCoordinatesRelativeToBase(fPosition, fAngle, fPosOffset, fAngleOffset)
			
			fPosX = fNew3dData[0]
			fPosY = fNew3dData[1]
			fPosZ = fNew3dData[2]
			fAngleX = fNew3dData[3]
			fAngleY = fNew3dData[4]
			fAngleZ = fNew3dData[5]
		endif
				
		; Rotation can only occur in the loaded area, so handle that immediately
		kTempPositionHelper.SetAngle(fAngleX, fAngleY, fAngleZ)
		
		if(kTargetWorldSpaceRef)
			kTempPositionHelper.MoveTo(kTargetWorldSpaceRef)
		endif
		
		kTempPositionHelper.SetPosition(fPosX, fPosY, fPosZ)
				
		; Place Object at temp object
		Bool bInitiallyDisabled = true
		
		if(bStartEnabled && bFadeIn) ; This will naturally fade in via PlaceAtMe
			bInitiallyDisabled = false
		endif
				
		kResult = kTempPositionHelper.PlaceAtMe(SpawnMe, 1, abInitiallyDisabled = bInitiallyDisabled, abDeleteWhenAble = false)
				
		if(kResult)			
			SimSettlements:SimPlot asPlot = kResult as SimSettlements:SimPlot
			Bool bFastBuildPlot = false
			if(asPlot)
				asPlot.workshopID = kWorkshopRef.GetWorkshopID()
				
				asPlot.PauseInit()
				
				if(BuildingPlan != None)
					asPlot.bPlayerSelectedBuildingPlan = true
					
					if(iForcePlotLevel == 0)
						; Set plot to use plan						
						asPlot.ForceBuildingPlanAndStage(BuildingPlan, 0)
					else
						; Fast build method assigns the plan and builds everything
						bFastBuildPlot = true
					endif
				else
					bFastBuildPlot = true
				endif
			endif
			
			if(SpawnMe as Door)
				Doors.AddRef(kResult)
			endif
			
			if(kResult as Actor)
				; Actors must be enabled before they can be manipulated
				kResult.Enable(false)
				(kResult as Actor).SetUnconscious(false)
				
				if(kResult.Is3dLoaded())
					; Can't rotate/scale actors until their 3d is loaded
					kResult.SetAngle(fAngleX, fAngleY, fAngleZ)
					kResult.SetPosition(fPosX, fPosY, fPosZ)
					
					if(fScale != 1 && fScale != 0)
						kResult.SetScale(fScale)
					endif
				else					
					RegisterForRemoteEvent(kResult, "OnLoad")
					bAwaitingOnLoadEvent = true
				endif
			endif
		
			if(bForceStatic)
				kResult.AddKeyword(ForceStaticKeyword)
				RegisterForRemoteEvent(kResult, "OnLoad")
				bAwaitingOnLoadEvent = true
			endif
			
			if(fScale != 1 && fScale != 0)
				kResult.SetScale(fScale)
			endif
			
			if(kResult.HasKeyword(WPMObjectKeyword))
				WPMObjects.AddRef(kResult)
				bStartEnabled = false
			endif
			
			if(bStartEnabled && ! bFadeIn)
				kResult.Enable(false)
			endif			
			
			if(TagKeywords.Length > 0)
				int i = 0
				while(i < TagKeywords.Length)
					kResult.AddKeyword(TagKeywords[i])
					
					i += 1
				endWhile
			endif			
			
			if(TagAVs.Length > 0)
				int i = 0
				while(i < TagAVs.Length)
					kResult.SetValue(TagAVs[i].AVForm, TagAVs[i].fValue)
					
					i += 1
				endWhile
			endif
			
			if(LinkedRefs.Length > 0)
				int i = 0
				while(i < LinkedRefs.Length)
					kResult.SetLinkedRef(LinkedRefs[i].kLinkToMe, LinkedRefs[i].LinkWith)
					
					i += 1
				endWhile
			endif			
						
			if(kWorkshopRef)
				kResult.SetLinkedRef(kWorkshopRef, WorkshopItemKeyword)
				
				if(bFauxPowered && kResult.HasKeyword(WorkshopCanBePowered))
					FauxPowered(kResult)
				endif
				
				if(asPlot)
					; Store positional data for use by refresh city
					asPlot.SetValue(PositionXAV, fPosX)
					asPlot.SetValue(PositionYAV, fPosY)
					asPlot.SetValue(PositionZAV, fPosZ)
					asPlot.SetValue(RotationXAV, fAngleX)
					asPlot.SetValue(RotationYAV, fAngleY)
					asPlot.SetValue(RotationZAV, fAngleZ)
								
					if(bFastBuildPlot) ; Attempt to build the plot directly to the correct level
						; Set the forced vars to ensure these are correctly used
						asPlot.ForcedVIP = VIPStory
						asPlot.ForcedSkin = BuildingPlanSkin
						asPlot.ForcedBuildingPlan = BuildingPlan
						asPlot.iForceStartingLevel = iForcePlotLevel
						
						; Attempt a quick build which skips most phases to ensure that the early settlements the player sees will have items on the plots at least
						asPlot.FastBuild(iForcePlotLevel, BuildingPlan, SubPlan, BuildingPlanSkin, abThreaded = true)
					endif
				endif
					
				
				if((kResult.HasKeyword(WorkshopCanBePowered) || kResult.HasKeyword(WorkshopStartPoweredOn)) && SkipPowerActivation.Find(SpawnMe) < 0)
					PowerAnimationQueue.AddRef(kResult)
				endif
				
				WorkshopObjectScript asWorkshopObject = kResult as WorkshopObjectScript
				if(asWorkshopObject)
					NewWorkshopObjects.AddRef(kResult)
				endif
			endif
			
			if(kResult)
				; Test if angle actually was set - if player happened to be in a menu it would have screwed up
				if(kResult.GetAngleZ() != fAngleZ)
					kResult.SetAngle(fAngleX, fAngleY, fAngleZ)
					kResult.SetPosition(fPosX, fPosY, fPosZ)
				endif
			endif
		endif
	endif
EndFunction


Function FauxPowered(ObjectReference akRef)
	float fPowerReq = akRef.GetValue(PowerRequired)
	if(fPowerReq > 0)
		akRef.ModValue(PowerRequired, fPowerReq * -1)
	endif
	
	akRef.SetValue(PowerGenerated, 0.1)
	akRef.SetValue(WorkshopResourceObject, 1.0)
EndFunction