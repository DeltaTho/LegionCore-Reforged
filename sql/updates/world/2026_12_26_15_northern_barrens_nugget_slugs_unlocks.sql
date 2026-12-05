-- Northern Barrens: Miner's Fortune (29015, Brak) and Return to Samophlanger (14004, Wenikee) are offered after Nugget Slugs
-- (29027), not before it.
-- Legion: both have PrevQuestID 0, so Brak offers 29015 to anyone and Wenikee offers 14004 together with 29027 as soon as
-- Wenikee Boltbucket (29026) is handed in, skipping the slugs. Sourced: Wowhead 2011-08-12 [+5] on 29027 "Unlocks quest
-- 14004 and quest 29015", 2011-03-10 [+14]; 2010-12-31 thread on 14004 (+4/+10/+5); MoP 68f3820c / 94039024 (G5, H7);
-- neither TDB carries the 29015 gate. The rest of the chain is Legion's and stays: 29026 (Brak, no prerequisite here) ->
-- 29027 (Prev 29026) -> 14004 -> 14006 (Prev 14004) -> 29094; 14004 keeps NextQuestID 14006. No quest loses its giver:
-- 29027 is always reachable from Brak's 29026, and its slugs drop from the 26 Tool Buckets at the farm.
UPDATE `quest_template_addon` SET `PrevQuestID` = 29027 WHERE `ID` IN (29015, 14004);
