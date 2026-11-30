-- Hillsbrad Foothills: MoP (mop_world) has 19 of the 34 Sludge Guards 47786 hold their rifle (emote 385 STATE_HOLD_RIFLE,
-- a state emote in 7.3.5 Emotes: EmoteSpecProc 2, AnimID 110) by creature_addon; Legion had none. Spawns matched by entry
-- and position: every one sits exactly (0.0 yd) on a MoP spot, the next Legion Sludge Guard 3.9 yd or more away. The other
-- 15 stand as before. The other Sludge Guard, 48083, has no emote in MoP (template or spawn) and gets none.
-- A creature_addon row replaces the template addon, so each row carries the template's columns after 2026_12_07_21
-- (bytes1 0, bytes2 257, auras '89285'). None of these spawns had a creature_addon row.
DELETE FROM `creature_addon` WHERE `guid` IN (130748,130749,130750,130998,131249,131250,131251,131252,131253,131259,131327,131348,131356,131357,131428,131431,131432,131433,131434);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(130748, 0, 0, 0, 257, 385, '89285'),
(130749, 0, 0, 0, 257, 385, '89285'),
(130750, 0, 0, 0, 257, 385, '89285'),
(130998, 0, 0, 0, 257, 385, '89285'),
(131249, 0, 0, 0, 257, 385, '89285'),
(131250, 0, 0, 0, 257, 385, '89285'),
(131251, 0, 0, 0, 257, 385, '89285'),
(131252, 0, 0, 0, 257, 385, '89285'),
(131253, 0, 0, 0, 257, 385, '89285'),
(131259, 0, 0, 0, 257, 385, '89285'),
(131327, 0, 0, 0, 257, 385, '89285'),
(131348, 0, 0, 0, 257, 385, '89285'),
(131356, 0, 0, 0, 257, 385, '89285'),
(131357, 0, 0, 0, 257, 385, '89285'),
(131428, 0, 0, 0, 257, 385, '89285'),
(131431, 0, 0, 0, 257, 385, '89285'),
(131432, 0, 0, 0, 257, 385, '89285'),
(131433, 0, 0, 0, 257, 385, '89285'),
(131434, 0, 0, 0, 257, 385, '89285');
