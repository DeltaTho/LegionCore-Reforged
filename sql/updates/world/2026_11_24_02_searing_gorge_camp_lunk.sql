-- Searing Gorge, Lunk's Task 27956 / Lunk No Kill 27957: Lunk yells "Why you do that? Why you kill?" when Lunk's Task is handed
-- in; after Lunk No Kill the camp Lunk is gone for that player, and the Lunk of 88212 (the quest's reward spell) appears at his
-- spot, yells, runs round the camp down to the road, turns, yells again and runs off to the south-west (C++ npc_sg_runaway_lunk,
-- same commit).
-- Sourced: 49414 on the template and 88176 by spell_area (both TDBs); spell_target_position 88212 (TDB 12.1.0 position, MoP's
-- orientation); BT 47698, 47424, 47425; the run (wiki 27957 notes, Wowhead 47429 2011-11-27 [+25]); Legion's own sniffed text
-- timing (47299 group 3: the second line 8.6 s after he appears).
-- Ours: the route and timings (MoP b9dd8f5a).
-- Legion rows overwritten: creature_template 47269 AIName '' -> SmartAI (no creature_template_spell rows, nothing silenced; the
-- quest giver keeps its npcflag), 47299 ScriptName '' -> npc_sg_runaway_lunk (was the generic AI, no rows, no spells). New:
-- template addon 47269 (none before), spell_area 88176/5629, spell_target_position 88212 (none before: the spell landed on its
-- caster), texts 47269 g0, 47299 g10/g11. Idempotent.

DELETE FROM `creature_template_addon` WHERE `entry`=47269;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(47269,0,0,0,1,0,'49414');

-- One row, keyed on 27957 only: Legion re-checks only the rows keyed on the changed quest (SetQuestUpdate), so a second row
-- keyed on 27956 (as MoP) would drop the aura when 27956 is rewarded. 27957 has PrevQuestID 27956 in Legion: no old order exists.
DELETE FROM `spell_area` WHERE `spell`=88176 AND `area`=5629;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88176,5629,27957,0,0,0,0,0,2,1,11,0);

DELETE FROM `spell_target_position` WHERE `id`=88212;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(88212,0,-6892.28,-1860.73,251.035,2.67035);

DELETE FROM `creature_text` WHERE `CreatureID`=47269 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=47299 AND `GroupID` IN (10,11);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47269,0,0,'Why you do that?  Why you kill?',14,0,100,15,0,0,47698,0,0,0,'Lunk - Lunk''s Task rewarded'),
(47299,10,0,'Lunk tired of all this killing!  Lunk quits!',14,0,100,0,0,0,47424,0,0,0,'Lunk - runs off'),
(47299,11,0,'Lunk going to find some real adventures!',14,0,100,22,0,0,47425,0,0,0,'Lunk - turns at the road');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=47269;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_runaway_lunk' WHERE `entry`=47299;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47269 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47269,0,0,0,'',20,0,100,0,27956,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lunk - On Quest Lunk''s Task Rewarded - Say 0');
