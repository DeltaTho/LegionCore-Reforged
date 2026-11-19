-- Eastern Plaguelands, Soft Landing (27460): the Crusader's Flare goes up when the quest is handed in at it.
-- Before (Legion): the flare 205875 has no AIName; nothing casts 85889 Argent Flare (7.3.5: 1.5 s aura on the caster with a
-- periodic trigger of 85888 Argent Flare Visual every 250 ms). The Generic Bunny 44775 on the flare (127785, = both TDBs)
-- already stands still in Legion (spawndist 0), so MoP's stop-wandering half is not needed.
-- Sourced: the quest is handed in at the flare to signal the attack; 85889 sits in the id block of the chain's spells; both
-- TDBs and Legion spawn the bunny on the flare.
-- Ours (as MoP): the wiring. On the reward (SmartGameObjectAI::QuestReward -> event REWARD_QUEST) the bunny within 10 yd casts
-- Argent Flare on itself (cross cast: caster and target both the bunny; a gameobject has no unit "self"). Every player near
-- the flare sees it; the flare and the bunny are unphased.
-- Legion rows changed: gameobject_template 205875 AIName '' -> SmartGameObjectAI. No Legion smart_scripts row existed.
-- Ported-From: MoP 5.4.8 720a4e10 "DB/GameObject: The Crusader's Flare goes up for Soft Landing"
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 205875;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 205875 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(205875,1,0,0,'',20,0,100,0,27460,0,0,0,0,86,85889,2,19,44775,10,0,19,44775,10,0,0,0,0,0,0,'Crusader''s Flare - On Quest Soft Landing Rewarded - Generic Bunny casts Argent Flare');
