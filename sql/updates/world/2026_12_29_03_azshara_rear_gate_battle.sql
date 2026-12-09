-- Azshara: the Orgrimmar Rear Gate is under attack only for a player on 14146 Defend the Gates! / 14155 Arborcide.
-- MoP: (2026_12_14_25), (2026_12_17_82), (2026_12_17_90), final state; rebuilt on
-- Legion's phase model. The 85 % floor that keeps the fight going is C++ (zone_azshara.cpp, S-A1e block: scripts
-- npc_azshara_talrendis_raider and npc_azshara_agtor_bloodfist_gate, named in section 6), in the same commit.
--
-- Legion before this file (verified 2026-12-08): 61 Talrendis Raiders and 16 Orgrimmar Gatekeepers carried Quest Invisibility 1
-- (65050, template addon) and nobody had its detection; Grabbit 35086's SmartAI took the aura off every raider and gatekeeper
-- around, for the whole server, when somebody accepted 14146 FROM HIM and put it back when somebody was rewarded. 14146 is
-- offered by the popup after 14135's log hand-in, where no creature hook runs, so in the normal flow the raiders never showed;
-- a respawned or evaded raider got the aura back; the cowering Grabbit 35195 (starter of 14146 / 14155), the fighting Ag'tor
-- 35194 and the Backup Shredders 35196 were not spawned; 14146 had to be carried to the standing Grabbit.
--
-- What the player sees now
--  * Before 14146, after the Ancient is dead (14155 complete or rewarded), and everybody else: a quiet gate, Grabbit 35086 and
--    Ag'tor 8576 at their posts.
--  * From accepting 14146 until the Ancient dies: Grabbit 35195 cowers in Grabbit's place, Ag'tor 35194 fights beside the
--    gatekeepers against the raiders (and still gives and takes Ag'tor's quests: MoP ruling Q1, 2026-12-08, ours), two
--    Backup Shredders stand by. 14146 is handed in from the log.
-- Sourced: Wowhead (Ag'tor 2010-11-26 [+12], 14117 2013-03-25 [+27], 2011-05-03 [+2]; 14146 2010-11-24 [+4], 2010-11-26
-- [+5], 2010-12-17 [+18], 2011-01-28 [+3]); DB2 66886 "Quest Phase - Defend the Gates" (aura 261 PHASE, phase id 170);
-- both TDBs: 14146 Flags 589824, factions 84 / 85 / 85 / 2160, no aura on 35177 / 35190.
-- Ours: phase 124 for the quiet gate, the area gate, the spawn spots of 35194 / 35195 / 35196 (MoP's; neither TDB spawns
-- them), 60 s raiders, 30 s Backup Shredders, 35195 not attackable by NPCs, the serving 35194.

