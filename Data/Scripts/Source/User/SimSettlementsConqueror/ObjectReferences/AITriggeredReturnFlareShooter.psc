Scriptname SimSettlementsConqueror:ObjectReferences:AITriggeredReturnFlareShooter extends ObjectReference
{ Fires a flare up into the air }

Weapon Property FlareWeapon Auto Const Mandatory
ReferenceAlias Property DirectionAlias Auto Const
{ The alias of the reference this should turn towards so it looks like the flare is firing from that direction }

ObjectReference Property kOriginRef Auto Hidden

Event OnLoad()
	FireFlare()
EndEvent

Float startingHeight = 0.0 Const
Function FireFlare()
	float angleToOrigin = 0.0
	
	if(DirectionAlias)
		kOriginRef = DirectionAlias.GetRef()
	endif
	
	if(kOriginRef != None)
		angleToOrigin = GetHeadingAngle(kOriginRef)
	endif
	
	Self.SetAngle(0.0, 0.0, GetAngleZ() + angleToOrigin)
	Self.SetPosition(afX=GetPositionX(), afY=GetPositionY(), afZ = GetPositionZ() + startingHeight)
	FlareWeapon.Fire(self)
	utility.wait(3.0)
	
	if(IsCreated())
		kOriginRef = None
		Delete()
	endif
EndFunction