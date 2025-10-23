Scriptname SimSettlementsConqueror:Aliases:TacticalDetonatorTriggered extends RefCollectionAlias Const

String sPluginRemoteExplosives = "RemoteExplosives.esp" Const
Int iRemoteExplosivesQuestID = 0x00000821 Const

Event OnAliasInit()
	Bool bRemoteExplosivesInstalled = Game.IsPluginInstalled(sPluginRemoteExplosives)
	
	Utility.Wait(0.1)
	Var[] params = new Var[0]
	
	int i = 0
	while(i < Self.GetCount())
		ObjectReference kFoundRef = Self.GetAt(i)
		
		SimSettlementsConqueror:ObjectReferences:WallBusterCharge asWallBuster = kFoundRef as SimSettlementsConqueror:ObjectReferences:WallBusterCharge
		if(asWallBuster)
			asWallBuster.CallFunctionNoWait("Detonate", params)
		else
			if(bRemoteExplosivesInstalled)
				Quest REQuest = Game.GetFormFromFile(iRemoteExplosivesQuestID, sPluginRemoteExplosives) as Quest
				ScriptObject REController = REQuest.CastAs("RemoteExplosives:RE_ControlQuest")
				
				if(REController)
					REController.CallFunction("DetonateAll", params)
				endif
			endif
		endif
		
		i += 1
	endWhile
	
	GetOwningQuest().Stop()
EndEvent