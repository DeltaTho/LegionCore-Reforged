-- Azshara: 24479 The Trial of Shadow. The altar starts the trial; shadows fly from the player to the portals, where Weeping Souls
-- appear and chase him alone; a soul lured onto a Shadow Rune dies and gives Shadow Bait, a soul's strike takes one, twenty
-- stacks complete it and end the shadows. Ported from MoP 5.4.8; the C++ is in zone_azshara.cpp (block
-- S-B2b); the hotfixes update 2026_12_29_55 restores Soul Consumption's 7.3.5 targets. Replaces UWOW's shortcut (25 souls from
-- a list, a helper bunny on every rune, the quest credit at the first soul) and its hand-placed runes.
-- 1. UWOW's shortcut goes: the altar as a gossip object, the Image summoning 25 souls from a list, a helper bunny on every rune that killed a passing soul and gave the quest credit at the first one.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 201597 AND `source_type` = 1 AND `id` = 0;
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 201597 AND `OptionID` = 0;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 201597 AND `OptionID` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36337 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3633700 AND `source_type` = 9 AND `id` BETWEEN 0 AND 24;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35913 AND `source_type` = 0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 734363 AND `source_type` = 0 AND `id` IN (0,1,2);
-- 31 'q24479 bunny' helpers on the runes
DELETE FROM `creature_addon` WHERE `guid` IN (146771356,146771357,146771358,146771359,146771360,146771361,146771362,146771363,146771364,146771365,146771366,146771367,146771368,146771369,146771370,146771371,146771372,146771373,146771374,146771375,146771376,146771377,146771378,146771379,146771380,146771381,146771382,146771383,146771384,146771385,146771386);
DELETE FROM `creature` WHERE `id` = 734363 AND `guid` IN (146771356,146771357,146771358,146771359,146771360,146771361,146771362,146771363,146771364,146771365,146771366,146771367,146771368,146771369,146771370,146771371,146771372,146771373,146771374,146771375,146771376,146771377,146771378,146771379,146771380,146771381,146771382,146771383,146771384,146771385,146771386);

-- 2. Templates back to retail (TDB 12.1 = 5.4.8): the altar casts 69872; the rune holds Soul Consumption, size 1.5. Radius 0 (MoP): an unowned trap fires for players only (GameObject.cpp:645), so the soul's script sets the rune off.
UPDATE `gameobject_template` SET `type` = 22, `Data0` = 69872, `Data3` = 0, `Data4` = 1, `AIName` = '' WHERE `entry` = 201597 AND `type` = 2;
UPDATE `gameobject_template` SET `Data2` = 0, `Data3` = 68242, `size` = 1.5 WHERE `entry` = 195661;

-- 3. Runes and portal bunnies: UWOW's 31 hand-placed runes make way for MoP's sniffed 17 (back after 5 s, ours); the 8 Shadow Portal Bunnies were never spawned.
-- 31 hand-placed runes
DELETE FROM `gameobject` WHERE `id` = 195661 AND `guid` IN (25663664,25663665,25663666,25663667,25663668,25663669,25663670,25663671,25663672,25663673,25663674,25663675,25663676,25663677,25663678,25663679,25663680,25663681,25663682,25663683,25663684,25663685,25663686,25663687,25663688,25663689,25663690,25663691,25663692,25663693,25663694);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960543 AND 25960559;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960543,195661,1,16,4800,1,1,'',4364.68,-5045.39,335.511,5.21854,0,0,-0.507538,0.861629,5,255,1) /* MoP 183667 */,
(25960544,195661,1,16,4800,1,1,'',4394.79,-5098.32,335.511,2.09439,0,0,0.866025,0.500001,5,255,1) /* MoP 183668 */,
(25960545,195661,1,16,4800,1,1,'',4353.91,-5094.51,335.511,0.802851,0,0,0.390731,0.920505,5,255,1) /* MoP 183669 */,
(25960546,195661,1,16,4800,1,1,'',4362.82,-5056.42,335.511,5.58505,0,0,-0.34202,0.939693,5,255,1) /* MoP 183670 */,
(25960547,195661,1,16,4800,1,1,'',4352.47,-5058.64,335.511,5.88176,0,0,-0.199367,0.979925,5,255,1) /* MoP 183671 */,
(25960548,195661,1,16,4800,1,1,'',4370.31,-5066.95,335.387,5.96903,0,0,-0.156434,0.987688,5,255,1) /* MoP 183672 */,
(25960549,195661,1,16,4800,1,1,'',4363.05,-5100.19,335.511,1.11701,0,0,0.529919,0.848048,5,255,1) /* MoP 183673 */,
(25960550,195661,1,16,4800,1,1,'',4342.81,-5063.58,335.511,6.10865,0,0,-0.0871553,0.996195,5,255,1) /* MoP 183674 */,
(25960551,195661,1,16,4800,1,1,'',4360.54,-5089.6,335.511,0.837758,0,0,0.406736,0.913545,5,255,1) /* MoP 183675 */,
(25960552,195661,1,16,4800,1,1,'',4361.85,-5107.76,335.511,1.16937,0,0,0.551936,0.833886,5,255,1) /* MoP 183676 */,
(25960553,195661,1,16,4800,1,1,'',4340.75,-5089.09,335.511,0.488691,0,0,0.241921,0.970296,5,255,1) /* MoP 183677 */,
(25960554,195661,1,16,4800,1,1,'',4379.15,-5105.66,335.511,1.58825,0,0,0.71325,0.70091,5,255,1) /* MoP 183678 */,
(25960555,195661,1,16,4800,1,1,'',4379.98,-5091.02,335.42,1.64061,0,0,0.731353,0.681999,5,255,1) /* MoP 183679 */,
(25960556,195661,1,16,4800,1,1,'',4345.92,-5074.37,335.511,0.157079,0,0,0.0784588,0.996917,5,255,1) /* MoP 183680 */,
(25960557,195661,1,16,4800,1,1,'',4373.04,-5080.3,335.381,1.09956,0,0,0.522498,0.852641,5,255,1) /* MoP 183681 */,
(25960558,195661,1,16,4800,1,1,'',4356.49,-5079.13,335.511,0.418879,0,0,0.207912,0.978148,5,255,1) /* MoP 183682 */,
(25960559,195661,1,16,4800,1,1,'',4388.6,-5087.18,335.389,2.09439,0,0,0.866025,0.500001,5,255,1) /* MoP 183683 */;
DELETE FROM `creature` WHERE `guid` BETWEEN 147002533 AND 147002540;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002533,36345,1,16,4800,1,1,'',27823,0,4330.53,-5053.82,335.543,5.79449,60,0,0,0,0,0) /* MoP 311439 */,
(147002534,36345,1,16,4800,1,1,'',27823,0,4331.03,-5086.92,335.595,0.366519,60,0,0,0,0,0) /* MoP 311440 */,
(147002535,36345,1,16,4800,1,1,'',27823,0,4386.87,-5113.11,335.595,1.81514,60,0,0,0,0,0) /* MoP 311452 */,
(147002536,36345,1,16,4800,1,1,'',27823,0,4366.58,-5120,335.604,1.62316,60,0,0,0,0,0) /* MoP 311453 */,
(147002537,36345,1,16,4800,1,1,'',27823,0,4336.19,-5102.63,335.595,0.715585,60,0,0,0,0,0) /* MoP 311460 */,
(147002538,36345,1,16,4800,1,1,'',27823,0,4322.61,-5069.79,336.026,0,60,0,0,0,0,0) /* MoP 311461 */,
(147002539,36345,1,16,4800,1,1,'',27823,0,4350.35,-5114.65,335.758,1.02974,60,0,0,0,0,0) /* MoP 311462 */,
(147002540,36345,1,16,4800,1,1,'',27823,0,4345,-5039.45,335.599,5.58505,60,0,0,0,0,0) /* MoP 311463 */;
UPDATE `creature_template` SET `unit_flags` = 33554688, `AIName` = 'NullCreatureAI' WHERE `entry` = 36345;
DELETE FROM `creature_template_addon` WHERE `entry` = 36345;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (36345,0,0,0,1,0,'40280');

