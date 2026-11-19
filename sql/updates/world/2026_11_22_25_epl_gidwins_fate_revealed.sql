-- Eastern Plaguelands, Gidwin's Fate Revealed (27526), the zone's finale: through the slaughterhouse door with the quest, the player
-- watches from a camera inside: Gidwin tied on the table, Baroness Anastari over him, the player's own double walking in with
-- Tarenar, the recruited party behind them, Tarenar's "Charge!", the Baroness's death and Gidwin's dance; then the quest completes.
-- Data for the C++ at_epl_gfr_slaughterhouse, npc_epl_gfr_gidwin (the scene's director), npc_epl_gfr_camera, npc_epl_gfr_actor,
-- spell_epl_gfr_mirror_image, player_epl_gfr_credit.
--
-- Legion before: the door (AreaTrigger 6300, 'SmartTrigger' + smart_scripts 6300/2 row 0) gave "Find Gidwin Goldbraids" (45940) to
-- whoever walked in, with no scene; the camera 45965 had no vehicle; no summon spell of the scene had a position (all would land on
-- the caster); every actor was faction 35, level 1, without lines; the camera and the double showed the GM Rocket Chicken (22903)
-- half the time.
-- Sourced (5.4.8 and 7.3.5 DB2, unchanged): the summon spells 85649-85663, 85680-85683, 85833 (SummonProperties 2993 personal, 3035
--   vehicle), Vehicle 1156 (seat 8645, CameraMode 70 "Eastern Plaguelands 4.x - GFR Event Camera"); the summon spots from TDB 4.4.2
--   spell_target_position (85657 / 85658 / 85659 / 85833 sniffed in 7.3.5 build 25950; the rest from the 4.x data); factions and
--   levels of TDB 4.4.2 (2244 the party and the double, 2245 the Baroness, hostile both ways; 474 Beezil; 35 George and the
--   ghosts); the six lines (broadcast texts 46064-46069: says, Tarenar's "Charge!" a yell, which bystanders saw).
-- Ours (as MoP 3c9889ff): the facings (the TDBs have none: those of mop_world), 85656 Vex'tul (Live)'s spot (no source: Argus's
--   entry), NO_XP_AT_KILL on the actors, the camera's and double's model (invisible only).
-- Replaces Legion's areatrigger_scripts 6300 'SmartTrigger' and smart_scripts (6300,2,0) (the instant credit) by
--   at_epl_gfr_slaughterhouse. Overwrites creature_template 45955-45965 / 45978 / 46043: faction, minlevel/maxlevel, flags_extra,
--   AIName, ScriptName, VehicleId (45965: 0 -> 1156); creature_template_wdb Displayid2 22903 -> 0 on 45965 and 45978.

-- Where each actor appears
DELETE FROM `spell_target_position` WHERE `id` IN (85649,85650,85651,85652,85653,85655,85656,85657,85658,85659,85663,85680,85833);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(85649,0,3008.63,-3434.42,151.157,2.85679),    -- Gidwin, on the table
(85650,0,3006.69,-3429.41,149.709,5.01269),    -- Baroness Anastari
(85651,0,3009.84,-3457,152.238,2.0164),        -- Tarenar (entry spot 1)
(85652,0,3009.84,-3457,152.238,2.0164),        -- Fiona
(85653,0,3009.84,-3457,152.238,2.0164),        -- Rimblat
(85655,0,2993.03,-3453.21,152.206,0.692997),   -- Argus (entry spot 2)
(85656,0,2993.03,-3453.21,152.206,0.692997),   -- Vex'tul (Live): no source, Argus's entry (ours)
(85657,0,3007.52,-3426.23,152.624,5.01269),    -- Lord Raymond George (7.3.5 sniff)
(85658,0,3011.12,-3427.91,152.381,5.01269),    -- Vex'tul (Dead) (7.3.5 sniff)
(85659,0,3000.76,-3422.93,149.809,5.01269),    -- Pamela Redpath (7.3.5 sniff)
(85663,0,3003.78,-3443.88,152.644,1.3818),     -- the camera, at the entry, looking into the chamber
(85680,0,2993.03,-3453.21,152.206,0.692997),   -- the player's double
(85833,0,2993.03,-3453.21,152.206,0.692997);   -- Beezil (7.3.5 sniff)

-- The camera is a vehicle (one seat, CameraMode 70)
UPDATE `creature_template` SET `VehicleId`=1156 WHERE `entry`=45965;

-- The camera and the double show only the invisible model (the GM Rocket Chicken 22903 was picked for half of them)
UPDATE `creature_template_wdb` SET `Displayid2`=0 WHERE `Entry` IN (45965,45978) AND `Displayid2`=22903;

-- Factions and levels (TDB 4.4.2; 45960's 1725 and 80-84 become the TDB's 2244 and 60)
UPDATE `creature_template` SET `faction`=2244 WHERE `entry` IN (45955,45957,45958,45959,45960,45963,45978);
UPDATE `creature_template` SET `faction`=2245 WHERE `entry`=45956;
UPDATE `creature_template` SET `faction`=474 WHERE `entry`=46043;
UPDATE `creature_template` SET `minlevel`=45, `maxlevel`=45 WHERE `entry` IN (45955,45959);
UPDATE `creature_template` SET `minlevel`=46, `maxlevel`=46 WHERE `entry`=45957;
UPDATE `creature_template` SET `minlevel`=51, `maxlevel`=51 WHERE `entry`=45956;
UPDATE `creature_template` SET `minlevel`=60, `maxlevel`=60 WHERE `entry`=45960;
UPDATE `creature_template` SET `minlevel`=61, `maxlevel`=61 WHERE `entry`=45958;
UPDATE `creature_template` SET `minlevel`=43, `maxlevel`=43 WHERE `entry` IN (45962,45963);
UPDATE `creature_template` SET `minlevel`=42, `maxlevel`=42 WHERE `entry`=45964;
UPDATE `creature_template` SET `minlevel`=40, `maxlevel`=40 WHERE `entry`=45978;
UPDATE `creature_template` SET `minlevel`=44, `maxlevel`=44 WHERE `entry`=46043;

-- Nobody's kill: the Baroness dies by the script, and no actor gives experience
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64 WHERE `entry` IN (45955,45956,45957,45958,45959,45960,45961,45962,45963,45964,45978,46043);

-- Scripts
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_gfr_camera' WHERE `entry`=45965;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_gfr_gidwin' WHERE `entry`=45955;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_gfr_actor' WHERE `entry` IN (45956,45957,45958,45959,45960,45961,45962,45963,45964,45978,46043);
DELETE FROM `smart_scripts` WHERE `entryorguid`=6300 AND `source_type`=2;
DELETE FROM `areatrigger_scripts` WHERE `entry`=6300;
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES
(6300,'at_epl_gfr_slaughterhouse');

-- The double's looks and weapons: 85682's three effects take a nearby Your Doppelganger (the script picks the caster's own)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=85682;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,85682,0,0,31,0,3,45978,0,0,0,'','GFR: Mirror Image Aura - Your Doppelganger');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (85682,85683);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85682,'spell_epl_gfr_mirror_image');

-- The lines (frFR comes with the broadcast texts)
DELETE FROM `creature_text` WHERE `CreatureID` IN (45955,45956,45957,45958);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(45955,0,0,'You''ll never get away with this, you ugly, stinkin'' witch!',12,0,100,0,0,0,46064,0,0,0,'Gidwin Goldbraids (GFR) - tied on the table'),
(45956,0,0,'Oh really?  What exactly will you do, dwarf?  There''s nobody to save you here.',12,0,100,0,0,0,46065,0,0,0,'Baroness Anastari (GFR) - to Gidwin'),
(45956,1,0,'Just the two of you?  You''ll never stand a chance.',12,0,100,0,0,0,46067,0,0,0,'Baroness Anastari (GFR) - to Tarenar and the player'),
(45957,0,0,'You''re wrong, banshee.  We''ve come to take Gidwin back.',12,0,100,0,0,0,46066,0,0,0,'Tarenar Sunstrike (GFR) - walks in'),
(45957,1,0,'Charge!',14,0,100,0,0,0,46069,0,0,0,'Tarenar Sunstrike (GFR) - the attack'),
(45958,0,0,'I beg to differ.',12,0,100,0,0,0,46068,0,0,0,'Argus Highbeacon (GFR) - the party walks in');
