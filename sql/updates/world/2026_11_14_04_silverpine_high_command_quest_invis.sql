-- Silverpine Forest, Forsaken High Command: the camp's Commander Belmont, his deathstalkers and High Warlord Cromush leave High
-- Command once Lordaeron is taken (they are at the Sepulcher afterwards), and Agatha is gone from it while she is the player's
-- companion on Fenris Isle (Rise, Forsaken taken until No Escape is turned in) and after Lordaeron.
-- Sourced: both TDBs (4.4.2, 12.1.0). Apply Quest Invis Zone 1 (83231) on Belmont and the deathstalkers (template addon, which also
-- kneels them: StandState 8 -> bytes1 8, SheathState 1 -> bytes2 1) and on the camp's Cromush (TDB guid 395645, here Legion's camp
-- spawn 446400), Apply Quest Invis Zone 3 (83988) on Agatha's High Command spawn (TDB guid 322163, AnimTier 3 / VisFlags 1 ->
-- bytes1 50397184, as Legion's template addon). The detections that reveal them, Detect: Quest Invis Zone 1 (83232) and Zone 3
-- (83989) on area 5369, are the Sepulcher file 2026_11_14_25's: THIS FILE MUST LAND WITH IT, or these four are invisible to everyone.
-- Cromush's aura is on his camp spawn, not his template: The Warchief Cometh summons 44640 too (file 01), and that copy must stay
-- visible during the scene. A creature_addon row by guid replaces the template addon completely (Legion's 44640 template addon now
-- has no aura; Agatha's guid row repeats her template's hover bytes).
-- Legion had none of these rows (no creature_addon for 446400 or 129505, no template addon for 44789/44790).

DELETE FROM `creature_template_addon` WHERE `entry` IN (44789, 44790);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(44789, 0, 0, 8, 1, 0, '83231'),
(44790, 0, 0, 8, 1, 0, '83231');

DELETE FROM `creature_addon` WHERE `guid` IN (446400, 129505);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(446400, 0, 0, 0, 0, 0, '83231'),
(129505, 0, 0, 50397184, 1, 0, '83988');
