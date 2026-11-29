-- Durotar, Razor Hill, Day of the Dead (game_event 51): the Cheerful Orc Spirit 34477 offers The Grateful Dead 14175 and the
-- Cheerful Troll Spirit 34482 offers The Grateful Dead 14177. Legion had them as enders only (creature_questender 34477/14175,
-- 34482/14177) and no starter of any kind, so neither quest could be taken. Both TDBs (4.4.2 and 12.1.0, VerifiedBuild 46366)
-- have exactly these two starter rows; the spirits (259679, 259681) spawn on event 51 with npcflag 2.
DELETE FROM `creature_queststarter` WHERE (`id` = 34477 AND `quest` = 14175) OR (`id` = 34482 AND `quest` = 14177);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (34477, 14175), (34482, 14177);
