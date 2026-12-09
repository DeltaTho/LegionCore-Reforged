-- Azshara: Xylem's three trial portals stand on one spot at the summit, each seen only after touching its stone, and lead
-- to their platforms; the fire and shadow platforms have a portal back (14300, 24478, 24479)
-- Sources and what is ours: internal notes B2-xylems-four-trials.md, internal notes S-B2a.md

-- 1. Templates back to the retail values (TDB 12.1 = 5.4.8): the stones and Grim Intention are spellcasters (22), the hubs generic (5).
--    UWOW had made them goobers (10) whose event id is their own entry (no event_scripts row) and whose spell sits in Data10.
UPDATE `gameobject_template` SET `type` = 22, `Data0` = 68696, `Data2` = 0, `Data10` = 0 WHERE `entry` = 196459 AND `type` = 10;
UPDATE `gameobject_template` SET `type` = 22, `Data0` = 68695, `Data2` = 0, `Data10` = 0 WHERE `entry` = 196460 AND `type` = 10;
UPDATE `gameobject_template` SET `type` = 22, `Data0` = 68694, `Data2` = 0, `Data10` = 0 WHERE `entry` = 196461 AND `type` = 10;
UPDATE `gameobject_template` SET `type` = 22, `Data0` = 68699, `Data2` = 0, `Data3` = 1, `Data10` = 0 WHERE `entry` = 195364 AND `type` = 10;
UPDATE `gameobject_template` SET `type` = 5, `Data2` = 0, `Data3` = 1 WHERE `entry` IN (196406,196409,196410) AND `type` = 10;
UPDATE `gameobject_template` SET `ScriptName` = 'go_azshara_trial_portal' WHERE `entry` IN (195364,195678,195680);

-- 2. The fire and frost portals and the two return portals were never spawned (MoP's sniffed rows). Grim Intention moves onto the same spot.
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960500 AND 25960500;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960500,195678,1,16,4801,1,1,'',4937.4,-6471.51,161.632,6.24828,0,0,-0.0174522,0.999848,300,255,1) /* MoP 183687 */;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960501 AND 25960501;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960501,195680,1,16,4801,1,1,'',4937.36,-6471.45,161.632,4.97419,0,0,-0.608761,0.793354,300,255,1) /* MoP 183685 */;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960502 AND 25960502;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960502,195681,1,16,4799,1,1,'',4521.21,-5184.36,304.471,4.88692,0,0,-0.642787,0.766045,300,255,1) /* MoP 183657 */;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960503 AND 25960503;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960503,195681,1,16,4800,1,1,'',4401.81,-5092.03,336.372,3.31614,0,0,-0.996194,0.087165,300,255,1) /* MoP 183658 */;
UPDATE `gameobject` SET `position_x` = 4937.39, `position_y` = -6471.46, `position_z` = 161.635, `orientation` = 3.94445, `rotation2` = -0.920505, `rotation3` = 0.390732 WHERE `guid` = 665941 AND `id` = 195364;
-- The three portal stones: UWOW's hand-placed rows (animprogress 0) stand in the reverse order 0.5 yd apart; the sniffed
-- layout (MoP's rows, animprogress 255) has them 1.9 yd apart, each on its glow (the Arcane Credit Bunnies of file 51).
UPDATE `gameobject` SET `position_x` = 4942.45, `position_y` = -6463.67, `position_z` = 160.841, `orientation` = 1.90241, `rotation0` = 0, `rotation1` = 0, `rotation2` = 0.814116, `rotation3` = 0.580703, `animprogress` = 255 WHERE `guid` = 665730 AND `id` = 196459;
UPDATE `gameobject` SET `position_x` = 4941.92, `position_y` = -6465.56, `position_z` = 160.801, `orientation` = 1.90241, `rotation0` = 0, `rotation1` = 0, `rotation2` = 0.814116, `rotation3` = 0.580703, `animprogress` = 255 WHERE `guid` = 665731 AND `id` = 196460;
UPDATE `gameobject` SET `position_x` = 4941.33, `position_y` = -6467.36, `position_z` = 160.844, `orientation` = 1.90241, `rotation0` = 0, `rotation1` = 0, `rotation2` = 0.814116, `rotation3` = 0.580703, `animprogress` = 255 WHERE `guid` = 665733 AND `id` = 196461;

-- 3. Destinations (ours, as on MoP: no source has them). Without a row Spell.cpp:1252 lands the player on himself.
DELETE FROM `spell_target_position` WHERE `id` IN (68697,68698,68699,66827);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68697,1,4603.5,-6794.5,213.3,0.80),
(68698,1,4520.5,-5191.0,304.4,4.70),
(68699,1,4397.5,-5090.0,335.8,3.30),
(66827,1,4936.0,-6463.0,160.9,1.60);

-- 4. Scripts: a new stone drops the other two detections; 68653 on arrival starts the Image's instructions (frost, shadow).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (68694,68695,68696) AND `ScriptName` IN ('spell_azshara_see_trial_portal');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68694,'spell_azshara_see_trial_portal'),
(68695,'spell_azshara_see_trial_portal'),
(68696,'spell_azshara_see_trial_portal');
DELETE FROM `spell_area` WHERE `spell` = 68653 AND `area` IN (5333,4800);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(68653,5333,0,0,0,0,0,0,2,1,0,0),
(68653,4800,0,0,0,0,0,0,2,1,0,0);

-- 5. The three trials follow Watch Your Step (its reward text: "Now, more. More trials!"); they are offered together.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14296 WHERE `ID` IN (14300,24478,24479) AND `PrevQuestID` = 0;

-- 6. Xylem's Images, Zoey and Darwin: unit_flags as TDB 12.1 (immune to NPC; the two apprentices to PC as well); the Images scale with the zone.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 512 WHERE `entry` IN (36334,36335,36336,36337,36361);
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` IN (36365,36368);
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~512 WHERE `entry` = 36364;
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (36334,36335,36336,36337,36361);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(36334,10,60,0,0,0),
(36335,10,60,0,0,0),
(36336,10,60,0,0,0),
(36337,10,60,0,0,0),
(36361,10,60,0,0,0);
