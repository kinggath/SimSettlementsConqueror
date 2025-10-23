;BEGIN FRAGMENT CODE - Do not edit anything between this and the end comment
Scriptname SimSettlementsConqueror:Fragments:Perks:PRKF__0300675D Extends Perk Hidden Const

;BEGIN FRAGMENT Fragment_Entry_00
Function Fragment_Entry_00(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
BetterLivingThroughCooking.StartShakedownScene()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_01
Function Fragment_Entry_01(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
SimSettlementsConqueror:ObjectReferences:DestructibleGenerator thisGenerator = akTargetRef as SimSettlementsConqueror:ObjectReferences:DestructibleGenerator

thisGenerator.Sabotage()
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_03
Function Fragment_Entry_03(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
RaidGangManager.AttemptToCaptureAnimal(akTargetRef as Actor)
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_05
Function Fragment_Entry_05(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
int iConfirm = RigMenu.Show()

if(iConfirm > 1)
DakkaQuest02.SetStage(45)
akTargetRef.IgnoreFriendlyHits(true)
RiggedSound.Play(akTargetRef)
RiggedMessage.Show()
endif
;END CODE
EndFunction
;END FRAGMENT

;BEGIN FRAGMENT Fragment_Entry_07
Function Fragment_Entry_07(ObjectReference akTargetRef, Actor akActor)
;BEGIN CODE
MMC14.AimedAtGangMember(akTargetRef)
;END CODE
EndFunction
;END FRAGMENT

;END FRAGMENT CODE - Do not edit anything between this and the begin comment

SimSettlementsConqueror:Quests:BetterLivingThroughCooking Property BetterLivingThroughCooking Auto Const Mandatory
SimSettlementsConqueror:RaidGangManager Property RaidGangManager Auto Const Mandatory
SimSettlementsConqueror:Quests:MMC14_DeadForADucat Property MMC14 Auto Const Mandatory

Quest Property DakkaQuest02 Auto Const Mandatory

Sound Property RiggedSound Auto Const

Message Property RiggedMessage Auto Const

Message Property RigMenu Auto Const Mandatory
