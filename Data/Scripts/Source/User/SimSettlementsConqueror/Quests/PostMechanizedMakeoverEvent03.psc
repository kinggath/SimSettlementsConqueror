Scriptname SimSettlementsConqueror:Quests:PostMechanizedMakeoverEvent03 extends Quest

import WorkshopFramework:Library:ThirdParty:Cobb:CobbLibraryRotations

ReferenceAlias Property WorkshopCenter Auto Const Mandatory
ReferenceAlias Property Ophelia Auto Const Mandatory
ReferenceAlias Property OpheliaClipboardMarker Auto Const Mandatory
ReferenceAlias Property OpheliaLowMarker Auto Const Mandatory
ReferenceAlias Property MsNanny Auto Const Mandatory
ReferenceAlias Property MsNannySaw Auto Const Mandatory
ReferenceAlias Property Jammer Auto Const Mandatory
ReferenceAlias Property JammerMarker Auto Const Mandatory
ReferenceAlias Property MoveMsNannyTo Auto Const Mandatory
ReferenceAlias Property FieldSurgeonName Auto Const Mandatory
Scene Property EventScene Auto Const Mandatory
SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory

int iBootUpAction = 24 Const
int iChangeNameAction = 37
int iAddToWorkshopAction = 23

Event OnQuestInit()
	Actor kMsNannySwap = MsNannySaw.GetActorReference()
	Actor kMsNanny = MsNanny.GetActorReference()
	
	; Prior to this point, MsNanny had different attachments, so we need to swap her
	kMsNanny.SetUnconscious(true)
	kMsNanny.MoveTo(WorkshopCenter.GetRef())
	kMsNanny.SetUnconscious(true) ; Make sure she is still unconscious
	kMsNannySwap.MoveTo(MoveMsNannyTo.GetRef()) ; Normally we'd just disable her, but we have her attached to an enable parent with some other items we don't want to also disable right now at Evans Way Culd De Sac
	
	ObjectReference kOpheliaClipboardMarker = OpheliaClipboardMarker.GetRef()
	ObjectReference kOpheliaLowMarker = OpheliaLowMarker.GetRef()
	ObjectReference kJammerMarker = JammerMarker.GetRef()
		
	; Try and find a large area we can work from
	Float[] fNewPosition = kMsNanny.GetSafePosition(aSearchRadius = -1, aSafeRadius = 400.0)
	
	if(fNewPosition.Length == 3)
		kMsNanny.SetPosition(fNewPosition[0], fNewPosition[1], fNewPosition[2])
	endif
		
	Float[] fRotationOffset = new Float[3]
	Float[] fOffset = new Float[3]
	
	fOffset[0] = -74.7561
	fOffset[1] = 9.6723
	fRotationOffset[2] = 104.8513
	
	; Stack these two to make it less likely Ophelia spins around
	MoveObjectRelativeToObject(kOpheliaClipboardMarker, kMsNanny, fOffset, fRotationOffset)
	
	fOffset[0] = -82.7489
	fOffset[1] = 8.2678
	fRotationOffset[2] = 104.8513
	
	MoveObjectRelativeToObject(kOpheliaLowMarker, kMsNanny, fOffset, fRotationOffset)
	
	fOffset[0] = 4.3490
	fOffset[1] = 79.2940
	fRotationOffset[2] = -167.8773
	
	MoveObjectRelativeToObject(kJammerMarker, kMsNanny, fOffset, fRotationOffset)
	
	EventScene.Start()	
	RegisterForRemoteEvent(EventScene, "OnAction")
EndEvent

Event Scene.OnAction(Scene akSender, int auiActionID, ReferenceAlias akAlias)
	if(auiActionID == iBootUpAction)
		MsNanny.GetActorReference().SetUnconscious(false)
		OpheliaLowMarker.GetRef().Activate(Ophelia.GetActorReference())
	elseif(auiActionID == iChangeNameAction)
		FieldSurgeonName.ApplyToRef(MsNanny.GetActorReference())

	endif
EndEvent


Event OnStageSet(int auiStageID, int auiItemID)
	if(auiStageID == 10)
		Actor kMsNanny = MsNanny.GetActorReference()
			
		RaidGangManager.OutpostManager.AddActorToOutpost(kMsNanny, RaidGangManager.MainOutpost)
		RaidGangManager.CorrectGangLeaderAssignments() ; Assign MsNanny to a field hospital if possible
		RaidGangManager.SetStage(RaidGangManager.iStage_UnlockFieldSurgeon)
		RaidGangManager.MsNannyAlias.ForceRefTo(kMsNanny)
		RaidGangManager.MsNannyDialogueQuestAlias.ForceRefTo(kMsNanny)
		
		Stop()
	endif
EndEvent


Event OnQuestShutdown()	
	UnregisterForAllEvents()
EndEvent