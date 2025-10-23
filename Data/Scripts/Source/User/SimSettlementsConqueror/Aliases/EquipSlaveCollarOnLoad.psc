Scriptname SimSettlementsConqueror:Aliases:EquipSlaveCollarOnLoad extends ReferenceAlias

Form Property SlaveCollar Auto Const Mandatory

Event OnLoad()
	GetActorReference().EquipItem(SlaveCollar, true)
EndEvent