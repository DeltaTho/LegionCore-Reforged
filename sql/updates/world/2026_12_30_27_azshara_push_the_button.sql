-- Azshara (Legion port, scope C3), Push the Button! 14477: the Goblin Detonator and Gorek exist, and the press completes the quest.
-- MoP (2026_12_16_81), adapted. Legion (read 2026-12-08): no spawn of the detonator 196870 or of Gorek 36662, no
-- script, and the quest has neither an objective nor the event flag: it was complete the moment it was accepted and handed
-- back to Kroum with nothing done. Neither TDB spawns the two either; the positions are MoP's (the button on the box beside
-- Bombardier Captain Smooks, Wowhead 14477 2010-11-24 [+32]).
-- Not ported: MoP's 3 s reset list. Legion's GameObjectTemplate::GetAutoCloseTime() returns data2 = 3 undivided and
-- GameObject::Update resets the button after it (GameObject.cpp:702), so a pressed detonator is ready again by itself.

-- 1. The quest completes by its event (Player.cpp:19382-19387: a quest with this flag and no event objective needs
--    AreaExploredOrEventHappens; SmartScriptMgr.cpp:920 wants the flag for action 15).
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 2 WHERE `ID` = 14477;

-- 2. Spawns (zone and area as Smooks 36785, guid 250498).
DELETE FROM `gameobject` WHERE `guid` = 25961200;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25961200,196870,1,16,3137,1,1,'',2596.46,-4167.9,159.277,1.90241,0,0,0.814116,0.580703,300,255,1);
DELETE FROM `creature` WHERE `guid` = 147006000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`) VALUES
(147006000,36662,1,16,3137,1,1,'',2595.4,-4170.65,158.962,1.11701,300,0,0);
-- Gorek as both TDBs: IMMUNE_TO_NPC.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 512, `AIName` = 'SmartAI' WHERE `entry` = 36662;

-- 3. The button: the five explosion bunnies stacked on the southern tower (36654 at 2655 -4220, about 80 yd away; they
--    answer Data 1 1, file 2026_12_30_22; the nearest other 36654 is 250 yd off) go off, Gorek speaks, the presser gets
--    the quest and the camera shake. Only for a presser with the quest incomplete (MoP's own gate: data9 11721 cannot be read).
--    MoP drove three 34346 bunnies by guid instead; Legion has TDB's 36654 stack there, which MoP lacks.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 196870;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 196870 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(196870,1,0,1,70,0,100,0,2,0,0,0,0,45,1,1,0,0,0,0,11,36654,100,0,0,0,0,0,0,'Goblin Detonator - On GO State Changed (pressed) - Set Data 1 1 (tower bunnies within 100 yd)'),
(196870,1,1,2,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,19,36662,10,0,0,0,0,0,0,'Goblin Detonator - Linked - Set Data 0 1 (Gorek)'),
(196870,1,2,3,61,0,100,0,0,0,0,0,0,15,14477,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Detonator - Linked - Quest Credit ''Push the Button!'' (presser)'),
(196870,1,3,0,61,0,100,0,0,0,0,0,0,86,44762,2,7,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Detonator - Linked - Presser Casts ''Camera Shake - Med''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 196870 AND `SourceId` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,196870,1,0,9,0,14477,0,0,0,0,'','Goblin Detonator - detonates only for a presser with Push the Button! incomplete');

-- 4. Gorek's two lines (wiki notes; Wowhead 14477 2010-11-25 [+17]; 36612 is the second, the first has no bound broadcast row).
DELETE FROM `creature_text` WHERE `CreatureID` = 36662;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36662,0,0,'For the Horde!',12,0,100,0,0,0,0,0,0,0,'Gorek - after the Goblin Detonator (wiki Push the Button!)'),
(36662,1,0,'Don''t shoot! Let ''em burn!',12,0,100,0,0,0,36612,0,0,0,'Gorek - after the Goblin Detonator');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36662 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36662,0,0,0,38,0,100,0,0,1,0,0,0,1,0,3000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorek - On Data Set 0 1 - Say Line 0'),
(36662,0,1,0,52,0,100,0,0,36662,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gorek - On Text 0 Over - Say Line 1');
