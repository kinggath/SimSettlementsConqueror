Scriptname SimSettlementsConqueror:Aliases:AttackerBonuses_Rank5 extends RefCollectionAlias Const

SimSettlementsConqueror:SoldierManager Property SoldierManager Auto Const Mandatory

Event OnEnterBleedout(ObjectReference akSenderRef)
	Actor asActor = akSenderRef as Actor
	
	asActor.SetNoBleedoutRecovery(true)
	asActor.AddKeyword(SoldierManager.PlayerCanStimpakSoldierKeyword)
EndEvent