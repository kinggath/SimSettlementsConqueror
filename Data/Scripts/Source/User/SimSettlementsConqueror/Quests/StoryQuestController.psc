Scriptname SimSettlementsConqueror:Quests:StoryQuestController extends Quest Conditional

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations
import SimSettlementsConqueror:UtilityFunctions
import SimSettlementsConqueror:DataStructures

; TODO - Need a "Kill all enemies within area when close enough" function that accepts a list of factions to kill/not kill

Struct StageChangeMonitor
	int iStageToSet
	{ Set this stage when the monitored conditions are met }
	ObjectReference kMonitoredRef
	{ ObjectReference that is being monitored so we can check the events for it as a lookup to find the iStageToSet }
	Float fMinDistance = 0.0
	Float fMaxDistance = 0.0
	ObjectReference kDistanceCheckRef
	{ ObjectReference to test distance against }
EndStruct

StageChangeMonitor[] OnLoadMonitors
StageChangeMonitor[] OnUnloadMonitors


Event ObjectReference.OnUnload(ObjectReference akSender)
	int iIndex = OnUnloadMonitors.FindStruct("kMonitoredRef", akSender)
	
	if(iIndex >= 0)
		if(OnUnloadMonitors[iIndex].fMinDistance > 0.0 && OnUnloadMonitors[iIndex].kDistanceCheckRef != None && OnUnloadMonitors[iIndex].kDistanceCheckRef.GetDistance(OnUnloadMonitors[iIndex].kMonitoredRef) > OnUnloadMonitors[iIndex].fMinDistance)
			SetStage(OnUnloadMonitors[iIndex].iStageToSet)
			OnUnloadMonitors.Remove(iIndex)
			UnregisterForRemoteEvent(akSender, "OnUnload")
		endif
	endif
EndEvent

Event ObjectReference.OnLoad(ObjectReference akSender)
	int iIndex = OnLoadMonitors.FindStruct("kMonitoredRef", akSender)
	
	if(iIndex >= 0)
		if(OnUnloadMonitors[iIndex].fMaxDistance > 0.0 && OnUnloadMonitors[iIndex].kDistanceCheckRef != None && OnUnloadMonitors[iIndex].kDistanceCheckRef.GetDistance(OnUnloadMonitors[iIndex].kMonitoredRef) < OnUnloadMonitors[iIndex].fMaxDistance)
			SetStage(OnLoadMonitors[iIndex].iStageToSet)
			OnLoadMonitors.Remove(iIndex)
			UnregisterForRemoteEvent(akSender, "OnLoad")
		endif
	endif
EndEvent

Event OnDistanceGreaterThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	int iIndex = OnUnloadMonitors.FindStruct("kMonitoredRef", akObj1)
	
	if(iIndex >= 0)
		SetStage(OnUnloadMonitors[iIndex].iStageToSet)
		OnUnloadMonitors.Remove(iIndex)
		UnregisterForDistanceEvents(akObj1, akObj2)
	endif
endEvent

Event OnDistanceLessThan(ObjectReference akObj1, ObjectReference akObj2, float afDistance)
	int iIndex = OnLoadMonitors.FindStruct("kMonitoredRef", akObj1)
	
	if(iIndex >= 0)
		SetStage(OnLoadMonitors[iIndex].iStageToSet)
		OnLoadMonitors.Remove(iIndex)
		UnregisterForDistanceEvents(akObj1, akObj2)
	endif
endEvent

; To be called by our StoryQuestScene script which should be added to each scene. This allows us to automatically react to any timer actions in scenes without needing to explicitly make those scenes properties and register for remote events
Function SceneActionTriggered(Scene akSender, Int aiActionID, ReferenceAlias akAlias)
	; Extend me 
EndFunction


; All of our scenes should call this to store themselves in an array on this quest, then in the complete stage, we'll loop through and stop them all to ensure no actors get stuck in a scene if the quest is left running for a bit. (For example, Wallbusters or the Twins quests continue to run after the player finishes)
Function QueueSceneForTerminationOnQuestComplete(Scene akSender)
EndFunction


Function SetStageOnLoadOrDistance(ObjectReference akMonitorMe, Int aiStageToSet, ObjectReference akCheckDistanceFrom = None, Float afMaxDistance = 0.0, Bool abDistanceRequired = true)
	if(akMonitorMe.Is3dLoaded())
		SetStage(aiStageToSet)
	else
		StageChangeMonitor newEntry = new StageChangeMonitor
		newEntry.iStageToSet = aiStageToSet
		newEntry.kMonitoredRef = akMonitorMe
		
		RegisterForRemoteEvent(akMonitorMe, "OnLoad")
		
		if(afMaxDistance > 0)
			if(akCheckDistanceFrom == None)
				akCheckDistanceFrom = PlayerRef
			endif
			
			if(abDistanceRequired)
				newEntry.kDistanceCheckRef = akCheckDistanceFrom
				newEntry.fMaxDistance = afMaxDistance
			endif
			
			RegisterForDistanceLessThanEvent(akMonitorMe, akCheckDistanceFrom, afMaxDistance)
		endif
		
		if(OnLoadMonitors == None || OnLoadMonitors.Length == 0)
			OnLoadMonitors = new StageChangeMonitor[0]
		endif
		
		OnLoadMonitors.Add(newEntry)
	endif
EndFunction


Function SetStageOnUnloadOrDistance(ObjectReference akMonitorMe, Int aiStageToSet, ObjectReference akCheckDistanceFrom = None, Float afMinDistance = 0.0, Bool abDistanceRequired = true)
	if( ! akMonitorMe.Is3dLoaded())
		SetStage(aiStageToSet)
	else
		StageChangeMonitor newEntry = new StageChangeMonitor
		newEntry.iStageToSet = aiStageToSet
		newEntry.kMonitoredRef = akMonitorMe
		
		RegisterForRemoteEvent(akMonitorMe, "OnUnload")
		
		if(afMinDistance > 0)
			if(akCheckDistanceFrom == None)
				akCheckDistanceFrom = PlayerRef
			endif
			
			if(abDistanceRequired)
				newEntry.kDistanceCheckRef = akCheckDistanceFrom
				newEntry.fMinDistance = afMinDistance
			endif
			
			RegisterForDistanceGreaterThanEvent(akMonitorMe, akCheckDistanceFrom, afMinDistance)
		endif
		
		
		if(OnUnloadMonitors == None || OnUnloadMonitors.Length == 0)
			OnUnloadMonitors = new StageChangeMonitor[0]
		endif
		
		OnUnloadMonitors.Add(newEntry)
	endif
EndFunction