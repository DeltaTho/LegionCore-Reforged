-- Silverpine Forest: Waiting to Exsanguinate (27045) - Deathstalker Rane Yorick can be called out of the Abandoned Outhouse again,
-- only a player on the quest hides in the armoire, and Yorick's body lies in the house once the quest is done.
-- Legion's own scene is kept (outhouse SmartGameObjectAI 205143 summons Yorick on accept; Yorick 44882 walks to the armoire; the
-- armoire 44894 summons Crowley 44883 and Bloodfang 44884 when a passenger boards; Bloodfang's lines end with Yorick's death and
-- Kill Credit 44882 to players within 30 yd; Crowley ejects the passenger). What it lacked:
-- 1. Yorick (a 5-minute summon of the outhouse) came out only on accepting the quest: a player who was slower, relogged or missed
--    the credit could only abandon and retake it. The outhouse's own menu 11897 (gameobject_template Data3) had no option; it now
--    has Yorick's broadcast option 44940, shown while the quest is in progress and no Yorick is near (MoP; the "Yorick not
--    near" test is ours: Legion's Yorick is not a personal summon, MoP's aura test does not apply).
-- 2. The armoire took anyone: its spell clicks had no condition. Now only while the quest is in progress (MoP: QUESTSTATE 8; MoP
--    condition type 47 is TERRAIN_SWAP in Legion, so this is QUESTTAKEN 9 = incomplete, ConditionMgr.cpp:165-187).
--    Legion's second click row 44894/83756 (Summon Hiding Spot) is removed: it summons a 44893 armoire with Hide in Armoire as its
--    ride, but Legion's 44893 has no VehicleId, so each click left a second, unusable armoire; Legion seats the player through its
--    83788 row on 44894 (VehicleId 490). Sourced alternative (TDB 4.4.2: click 83756 only, 44893 VehicleId 1055) not taken: Legion's
--    SmartAI is built on 44894 as the vehicle.
-- 3. Yorick's body (44899, TDB 395673 / MoP, with Apply Quest Invis Zone 2 83738 and Permanent Feign Death) was not spawned, and
--    nothing gave Detect: Quest Invis Zone 2. Spawned, standing still; detection by spell_area on Ivar Patch (239) once the quest is
--    complete or rewarded (TDB 4.4.2 / MoP row; quest_end_status read as allowed statuses since 2026_11_13_20).
-- Overwrites/removes: npc_spellclick_spells (44894, 83756); creature_template_addon 44899 (none in Legion: inserted).

-- 1. The outhouse option
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11897 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11897, 0, 0, 'Yorick, you in there? I''m ready to do this! Let''s go!', 44940, 0, 0, 0, 0, NULL, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11897 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11897, 0, 0, 0, 9, 0, 27045, 0, 0, 0, 0, '', 'Abandoned Outhouse - Show option while Waiting to Exsanguinate is in progress'),
(15, 11897, 0, 0, 0, 29, 0, 44882, 60, 0, 1, 0, '', 'Abandoned Outhouse - Show option while no Deathstalker Rane Yorick is near');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 205143 AND `source_type` = 1 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(205143, 1, 1, 2, '', 62, 0, 100, 0, 11897, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Abandoned Outhouse - On gossip option 0 - Close gossip'),
(205143, 1, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 44882, 1, 300000, 0, 0, 0, 8, 0, 0, 0, 0, 1304.37, 1192.5, 52.366, 2.9584, 'Abandoned Outhouse - Linked - Summon Deathstalker Rane Yorick (as on accept, id 0)');

-- 2. The armoire
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 44894 AND `spell_id` = 83756;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 44894 AND `SourceEntry` IN (83756, 83788);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 44894, 83788, 0, 0, 9, 0, 27045, 0, 0, 0, 0, '', 'Armoire - Hide in Armoire only while Waiting to Exsanguinate is in progress');

-- 3. Yorick's body
DELETE FROM `creature` WHERE `guid` = 146940030;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146940030, 44899, 0, 130, 239, 1, 0x1, '', 1295.52, 1206.65, 58.5013, 0.023232, 120, 0, 0);
DELETE FROM `creature_template_addon` WHERE `entry` = 44899;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(44899, 0, 0, 0, 1, 0, '83738 29266');
DELETE FROM `spell_area` WHERE `spell` = 83739 AND `area` = 239;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(83739, 239, 27045, 0, 0, 0, 0, 0, 2, 1, 66, 11);
