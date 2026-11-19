-- Eastern Plaguelands, Fiona's Caravan: the light above a tower shows once the caravan has reached it (Crown Guard, Eastwall,
-- Northpass) or The Plaguewood Tower (27532) has been handed in, and is seen from afar.
--
--  * Before (Legion): the five Northwatch Tower Stalkers 41178 (above Crown Guard 88511, Eastwall 1404, Northpass 1405, the
--    Plaguewood Tower 97734 and Light's Shield 1403) had no addon at all, so none wore Tower Beam 77064 and no tower was ever lit.
--  * Sourced: "each time the caravan reaches a tower, a great orb of Light shines above it" (wiki, Fiona's Caravan); the
--    stalkers' template auras '82358 77064' and visibility type 5 (far) in TDB 12.1; Tower Beam 77064 is in 7.3.5 (a dummy
--    aura that carries the beam's visual); the zone-wide See Quest Invis 6-9 spells 85817, 85097, 85315, 84889 (AreaGroup 25 =
--    zone 139 in 7.3.5) and their Generic Quest Invisibility partners 82358, 85096, 78718, 84886 (types 14, 15, 16, 17).
--  * Ours (MoP's, user-tested): one type per tower so each light has its own window, and the windows: Crown Guard from Onward
--    27373 complete, Eastwall from Boys Will Be Boys 27455 rewarded (the caravan moves there then), Northpass from Nobody to
--    Blame but Myself 27489 complete, the Plaguewood Tower from 27532 rewarded; none ends. Light's Shield's stalker 1403 (a
--    fifth stalker Legion and TDB 12.1 have and MoP did not) shares Crown Guard's type 17: no zone-wide type is left for it,
--    so it is lit from Onward complete, one ride before the caravan gets there. The far sight: 250 yd (Legion's lowest
--    VisibilityDistance in use; the template makes the five stalkers active, Creature.cpp: five grids kept loaded).
--  * Also relied on by the staging (2026_11_21_00): 85315 (Northpass lit) closes the first window of the chapel pair.
--  * No other creature in or near the zone wears type 14, 15, 16 or 17, and nothing else gives these detections.

DELETE FROM `creature_addon` WHERE `guid` IN (88511,1404,1405,97734,1403);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(88511,0,0,0,1,0,'84886 77064'),   -- Crown Guard Tower, type 17
(1404,0,0,0,1,0,'85096 77064'),    -- Eastwall Tower, type 15
(1405,0,0,0,1,0,'78718 77064'),    -- Northpass Tower, type 16
(97734,0,0,0,1,0,'82358 77064'),   -- The Plaguewood Tower, type 14 (the TDB template's)
(1403,0,0,0,1,0,'84886 77064');    -- Light's Shield Tower, type 17 (with Crown Guard)

UPDATE `creature_template` SET `VisibilityDistance`=250 WHERE `entry`=41178;

DELETE FROM `spell_area` WHERE `spell` IN (84889,85097,85315,85817) AND `area`=139;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84889,139,27373,0,0,0,0,2,1,66,0),   -- Crown Guard and Light's Shield lights (See Quest Invis 9, type 17): Onward complete
(85097,139,27455,0,0,0,0,2,1,64,0),   -- Eastwall light (See Quest Invis 7, type 15): Boys Will Be Boys rewarded
(85315,139,27489,0,0,0,0,2,1,66,0),   -- Northpass light (See Quest Invis 8, type 16): Nobody to Blame but Myself complete
(85817,139,27532,0,0,0,0,2,1,64,0);   -- Plaguewood Tower light (See Quest Invis 6, type 14): The Plaguewood Tower rewarded
