Scriptname SimSettlementsConqueror:MonitorAttackersAlias extends RefCollectionAlias

String Property sCastQuestAs Auto Const Mandatory
String Property sKillCounterFunctionName Auto Const Mandatory

Event OnDeath(ObjectReference akSenderRef, Actor akKiller)
	Quest thisQuest = GetOwningQuest()
	
	ScriptObject kCast = thisQuest.CastAs(sCastQuestAs)
	Var[] kArgs = new Var[0]
	
	kCast.CallFunction(sKillCounterFunctionName, kArgs)
EndEvent

