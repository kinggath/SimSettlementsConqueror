Scriptname SimSettlementsConqueror:MagicEffects:PacifyEffect extends ActiveMagicEffect Const

Int iHoldAggressionFormID = 0x000300D8 Const
Int iHoldAssistanceFormID = 0x000300DC Const
Int iHoldConfidenceFormID = 0x000300DB Const

Int iAggressionFormID = 0x000002BC Const
Int iAssistanceFormID = 0x000002C1 Const
Int iConfidenceFormID = 0x000002BD Const

Event OnEffectStart(Actor akTarget, Actor akCaster)
	; Store values on the actor for later
	ActorValue AggressionAV = GetAV(iAggressionFormID, "Fallout4.esm")
	ActorValue AssistanceAV = GetAV(iAssistanceFormID, "Fallout4.esm")
	ActorValue ConfidenceAV = GetAV(iConfidenceFormID, "Fallout4.esm")
	
	Float fStartingValue = akTarget.GetValue(AggressionAV)
	if(fStartingValue > 0)
		akTarget.SetValue(GetAV(iHoldAggressionFormID, "SimSettlements_XPAC_Conqueror.esp"), fStartingValue)
	endif
	
	fStartingValue = akTarget.GetValue(AssistanceAV)
	if(fStartingValue > 0)
		akTarget.SetValue(GetAV(iHoldAssistanceFormID, "SimSettlements_XPAC_Conqueror.esp"), fStartingValue)
	endif
	
	fStartingValue = akTarget.GetValue(ConfidenceAV)
	if(fStartingValue > 0)
		akTarget.SetValue(GetAV(iHoldConfidenceFormID, "SimSettlements_XPAC_Conqueror.esp"), fStartingValue)
	endif
	
	; Now set these all to 0.0
	akTarget.SetValue(AggressionAV, 0.0)
	akTarget.SetValue(AssistanceAV, 0.0)
	akTarget.SetValue(ConfidenceAV, 0.0)
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
	if( ! akTarget.HasSpell(Self.GetBaseObject()))
		akTarget.SetValue(GetAV(iAggressionFormID, "Fallout4.esm"), akTarget.GetValue(GetAV(iHoldAggressionFormID, "SimSettlements_XPAC_Conqueror.esp")))
		akTarget.SetValue(GetAV(iAssistanceFormID, "Fallout4.esm"), akTarget.GetValue(GetAV(iHoldAssistanceFormID, "SimSettlements_XPAC_Conqueror.esp")))
		akTarget.SetValue(GetAV(iConfidenceFormID, "Fallout4.esm"), akTarget.GetValue(GetAV(iHoldConfidenceFormID, "SimSettlements_XPAC_Conqueror.esp")))
	endif
EndEvent

Event OnDeath(Actor akKiller)
	Dispel()
EndEvent

ActorValue Function GetAV(Int aiFormID, String asPlugin)
	return Game.GetFormFromFile(aiFormID, asPlugin) as ActorValue
EndFunction