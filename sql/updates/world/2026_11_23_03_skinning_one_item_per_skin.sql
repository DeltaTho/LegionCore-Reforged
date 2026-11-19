-- World-wide: skinning tables whose rows are shares of one result are rolled row by row (GroupId 0), so a skin can come up
-- empty or give two or three items. Legion's LootMgr puts a row with GroupId > 0 and MinCount > 0 into its group, and
-- LootGroup::Process rolls once over the group's explicit chances and adds the one item hit; ungrouped rows roll each on
-- their own (LootTemplate::Process). On retail a skin never comes up empty and gives one result; TDB 12.1 and 4.4.2
-- (885 entries each, identical) have 803 grouped (732 as one group summing to 100), 79 ungrouped with a 100 % row and
-- only 3 ungrouped below 100.
-- Co-drops stay out: items rolled beside the result, not instead of it. They are the items that make an entry's sum go
-- over 100 by their own share (the other rows still sum to ~100 without them: 37701 Crystallized Earth, 67495 Strange
-- Bloated Stomach, 72201 Plump Intestines, 103643 Dew of Eternal Morning, 111351 A Guide to Skinning in Draenor, 120945
-- Primal Spirit), and the items that stand in 10 or more entries beside a row of 99.5 % or more (the 7.x Blood of
-- Sargeras, Unbroken Claw/Tooth, meats, samples, technique books, Primal Sargerite). They keep rolling on their own, as do the QuestRequired rows.
-- An entry qualifies when it is wholly ungrouped, without reference or currency, has no row of 100 %, and its other rows
-- sum to 80-100.5 %, or to 100.5-103 % with no row of 98 % or more (shares with sampling noise; with a row of 98 % or
-- more the extra rows read as co-drops of a near-certain item and the entry is left alone). Its rows go into GroupId 1,
-- scaled to sum to 100, keeping their proportions and Min/MaxCount. Entries below 80 % (item lists that look incomplete)
-- and above 103 % are left for a separate decision.
-- Overwrites GroupId (0 -> 1) and Chance of 6594 Legion rows in 2307 entries (counted by SELECT 2026-11-19;
-- legion_impact.py cannot rewrite a multi-table UPDATE). Idempotent: a grouped entry no longer qualifies.
UPDATE `skinning_loot_template` s
JOIN (SELECT `Entry`,
             SUM(CASE WHEN `Item` NOT IN (37701, 67495, 72201, 103643, 111351, 120945, 124117, 124118, 124119, 124120, 124124, 124438,
        124439, 129746, 129860, 129862, 129864, 129865, 129866, 139893, 139894, 151568, 151866) THEN `Chance` ELSE 0 END) AS sm,
             MAX(CASE WHEN `Item` NOT IN (37701, 67495, 72201, 103643, 111351, 120945, 124117, 124118, 124119, 124120, 124124, 124438,
        124439, 129746, 129860, 129862, 129864, 129865, 129866, 139893, 139894, 151568, 151866) THEN `Chance` ELSE 0 END) AS mx
      FROM `skinning_loot_template` WHERE `QuestRequired` = 0 GROUP BY `Entry`
      HAVING MAX(`GroupId`) = 0 AND SUM(`Reference` <> 0) = 0 AND SUM(`Currency` <> 0) = 0
         AND sm >= 80 AND mx < 100 AND (sm < 100.5 OR (sm < 103 AND mx < 98))) x
  ON x.`Entry` = s.`Entry`
SET s.`GroupId` = 1, s.`Chance` = s.`Chance` * 100 / x.sm
WHERE s.`QuestRequired` = 0 AND s.`Item` NOT IN (37701, 67495, 72201, 103643, 111351, 120945, 124117, 124118, 124119, 124120, 124124, 124438,
        124439, 129746, 129860, 129862, 129864, 129865, 129866, 139893, 139894, 151568, 151866);
