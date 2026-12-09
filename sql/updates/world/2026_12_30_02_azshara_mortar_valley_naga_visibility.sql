-- Azshara, First Degree Mortar (14471) / In The Face! (14472): the Spitelash Myrmidons of the mortar valley are there
-- only for a player on those quests, and are seen from the mortars.
-- Port of MoP (2026_12_17_84, final state), adapted to Legion's spawns.
-- What the player sees: the valley below the Gallywix Defense Post is empty until First Degree Mortar is accepted; then
-- 64 Spitelash Myrmidons stand in it, seen from the mortars on the ridge and from the valley floor, until In The Face!
-- is handed in. They do not see a player who cannot see them (WorldObject::CanDetectInvisibilityOf is mutual for
-- units). The two Myrmidons and two Screamers of the north-east group (area 1233, by Warlord Krellian) stay visible to
-- everybody. Before: all 66 stood there for every passer-by, and from the mortars (68-80 yd out, 43 yd up) most were
-- beyond the 90 yd continent visibility.
-- Sourced: TDB 12.1.0 creature_template_addon 6196 auras 49414 (Generic Quest Invisibility 1) with
-- visibilityDistanceType 3 (large); Wowhead's map shows no valley group (6196 2011-11-18 [+2]).
-- Ours: the detection window (49416 by spell_area in areas 1221 Ruins of Eldarath and 1233 Forlorn Ridge, from the
-- accept of 14471 until 14472 is rewarded), and 200 yd.
-- Invisibility and not a phase, on purpose: the mortar shell 69281 selects its targets by conditions (2026_12_30_03),
-- which ignores invisibility, and a charmed mortar detects with its gunner (WorldObject::CanDetect).

-- 1. The aura on the entry (Legion's 66 spawns have no creature_addon rows; 6196 is spawned nowhere else).
UPDATE `creature_template_addon` SET `auras` = '49414' WHERE `entry` = 6196;
--    The north-east pair keeps an aura-less addon row of its own (a spawn row wins over the entry's:
--    Creature::GetCreatureAddon). Legion guids, matched by entry.
DELETE FROM `creature_addon` WHERE `guid` IN (99066, 99077);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`)
SELECT `guid`, 0, 0, 0, 1, 0, '' FROM `creature` WHERE `guid` IN (99066, 99077) AND `id` = 6196;

-- 2. Seen from the ridge. A template VisibilityDistance also makes the spawns active objects (Creature.cpp:1446), so
--    the far end of the valley is updated (corpses decay, spawns return) while a gunner is at the mortars.
UPDATE `creature_template` SET `VisibilityDistance` = 200 WHERE `entry` = 6196;

-- 3. The detection: 14471 incomplete, complete or rewarded (74) and 14472 not rewarded (11 = none, complete,
--    incomplete). SpellArea::IsFitToRequirements reads both masks as allowed statuses.
DELETE FROM `spell_area` WHERE `spell` = 49416 AND `area` IN (1221, 1233) AND `quest_start` = 14471;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`,
    `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 1221, 14471, 14472, 0, 0, 0, 0, 2, 1, 74, 11),
(49416, 1233, 14471, 14472, 0, 0, 0, 0, 2, 1, 74, 11);
