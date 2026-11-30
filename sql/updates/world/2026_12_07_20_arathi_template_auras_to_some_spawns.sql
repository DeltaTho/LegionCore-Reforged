-- Arathi Highlands: two auras that UWOW's import put in creature_template_addon, so every spawn of the entry had them, while
-- MoP (mop_world) has them on single spawns only, by creature_addon. TDB 4.4.2/12.1 have neither on the template nor a spawn.
-- Spawns are matched by entry and position (the Legion spawns sit exactly on MoP's spots).
-- A creature_addon row replaces the template addon completely, so each row repeats the template's columns (SheathState 1 ->
-- bytes2 1, and any aura the template keeps). None of these spawns had a creature_addon row; no SmartAI or C++ uses the auras.

-- Syndicate Thief 24477: all 22 slept (Sleeping Sleep 42648, a self-stun that breaks on damage or a hit). MoP: 2 of 35
-- spawns asleep: 160662 -> 97695 (0 yd), 161239 -> 97692 (2.1 yd). The others stand awake. Once woken a thief fights as
-- before: the generic AI never re-casts 42648 on itself (CanAutoCast refuses a permanent aura on a target other than the
-- caster), and an evade puts only these two back to sleep (addon reload).
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 24477;
DELETE FROM `creature_addon` WHERE `guid` IN (97692,97695);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(97695, 0, 0, 0, 1, 0, '42648'),
(97692, 0, 0, 0, 1, 0, '42648');

-- Syndicate Magus 2591: all 7 channelled Arcane Channeling 32783. MoP: one of 12, 161250 -> 97675 (0 yd). Frost Armor 12544
-- stays on the template (MoP casts it out of combat on every magus by SmartAI), so 97675's row carries both.
UPDATE `creature_template_addon` SET `auras` = '12544' WHERE `entry` = 2591;
DELETE FROM `creature_addon` WHERE `guid` = 97675;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(97675, 0, 0, 0, 1, 0, '12544 32783');