-- 4. Weeping Soul 35913 (summoned by 68233): scripted, its strike aura, scales with the zone. Speeds stay Legion's (= TDB 4.4.2 and 12.1); MoP's 2.2 / 0.785714 has no witness.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_weeping_soul' WHERE `entry` = 35913;
DELETE FROM `creature_template_addon` WHERE `entry` = 35913;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (35913,0,0,0,1,0,'69884');
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (35913);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(35913,10,60,0,0,0);

-- 5. Soul Consumption kills Weeping Souls only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (68242);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68242,0,0,31,0,3,35913,0,0,0,'','Soul Consumption (Shadow Rune) - only Weeping Soul');

-- 6. Scripts (the shadow missile 69881 is aimed by the altar's aura script: no script of its own).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (68242,68651,69862,69863,69884) AND `ScriptName` IN ('spell_azshara_shadow_puzzle_credit','spell_azshara_soul_consumption','spell_azshara_trial_stack_credit','spell_azshara_under_the_looming_shadow','spell_azshara_weeping_soul_strike');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69863,'spell_azshara_under_the_looming_shadow'),
(68242,'spell_azshara_soul_consumption'),
(69862,'spell_azshara_trial_stack_credit'),
(69884,'spell_azshara_weeping_soul_strike'),
(68651,'spell_azshara_shadow_puzzle_credit');

-- 7. The shadow platform's Image: group 0 on arrival, groups 1-5 at the altar.
DELETE FROM `creature_text` WHERE `CreatureID` = 36337 AND `GroupID` BETWEEN 0 AND 5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36337,0,0,'When you are ready, touch the altar to begin.',42,0,100,0,0,0,50209,0,0,0,'Image of Archmage Xylem - Trial of Shadow instructions'),
(36337,1,0,'When the trial begins, shadows from under you will periodically break free, traveling to a nearby portal to summon a Weeping Soul.',42,0,100,0,0,0,50210,0,0,0,'Image of Archmage Xylem - Trial of Shadow instructions'),
(36337,2,0,'The Weeping Souls may be frightening, but they are somewhat predictable. Lure them into the rune traps spread across the ground.',42,0,100,0,0,0,50211,0,0,0,'Image of Archmage Xylem - Trial of Shadow instructions'),
(36337,3,0,'Each time you successfully trap a Weeping Soul, you will receive a stack of Shadow Bait.',42,0,100,0,0,0,50212,0,0,0,'Image of Archmage Xylem - Trial of Shadow instructions'),
(36337,4,0,'Each time a Weeping Soul strikes you, you will lose a stack of Shadow Bait.',42,0,100,0,0,0,50213,0,0,0,'Image of Archmage Xylem - Trial of Shadow instructions'),
(36337,5,0,'Attain 20 stacks of Shadow Bait to complete the trial.',42,0,100,0,0,0,50214,0,0,0,'Image of Archmage Xylem - Trial of Shadow instructions');
