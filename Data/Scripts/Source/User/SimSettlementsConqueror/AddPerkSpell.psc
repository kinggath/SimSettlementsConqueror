Scriptname SimSettlementsConqueror:AddPerkSpell extends activemagiceffect Const

Perk Property PerkToAdd Auto Const Mandatory

Event OnEffectStart(Actor akTarget, Actor akCaster)
	akTarget.AddPerk(PerkToAdd)
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
	akTarget.RemovePerk(PerkToAdd)
EndEvent