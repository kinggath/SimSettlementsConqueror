Scriptname SimSettlementsConqueror:RecruitableRaidersManager extends Quest Conditional

CustomEvent RaiderRecruited

Group Controllers
	SimSettlementsConqueror:OutpostManager Property OutpostManager Auto Const Mandatory
	SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory
	SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
	SimSettlementsConqueror:Quests:PoundingThePavement Property MMC08 Auto Const Mandatory
	
	GlobalVariable Property CurrentVersion Auto Const
	
	Actor Property PlayerRef Auto Const Mandatory
EndGroup

Group Aliases
	ReferenceAlias Property MinutemenImposterAlias Auto Const Mandatory
	ReferenceAlias Property BrawlPlayer Auto Const Mandatory
	ReferenceAlias Property BrawlOpponent Auto Const Mandatory
	RefCollectionAlias Property BrawlSpectators Auto Const Mandatory
EndGroup

Group Assets
	Keyword Property RecruitableKeyword Auto Const Mandatory
	Keyword Property RecruitedTeammateKeyword Auto Const Mandatory
	Keyword Property GangLinkKeyword Auto Const Mandatory
	{ Other members of this small gang will be linked and should be recruited when the leader is recruited }
	Keyword Property DialogueKeyword_RecruitSuccess Auto Const Mandatory
	Keyword Property DialogueKeyword_RecruitFail Auto Const Mandatory
	Keyword Property DialogueKeyword_RecruitCheat Auto Const Mandatory
	Keyword Property DialogueKeyword_Cheer Auto Const Mandatory
	Faction Property PlayerGangFaction Auto Const Mandatory
	Faction Property RecruitableRaiderFaction Auto Const Mandatory
	Faction Property AidenMinutemenFaction Auto Const Mandatory
	ActorValue Property RecruitmentTypeAV Auto Const Mandatory
	RecruitmentCost[] Property RecruitmentCosts Auto Const Mandatory
	
	Keyword Property EventKeyword_RecruitableRaiders Auto Const Mandatory
	Worldspace Property CommonwealthWorldspace Auto Const Mandatory
	
	LeveledItem Property LvlLaserMusket Auto Const Mandatory
	Weapon Property LaserMusket Auto Const Mandatory
	Weapon Property Unarmed Auto Const Mandatory
	
	Idle Property BleedOutStop Auto Const Mandatory
EndGroup

; Consts
int Property iRecruitmentType_Booze = 1 autoReadOnly
int Property iRecruitmentType_Caps = 2 autoReadOnly
int Property iRecruitmentType_Chems = 3 autoReadOnly
int Property iRecruitmentType_Smokes = 4 autoReadOnly
int Property iRecruitmentType_Brawl = 5 autoReadOnly
int Property iRecruitmentType_Imposters = 6 autoReadOnly

; Dynamic
Int Property InstalledVersion = 0 Auto Hidden ; Version control

Float Property fChanceOfLocationChangeEvent = 0.02 Auto Hidden ; 1 in 50 chance
Float Property fChanceOfMMAmbush = 0.1 Auto Hidden

Int iBrawlStatus = 0 Conditional ; 0 - not running, 1 - running, 2 - player won, 3 - player lost, 4 - cheater

Struct RecruitmentCost
	Int iRecruitType
	Int iItemCount
	Form ItemForm
EndStruct


Event OnQuestInit()
	RegisterForRemoteEvent(PlayerRef, "OnPlayerLoadGame")
	RegisterForRemoteEvent(PlayerRef, "OnLocationChange")
EndEvent


Event Actor.OnPlayerLoadGame(Actor akSenderRef)
	Startup()
EndEvent


Event Actor.OnLocationChange(Actor akSenderRef, Location akOldLoc, Location akNewLoc)
	if(Utility.RandomFloat() < fChanceOfLocationChangeEvent && MMC08.GetStageDone(MMC08.iStage_FirstObjectiveReceived) && ! PlayerRef.IsInInterior() && PlayerRef.GetWorldSpace() == CommonwealthWorldspace)
		EventKeyword_RecruitableRaiders.SendStoryEvent(akRef1 = PlayerRef)
	endif
EndEvent


Event Actor.OnEnterBleedout(Actor akSenderRef)
	if(akSenderRef == BrawlOpponent.GetRef())
		EndBrawl(2)
	elseif(akSenderRef == PlayerRef)
		EndBrawl(3)
	endif
EndEvent


Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akWeapon, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string asMaterialName)
 	; if the player hits with any weapon other than hands
	Actor kOpponent = BrawlOpponent.GetActorReference()
	if(akAggressor == PlayerRef)
		if(akProjectile || (akWeapon && akWeapon != Unarmed))
			EndBrawl(4)
		else
			RegisterForHitEvent(kOpponent) ; go around for another try
		endif
	else
		; if hit by anybody else, end brawl
		EndBrawl(0)
	endif
