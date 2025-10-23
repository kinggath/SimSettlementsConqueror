Scriptname SimSettlementsConqueror:Scenes:RepeatSceneUntilComplete extends Scene

Int[] Property iStages_CountAsComplete Auto Const Mandatory
{ Set any stages that should count as this scene completing. If any of these is reached, the loop will stop. }

Scene Property SetupScene Auto Const
{ [Optional] If another scene sets this one up, perhaps to make the characters walk into position, this property scene will start instead when the repeat is triggered. }

Scene Property TargetScene Auto Const
{ [Optional] If this is the SetupScene, then it will check the TargetScene to see if it's playing before deciding to restart itself. }

Event OnEnd()
	(GetOwningQuest() as SimSettlementsConqueror:SceneRepeatManager).QueueSceneRestart(Self)
EndEvent