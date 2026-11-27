-- Resistance is Futile (27423) is "automatically given when walking a few steps outside the area where you accept A Man Named
-- Godfrey" (warcraft.wiki.gg). 2026_11_14_36 offers it from area triggers 6256-6259 on entering, but Belmont, who gives A Man
-- Named Godfrey, stands inside 6256 (radius 30): a player hands in Fall Back! there and walks out of the trigger without ever
-- entering it with the quest available, and is offered it only at 6257/6258 (15-yd spots) or the 6259 band 240 yd west.
-- 6256 gets a script that offers it on leaving as well as entering (at_silverpine_emberstone_resistance_is_futile);
-- 6257-6259 keep their SmartAI offers.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 6256 AND `source_type` = 2;
DELETE FROM `areatrigger_scripts` WHERE `entry` = 6256;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6256, 'at_silverpine_emberstone_resistance_is_futile');
