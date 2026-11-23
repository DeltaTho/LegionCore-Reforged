-- Badlands: Rhea 46654 also offers The Wrath of a Dragonflight 27829 / 27894, for a player who abandoned it or whose companions
-- are not at hand.
--
-- Legion (read 2026-11-22): only the companions start 27829 / 27894 (creature_queststarter 46855 / 46856 / 46857 and
--   47021 / 47022 / 47024); Rhea already ends both (creature_questender 46654).
-- Sourced: "re-taking the quest from each of the toons who can give it to me (Eric, Olaf and Rhea)" (62855 2011-01-21 [+4]);
--   PortraitGiver Rheastrasza 35212 on 27829 (Legion's quest_template). She offers it only to a player who can take it (all three
--   training quests rewarded, 2026_11_30_64).
-- Where she is seen (scope B's 2026_11_30_18 windows): the Dragon's Mouth copy (Legion's guid 260259) and the New Kargath copy
--   from Into the Dragon's Mouth 27826 / New Kargath 27889 taken until The Hidden Clutch 27832 / 27897 is taken, which covers the
--   whole time 27829 / 27894 can be taken. Her ScriptName and copies are B's; this file adds only the two starter rows.
-- Legion rows: none removed (no 46654 row for 27829 / 27894 existed).

DELETE FROM `creature_queststarter` WHERE `id` = 46654 AND `quest` IN (27829, 27894);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(46654, 27829),
(46654, 27894);
