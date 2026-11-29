-- Echo Isles, Spitescale Cove: Vol'jin on the hill above the cove (38225) also offers An Ancient Enemy (24814), as Morakki
-- does at the cavern mouth. A player who finished No More Mercy and Territorial Fetish and walked up the hill without taking
-- 24814 from Morakki can take it from Vol'jin and start the event at once. Legion had Morakki (38442) as the only starter;
-- Vol'jin carried the questgiver flag (npcflag 3) with nothing to give.
-- Sourced: creature_queststarter (38225, 24814) in TDB 4.4.2 and 12.1.0 alike. Prerequisites are unchanged (24814's own).
-- New row only; nothing removed or overwritten. While the event runs Vol'jin has no questgiver flag (the C++ removes it).
DELETE FROM `creature_queststarter` WHERE `id` = 38225 AND `quest` = 24814;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(38225, 24814);
