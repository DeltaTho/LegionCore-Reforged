-- Feed of Evil 14461 / The Battleboars 14459: the torch finds the trough, the trough burns, and the boars eating there catch
-- fire, run off and die, each counting for The Battleboars.
--
-- Legion: Throw Torch 69228 (Adana's Torch 49539) has no conditions at all. Effect 0 (TARGET_DEST_NEARBY_ENTRY, 60 yd: 7.3.5
-- SpellRange 14) and effect 1 (TARGET_UNIT_NEARBY_ENTRY) then take the nearest object of any kind (Spell::
-- SelectImplicitNearbyTargets "emergency case" -> SearchNearbyTarget with no condition list: the caster himself at 0 yd), and
-- effect 2 (TARGET_UNIT_DEST_AREA_ENTRY, 5 yd) hits whatever stands within 5 yd of that spot: the trough is credited only when
-- the player stands within about 5 yd of it [inferred from Spell.cpp ~674-760 and 10815-10939]. The troughs' SmartAI has only the
-- credit row; TDB's flame patch row is missing. Armored Battleboar 36696 has only Boar Charge (Legion's own RANGE row, kept).
-- No boar stands at the First Trough (nearest 7.7 yd, wandering 3 yd); 169798 and 169825 stand 3 yd from the Second and Third.
-- Sourced: TDB 12.1 = TDB 4.4.2 conditions 13/1/69228 (effect 0 -> the three troughs) and trough smart_scripts id 1 (linked
-- from id 0: cast 42345 Cosmetic - Flame Patch on self, 35 s); four boars at the troughs (TDB 295882 295885 at the First,
-- 295913 at the Second, 295910 at the Third; positions and facings as sniffed, idle). The burning boars: Wowhead comments on
-- 14459/14461/36696 2010-11-24 [+8] and replies, 2011-01-11 [+9], 2011-05-09 [+4], 2010-12-02 [+15] "They die after 7 seconds
-- ON THE DOT"; warcraft.wiki.gg notes on 14459 and 14461. 5 yd = effect 2's radius (SpellRadius 8).
-- Ours (MoP, adapted): effects 0-1 keep the troughs (mask 3), effect 2 takes living Armored Battleboars (mask 4); the
-- boar's reaction: credit the thrower, the fire visual 71597 (10 s; the real one is unknown), Fear 26661 on itself (10 s,
-- TARGET_UNIT_CASTER: it runs about in panic; replaces MoP's MOVE_OFFSET, which Legion does not have), passive, auto-attack off,
-- die 7 s after the hit (actionlist 3669600). The respawn restores react state and auto-attack and clears a burn list left
-- frozen by an earlier death (3669601 has no rows: SetScript9 clears the list). MoP's flags_extra 0x400000 is not ported
-- (EVENT_LOOT in Legion). Respawn of the four new boars 60 s (MoP's; TDB 120 is its sniff default).
-- Overwrites: smart_scripts 36727/37155/37156 id 0 link 0 -> 1 (same row otherwise); creature_template 36696 AIName stays
-- SmartAI. Adds conditions 13/3 and 13/4 on 69228, trough rows id 1, boar rows ids 1-9, list 3669600, 4 creature spawns.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69228;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 69228, 0, 0, 31, 0, 3, 36727, 0, 0, 0, '', 'Throw Torch effects 0-1 target First Trough'),
(13, 3, 69228, 0, 1, 31, 0, 3, 37155, 0, 0, 0, '', 'Throw Torch effects 0-1 target Second Trough'),
(13, 3, 69228, 0, 2, 31, 0, 3, 37156, 0, 0, 0, '', 'Throw Torch effects 0-1 target Third Trough'),
(13, 4, 69228, 0, 0, 31, 0, 3, 36696, 0, 0, 0, '', 'Throw Torch effect 2 targets Armored Battleboar'),
(13, 4, 69228, 0, 0, 36, 0, 0, 0, 0, 0, 0, '', 'Throw Torch effect 2 target must be alive');
UPDATE `smart_scripts` SET `link` = 1 WHERE `entryorguid` IN (36727, 37155, 37156) AND `source_type` = 0 AND `id` = 0 AND `event_type` = 8 AND `action_type` = 33;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (36727, 37155, 37156) AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36696 AND `source_type` = 0 AND `id` BETWEEN 1 AND 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3669600, 3669601) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36727, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42345, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'First Trough - On Spellhit Throw Torch - Cast Cosmetic - Flame Patch'),
(37155, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42345, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Second Trough - On Spellhit Throw Torch - Cast Cosmetic - Flame Patch'),
(37156, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 42345, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Third Trough - On Spellhit Throw Torch - Cast Cosmetic - Flame Patch'),
(36696, 0, 1, 2, 8, 0, 100, 0, 69228, 0, 10000, 10000, 0, 33, 36696, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - On Spellhit Throw Torch - Credit the thrower'),
(36696, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 71597, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Cast Low Poly Fire on self'),
(36696, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - React Passive'),
(36696, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Auto Attack Off'),
(36696, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 26661, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Cast Fear on self (runs about burning)'),
(36696, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3669600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Run Script (die in 7 s)'),
(36696, 0, 7, 8, 11, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - On Respawn - React Aggressive'),
(36696, 0, 8, 9, 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Auto Attack On'),
(36696, 0, 9, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3669601, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Clear a frozen burn script (3669601 has no rows)'),
(3669600, 9, 0, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Script - Die');
DELETE FROM `creature` WHERE `guid` BETWEEN 146990000 AND 146990003;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`,
 `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`,
 `dynamicflags`) VALUES
(146990000, 36696, 1, 6452, 4879, 1, 1, '', 0, 0, -3361.36, -233.743, 61.4824, 0.15708, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(146990001, 36696, 1, 6452, 4879, 1, 1, '', 0, 0, -3355.31, -231.285, 61.8713, 3.36848, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(146990002, 36696, 1, 6452, 4879, 1, 1, '', 0, 0, -3391.91, -206.99, 61.8971, 4.69494, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(146990003, 36696, 1, 6452, 4879, 1, 1, '', 0, 0, -3405.19, -261.84, 61.7222, 4.17134, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0);
