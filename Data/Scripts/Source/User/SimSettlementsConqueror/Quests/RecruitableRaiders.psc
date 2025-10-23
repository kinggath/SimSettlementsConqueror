Scriptname SimSettlementsConqueror:Quests:RecruitableRaiders extends Quest

SimSettlementsConqueror:RecruitableRaidersManager Property RecruitableRaidersManager Auto Const Mandatory

LocationAlias Property SpawnedLocation Auto Const Mandatory
ReferenceAlias Property GangLeader Auto Const Mandatory
ReferenceAlias[] Property GangMembers Auto Const Mandatory
Keyword Property GangLinkKeyword Auto Const Mandatory
LocationRefType Property RecruitableRefType Auto Const Mandatory

Event OnReset()
	Actor kLeaderRef = GangLeader.GetActorReference()
	Location thisLocation = SpawnedLocation.GetLocation()
	
	kLeaderRef.SetPersistLoc(thisLocation)
	kLeaderRef.SetLocRefType(thisLocation, RecruitableRefType)
	
	int i = 0
	while(i < GangMembers.Length)
		GangMembers[i].GetRef().SetLinkedRef(kLeaderRef, GangLinkKeyword)
		GangMembers[i].GetRef().SetPersistLoc(thisLocation)
		GangMembers[i].GetRef().SetLocRefType(thisLocation, RecruitableRefType)
		
		i += 1
	endWhile
	
	
	
	RecruitableRaidersManager.ConfigureRecruitable(kLeaderRef)	
	
	StartTimer(20.0) ; Stop the quest a little while later - basically want to give time to hold the reserve on the location
EndEvent


Event OnTimer(Int aiTimerID)
	Stop()
EndEvent