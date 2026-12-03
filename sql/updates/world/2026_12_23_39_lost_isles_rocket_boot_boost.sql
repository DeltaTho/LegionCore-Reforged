-- The Lost Isles, Lost Peak (24952 Rocket Boot Boost): Coach's accept line, and the boost works where Coach stands.
--
-- 1. Coach's Rocket Boot Boost accept line: Legion's group 1 is "This should be good!" (BroadcastText 117445, a 7.x text
--    of no known Coach source). TDB 12.1 and 4.4.2: 38738/1 "You're going to love this!" (BroadcastText 50083, emote 273).
UPDATE `creature_text` SET `Text` = 'You''re going to love this!', `BroadcastTextID` = 50083, `Emote` = 273
WHERE `CreatureID` = 38738 AND `GroupID` = 1 AND `ID` = 0 AND `BroadcastTextID` = 117445;


-- 2. Rocket Boot Boost 24952: the Rockin' Powder Infused Rocket Boots (52032 -> 72971) need spell focus 1648 within the
--    focus object's radius; no object of focus 1648 is spawned, so the cast only passes through Spell::CheckCast's
--    fallback (within 20 yd of 72971's spell_target_position = the landing spot beside Hobart in the caldera): the player
--    must walk down to Hobart to "jump" there. Spawn the template's own focus object 202362 "Coach Crosscheck Spell Focus"
--    (type 8, focus 1648, radius 5, display 5811 = the invisible display of 25 spell-focus templates) on Coach's Lost Peak
--    spot (Legion guid 241835, 8192).
--    Sourced: comment 2010-12-07 [+33] ("stand on the quest giver and use the boots"); 72971 RequiresSpellFocus 1648;
--    template 202362. Ours: the spawn (neither TDB spawns 202362), its position and mask.
DELETE FROM `gameobject` WHERE `guid` = 25951750;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `AiID`, `state`, `isActive`, `personal_size`) VALUES
(25951750, 202362, 648, 4720, 4899, 1, 8192, '', 1463.27, 2044.97, 225.834, 0, 0, 0, 0, 1, 120, 255, 0, 1, 0, 0);

