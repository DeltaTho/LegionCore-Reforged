-- Azshara: The Trial of Fire (14300) - fifteen runes glow, strike and send bolts to the next ones; a rune that smokes gives
-- Fire Dancing to whoever stands on it at the next burst, and ten stacks complete the trial
-- Sources and what is ours: internal notes B2-xylems-four-trials.md, internal notes S-B2a.md

-- 1. UWOW's shortcut goes: 13 'controllers' stacked on the runes, each giving Fire Dancing and the quest credit to whoever stood within 1 yd.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34774 AND `source_type` = 0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3477400 AND `source_type` = 9 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (34773,36338) AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36335 AND `source_type` = 0 AND `id` = 0;
-- 13 hand-placed controller clones
DELETE FROM `creature_addon` WHERE `guid` IN (146770976,146770977,146770984,146770985,146770986,146770987,146770988,146770989,146770990,146770991,146770992,146770993,146770994);
DELETE FROM `creature` WHERE `id` = 34774 AND `guid` IN (146770976,146770977,146770984,146770985,146770986,146770987,146770988,146770989,146770990,146770991,146770992,146770993,146770994);
-- 13 hand-placed runes (2.5 to 9.5 yd off MoP's sniffed grid)
DELETE FROM `creature_addon` WHERE `guid` IN (146770600,146770601,146770778,146770779,146770780,146770782,146770783,146770784,146770785,146770786,146770787,146770788,146770794);
DELETE FROM `creature` WHERE `id` = 34773 AND `guid` IN (146770600,146770601,146770778,146770779,146770780,146770782,146770783,146770784,146770785,146770786,146770787,146770788,146770794);
-- 5 hand-placed fire walls
DELETE FROM `creature_addon` WHERE `guid` IN (146770421,146770422,146770423,146770795,146770796);
DELETE FROM `creature` WHERE `id` = 36338 AND `guid` IN (146770421,146770422,146770423,146770795,146770796);

-- 2. MoP's sniffed layout: 15 runes and the controller on a 4 x 4 grid, 4 fire walls. Invisible display forced (Legion draws 17856 at random).
DELETE FROM `creature` WHERE `guid` BETWEEN 147002510 AND 147002524;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002510,34773,1,16,4799,1,1,'',27823,0,4534.98,-5235.04,304.29,5.72468,60,0,0,0,0,0) /* MoP 300816 */,
(147002511,34773,1,16,4799,1,1,'',27823,0,4514.17,-5232.38,304.303,5.72468,60,0,0,0,0,0) /* MoP 300819 */,
(147002512,34773,1,16,4799,1,1,'',27823,0,4504.55,-5220.82,304.287,5.72468,60,0,0,0,0,0) /* MoP 300821 */,
(147002513,34773,1,16,4799,1,1,'',27823,0,4526.21,-5223.18,304.287,5.72468,60,0,0,0,0,0) /* MoP 300822 */,
(147002514,34773,1,16,4799,1,1,'',27823,0,4503.49,-5231.25,304.29,5.72468,60,0,0,0,0,0) /* MoP 300824 */,
(147002515,34773,1,16,4799,1,1,'',27823,0,4505.58,-5210.48,304.287,5.72468,60,0,0,0,0,0) /* MoP 300826 */,
(147002516,34773,1,16,4799,1,1,'',27823,0,4516.49,-5211.53,304.287,5.72468,60,0,0,0,0,0) /* MoP 300827 */,
(147002517,34773,1,16,4799,1,1,'',27823,0,4536.45,-5224.38,304.289,5.72468,60,0,0,0,0,0) /* MoP 300828 */,
(147002518,34773,1,16,4799,1,1,'',27823,0,4517.83,-5201.04,304.288,5.72468,60,0,0,0,0,0) /* MoP 300829 */,
(147002519,34773,1,16,4799,1,1,'',27823,0,4528.85,-5202.38,304.289,5.72468,60,0,0,0,0,0) /* MoP 300831 */,
(147002520,34773,1,16,4799,1,1,'',27823,0,4539.15,-5203.7,304.287,5.72468,60,0,0,0,0,0) /* MoP 300832 */,
(147002521,34773,1,16,4799,1,1,'',27823,0,4524.71,-5233.67,304.303,5.72468,60,0,0,0,0,0) /* MoP 300833 */,
(147002522,34773,1,16,4799,1,1,'',27823,0,4515.34,-5221.93,304.287,5.72468,60,0,0,0,0,0) /* MoP 300834 */,
(147002523,34773,1,16,4799,1,1,'',27823,0,4537.77,-5213.72,304.287,5.72468,60,0,0,0,0,0) /* MoP 300835 */,
(147002524,34773,1,16,4799,1,1,'',27823,0,4527.5,-5212.69,304.287,5.72468,60,0,0,0,0,0) /* MoP 300836 */;
DELETE FROM `creature` WHERE `guid` BETWEEN 147002525 AND 147002525;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002525,34774,1,16,4799,1,1,'',27823,0,4521.56,-5216.6,304.287,1.25664,300,0,0,0,0,0) /* MoP 300820 */;
DELETE FROM `creature` WHERE `guid` BETWEEN 147002526 AND 147002529;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147002526,36338,1,16,4799,1,1,'',27823,0,4518.58,-5244.38,303.769,1.53589,300,0,0,0,0,0) /* MoP 300817 */,
(147002527,36338,1,16,4799,1,1,'',27823,0,4546.42,-5212.98,302.101,3.01942,300,0,0,0,0,0) /* MoP 300818 */,
(147002528,36338,1,16,4799,1,1,'',27823,0,4497.38,-5236.68,304.144,3.61283,300,0,0,0,0,0) /* MoP 300823 */,
(147002529,36338,1,16,4799,1,1,'',27823,0,4542.15,-5241.88,303.699,5.35816,300,0,0,0,0,0) /* MoP 300830 */;

