Scriptname SimSettlementsConqueror:OpheliaCapGrenades extends Actor Const

Weapon Property CapGrenade Auto Const Mandatory

Event OnCombatStateChanged(Actor akTarget, int aeCombatState)
	if(aeCombatState == 1)
		if(GetItemCount(CapGrenade) < 1)
			AddItem(CapGrenade)
		endif
	endif
EndEvent