-- The Lost Isles, crash site: Trade Prince Gallywix 36403 on the beach (190050, area 4721, mask 14) (dossier L1 Legion-only
-- 14014 #2, hand-off L2 H-5 / legion-lint L1).
-- Legion today (verified): SmartAI 36403 id 0 UPDATE 30-60 s -> TALK group 0, target 0 (no invoker). Group 0 holds two lines;
-- line 1 (BroadcastText 36381) "...the meddling of $n back on Kezan..." then has no player and prints an empty name
-- (SmartScript.cpp:158-188: $n comes from a player target or the last invoker only).
-- Now: line 0 (36384, the camp speech) stays on the timer; line 1 moves to group 1 and is said to a goblin who walks up to him
-- (OOC_LOS, friendly units only, 20 yd, at most every 2 min; a player invoker fills $n). TDB 12.1 has only line 0 and no SAI;
-- the trigger of line 1 is ours. Idempotent: DELETE + INSERT on full keys.
DELETE FROM `creature_text` WHERE `CreatureID` = 36403 AND `BroadcastTextId` = 36381;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36403,1,0,'I can''t help but think that if it weren''t for the meddling of $n back on Kezan, we''d all be safe and sound in Azshara by now.',14,0,100,5,0,19590,36381,0,0,0,'Trade Prince Gallywix - to a player in sight');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36403 AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36403,0,1,0,'',10,0,100,0,1,20,120000,120000,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - OOC LOS friendly (player) - Yell Line 1 ($n) to the invoker');
-- Players only (OOC_LOS also fires for walking NPCs): CONDITION_TYPE_MASK 32, TYPEMASK_PLAYER 0x10, on the invoker.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` = 36403 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,36403,0,0,32,0,16,0,0,0,0,'','Trade Prince Gallywix - line 1 only for a player');
