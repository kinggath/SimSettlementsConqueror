Scriptname SimSettlementsConqueror:ObjectReferences:TriggerExplosives extends ObjectReference Const

Keyword Property EventKeyword Auto Const Mandatory
Ammo Property DummyAmmo Auto Const Mandatory
{ Weapons must have ammo, so we have to give the player fake ammo }
Event OnInit()
	EventKeyword.SendStoryEvent(akRef1 = Self)
	
	Game.GetPlayer().AddItem(DummyAmmo, 10, abSilent = true)
	
	Utility.Wait(5.0)
	Self.DisableNoWait()
	Self.Delete()
EndEvent
