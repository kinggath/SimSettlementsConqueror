Scriptname SimSettlementsConqueror:OverrideDialogueWithNukaRaiders extends Actor

String sNukaWorldPlugin = "DLCNukaWorld.esm" Const
Int iFormID_DLC04WorkshopRaiderDialogueFaction = 0x00007CE9 Const

Int[] Property MaleRaiderVoiceTypeFormIDs Auto Const
Int[] Property FemaleRaiderVoiceTypeFormIDs Auto Const

Event OnInit()	
	if(Game.IsPluginInstalled(sNukaWorldPlugin))
		Faction NukaDialogueFaction = Game.GetFormFromFile(iFormID_DLC04WorkshopRaiderDialogueFaction, sNukaWorldPlugin) as Faction
		
		AddToFaction(NukaDialogueFaction)
		
		; Give a nuka world voice type
		VoiceType ChangeVoiceType
		int iSex = GetLeveledActorBase().GetSex()
		
		if(iSex == 1) ; Female
			int iFormID = FemaleRaiderVoiceTypeFormIDs[Utility.RandomInt(0, FemaleRaiderVoiceTypeFormIDs.Length - 1)]
			
			ChangeVoiceType = Game.GetFormFromFile(iFormID, sNukaWorldPlugin) as VoiceType
		else
			int iFormID = MaleRaiderVoiceTypeFormIDs[Utility.RandomInt(0, MaleRaiderVoiceTypeFormIDs.Length - 1)]
			
			ChangeVoiceType = Game.GetFormFromFile(iFormID, sNukaWorldPlugin) as VoiceType			
		endif
		
		if(ChangeVoiceType)
			SetOverrideVoiceType(ChangeVoiceType)
		endif
	endif
EndEvent