-- 3. Templates as TDB 12.1 (= MoP): faction 14, immune to PC, the rune and wall visuals as template auras; no AI (Unit.cpp:15229 does not stop an IMMUNE_TO_PC creature attacking a player).
UPDATE `creature_template` SET `faction` = 14, `unit_flags` = 33554688, `AIName` = 'NullCreatureAI' WHERE `entry` IN (34773,36338);
UPDATE `creature_template` SET `unit_flags` = 33554688, `AIName` = '', `ScriptName` = 'npc_azshara_fire_pillar_controller' WHERE `entry` = 34774;
UPDATE `creature_template_addon` SET `auras` = '66187' WHERE `entry` = 34773;
UPDATE `creature_template_addon` SET `auras` = '62756' WHERE `entry` = 36338;
UPDATE `creature_template_addon` SET `emote` = 10 WHERE `entry` = 36368;

-- 4. Implicit targets.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (66194,66190,71233,66212);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,66194,0,0,31,0,3,34773,0,0,0,'','Activation Trigger (fire rune bolt) - Fire Pillar Bunny'),
(13,3,66190,0,0,31,0,4,0,0,0,0,'','Flame Strike (fire rune) - players'),
(13,1,71233,0,0,31,0,4,0,0,0,0,'','Flame Strike flames (fire rune) - players'),
(13,1,66212,0,0,31,0,4,0,0,0,0,'','Fire Dancing - players');

-- 5. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (66190,66194,66212,66222,71233) AND `ScriptName` IN ('spell_azshara_activation_trigger','spell_azshara_fire_rune_players','spell_azshara_fizzle','spell_azshara_flame_strike','spell_azshara_trial_stack_credit');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66194,'spell_azshara_activation_trigger'),
(66222,'spell_azshara_fizzle'),
(66190,'spell_azshara_flame_strike'),
(71233,'spell_azshara_fire_rune_players'),
(66212,'spell_azshara_fire_rune_players'),
(66212,'spell_azshara_trial_stack_credit');

-- 6. The fire platform's Image: the six instruction lines (its one line was a copy of the summit Image's 36376).
DELETE FROM `creature_text` WHERE `CreatureID` = 36335 AND `GroupID` BETWEEN 0 AND 5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36335,0,0,'Every few seconds, many of the nearby runes will burst with fire.',42,0,100,0,0,0,50216,0,0,0,'Image of Archmage Xylem - Trial of Fire instructions'),
(36335,1,0,'As each rune bursts, a bolt of fire will travel to one or more nearby runes, triggering it to be one of the next runes to burst.',42,0,100,0,0,0,50217,0,0,0,'Image of Archmage Xylem - Trial of Fire instructions'),
(36335,2,0,'If you watch these bolts of fire closely to see which runes are not hit, you can spot safe spots for the next burst.',42,0,100,0,0,0,50218,0,0,0,'Image of Archmage Xylem - Trial of Fire instructions'),
(36335,3,0,'Occassionally, some runes will fizzle with black smoke, preventing them from firing during the following burst.',42,0,100,0,0,0,50219,0,0,0,'Image of Archmage Xylem - Trial of Fire instructions'),
(36335,4,0,'Stay within the runes without getting hit by fire until you have 10 stacks of Fire Dancing to complete the trial.',42,0,100,0,0,0,50220,0,0,0,'Image of Archmage Xylem - Trial of Fire instructions'),
(36335,5,0,'Beware: straying from the runes for too long or getting hit by multiple bursts in a row will require you to start over.',42,0,100,0,0,0,50221,0,0,0,'Image of Archmage Xylem - Trial of Fire instructions');