-- 1. Phases. Definitions are keyed on zone 16 and gated to area 4745 Orgrimmar Rear Gate (a zone-wide phase id would leak
--    into every summon the player makes elsewhere in Azshara: runtime-phasing, EPL). Entry 10 is taken (44925): 11 and 12.
--    "In the log" = QUESTTAKEN 9 (incomplete) or QUEST_COMPLETE 28. 14155 needs 14146 rewarded (PrevQuestID).
DELETE FROM `phase_definitions` WHERE `zoneId` = 16 AND `entry` IN (11, 12);
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(16, 11, 0, '170', 0, 0, 0, 16, 'Azshara - Orgrimmar Rear Gate under attack (Defend the Gates! until the Talrendis Ancient is dead)'),
(16, 12, 0, '124', 0, 0, 0, 16, 'Azshara - Orgrimmar Rear Gate quiet (everyone not in the gate battle)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 16 AND `SourceEntry` IN (11, 12);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
    `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 16, 11, 0, 0, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate battle: at the Orgrimmar Rear Gate'),
(23, 16, 11, 0, 0,  9, 0, 14146, 0, 0, 0, 0, '', 'Gate battle: Defend the Gates! in progress'),
(23, 16, 11, 0, 1, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate battle: at the Orgrimmar Rear Gate'),
(23, 16, 11, 0, 1, 28, 0, 14146, 0, 0, 0, 0, '', 'Gate battle: Defend the Gates! complete'),
(23, 16, 11, 0, 2, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate battle: at the Orgrimmar Rear Gate'),
(23, 16, 11, 0, 2,  8, 0, 14146, 0, 0, 0, 0, '', 'Gate battle: Defend the Gates! rewarded'),
(23, 16, 11, 0, 2, 14, 0, 14155, 0, 0, 0, 0, '', 'Gate battle: and Arborcide not taken'),
(23, 16, 11, 0, 3, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate battle: at the Orgrimmar Rear Gate'),
(23, 16, 11, 0, 3,  9, 0, 14155, 0, 0, 0, 0, '', 'Gate battle: Arborcide in progress'),
(23, 16, 12, 0, 0, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate quiet: at the Orgrimmar Rear Gate'),
(23, 16, 12, 0, 0, 14, 0, 14146, 0, 0, 0, 0, '', 'Gate quiet: Defend the Gates! never taken'),
(23, 16, 12, 0, 1, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate quiet: at the Orgrimmar Rear Gate'),
(23, 16, 12, 0, 1, 28, 0, 14155, 0, 0, 0, 0, '', 'Gate quiet: Arborcide complete (the Ancient is dead)'),
(23, 16, 12, 0, 2, 23, 0, 4745, 0, 0, 0, 0, '', 'Gate quiet: at the Orgrimmar Rear Gate'),
(23, 16, 12, 0, 2,  8, 0, 14155, 0, 0, 0, 0, '', 'Gate quiet: Arborcide rewarded');

-- 2. The layers. Legion rows overwritten: PhaseId '' -> '170' on the 61 spawns of 35177 and the 16 of 35190 (all in area
--    4745), '' -> '124' on Grabbit 96918 and Ag'tor 96919; template addon auras 65050 -> '' on 35177 and 35190 (the phase
--    replaces the invisibility); spawntimesecs 300 -> 60 on 42 raiders (19 already have 30).
UPDATE `creature` SET `PhaseId` = '170' WHERE `id` IN (35177, 35190) AND `map` = 1 AND `zoneId` = 16 AND `areaId` = 4745;
UPDATE `creature` SET `spawntimesecs` = 60 WHERE `id` = 35177 AND `map` = 1 AND `zoneId` = 16 AND `spawntimesecs` = 300;
UPDATE `creature` SET `PhaseId` = '124' WHERE (`guid` = 96918 AND `id` = 35086) OR (`guid` = 96919 AND `id` = 8576);
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (35177, 35190) AND `auras` = '65050';

-- The battle versions (not spawned in Legion; spots as MoP: 35195 on Grabbit's spot, the backups behind him).
DELETE FROM `creature` WHERE `guid` BETWEEN 147000000 AND 147000003;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(147000000, 35194, 1, 16, 4745, 1, 1, '170', 1, 2570.01, -4835.58, 146.79, 0.37, 300, 0, 0),
(147000001, 35195, 1, 16, 4745, 1, 1, '170', 1, 2546.96, -4861.80, 145.88, 0.37, 300, 0, 0),
(147000002, 35196, 1, 16, 4745, 1, 1, '170', 0, 2552.27, -4843.79, 146.99, 5.34, 30, 0, 0),
(147000003, 35196, 1, 16, 4745, 1, 1, '170', 0, 2543.03, -4863.48, 146.70, 0.19, 30, 0, 0);

-- 3. Templates as TDB 12.1 (port-diff "MoP = TDB"): Legion 16 / 2 / 35 / 35.
UPDATE `creature_template` SET `faction` = 84 WHERE `entry` = 35177;
UPDATE `creature_template` SET `faction` = 85 WHERE `entry` = 35190;
-- Ag'tor 35194: serves like 8576 (ours), hits softly (level 45 against level 11-12 raiders; ours, MoP DamageModifier 0.05).
UPDATE `creature_template` SET `faction` = 85, `npcflag` = 2, `dmg_multiplier` = 0.05 WHERE `entry` = 35194;
-- Grabbit 35195 cowers and is no combatant (UNIT_FLAG_IMMUNE_TO_NPC; 2160 and the raiders' 84 are hostile).
UPDATE `creature_template` SET `faction` = 2160, `unit_flags` = 512 WHERE `entry` = 35195;
DELETE FROM `creature_template_addon` WHERE `entry` = 35195;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(35195, 0, 0, 0, 1, 431, '');
UPDATE `creature_template` SET `npcflag` = 16777216, `unit_flags` = 32768 WHERE `entry` = 35196;

-- 4. Grabbit 35086's six SmartAI rows go (ids 0-3: Quest Invisibility on and off for everybody; ids 4-5: two Reprogrammed
--    Shredders for 300 s on accept, replaced by the Backup Shredders). He has no other row.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35086 AND `source_type` = 0 AND `id` BETWEEN 0 AND 5;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 35086 AND `AIName` = 'SmartAI';

-- 5. Quests. 14146 is handed in from the log (both TDBs 589824; Legion 8). The battle versions take what their quiet
--    versions take.
UPDATE `quest_template` SET `Flags` = 589824 WHERE `ID` = 14146;
DELETE FROM `creature_questender` WHERE `id` = 35195 AND `quest` IN (14146, 25275, 28496);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (35195, 14146), (35195, 25275), (35195, 28496);
DELETE FROM `creature_queststarter` WHERE `id` = 35194;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (35194, 14117), (35194, 14118), (35194, 14128);
DELETE FROM `creature_questender` WHERE `id` = 35194;
INSERT INTO `creature_questender` (`id`, `quest`) VALUES (35194, 14117), (35194, 14118), (35194, 14127), (35194, 25648);

-- 6. The battle's scripts (C++, the 85 % floor against NPC damage; user ruling U5, 2026-12-09). The raider's AI derives from
--    SmartAI, so its 22 rows keep running; the gatekeepers keep guard_generic (their floor is applied by the raiders that hit
--    them). Legion rows overwritten: creature_template ScriptName '' on 35177 and 35194.
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_talrendis_raider' WHERE `entry` = 35177;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_agtor_bloodfist_gate' WHERE `entry` = 35194;
