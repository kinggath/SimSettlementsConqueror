Scriptname SimSettlementsConqueror:Aliases:UnlockOnLoad extends ReferenceAlias

Bool Property bOpenDoor = false Auto Const
Event OnLoad()
	GetRef().Lock(false, true)
	
	if(bOpenDoor)
		GetRef().SetOpen(true)
	endif
EndEvent