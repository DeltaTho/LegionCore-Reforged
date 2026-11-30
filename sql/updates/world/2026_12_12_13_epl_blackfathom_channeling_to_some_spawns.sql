-- Eastern Plaguelands: Blackfathom Channeling 8734 that UWOW's import put in creature_template_addon, so every spawn of five
-- cultist entries had it, while MoP (mop_world) has it on single spawns only, by creature_addon, and neither TDB has it at all.
-- Spawns are matched by entry and position (the Legion spawns sit exactly on MoP's spots, 0 yd). A creature_addon row replaces
-- the template addon completely, so each row repeats the template's columns (bytes2 1, and any aura the template keeps).
-- Kept in the templates: 8546 Dark Adept 3417 (MoP's template has it too), 8550 Shadowmage 16592 Shadowform. The cultists'
-- own SmartAI already casts 8734 (8547 on reset) and Shadowform (8550 on respawn and evade, 8553 out of combat), as in MoP,
-- so Shadowform on the template is not touched. MoP's two Shadowform-only Shadowmage rows (126350, 126354) therefore need no row.
UPDATE `creature_template_addon` SET `auras` = '3417' WHERE `entry` = 8546;
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (8547,8553,8561);
UPDATE `creature_template_addon` SET `auras` = '16592' WHERE `entry` = 8550;
DELETE FROM `creature_addon` WHERE `guid` IN (126424,125999,126360,126480,126096,127578,127579,127581,127584,127587,127647,127648,127649,127650,127651,127652,127653);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(126424, 0, 0, 0, 1, 0, '3417 8734'),
(125999, 0, 0, 0, 1, 0, '8734'),
(126360, 0, 0, 0, 1, 0, '8734'),
(126480, 0, 0, 0, 1, 0, '16592 8734'),
(126096, 0, 0, 0, 1, 0, '8734'),
(127578, 0, 0, 0, 1, 0, '8734'),
(127579, 0, 0, 0, 1, 0, '8734'),
(127581, 0, 0, 0, 1, 0, '8734'),
(127584, 0, 0, 0, 1, 0, '8734'),
(127587, 0, 0, 0, 1, 0, '8734'),
(127647, 0, 0, 0, 1, 0, '8734'),
(127648, 0, 0, 0, 1, 0, '8734'),
(127649, 0, 0, 0, 1, 0, '8734'),
(127650, 0, 0, 0, 1, 0, '8734'),
(127651, 0, 0, 0, 1, 0, '8734'),
(127652, 0, 0, 0, 1, 0, '8734'),
(127653, 0, 0, 0, 1, 0, '8734');
