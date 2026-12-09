-- Azshara: Watch Your Step (14296) - the pads throw the climber ledge to ledge up the Arcane Pinnacle, orbs fall where he
-- stands and blast him into the sea, and only landing at the top with 6 stacks of Energized gives the credit
-- Sources and what is ours: internal notes B2-xylems-four-trials.md, internal notes S-B2a.md

-- 1. Latent Energy 196407 casts Energy Jump 2 again (TDB 12.1 = 5.4.8: 68584). UWOW's 329607 is a hotfix-only Leap Back.
UPDATE `gameobject_template` SET `Data3` = 68584 WHERE `entry` = 196407 AND `Data3` = 329607;

-- 2. Pads: the 11 hand-placed 196407 (2 to 6 yd off the sniffed spots, all one template) make way for MoP's sniffed 6 x 195367 + 5 x 196407. Water pad 35183 is the sniffed row and stays.
-- UWOW's hand-placed pads
DELETE FROM `gameobject` WHERE `id` = 196407 AND `guid` IN (665096,665101,665102,665307,665308,665310,665312,665313,665314,665522,665526);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960504 AND 25960509;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960504,195367,1,16,4801,1,1,'',4995.37,-6481.1,62.8871,0,0,0,0,1,300,255,1) /* MoP 183659 */,
(25960505,195367,1,16,4801,1,1,'',4918.4,-6407.51,88.6822,0,0,0,0,1,300,255,1) /* MoP 183660 */,
(25960506,195367,1,16,4801,1,1,'',4892.65,-6485.79,108.739,0,0,0,0,1,300,255,1) /* MoP 183661 */,
(25960507,195367,1,16,4801,1,1,'',4839.37,-6473.45,18.9335,0,0,0,0,1,300,255,1) /* MoP 183662 */,
(25960508,195367,1,16,4801,1,1,'',4908.67,-6547.92,31.5632,0,0,0,0,1,300,255,1) /* MoP 183665 */,
(25960509,195367,1,16,4801,1,1,'',4968.15,-6460.51,135.27,0,0,0,0,1,300,255,1) /* MoP 183666 */;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960510 AND 25960514;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960510,196407,1,16,4801,1,1,'',4947.05,-6507.79,120.857,0,0,0,0,1,300,255,1) /* MoP 183653 */,
(25960511,196407,1,16,4801,1,1,'',4980.78,-6421.79,82.7102,0,0,0,0,1,300,255,1) /* MoP 183654 */,
(25960512,196407,1,16,4801,1,1,'',4968.88,-6537.35,36.4903,0,0,0,0,1,300,255,1) /* MoP 183655 */,
(25960513,196407,1,16,4801,1,1,'',4899.54,-6435.67,121.737,0,0,0,0,1,300,255,1) /* MoP 183656 */,
(25960514,196407,1,16,4801,1,1,'',4861.09,-6516.77,25.9545,0,0,0,0,1,300,255,1) /* MoP 183664 */;

-- 3. Arcane Detonation Bunny 35171: flags and aura as TDB 12.1 (65050 Quest Invisibility 1 is UWOW's; an invisible bunny finds no target), invisible display, and the six bunnies of the upper ledges.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 33554432 WHERE `entry` IN (35171,36408);
UPDATE `creature_template_addon` SET `auras` = '68603' WHERE `entry` = 35171;
UPDATE `creature` SET `modelid` = 27823 WHERE `id` = 35171 AND `guid` IN (99832,99836,99848);
DELETE FROM `creature` WHERE `guid` BETWEEN 147002500 AND 147002505;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002500,35171,1,16,4801,1,1,'',27823,0,4986.22,-6437.62,107.008,0,60,0,0,0,0,0) /* MoP 311448 */,
(147002501,35171,1,16,4801,1,1,'',27823,0,4990,-6490.35,83.1727,0,60,0,0,0,0,0) /* MoP 311450 */,
(147002502,35171,1,16,4801,1,1,'',27823,0,4976.39,-6471.09,151.62,0,60,0,0,0,0,0) /* MoP 311451 */,
(147002503,35171,1,16,4801,1,1,'',27823,0,4889.84,-6470.6,130.576,0,60,0,0,0,0,0) /* MoP 311457 */,
(147002504,35171,1,16,4801,1,1,'',27823,0,4858.62,-6505,45.8094,0,60,0,0,0,0,0) /* MoP 311459 */,
(147002505,35171,1,16,4801,1,1,'',27823,0,4935.35,-6500.79,140.118,0,60,0,0,0,0,0) /* MoP 311464 */;

