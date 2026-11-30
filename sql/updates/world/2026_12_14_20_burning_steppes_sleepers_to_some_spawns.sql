-- Burning Steppes: "Cosmetic - Sleep Zzz Breakable" 78677 (a DUMMY aura, only the Zzz pose, no stun) sat in the
-- creature_template_addon of Blackrock Sorcerer 7026, Blackrock Slayer 7027 and Firegut Reaver 48120 (UWOW's import), so all 54
-- spawns of the three lay asleep. MoP (mop_world) has no such template aura and puts 78677 on single spawns by creature_addon:
-- 1 of 20 Sorcerers, 3 of 13 Slayers, 2 of 21 Reavers; TDB 12.1 has it on no template. Smolderthorn Shaman 48118 keeps it
-- (MoP and TDB both have it on the template). Spawns are matched by entry and position (each sits 0.0-0.9 yd from MoP's):
--  7026: MoP 165388 (-8066.76,-1762.61) -> 95037 (0.9 yd)
--  7027: MoP 165357 (-8067.4,-1763.3) -> 95038 (0.9 yd), 165368 -> 95032 (0.0), 165400 -> 95040 (0.0)
--  48120: MoP 165865 -> 94851 (0.0), 166200 -> 94888 (0.0)
-- A creature_addon row replaces the template addon completely, so each row repeats the template's other columns (7026:
-- bytes1 0 / bytes2 1; 7027: bytes1 1 / bytes2 1; 48120: bytes1 0 / bytes2 1) and the aura the template keeps: Firegut Reaver
-- keeps Firegut Chili 91279 (7026 and 7027 keep nothing). None of the six spawns had a creature_addon, pool, game_event or
-- formation row; no src code or SmartAI uses 78677 on these entries.
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (7026, 7027);
UPDATE `creature_template_addon` SET `auras` = '91279' WHERE `entry` = 48120;
DELETE FROM `creature_addon` WHERE `guid` IN (95037,95038,95032,95040,94851,94888);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(95037, 0, 0, 0, 1, 0, '78677'),
(95038, 0, 0, 1, 1, 0, '78677'),
(95032, 0, 0, 1, 1, 0, '78677'),
(95040, 0, 0, 1, 1, 0, '78677'),
(94851, 0, 0, 0, 1, 0, '78677 91279'),
(94888, 0, 0, 0, 1, 0, '78677 91279');
