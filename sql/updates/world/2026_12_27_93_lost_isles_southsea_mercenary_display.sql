-- The Lost Isles (Slave Pits): the Southsea Mercenaries (39449) are ordinary hostile pirates again; the five lying at
-- the orc scouts' camp below Town-in-a-Box are corpses. Takes back 2026_12_23_62 (94e4b733), which made all 31
-- untargetable from the template flags of TDB 4.4.2 / 12.1.
-- Those template flags are the sniffed state of the corpses, not of the living: TDB 12.1 has 0x22040300 (IMMUNE_TO_PC |
-- IMMUNE_TO_NPC | STUNNED | NOT_SELECTABLE | 0x20000000 feign death), and both TDBs give exactly five spawns the aura
-- 29266 "Permanent Feign Death" (guids 394818, 394961, 394965, 394968, 394969), all at the orc camp.
-- The living ones are fought on retail: Wowhead lists 39449 as hostile, level 9-10, with 100268 looted kills and 6566
-- pickpockets (retail page) / 1088 looted kills (Cataclysm Classic page), the ability 75361 "Swashbuckling Slice" (what
-- Legion's SmartAI row casts), and a quest 25214 comment: "While killing the pirates you can obtain several Slave Pits
-- Cage Keys" (52575, in Legion's loot of 39449 at 50%).

-- Template: back to Legion's own 0x8000 (hostile, selectable, attackable).
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~0x2000300 WHERE `entry` = 39449;

-- The five corpses, matched to the TDB spawns by position (same coordinates to 0.1 yd):
-- 242891 = 394818, 242879 = 394961, 242889 = 394965, 242878 = 394968, 242888 = 394969.
-- Flags as the zone's other feign-death corpses (38531: spawn unit_flags 0x2008300 + aura 29266); bytes2 1 keeps the
-- template addon's sheath state, which a spawn addon row replaces.
UPDATE `creature` SET `unit_flags` = 0x2008300, `MovementType` = 0, `spawndist` = 0
WHERE `guid` IN (242878, 242879, 242888, 242889, 242891) AND `id` = 39449;

DELETE FROM `creature_addon` WHERE `guid` IN (242878, 242879, 242888, 242889, 242891);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(242878, 0, 0, 0, 1, 0, '29266'),
(242879, 0, 0, 0, 1, 0, '29266'),
(242888, 0, 0, 0, 1, 0, '29266'),
(242889, 0, 0, 0, 1, 0, '29266'),
(242891, 0, 0, 0, 1, 0, '29266');