endEvent

Event OnMagicEffectApply(ObjectReference akTarget, ObjectReference akCaster, MagicEffect akEffect)
	; if player hits with any magic effect
	if(akCaster == PlayerRef)
		EndBrawl(4) ; Cheater!
	endif 	
endEvent


Function Startup()
	if(InstalledVersion < CurrentVersion.GetValueInt())
		if(InstalledVersion > 0)
			InstallModChanges()
		else
			InstalledVersion = CurrentVersion.GetValueInt()
		endif
	endif
EndFunction


Function InstallModChanges()	
	; Once complete, flag our version as up to date
	InstalledVersion = CurrentVersion.GetValueInt()
EndFunction



Function MakeRecruitable(Actor akActorRef)
	akActorRef.AddKeyword(RecruitableKeyword)
EndFunction


Function TryToRecruit(Actor akActorRef)
	if( ! akActorRef)
		return
	endif
	
	; Check AV
	int iRecruitType = akActorRef.GetValue(RecruitmentTypeAV) as Int
	
	if(iRecruitType == iRecruitmentType_Brawl)
		akActorRef.SayCustom(DialogueKeyword_RecruitSuccess, akTarget = PlayerRef)
	elseif(iRecruitType != iRecruitmentType_Imposters)
		; Check if player has resources. If so, remove resources. Make NPC respond either way.
		int i = 0
		bool bResourcesNotFound = true
		while(i < RecruitmentCosts.Length && bResourcesNotFound)
			if(RecruitmentCosts[i].iRecruitType == iRecruitType && PlayerRef.GetItemCount(RecruitmentCosts[i].ItemForm) >= RecruitmentCosts[i].iItemCount)
				PlayerRef.RemoveItem(RecruitmentCosts[i].ItemForm, RecruitmentCosts[i].iItemCount)
				akActorRef.SayCustom(DialogueKeyword_RecruitSuccess, akTarget = PlayerRef)
				
				bResourcesNotFound = false
			endif
			
			i += 1
		endWhile
		
		if(bResourcesNotFound)
			akActorRef.SayCustom(DialogueKeyword_RecruitFail, akTarget = PlayerRef)
		endif
	endif
EndFunction


Function TriggerBrawl(Actor akActorRef)
	RegisterForHitEvent(akActorRef)
	RegisterForMagicEffectApplyEvent(akActorRef)
	RegisterForRemoteEvent(akActorRef, "OnEnterBleedout")
	RegisterForRemoteEvent(PlayerRef, "OnEnterBleedout")
	BrawlOpponent.ForceRefTo(akActorRef)
	BrawlPlayer.ForceRefTo(PlayerRef)
	iBrawlStatus = 1
	
	akActorRef.SetNoBleedoutRecovery(true)	
	akActorRef.AllowBleedoutDialogue(true)	
	PlayerRef.EquipItem(Unarmed, abSilent=True)
	akActorRef.EquipItem(Unarmed, abSilent=True)
	akActorRef.StartCombat(Game.GetPlayer())
	
	ObjectReference[] kLinkedMembers = akActorRef.GetRefsLinkedToMe(GangLinkKeyword)
	BrawlSpectators.AddArray(kLinkedMembers)
	
	kLinkedMembers[0].SayCustom(DialogueKeyword_Cheer, akTarget = akActorRef)
EndFunction


Function EndBrawl(Int aiResult)
	iBrawlStatus = aiResult
	
	Actor kOpponent = BrawlOpponent.GetActorReference()
	
	kOpponent.SetNoBleedoutRecovery(false)	
	
	if(aiResult == 0)
		; Someone else got involved
		iBrawlStatus = 0
	elseif(aiResult == 4)
		; Player cheated
		kOpponent.SayCustom(DialogueKeyword_RecruitCheat)
		kOpponent.StopCombat()
		kOpponent.SendAssaultAlarm()
		kOpponent.StartCombat(PlayerRef)
		
		ObjectReference[] kLinkedMembers = kOpponent.GetRefsLinkedToMe(GangLinkKeyword)
		int i = 0
		while(i < kLinkedMembers.Length)
			(kLinkedMembers[i] as Actor).StartCombat(PlayerRef)
			
			i += 1
		endWhile
	else
		PlayerRef.StopCombatAlarm()
		kOpponent.StopCombatAlarm()
		
		if(iBrawlStatus == 2)
			kOpponent.ResetHealthAndLimbs()
			MakeRecruitable(kOpponent)
			
			Utility.Wait(3.0)
			; SayCustom does not appear to work with AllowBleedoutDialogue - we've set up a greeting instead so the player can talk to them to get an appropriate response
			; kOpponent.SayCustom(DialogueKeyword_RecruitSuccess, akTarget = PlayerRef)			
			
			Utility.Wait(10.0)
			kOpponent.AllowBleedoutDialogue(false)
		elseif(iBrawlStatus == 3)
			kOpponent.SayCustom(DialogueKeyword_RecruitFail, akTarget = PlayerRef)	
		endif
	endif
	
	BrawlOpponent.Clear()
	BrawlPlayer.Clear()
