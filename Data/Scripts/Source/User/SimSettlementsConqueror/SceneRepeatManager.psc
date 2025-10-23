Scriptname SimSettlementsConqueror:SceneRepeatManager extends Quest
{ Add to a quest that you are using RepeatSceneUntilComple scripts on any scenes within to ensure those scenes continue to be restarted until the appropriate quest stage/stages have been hit. }


int iTimerID_RestartScenes = 9797 Const
int iTimerID_ConfirmScenesRestarted = 9798 Const

Struct SceneRestarter
	Bool bAttemptedRestartInProgress = false
	Scene SceneToRestart
EndStruct

SceneRestarter[] Property QueuedForRestart Auto Hidden

Event OnTimer(int aiTimerID)
	if(aiTimerID == iTimerID_RestartScenes)
		TryToRestartScenes()
	elseif(aiTimerID == iTimerID_ConfirmScenesRestarted)
		ConfirmRestartedScenes()
	endif
EndEvent


Function QueueSceneRestart(Scene akSceneRef)
	if(ShouldRepeat(akSceneRef))
		if(QueuedForRestart == None || QueuedForRestart.Length == 0)
			QueuedForRestart = new SceneRestarter[0]
		endif
		
		int iIndex = QueuedForRestart.FindStruct("SceneToRestart", akSceneRef)
			
		if(iIndex >= 0)
			; Already queued, just be sure to update our attempt flag so we try again
			QueuedForRestart[iIndex].bAttemptedRestartInProgress = false
		else
			SceneRestarter newEntry = new SceneRestarter
			newEntry.SceneToRestart = akSceneRef
			
			QueuedForRestart.Add(newEntry)
		endif
		
		StartTimer(2.0, iTimerID_RestartScenes)
	endif
EndFunction


Function TryToRestartScenes()
	int i = 0
	int[] iRemoveMe = new Int[0]
	Bool bRestartAttempted = false
	while(i < QueuedForRestart.Length)
		SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete repeatScene = QueuedForRestart[i].SceneToRestart as SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete
		
		if(ShouldRepeat(repeatScene) && ! QueuedForRestart[i].bAttemptedRestartInProgress && ! repeatScene.IsPlaying() && ( ! repeatScene.SetupScene || ! repeatScene.SetupScene.IsPlaying()))
			QueuedForRestart[i].bAttemptedRestartInProgress = true
			
			Scene PlayMe = repeatScene
			if(repeatScene.SetupScene != None)
				PlayMe = repeatScene.SetupScene
			endif
			
			PlayMe.Stop()
			PlayMe.Start()
			
			bRestartAttempted = true
		else
			iRemoveMe.Add(i)
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < iRemoveMe.Length)
		QueuedForRestart.Remove(iRemoveMe[i])
		
		i += 1
	endWhile
	
	if(bRestartAttempted)
		StartTimer(5.0, iTimerID_ConfirmScenesRestarted)
	endif
EndFunction


Function ConfirmRestartedScenes()
	int i = 0
	int[] iRemoveMe = new Int[0]
	Bool bAnotherRestartNeeded = false
	while(i < QueuedForRestart.Length)
		if(QueuedForRestart[i].bAttemptedRestartInProgress)
			SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete repeatScene = QueuedForRestart[i].SceneToRestart as SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete
			
			if( ! repeatScene.IsPlaying() && ( ! repeatScene.SetupScene || ! repeatScene.SetupScene.IsPlaying()) && ShouldRepeat(repeatScene))
				QueuedForRestart[i].bAttemptedRestartInProgress = false
				bAnotherRestartNeeded = true
			else
				iRemoveMe.Add(i)
			endif
		endif
		
		i += 1
	endWhile
	
	i = 0
	while(i < iRemoveMe.Length)
		QueuedForRestart.Remove(iRemoveMe[i])
		
		i += 1
	endWhile
	
	if(bAnotherRestartNeeded)
		StartTimer(2.0, iTimerID_RestartScenes)
	endif
EndFunction


Bool Function ShouldRepeat(Scene akSceneRef)
	Bool bShouldRepeat = true
	
	SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete repeatScene = akSceneRef as SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete
	
	if(repeatScene.TargetScene != None && repeatScene.TargetScene.IsPlaying())
		return false
	endif
	
	int[] iStages_CountAsComplete = repeatScene.iStages_CountAsComplete
	
	int i = 0
	while(i < iStages_CountAsComplete.Length && bShouldRepeat)
		if(Self.GetStageDone(iStages_CountAsComplete[i]))
			bShouldRepeat = false
		endif
		
		i += 1
	endWhile
		
	return bShouldRepeat
EndFunction