-- Searing Gorge, Dig-Boss Dinwhisker 27964 turn-in: Jack Rockleg says "Let's see what this ember does... whaaaa?", and the Image of
-- Archduke Calcinder (88220, the quest's reward spell) appears over the campfire, burns, and yells its four lines to the player,
-- then fades (C++ npc_sg_calcinder_image, same commit).
-- Sourced: wiki 27964 "On complete", BT 47710 / 47690-47693, TDB spell_target_position 88220 (z 251.742), and Legion's own sniffed
-- line offsets (creature_text 47301 group 3: 2.0, 7.8, 13.0, 19.1 s after the image appears).
-- Ours: the fire visual 88221 on appearing, the fade 5 s after the last line (MoP 56e7c0c0).
-- Legion rows overwritten: spell_target_position 88220 z 250.638 -> 251.742; creature_template 47266 AIName '' -> SmartAI (no
-- creature_template_spell rows), 47301 ScriptName '' -> npc_sg_calcinder_image (was the generic AI, nothing to cast). New: texts
-- 47266 g0, 47301 g10-13 (Legion's group 0 holds three of the four lines under one key; group 3 is never played). Idempotent.

UPDATE `spell_target_position` SET `target_position_z`=251.742 WHERE `id`=88220;

DELETE FROM `creature_text` WHERE `CreatureID`=47266 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=47301 AND `GroupID` BETWEEN 10 AND 13;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47266,0,0,'Let''s see what this ember does... whaaaa?',12,0,100,0,0,0,47710,0,0,0,'Jack Rockleg - Dig-Boss Dinwhisker rewarded'),
(47301,10,0,'You dwarves are worthless!  You come to Ragnaros seeking ascendance, but you have nothing to offer!',14,0,100,0,0,0,47690,0,0,0,'Image of Archduke Calcinder - 1'),
(47301,11,0,'Nothing to offer, except your backs and your shovels.  So you will dig.',14,0,100,0,0,0,47691,0,0,0,'Image of Archduke Calcinder - 2'),
(47301,12,0,'Dig wide, dig deep.  Seek out the places of fire beneath the world.  My brothers and sisters yearn to be free.',14,0,100,0,0,0,47692,0,0,0,'Image of Archduke Calcinder - 3'),
(47301,13,0,'Succeed, and you may ascend after all.  Fail, and burn.',14,0,100,0,0,0,47693,0,0,0,'Image of Archduke Calcinder - 4');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=47266;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_calcinder_image' WHERE `entry`=47301;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47266 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47266,0,0,0,'',20,0,100,0,27964,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Jack Rockleg - On Quest Dig-Boss Dinwhisker Rewarded - Say 0');
