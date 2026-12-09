-- Azshara: Fade to Black (24467). When Twilight Lord Katrana dies, Malicion swoops on the player closest to her, carries him
-- off and threatens him; Kalecgos flies in, yells "I don't think so, little wyrm." and kills Malicion with one breath; every
-- player near gets the Malicion kill; Kalecgos becomes Kalec, says "And so it is done." and takes the quest for two minutes.
-- The scene is npc_azshara_twilight_lord_katrana / npc_azshara_malicion in zone_azshara.cpp plus Kalecgos' SmartAI below.
-- Legion's own scene (removed here, read 2026-12-08): Katrana's death -> Malicion's line -> 5 s -> Kalecgos summoned 22 yd
-- away -> 1 s -> Frostfire Breath -> Malicion dies -> credit to players within 30 yd -> Kalecgos vanishes at once and unhides
-- a hidden Kalec spawn for everyone until its respawn. No grab, no lift-off, no Kalecgos line, no transform; Malicion faction
-- 36 and no vehicle; his line had "$N." and no broadcast text.
-- Not ported: DamageModifier 0 (no such column; the script never lets him swing) and spell_custom_attribute (no such table).
-- Locales: every line carries a broadcast text (client-localised); Legion's frFR row 36649/0/0 is keyed apart and stays.

-- 1. Malicion as TDB 12.1 = 4.4.2 = MoP: faction 2146, vehicle 571 (seat 6746), speed_walk 1.2. speed_run 2.5 and CIVILIAN
--    are MoP's (the script flies him). Kalecgos: faction 2110 (both TDBs; Legion 35), questgiver only (TDB npcflag 2).
UPDATE `creature_template` SET `faction` = 2146, `VehicleId` = 571, `speed_walk` = 1.2, `speed_run` = 2.5, `flags_extra` = `flags_extra` | 2,
  `AIName` = '', `ScriptName` = 'npc_azshara_malicion' WHERE `entry` = 36649;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_twilight_lord_katrana' WHERE `entry` = 36638;
UPDATE `creature_template` SET `faction` = 2110, `npcflag` = 2, `speed_run` = 2 WHERE `entry` = 36689;

-- 2. Removes Legion's scene rows: smart_scripts 36638/0/0-2, 36649/0/0-4 and 6, 3664900/9/0, 36689/0/0-4 (replaced by the
--    scripts and by MoP's Kalecgos rows below), and the hidden Kalec 35867 spawn 146769131 beside Malicion (aura 65050,
--    which only the removed row 36689/0/3 ever lifted; with the transform Kalecgos 36689 himself is the quest ender).
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND `entryorguid` IN (36638, 36649, 36689)) OR (`source_type` = 9 AND `entryorguid` = 3664900);
DELETE FROM `creature_addon` WHERE `guid` = 146769131;
-- and its guid SmartAI row (on reward of 24467, despawn 120 s), which would log a missing creature at every start
DELETE FROM `smart_scripts` WHERE `entryorguid` = -146769131 AND `source_type` = 0;
DELETE FROM `creature` WHERE `guid` = 146769131 AND `id` = 35867;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36689,0,0,1,54,0,100,0,0,0,0,0,0,53,1,36689,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - On Just Summoned - Waypoint Start'),
(36689,0,1,0,61,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Remove NpcFlag Questgiver'),
(36689,0,2,3,58,0,100,0,1,36689,0,0,0,66,0,0,0,0,0,0,19,36649,40,0,0,0,0,0,0,'Kalecgos - On Waypoint Ended - Face Malicion'),
(36689,0,3,0,61,0,100,0,0,0,0,0,0,1,0,2000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Say Line 0'),
(36689,0,4,5,52,0,100,0,0,36689,0,0,0,11,69841,0,0,0,0,0,19,36649,40,0,0,0,0,0,0,'Kalecgos - On Text 0 Over - Cast ''Frostfire Breath'' on Malicion'),
(36689,0,5,0,61,0,100,0,0,0,0,0,0,67,1,3000,3000,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Create Timed Event 1'),
(36689,0,6,7,59,0,100,0,1,0,0,0,0,11,69852,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - On Timed Event 1 - Cast ''Kalecgos to Kalec Transform'''),
(36689,0,7,8,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Say Line 1'),
(36689,0,8,9,61,0,100,0,0,0,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Add NpcFlag Questgiver'),
(36689,0,9,0,61,0,100,0,0,0,0,0,0,41,120000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Despawn after 2 min');

-- 3. Texts and paths.
DELETE FROM `creature_text` WHERE `CreatureID` IN (36649, 36689);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36649,0,0,'You may have saved Azuregos, $r, but your life ends here.',12,0,100,0,0,0,36897,0,0,0,'Malicion - to his captive'),
(36689,0,0,'I don''t think so, little wyrm.',14,0,100,0,0,0,36898,0,0,0,'Kalecgos - arrives'),
(36689,1,0,'And so it is done.',12,0,100,0,0,0,36906,0,0,0,'Kalecgos - as Kalec');
-- Kalecgos' path only (WP_START above); Malicion's flights are the script's own points.
DELETE FROM `waypoints` WHERE `entry` IN (36649, 36689);
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(36689,1,4761.24,-7334.37,128.923,'Kalecgos - before Malicion');

-- 4. The area credit and the flames' knock-back reach players only (TYPEMASK_PLAYER 16).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (69853, 69115);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69853,0,0,32,0,16,0,0,0,0,'','Malicion Kill Credit - players only'),
(13,1,69115,0,0,32,0,16,0,0,0,0,'','Flame Burst - the knock-back moves players only');

-- 5. Malicion can be fought now (faction 2146): he scales with the zone as Katrana does (creature_template_scaling 36638 10-60).
DELETE FROM `creature_template_scaling` WHERE `Entry` = 36649;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(36649,10,60,0,0,0);
