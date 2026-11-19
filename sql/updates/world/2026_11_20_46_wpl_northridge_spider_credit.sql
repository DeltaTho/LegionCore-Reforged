-- Western Plaguelands, Northridge Lumber Camp, This Means WAR (Wild Arachnid Roundup) 27001: a frightened Northridge Spider counts
-- when the Hearthglen Recruits kill it at the mill, for the players around, not the moment the Whinny hits it.
-- Before (Legion): the spider's SmartAI (44284) linked the Whinny hit (id 3: run to the nearest Hearthglen Recruit 44437 within
-- 200 yd) straight to id 4, which gave the 27001 credit 44838 at once to every player within 10 yd. A rider whinnying spiders
-- anywhere in Northridge finished the quest without luring any of them to the mill.
-- Sourced: objective "Northridge Spider lured to Lumber Mill" (266544); Wowhead comments (MoP research evidence\quest_27001.md):
-- the spiders run from the horse toward the recruits, and a spider counts when the recruits kill it, for the players near it
-- ("make sure you lure the spiders right on top of the NPCs"). Legion's recruits (faction 2320, Enemies_0 = 148, the spiders'
-- faction 190) attack the spiders on their own (no AIName: AggressorAI).
-- Ours: id 4 becomes a death event, gated by a source-22 condition "killed by a Hearthglen Recruit" (CONDITION_OBJECT_ENTRY 31 on
-- the invoker = the killer), crediting players within 40 yd (SMART_TARGET_PLAYER_DISTANCE 18); id 3 no longer links to it.
-- Kept from Legion: the Whinny on the Hearthglen Mustang's bar (creature_template 44832 spell1 83605), the 27000 credit 44850 on
-- every Whinny hit (id 0, to the vehicle's passengers), the self-Fear 83613 (id 1) and its removal (id 2), and the run to the
-- recruits (id 3). The MoP fix for Whinny putting the spider in combat (SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE) is not needed:
-- Whinny has SPELL_ATTR1_NO_THREAT (0x400), so Spell::DoAllEffectOnTarget calls CombatStart(unit, false), which starts no combat.
-- Legion rows replaced: smart_scripts 44284 id 3 (link 4 -> 0) and id 4 (LINK -> DEATH, target radius 10 -> 40).
-- Ported-From: MoP 5.4.8 6303945d "Scripts/WesternPlaguelands: Give the Hearthglen Mustang its Whinny for the Northridge spider quests"
UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=44284 AND `source_type`=0 AND `id`=3;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44284 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44284,0,4,0,'',6,0,100,0,0,0,0,0,0,33,44838,0,0,0,0,0,18,40,0,0,0,0,0,0,0,'Northridge Spider - On Death by a Hearthglen Recruit - Kill Credit Lured to Lumber Mill to players within 40 yd');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=44284 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,44284,0,0,31,0,3,44437,0,0,0,'','Northridge Spider - lured credit only when a Hearthglen Recruit kills it');
