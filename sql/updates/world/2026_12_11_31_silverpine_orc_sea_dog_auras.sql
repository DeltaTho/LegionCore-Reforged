-- Silverpine Forest: the Orc Sea Dogs (44913, Sepulcher docks) no longer all carry the tankard, both Drunken Seadog variants and Sick.
-- UWOW's template addon gave all 20 spawns 42871 Cosmetic - Drink Tankard, 83829, 83831, 83832 (the three Drunken Seadog visuals)
-- and 83885 Sick. MoP's template has 83829 alone (TDB 4.4.2 and 12.1 agree: template 83829 only) and gives 12 spawns their own
-- creature_addon: 4 with 83829 + 42871 (guids 186914, 186917, 186918, 186919), 5 with 83831 and 3 with 83832. Each of the 12 is
-- matched to the Legion spawn at the same spot (0-2.0 yd). A guid addon replaces the whole template addon, so those rows hold exactly
-- MoP's auras; bytes2 1 is the template's sheath state, bytes1 0 keeps the current stand state. All five spells are dummy visual
-- auras (aura 4, no gameplay effect).
-- 83885 Sick is in neither MoP, TDB 4.4.2 nor TDB 12.1, no script, SmartAI or quest in src/ or sql/ reads it, and the Sea Dog
-- has no SmartAI: dropped.
UPDATE `creature_template_addon` SET `auras`='83829' WHERE `entry`=44913;
DELETE FROM `creature_addon` WHERE `guid` IN (129213,129214,129215,129216,129218,129219,129255,129259,129269,129271,129274,129277);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(129213,0,0,0,1,0,'83831'),
(129214,0,0,0,1,0,'83831'),
(129215,0,0,0,1,0,'83831'),
(129259,0,0,0,1,0,'83831'),
(129277,0,0,0,1,0,'83831'),
(129218,0,0,0,1,0,'83832'),
(129219,0,0,0,1,0,'83832'),
(129274,0,0,0,1,0,'83832'),
(129216,0,0,0,1,0,'83829 42871'),
(129255,0,0,0,1,0,'83829 42871'),
(129269,0,0,0,1,0,'83829 42871'),
(129271,0,0,0,1,0,'83829 42871');