-- 4. Arcane Credit Bunny 36408: the summit caster of 68681 and the three stone glows (none spawned in Legion).
DELETE FROM `creature` WHERE `guid` BETWEEN 147002506 AND 147002509;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002506,36408,1,16,4801,1,1,'',27823,0,4941.32,-6467.36,160.927,1.90241,300,0,0,0,0,0) /* MoP 311447 */,
(147002507,36408,1,16,4801,1,1,'',27823,0,4941.92,-6465.56,160.884,1.90241,300,0,0,0,0,0) /* MoP 311454 */,
(147002508,36408,1,16,4801,1,1,'',27823,0,4942.45,-6463.67,160.924,1.90241,300,0,0,0,0,0) /* MoP 311455 */,
(147002509,36408,1,16,4801,1,1,'',27823,0,4934.33,-6458.67,160.713,0,300,0,0,0,0,0) /* MoP 311456 */;
DELETE FROM `creature_template_addon` WHERE `entry` = 36408;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (36408,0,0,0,1,0,'68691');
DELETE FROM `creature_addon` WHERE `guid` IN (147002507,147002508,147002509);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(147002507,0,0,0,1,0,'68690'),
(147002508,0,0,0,1,0,'68688'),
(147002509,0,0,0,1,0,'');

-- 5. Arcane Detonation 36295 (summoned by 68601): faction as TDB 12.1, not selectable, its pulse aura.
UPDATE `creature_template` SET `faction` = 2110, `unit_flags` = 33554944, `ScriptName` = 'npc_azshara_arcane_detonation' WHERE `entry` = 36295;
DELETE FROM `creature_template_addon` WHERE `entry` = 36295;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (36295,0,0,0,1,0,'67921');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_arcane_credit_bunny' WHERE `entry` = 36408;

-- 6. Implicit targets. 67926 has two users (the Arcane Charge of 14250 hits Balboa, the orb hits players): MoP's final two else-groups.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (68612,68681,68602,67926);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68612,0,0,31,0,4,0,0,0,0,'','Arcane Detonation Targetting - players'),
(13,1,68681,0,0,31,0,4,0,0,0,0,'','Arcane Puzzle Credit Forcecast - players'),
(13,7,68602,0,0,31,0,4,0,0,0,0,'','Arcane Detonation - players'),
(13,1,67926,0,0,31,1,3,35762,0,0,0,'','Arcane Detection Pulse - cast by an Arcane Charge (14250)'),
(13,1,67926,0,0,31,0,3,35759,0,0,0,'','Arcane Detection Pulse - the charges pulse hits Balboa only'),
(13,1,67926,0,1,31,1,3,35762,0,1,0,'','Arcane Detection Pulse - not cast by an Arcane Charge (the orb of 14296)'),
(13,1,67926,0,1,31,0,4,0,0,0,0,'','Arcane Detection Pulse - the orb pulse hits players only');

-- 7. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (66860,67926,68583,68602,68612,68681) AND `ScriptName` IN ('spell_azshara_arcane_detection_pulse','spell_azshara_arcane_detonation','spell_azshara_arcane_detonation_targetting','spell_azshara_arcane_puzzle_credit_forcecast','spell_azshara_energy_jump');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66860,'spell_azshara_energy_jump'),
(68583,'spell_azshara_energy_jump'),
(68612,'spell_azshara_arcane_detonation_targetting'),
(67926,'spell_azshara_arcane_detection_pulse'),
(68602,'spell_azshara_arcane_detonation'),
(68681,'spell_azshara_arcane_puzzle_credit_forcecast');

-- 8. UWOW's shortcut goes: the summit Image gave the credit to anyone within 5 yd, stacks or not (36361 id 0). Its line on hand-in (id 1) goes too: the script says it at the credit.
--    36334's two-line emote on accept (ids 0, 1) is replaced by the five whispered instruction lines (player_azshara_watch_your_step,
--    on accept, a shared accept included). 36334 keeps its AIName (no row left; nothing else scripts it).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36361 AND `source_type` = 0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36334 AND `source_type` = 0 AND `id` IN (0,1);

-- 9. Texts.
DELETE FROM `creature_text` WHERE `CreatureID` = 36334 AND `GroupID` BETWEEN 0 AND 4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36334,0,0,'Spread across the ledge of the Arcane Pinnacle are 6 pedestals that will energize you if touched.',42,0,100,0,0,0,50228,0,0,0,'Image of Archmage Xylem - Watch Your Step instructions'),
(36334,1,0,'Using the energy pads on the ground, ascend the Arcane Pinnacle, touching all the pedestals along the way.',42,0,100,0,0,0,50229,0,0,0,'Image of Archmage Xylem - Watch Your Step instructions'),
(36334,2,0,'Keep moving or you will risk being hit by arcane detonations that will hurl you into the waters below.',42,0,100,0,0,0,50230,0,0,0,'Image of Archmage Xylem - Watch Your Step instructions'),
(36334,3,0,'If you fall into the water below, don''t be discouraged. Swim back to the first ledge and start again.',42,0,100,0,0,0,50231,0,0,0,'Image of Archmage Xylem - Watch Your Step instructions'),
(36334,4,0,'Reach the top of the Arcane Pinnacle with 6 stacks of Energized to complete the trial.',42,0,100,0,0,0,50232,0,0,0,'Image of Archmage Xylem - Watch Your Step instructions');
DELETE FROM `creature_text` WHERE `CreatureID` = 36365 AND `GroupID` BETWEEN 0 AND 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36365,0,0,'Barely a scratch on you! Way to go!',12,0,100,0,0,0,36375,0,0,0,'Zoey Wizzlespark - Watch Your Step complete');
