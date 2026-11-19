-- Western Plaguelands, The Depravity of the Forsaken (27205, Alliance): on accept the player sees what Thassarian is looking at -
-- Aradne and a val'kyr raising the dead over the town - from the scene's camera, and Thassarian whispers "Is that a.. a val'kyr?".
-- The quest has no objective and is complete on accept; the scene is display only and the hand-in never waits for it.
-- Legion before: nothing was shown (no row for this quest on Thassarian 44453 or its scene spells).
-- Sourced (5.4.8 and 7.3.5 DB2, unchanged): 84483 Summon Camera 45245 (SummonProperties 161: vehicle), 84484 Summon Aradne 45246 and
-- 84503 Summon Val'kyr 2 45252 (2993: personal), 84525 Force Phase (phase 272 on the camera's passenger), 84532 Aradne Lightning;
-- Vehicle 1092, the only vehicle whose seats (8486, 8493) use CameraMode 51/52 "Western Plaguelands 4.x - Depravity 1/2"; the summon
-- spots (TDB 4.4.2 spell_target_position, sniffed, VerifiedBuild 25928); broadcast_text 45495 and its frFR (hotfixes_legion).
-- Ours (as MoP 9d69883b): the orientations, the camera's vehicle id (45245 has none in either TDB or in Legion), the speaker of 45495
-- (the camp Thassarian, whispered), the timing (npc_wpl_depravity_camera), the accept row on Thassarian (data: smart_scripts 44453
-- row 3, beside Legion's row 1 and scope A's row 2), far visibility for the two actors (211 yd from the camera; VisibilityDistance
-- replaces MoP's object_visibility), the camera's model (the GM-view Rocket Chicken 22903 beside the invisible model 11686).
-- Overwrites creature_template 45245 VehicleId 0 -> 1092 and ScriptName '' -> 'npc_wpl_depravity_camera', 45246 / 45252 ScriptName
-- '' -> 'npc_wpl_depravity_actor' and VisibilityDistance -> 250 (no AIName on the three: generic AI before, never summoned by
-- anything); creature_template_wdb 45245 Displayid2 22903 -> 0. Inserts spell_target_position x3, conditions 13 on 84532,
-- spell_script_names 84525, creature_text 44453 group 11 (+ frFR), smart_scripts 44453 row 3. Removes nothing.
UPDATE `creature_template` SET `VehicleId`=1092, `AIName`='', `ScriptName`='npc_wpl_depravity_camera' WHERE `entry`=45245;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_wpl_depravity_actor', `VisibilityDistance`=250 WHERE `entry` IN (45246,45252);
UPDATE `creature_template_wdb` SET `Displayid2`=0 WHERE `Entry`=45245 AND `Displayid2`=22903;

DELETE FROM `spell_target_position` WHERE `id` IN (84483,84484,84503);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(84483,0,1373.79,-1291.94,58,4.694),
(84484,0,1371.83,-1497.85,105.349,1.561),
(84503,0,1371.83,-1497.85,105.349,1.561);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=84532;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,84532,0,0,31,0,3,45252,0,0,0,'','The Depravity of the Forsaken: Aradne Lightning - target the scene''s Val''kyr');

DELETE FROM `spell_script_names` WHERE `spell_id`=84525 AND `ScriptName`='spell_wpl_depravity_force_phase';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (84525,'spell_wpl_depravity_force_phase');

-- Thassarian's accept: the player summons the scene's camera, which seats him (Legion has rows 1 and 3 is free; scope A uses 2)
DELETE FROM `smart_scripts` WHERE `entryorguid`=44453 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44453,0,3,0,'',19,0,100,0,27205,0,0,0,0,85,84483,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thassarian - On The Depravity of the Forsaken accepted - Invoker casts Summon Camera');

-- Thassarian's line in the scene (group 11: Legion uses 0 and 3, scope A 1 and 4-10)
DELETE FROM `creature_text` WHERE `CreatureID`=44453 AND `GroupID`=11;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(44453,11,0,'Is that a.. a val''kyr?',15,0,100,0,0,0,45495,0,0,0,'Thassarian - The Depravity of the Forsaken, whispered to the player in the scene');
DELETE FROM `creature_text_locale` WHERE `CreatureID`=44453 AND `GroupID`=11;
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(44453,11,0,'frFR','Est-ce que c’est… une val’kyr ?');
