-- Hillsbrad Foothills: auras that UWOW's import put in creature_template_addon, so every spawn of the entry had them, while
-- MoP (mop_world) has them on some spawns only, by creature_addon, or not at all. TDB 4.4.2/12.1 have none of them on a
-- template or a spawn. Spawns are matched by entry and position (the Legion spawns sit exactly on MoP's spots).
-- A creature_addon row replaces the template addon completely, so each row repeats the template's columns (SheathState 1 ->
-- bytes2 1). None of these spawns had a creature_addon row; no SmartAI or C++ uses the auras (the generic AI never casts
-- Spyglass 80681 from the SI:7 spell list: CanAutoCast refuses a permanent aura on a target other than the caster).

-- Stormpike Soldier 48878 (Decimation 28566): all 24 wore Chef's Hat 91154. MoP: the one cook at the Cookpot, 176499 ->
-- 130641 (0 yd), chopping (emote state 234 STATE_WORK_CHOPWOOD, as MoP's row).
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 48878;
DELETE FROM `creature_addon` WHERE `guid` = 130641;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(130641, 0, 0, 0, 1, 234, '91154');

-- SI:7 Operative 48741: all 10 peered through a Spyglass 80681. MoP: 6 of 10, 176027 -> 130425, 176134 -> 130424,
-- 176135 -> 130428, 176136 -> 130423, 176137 -> 130429, 176427 -> 130511 (all 0 yd).
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 48741;
DELETE FROM `creature_addon` WHERE `guid` IN (130423,130424,130425,130428,130429,130511);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(130425, 0, 0, 0, 1, 0, '80681'),
(130424, 0, 0, 0, 1, 0, '80681'),
(130428, 0, 0, 0, 1, 0, '80681'),
(130423, 0, 0, 0, 1, 0, '80681'),
(130429, 0, 0, 0, 1, 0, '80681'),
(130511, 0, 0, 0, 1, 0, '80681');

-- Sludge Guard 47786: all 34 cast Blight Spray 88945 (a 5 s cone of 88946 at enemies in front) at each spawn and evade. No
-- MoP spawn or template has it (MoP and TDB 12.1: only the backpack 89285); the other Sludge Guard, 48083, casts it in combat by SmartAI. Dropped.
UPDATE `creature_template_addon` SET `auras` = '89285' WHERE `entry` = 47786;

-- Risen Hillsbrad Peasant 47861: all 25 channelled Eat Face 89189 (6 s, periodic 89190) at each spawn and evade. No MoP spawn
-- or template has it; MoP casts Eat Face 89272 in combat, which Legion's spell list already holds. Dropped.
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 47861;