EndFunction


Function TriggerMinutemenReveal(Actor akActorRef)
	ObjectReference[] kLinkedMembers = akActorRef.GetRefsLinkedToMe(GangLinkKeyword)
	
	akActorRef.AddItem(LvlLaserMusket)
	akActorRef.EquipItem(LaserMusket)
	akActorRef.RemoveFromFaction(PlayerGangFaction)
	akActorRef.AddToFaction(AidenMinutemenFaction)
	akActorRef.StartCombat(PlayerRef)
	MinutemenImposterAlias.ApplyToRef(akActorRef)
	
	int i = 0
	while(i < kLinkedMembers.Length)
		Actor kImposter = kLinkedMembers[i] as Actor
		
		MinutemenImposterAlias.ApplyToRef(kImposter)
		kImposter.RemoveFromFaction(PlayerGangFaction)
		kImposter.AddToFaction(AidenMinutemenFaction)
		kImposter.StartCombat(PlayerRef)
		
		
		i += 1
	endWhile
EndFunction


Function SendRecruitToOutpost(Actor akActorRef)
	if( ! akActorRef)
		return
	endif
	
	akActorRef.RemoveFromFaction(RecruitableRaiderFaction)
	akActorRef.AddToFaction(PlayerGangFaction)
	
	ObjectReference[] kLinkedMembers = akActorRef.GetRefsLinkedToMe(GangLinkKeyword)
	Location SelectedLocation = SoldierManager.AddActorToOutpostPlayerChoice(akActorRef, abRespectCharismaLimit = false)
	
	RaidGangManager.ConfigureNewGangMember(akActorRef)
	
	int i = 0
	while(i < kLinkedMembers.Length)
		RaidGangManager.ConfigureNewGangMember(kLinkedMembers[i] as Actor)
		
		i += 1
	endWhile
	
	if( ! SelectedLocation)
		; Make them teammates for the player and add the keyword so the player can send them back to a settlement at any time
		akActorRef.SetPlayerTeammate(true, true, true)
		akActorRef.AddKeyword(RecruitedTeammateKeyword)
		
		i = 0
		while(i < kLinkedMembers.Length)
			(kLinkedMembers[i] as Actor).SetPlayerTeammate(true, true, true)
			(kLinkedMembers[i] as Actor).AddKeyword(RecruitedTeammateKeyword)
			kLinkedMembers[i].SetLinkedRef(None, GangLinkKeyword)
			
			i += 1
		endWhile
	else
		akActorRef.RemoveKeyword(RecruitableKeyword)
		akActorRef.RemoveKeyword(RecruitedTeammateKeyword)
		akActorRef.SetPlayerTeammate(false)
		
		Var[] kArgs = new Var[2]
	
		kArgs[0] = akActorRef
		kArgs[1] = SelectedLocation
		
		SendCustomEvent("RaiderRecruited", kArgs)
		
		WorkshopScript kWorkshopRef = OutpostManager.WorkshopParent.GetWorkshopFromLocation(SelectedLocation)
		
		i = 0
		while(i < kLinkedMembers.Length)
			Actor asActor = kLinkedMembers[i] as Actor
			asActor.RemoveKeyword(RecruitableKeyword)
			asActor.RemoveKeyword(RecruitedTeammateKeyword)
			asActor.SetPlayerTeammate(false)
			asActor.SetLinkedRef(None, GangLinkKeyword)
			SoldierManager.AddActorToOutpost(asActor, kWorkshopRef)
			
			kArgs = new Var[2]
	
			kArgs[0] = asActor
			kArgs[1] = SelectedLocation
			
			SendCustomEvent("RaiderRecruited", kArgs)
			
			i += 1
		endWhile
	endif
EndFunction


Function ConfigureRecruitable(Actor akActorRef)
	if(Utility.RandomFloat() < fChanceOfMMAmbush)
		akActorRef.SetValue(RecruitmentTypeAV, iRecruitmentType_Imposters as Float)
	else
		akActorRef.SetValue(RecruitmentTypeAV, Utility.RandomInt(1, 5) as Float)
	endif
	
	ObjectReference[] kMembers = akActorRef.GetLinkedRefChildren(GangLinkKeyword)
	
	int i = 0
	while(i < kMembers.Length)
		if(i < 2 || Utility.RandomFloat() < 0.25)
			kMembers[i].Enable(false)
			
			(kMembers[i] as Actor).EvaluatePackage()
		endif
		
		i += 1
	endWhile
	
	if(MMC08.IsRunning() && ! MMC08.IsCompleted())
		MMC08.PotentialRecruits.AddRef(akActorRef)
	endif
EndFunction