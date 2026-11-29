-- Durotar, Valley of Trials: a ghost finds the Valley's Spirit Healer, new orcs face Kaltunk, Gato cannot be attacked,
-- Galgar scolds Duokna only when she dances, and Sarkoth, Yarrog and Thazz'ril's Pick come back sooner.

-- Graveyard. Area 363 (the Valley) has parent 6451, so a player dying there is in zone 6451 (Map::GetZoneId), and
-- game_graveyard_zone had no row for 6451: ObjectMgr::GetClosestGraveYard logs "does not have a linked graveyard" and
-- returns nothing, the ghost is left on its corpse and the Spirit Healer at the Valley graveyard (guid 145999) is never
-- reached. Sourced: both TDBs link WorldSafeLocs 709 ("Durotar, Valley of Trials") to 6451; Legion's own 709 row for zone 14
-- uses faction 67 (Horde), kept here.
DELETE FROM `game_graveyard_zone` WHERE `id` = 709 AND `ghost_zone` = 6451;
INSERT INTO `game_graveyard_zone` (`id`, `ghost_zone`, `faction`) VALUES (709, 6451, 67);

-- A new orc is created facing Kaltunk (3 yd north of the start point, Legion spawn 81375) instead of looking south-west (4.72).
-- Sourced: both TDBs playercreateinfo orientation 0 for the seven orc classes that start here. The death knight row
-- (Ebon Hold) is not touched.
UPDATE `playercreateinfo` SET `orientation` = 0 WHERE `race` = 2 AND `map` = 1 AND `zone` = 14 AND `class` IN (1, 3, 4, 7, 8, 9, 10);

-- Gato (63296), the monk trainer, had unit_flags 0: an Alliance player (his faction 1734 is Horde, enemy group Alliance) or a
-- hostile NPC could fight him. Every other Valley trainer has 768 (IMMUNE_TO_PC | IMMUNE_TO_NPC), as TDB 12.1 has Gato.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` = 63296;

-- Galgar (9796) had his own out-of-combat line every 60-62 s ("On Duokna Dance Galbar talk"), so he scolded an empty table
-- and doubled the line Duokna's action list (315800 id 2) already has him say while she dances. Neither TDB gives Galgar any
-- SmartAI; Duokna's rows (3158, 315800: identical to both TDBs) stay. Removes Legion's smart_scripts 9796 id 0, the
-- creature's only row, and its AIName (Talk through Duokna's target 19 does not need Galgar's AI).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 9796 AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 9796 AND `AIName` = 'SmartAI';

-- Respawns. Thazz'ril's Pick (178087, a consumable chest that despawns when looted) "There is a 10 second respawn time"
-- (wiki, Cataclysm page) and "15 second respawn time" (Wowhead 2010-09-22, pre-revamp): 10 s; at 120 s a second player waits in the
-- cave. Sarkoth (3281) "every 90 seconds" and Yarrog (3183) "90-120 s", "2 min" (Wowhead, late comments, 2021 for Sarkoth); Legion's 120 s is
-- the value of every spawn in this box in both TDBs. The user's rule when sources disagree: the less grindy value, 90 s.
UPDATE `gameobject` SET `spawntimesecs` = 10 WHERE `id` = 178087 AND `guid` = 20437;
UPDATE `creature` SET `spawntimesecs` = 90 WHERE (`id` = 3281 AND `guid` = 81346) OR (`id` = 3183 AND `guid` = 81533);
