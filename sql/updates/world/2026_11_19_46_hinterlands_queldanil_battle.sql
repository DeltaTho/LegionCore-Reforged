-- The Hinterlands, Quel'Danil Lodge: once Quel'Danil Lodge (27725) is handed in to Anchorite Traska ("<Screams and the clash of metal
-- break out to the south.> By the light... they are here!"), the player sees Highvale Swiftblades and Vindicators fighting Deathstalker
-- Invaders all around the lodge; before that the lodge is quiet. In Defense of Quel'Danil (27625, after 27725) has 39 Invaders on
-- one-minute respawns to kill instead of 13 on five minutes.
-- Legion before: 13 Deathstalker Invaders 43541 (guids 260848-260860, 300 s, unphased, faction 1801) stood around the lodge for every
-- player, Horde included, from the start; no Highvale Swiftblade 43539 or Vindicator 43540 was spawned (both templates carry 7.3.5
-- scaling rows, VerifiedBuild 25996, so retail 7.3.5 had them); 43539/43540 had no AI rows and no equipment.
-- Sourced: warcraft.wiki.gg (Quel'Danil Lodge): "Completing the quest phases in melee fights between Highvale Vindicators and
-- Swiftblades and Deathstalker Invaders"; Wowhead comments (26532: "You pick up two quests there, get phased"; 27625: "the re-spawn is so
-- fast that you have effectively no wait"); Phase 294 "Quel'Danil Battle" (7.3.5 Phase DB2, flags 4; no spell or definition grants
-- it); spots: Wowhead MoP Classic map pins of 43539/43540/43541 as MoP f307891c placed them (one spawn per pin, a Highvale and an
-- Invader on a shared pin 2.4 yd apart facing each other, z from the map); equipment and abilities (Expose Armor 60842, Crusader Strike
-- 14517, unchanged in 7.3.5) from both TDBs. No TDB spawns any of the three entries (unsniffed).
-- Ours: phase 294 (Legion phasing: phase_definitions zone 47 entry 30, phasemask 0 = no server mask change, phaseId 294, flags 16
-- as Legion's rows) for every player of the zone who has 27725 rewarded (condition source 23 QUESTREWARDED), or who holds 27625
-- unfinished (else-group 1, QUESTTAKEN: a character that took In Defense of Quel'Danil before it required Quel'Danil Lodge still sees
-- the Invaders it must kill); Legion's 13 Invaders kept on their spots and moved into the phase; MoP's Invader pins within 12 yd of a
-- Legion Invader left out (4); 60 s respawn as MoP. Also left out (ours): the two Invader pins 19-20 yd from a quest giver (31.0 47.6
-- by Gilda Cloudcaller, 32.4 43.2 by Anchorite Traska), which would pull every player handing in or picking up quests there, and the
-- Swiftblade and Vindicator pins on the lakeside deck (30.4 47.2 / 30.4 46.8), which may not connect to the fighting ground; no
-- sniff spawns any of these entries, so nothing sources those exact spots. No source says when the battle ends: it never does here
-- (as on MoP), so after In Defense of Quel'Danil is handed in the fight and its one-minute respawns go on around the lodge.
-- Legion phase rules (WorldObject::InSamePhaseId): a player without phase 294 does not see these creatures; phased creatures do not see
-- unphased ones, so the Highvale Sentries 46478, Traska and Gilda (unphased) stay out of the fight; a player with 294 still sees every
-- unphased creature. MoP's flags_extra 0x400000 on 43541 is NOT carried over: in Legion it is EVENT_LOOT (item level on kill); Legion
-- gives kill credit and loot for any player damage already.
-- Overwrites creature 260848-260860 (43541) PhaseId '' -> '294' and spawntimesecs 300 -> 60; AIName '' -> SmartAI on 43539/43540;
-- inserts phase_definitions (47,30), its two conditions, 64 creature rows in 146961400-146961467 (28 Swiftblades, 10 Vindicators, 26 Invaders), equipment 43539/43540, smart_scripts
-- 43539/43540 id 0 (none existed).
DELETE FROM `phase_definitions` WHERE `zoneId` = 47 AND `entry` = 30;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(47,30,0,'294',0,0,0,16,'The Hinterlands - phase 294 (Quel''Danil Battle) once Quel''Danil Lodge is rewarded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 47 AND `SourceEntry` = 30;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,47,30,0,0,8,0,27725,0,0,0,0,'','The Hinterlands - Quel''Danil Battle once Quel''Danil Lodge is rewarded'),
(23,47,30,0,1,9,0,27625,0,0,0,0,'','The Hinterlands - Quel''Danil Battle while In Defense of Quel''Danil is in the log (taken before it needed Quel''Danil Lodge)');
UPDATE `creature` SET `PhaseId` = '294', `spawntimesecs` = 60 WHERE `id` = 43541 AND `guid` BETWEEN 260848 AND 260860;
DELETE FROM `creature` WHERE `guid` BETWEEN 146961400 AND 146961467;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`,`AiID`,`MovementID`,`MeleeID`,`isActive`,`skipClone`,`personal_size`,`isTeemingSpawn`,`unit_flags3`) VALUES
(146961400,43541,0,47,350,1,1,'294',0,1,305.334,-2668.400,114.778,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 28.4 45.2
(146961401,43541,0,47,350,1,1,'294',0,1,295.067,-2668.400,116.777,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 28.4 45.6
(146961402,43541,0,47,350,1,1,'294',0,1,274.534,-2676.100,119.584,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 28.6 46.4
(146961403,43541,0,47,350,1,1,'294',0,1,224.400,-2706.900,119.677,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 29.4 48.4
(146961404,43541,0,47,350,1,1,'294',0,1,193.600,-2706.900,114.689,4.1244,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 29.4 49.6
(146961405,43541,0,47,350,1,1,'294',0,1,147.400,-2714.600,114.823,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 29.6 51.4
(146961406,43541,0,47,350,1,1,'294',0,1,352.734,-2730.000,118.383,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 30.0 43.4
(146961407,43541,0,47,350,1,1,'294',0,1,203.867,-2753.100,121.091,0.9828,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 30.6 49.2
(146961409,43541,0,47,350,1,1,'294',0,1,347.600,-2776.200,117.206,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.2 43.6
(146961410,43541,0,47,350,1,1,'294',0,1,357.867,-2783.900,120.069,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.4 43.2
(146961411,43541,0,47,350,1,1,'294',0,1,250.067,-2783.900,123.421,5.1846,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.4 47.4
(146961412,43541,0,47,350,1,1,'294',0,1,147.400,-2791.600,112.039,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.6 51.4
(146961413,43541,0,47,350,1,1,'294',0,1,275.734,-2799.300,120.990,5.3004,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.8 46.4
(146961414,43541,0,47,350,1,1,'294',0,1,260.334,-2799.300,123.421,2.0431,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.8 47.0
(146961415,43541,0,47,350,1,1,'294',0,1,224.400,-2799.300,121.535,1.8925,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.8 48.4
(146961416,43541,0,47,350,1,1,'294',0,1,193.600,-2799.300,117.426,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 31.8 49.6
(146961417,43541,0,47,350,1,1,'294',0,1,202.667,-2807.000,117.601,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 32.0 49.2
(146961418,43541,0,47,350,1,1,'294',0,1,142.267,-2807.000,107.231,5.3004,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 32.0 51.6
(146961420,43541,0,47,350,1,1,'294',0,1,347.600,-2822.400,120.363,2.1588,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 32.4 43.6
(146961421,43541,0,47,350,1,1,'294',0,1,352.734,-2837.800,119.167,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 32.8 43.4
(146961422,43541,0,47,350,1,1,'294',0,1,316.800,-2845.500,115.423,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 33.0 44.8
(146961423,43541,0,47,350,1,1,'294',0,1,183.333,-2845.500,105.241,5.5791,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 33.0 50.0
(146961424,43541,0,47,350,1,1,'294',0,1,265.467,-2853.200,111.901,4.1244,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 33.2 46.8
(146961425,43541,0,47,350,1,1,'294',0,1,228.934,-2861.939,110.288,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 33.4 48.2
(146961426,43541,0,47,350,1,1,'294',0,1,188.467,-2876.300,103.144,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 33.8 49.8
(146961427,43541,0,47,350,1,1,'294',0,1,315.600,-2884.000,114.533,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Deathstalker Invader, pin 34.0 44.8
(146961428,43539,0,47,350,1,1,'294',0,1,307.734,-2668.400,114.260,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 28.4 45.2
(146961429,43539,0,47,350,1,1,'294',0,1,276.934,-2676.100,119.417,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 28.6 46.4
(146961430,43539,0,47,350,1,1,'294',0,1,265.467,-2676.100,119.590,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 28.6 46.8
(146961431,43539,0,47,350,1,1,'294',0,1,203.867,-2691.500,119.553,4.1244,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 29.0 49.2
(146961432,43539,0,47,350,1,1,'294',0,1,229.534,-2699.200,117.907,4.1243,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 29.2 48.2
(146961433,43539,0,47,350,1,1,'294',0,1,224.400,-2714.600,120.938,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 29.6 48.4
(146961434,43539,0,47,350,1,1,'294',0,1,188.467,-2714.600,114.956,0.9828,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 29.6 49.8
(146961435,43539,0,47,350,1,1,'294',0,1,352.734,-2737.700,118.470,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 30.2 43.4
(146961436,43539,0,47,350,1,1,'294',0,1,214.134,-2737.700,123.421,4.1244,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 30.2 48.8
(146961438,43539,0,47,350,1,1,'294',0,1,234.667,-2768.500,123.419,0.0000,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 31.0 48.0
(146961439,43539,0,47,350,1,1,'294',0,1,347.600,-2783.900,118.737,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 31.4 43.6
(146961440,43539,0,47,350,1,1,'294',0,1,219.267,-2783.900,123.405,5.0341,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 31.4 48.6
(146961441,43539,0,47,350,1,1,'294',0,1,256.400,-2791.600,123.421,5.1847,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 31.6 47.2
(146961442,43539,0,47,350,1,1,'294',0,1,203.867,-2791.600,120.649,3.7851,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 31.6 49.2
(146961443,43539,0,47,350,1,1,'294',0,1,280.867,-2807.000,121.302,2.1588,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 32.0 46.2
(146961444,43539,0,47,350,1,1,'294',0,1,193.600,-2807.000,116.589,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 32.0 49.6
(146961445,43539,0,47,350,1,1,'294',0,1,352.734,-2814.700,120.708,5.3004,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 32.2 43.4
(146961446,43539,0,47,350,1,1,'294',0,1,342.467,-2814.700,120.947,5.3004,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 32.2 43.8
(146961447,43539,0,47,350,1,1,'294',0,1,147.400,-2814.700,106.760,2.1588,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 32.2 51.4
(146961448,43539,0,47,350,1,1,'294',0,1,378.400,-2853.200,119.792,2.6012,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.2 42.4
(146961449,43539,0,47,350,1,1,'294',0,1,286.000,-2853.200,113.841,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.2 46.0
(146961450,43539,0,47,350,1,1,'294',0,1,194.800,-2853.200,105.613,2.5503,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.2 49.6
(146961451,43539,0,47,350,1,1,'294',0,1,260.334,-2860.900,112.427,0.9828,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.4 47.0
(146961452,43539,0,47,350,1,1,'294',0,1,230.734,-2860.900,110.388,3.6651,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.4 48.2
(146961453,43539,0,47,350,1,1,'294',0,1,147.400,-2860.900,113.768,0.4049,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.4 51.4
(146961454,43539,0,47,350,1,1,'294',0,1,357.867,-2876.300,118.010,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.8 43.2
(146961455,43539,0,47,350,1,1,'294',0,1,225.600,-2876.300,109.365,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 33.8 48.4
(146961456,43539,0,47,350,1,1,'294',0,1,318.000,-2884.000,114.454,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Swiftblade, pin 34.0 44.8
(146961457,43540,0,47,350,1,1,'294',0,1,297.467,-2668.400,116.205,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 28.4 45.6
(146961458,43540,0,47,350,1,1,'294',0,1,224.400,-2699.200,117.494,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 29.2 48.4
(146961460,43540,0,47,350,1,1,'294',0,1,224.400,-2745.400,123.421,3.5004,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 30.4 48.4
(146961461,43540,0,47,350,1,1,'294',0,1,254.000,-2791.600,123.421,2.0430,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 31.6 47.2
(146961462,43540,0,47,350,1,1,'294',0,1,205.067,-2807.000,117.784,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 32.0 49.2
(146961463,43540,0,47,350,1,1,'294',0,1,234.667,-2822.400,114.364,1.9890,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 32.4 48.0
(146961464,43540,0,47,350,1,1,'294',0,1,291.134,-2845.500,115.204,3.1416,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 33.0 45.8
(146961465,43540,0,47,350,1,1,'294',0,1,192.400,-2853.200,104.905,2.4375,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 33.2 49.6
(146961466,43540,0,47,350,1,1,'294',0,1,228.934,-2859.861,110.307,4.7124,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0), -- Highvale Vindicator, pin 33.4 48.2
(146961467,43540,0,47,350,1,1,'294',0,1,188.467,-2884.000,104.214,1.5708,60,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0); -- Highvale Vindicator, pin 34.0 49.8
DELETE FROM `creature_equip_template` WHERE `CreatureID` IN (43539,43540) AND `ID` = 1;
INSERT INTO `creature_equip_template` (`CreatureID`,`ID`,`ItemID1`,`ItemID2`,`ItemID3`,`ItemID4`,`ItemID5`,`ItemID6`) VALUES
(43539,1,34288,0,34288,0,0,0),
(43540,1,28488,0,0,0,0,0);
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (43539,43540);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43539,43540) AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43539,0,0,0,'',0,0,100,0,3000,4500,18000,20000,0,11,60842,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highvale Swiftblade - In Combat - Cast ''Expose Armor'''),
(43540,0,0,0,'',0,0,100,0,2000,4000,10000,10500,0,11,14517,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Highvale Vindicator - In Combat - Cast ''Crusader Strike''');
