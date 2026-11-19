-- Eastern Plaguelands, Pamela's Doll (27384): a Ghost of the Past comes when a player nears or loots a doll part; Pamela thanks you.
--
-- Sourced (MoP research, dossiers\darrowshire.md F2, R7):
--  * Approach: wiki Notes ("Approaching any doll part will summon a Ghost of the Past"), comments 2013-12-19 [+5], 2014-08-21 [+1],
--    OLD 2007-09-23 [+7]; retail TDB 12.1 template 176117: displayId 327 (the invisible marker model) and Data2 (radius) 4.
--    Legion reads the radius as Data2 / 3 * 2 (GameObject.cpp), so the ghost comes within about 2.7 yd of a part.
--  * On loot as well (wiki patch 4.2.0, comments 2012-07-04, 2012-09-07): the parts' Data7 is this trap; 17132 has range 5, so the
--    chest finds it for a looter within 5 yd (GameObject::TriggeringLinkedGameObject).
--  * Ghost: Frost Armor 12556 in the addon and no XP (both TDBs "17327 12556", flags_extra 64); Frost Shock as TDB 12.1.
--  * Its line is Legion's own 7.x row (group 3, broadcast 111043 "Get away from there!"), said when it appears; MoP used the TDB's
--    6260 "LEAVE THIS PLACE!" on aggro.
--  * Pamela's two lines on the turn-in (both TDBs: SmartAI event 20 -> script 1092600, broadcast 6416, then 6417 3 s later); 6417 is
--    Legion's own group-3 row, reused.
-- Before (Legion): no trap stood at any part, so no ghost ever came; the trap template showed a rock (display 299) wherever it would
-- be spawned; a summoned ghost without AIName would run the core's AggressorAI (melee only, no line, no Frost Armor); Pamela said
-- nothing.
-- Kept from Legion: the six parts (= the retail TDB 12.1 layout) and their 120 s respawn; the ghost's loot rows (the doll parts,
-- 12887/12888 quest-gated, 12886 not; harmless); Pamela's group-3 row.
-- Ours: the traps' 300 s respawn (= the ghost's 5 minute summon); "attack the closest player" on appearing (a ghost that stands
-- next to a still player otherwise waits for movement). One ghost per part: spell_darrowshire_pamelas_doll_trap (C++).

-- the trap: retail's invisible model and radius
UPDATE `gameobject_template` SET `displayId`=327, `Data2`=4 WHERE `entry`=176117;

-- one trap on each of Legion's six doll parts (gameobject 38210-38215), same spot
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25943600 AND 25943605;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25943600,176117,0,139,2262,1,1,'',1420.38,-3659.88,82.0166,2.74016,0,0,0,1,300,100,1),
(25943601,176117,0,139,2262,1,1,'',1408.95,-3657.77,82.0193,5.74214,0,0,0,1,300,100,1),
(25943602,176117,0,139,2262,1,1,'',1411.16,-3657.82,77.694,4.67748,0,0,0,1,300,100,1),
(25943603,176117,0,139,2262,1,1,'',1405.48,-3716.77,78.1764,2.58308,0,0,0,1,300,100,1),
(25943604,176117,0,139,2262,1,1,'',1411.24,-3712.94,78.1772,1.62316,0,0,0,1,300,100,1),
(25943605,176117,0,139,2262,1,1,'',1470.4,-3721.01,80.5162,2.9845,0,0,0,1,300,100,1);

-- the ghost
DELETE FROM `creature_template_addon` WHERE `entry`=10940;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(10940,0,0,0,1,0,'17327 12556');
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64, `AIName`='SmartAI' WHERE `entry`=10940;
DELETE FROM `smart_scripts` WHERE `entryorguid`=10940 AND `source_type`=0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10940,0,0,1,'',54,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ghost of the Past - On Just Summoned - Say Line 3 (Legion 7.x line)'),
(10940,0,1,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,10,0,0,0,0,0,0,0,'Ghost of the Past - Linked - Attack Closest Player (ours)'),
(10940,0,2,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15089,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ghost of the Past - In Combat - Cast Frost Shock (TDB 12.1)');

-- Pamela's thanks
DELETE FROM `creature_text` WHERE `CreatureID`=10926 AND `GroupID`=14;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(10926,14,0,'Hurray!  My doll!',12,0,100,0,0,0,6416,0,0,0,'Pamela Redpath - Pamela''s Doll rewarded');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=10926;
DELETE FROM `smart_scripts` WHERE (`entryorguid`=10926 AND `source_type`=0 AND `id`=0) OR (`entryorguid`=1092600 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10926,0,0,0,'',20,0,100,0,27384,0,0,0,0,80,1092600,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pamela Redpath - On Quest Pamela''s Doll Rewarded - Run Script'),
(1092600,9,0,0,'',0,0,100,0,0,0,0,0,0,1,14,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Pamela Redpath - On Script - Say Line 14 (6416)'),
(1092600,9,1,0,'',0,0,100,0,3000,3000,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Pamela Redpath - On Script - Say Line 3 (6417, Legion''s row)');

DELETE FROM `spell_script_names` WHERE `spell_id`=17132;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (17132,'spell_darrowshire_pamelas_doll_trap');
