Scriptname SimSettlementsConqueror:Aliases:EnslaveOnLoad extends ReferenceAlias

SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory

Event OnLoad()
	Actor thisActor = GetActorReference()
	if(thisActor && ! thisActor.HasKeyword(RaidGangManager.EnslavedKeyword))
		RaidGangManager.EnslaveNPC(thisActor, false)
	endif
EndEvent