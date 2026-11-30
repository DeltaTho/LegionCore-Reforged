-- Mulgore: four wildlife spawns that stood on another of their kind go (two Palemane Tanners, three Prairie Wolves and two
-- Swoops pulled as one).
-- Legion's own doubles, not MoP's: MoP's 134 deletes name LoA's Cataclysm-import copies (26xxxx), which world_legion
-- never had (Legion's wildlife counts equal TDB 12.1 for most entries). These four are pairs under 3 yd in Legion's later
-- 169xxx batch where TDB 12.1 has one spawn or none within 5 yd (legion_lint L16b; same rule as 2026_11_16_86):
--   169871 Palemane Tanner 2949, 0.40 yd from 169813 (TDB 12.1 one Tanner, 294732, 3 yd away)
--   169583 Prairie Wolf 2958, 2.38 yd from 93716 (93716 is TDB 12.1 294756's exact spot)
--   169879 Prairie Wolf 2958, 0.58 yd from 169730 (TDB 12.1 none within 5 yd)
--   169573 Swoop 2970, 1.9 yd from 169501 (TDB 12.1 none within 5 yd)
-- Rechecked 2026-11-30 on world_legion: no creature_addon, pool, game event, formation or guid SmartAI row ties to them.
-- Ours: keeping the earlier guid of each pair.
DELETE FROM `creature` WHERE `id`=2949 AND `guid`=169871;
DELETE FROM `creature` WHERE `id`=2958 AND `guid` IN (169583,169879);
DELETE FROM `creature` WHERE `id`=2970 AND `guid`=169573;
