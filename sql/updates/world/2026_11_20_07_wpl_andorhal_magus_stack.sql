-- Western Plaguelands, Andorhal: one Desiccated Magus instead of three on the same spot at (1331.6, -1451.0).
-- Legion before: Desiccated Magus 44315 137534, 137891 and 137892 stood 0.11-0.30 yd apart (the same sniffed creature recorded three
-- times: TDB 4.4.2 has the same three rows, 327969 / 328326 / 328327; Legion's Andorhal Scourge is that TDB spawn for spawn).
-- Every other Magus, Spearman and Behemoth pair of the town stands 0.9-1.3 yd apart and is kept (two creatures can stand there).
-- Ours: which two go (the later sniff rows). Removes creature 137891, 137892 (44315; no addon, formation, pool or event rows).
DELETE FROM `creature` WHERE `id` = 44315 AND `guid` IN (137891,137892);
