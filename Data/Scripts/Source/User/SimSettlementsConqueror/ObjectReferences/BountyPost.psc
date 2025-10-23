Scriptname SimSettlementsConqueror:ObjectReferences:BountyPost extends Form

import WorkshopFramework:Library:DataStructures

Group Basics
	Quest Property QuestToStart Auto Const
	{ [ADVANCED] If this is a radiant or event driven quest, be sure to setup the EventKeyword as well in the Advanced section }
	Int Property iJumpToStage Auto Const
	{ QuestToStart will be jumped to this stage. This can be used with QuestToStart to advance a running quest as well. }
	Faction Property FactionForm Auto Const
	{ [Optional] If this bounty is only for a particular faction, fill this in. }
	Bool Property bAnyConqueror = false Auto Const
	{ If true, this bounty will be available for any faction flagged as a Conqueror. }
	Bool Property bAnyLiberator = false Auto Const
	{ If true, this bounty will be available for any faction flagged as a Liberator. }
EndGroup

Group Advanced Collapsed
	Keyword Property EventKeyword Auto Const
	{ Either fill out EventKeyword or QuestToStart }
	Bool Property bRepeatable = false Auto Const
	{ If this is a radiant quest and you want this same bounty to show up again in the future, check this in. }	
EndGroup

Group Requirements Collapsed
	Int Property iMinPlayerLevel = 1 Auto Const 
	GlobalVariableSet[] Property GlobalRequirements Auto Const
	{ These globals must be set to the corresponding values for this bounty to be eligible to display. }
	QuestStageSet[] Property QuestRequirements Auto Const
	{ These quests must have the corresponding stages complete for this bounty to be eligible to display. }
EndGroup


Function PlayerReadBounty()
	if(EventKeyword)
		EventKeyword.SendStoryEvent()
	elseif(QuestToStart != None &&  ! QuestToStart.IsRunning() && (bRepeatable || ! QuestToStart.IsCompleted()))
		QuestToStart.Start()
	endif
	
	if(iJumpToStage > 0 && QuestToStart != None && QuestToStart.IsRunning() && ! QuestToStart.IsCompleted())
		QuestToStart.SetStage(iJumpToStage)
	endif
EndFunction