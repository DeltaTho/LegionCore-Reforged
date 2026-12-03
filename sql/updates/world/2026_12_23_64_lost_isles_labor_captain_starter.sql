-- Durotar / goblin hand-off: Saurfang (14720), who takes Message for Garrosh (25267), offers Report to the Labor Captain (25275).
-- (dossier L6b, gate hand-off H-5; Legion-only).
-- Legion before: 25267's only spawned ender is High Overlord Saurfang 14720 (guid 264165, Grommash Hold, mask 1); 25275's
-- starters are Garrosh 39605 and Vol'jin 86832, neither spawned in Legion, so a goblin who hands in 25267 gets no follow-up
-- (25267 RewardNextQuest 25275 opens a pop-up only when the giver starts that quest, Player::GetNextQuest Player.cpp:18876 /
-- QuestHandler.cpp:493) and the only road to Azshara is the 28496 board (ExclusiveGroup 25275).
-- Sourced: TDB 12.1 25267 enders 14720 + 86832 (Saurfang is the post-Cata hand-in), 7.3.5 DB2 spells 74031 / 74032
-- "Message For Saurfang" (the 7.x form of the 25267 ride); 25275 starters in both TDBs = the warchief of the day (Garrosh in
-- 4.x, Vol'jin in 6.x). Saurfang as 25275's starter is the 7.x warchief stand-in (inferred: no 7.x sniff of the starter).
-- Keeps 39605 / 86832 rows. 25275 stays goblin-only (AllowableRaces 256), PrevQuestID 25267, ExclusiveGroup 25275 with 28496.
DELETE FROM `creature_queststarter` WHERE `id` = 14720 AND `quest` = 25275;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES (14720, 25275);
