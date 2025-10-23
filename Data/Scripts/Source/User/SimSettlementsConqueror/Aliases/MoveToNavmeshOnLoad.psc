Scriptname SimSettlementsConqueror:Aliases:MoveToNavmeshOnLoad extends ReferenceAlias

Event OnAliasInit()
	GetReference().MoveToNearestNavmeshLocation()
EndEvent

Event OnLoad()
	GetReference().MoveToNearestNavmeshLocation()
EndEvent