-- Swamp of Sorrows: Legends of the Sunken Temple (27704) completes on entering the Hall of Masks.
--
-- Legion had no areatrigger_questender row for AreaTrigger 6327 (7.3.5 DB2: map 0, box 38x38x15 at -10283.2 -3953.1 -73.0),
-- and the quest's objective 252075 has ObjectID -1, so nothing ever counted it (MiscHandler.cpp HandleAreaTrigger ->
-- GetQuestsForAreaTrigger -> Player::AreaExploredOrEventHappens; QuestData.cpp registers an objective by itself only when its
-- ObjectID is a DB2 trigger): 27704 could never complete, and Step One .. Blessing (27705-27914) behind it were unreachable.
-- Sourced: wiki quest_27704 Notes ("Upon reaching the Hall of Masks ... the quest completes automatically"); Wowhead comment
-- 2010-11-24 [+10]; mop_world has the same pair (areatrigger_involvedrelation).
--
-- Adds: areatrigger_questender 6327 (Legion has no row for 6327 or for 27704). Idempotent: DELETE + INSERT of that one row.

DELETE FROM `areatrigger_questender` WHERE `id` = 6327 AND `quest` = 27704;
INSERT INTO `areatrigger_questender` (`id`, `quest`) VALUES
(6327, 27704); -- Hall of Masks found -> Legends of the Sunken Temple
