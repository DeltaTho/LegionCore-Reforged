-- Azshara, 14408 Nine's Plan: the Mutant Goblin 36156 summoned in the Secret Lab archives attacks the players within
-- 20 yd again. Row 1's target 18 is SMART_TARGET_PLAYER_DISTANCE {maxDist, spell} in Legion (SmartScriptMgr.h:1262,
-- struct playerDistance {dist; spell} :1307-1311; SmartScript.cpp:3250-3265 searches dist and, with a spell, keeps only
-- players holding that aura). UWOW's (20, 0) was right; 2026_12_29_81 block 3 read it as PLAYER_RANGE {min, max} (that is
-- target 17) and wrote (0, 20): a radius of 0 for players with aura 20, so the director stood idle.
UPDATE `smart_scripts` SET `target_param1` = 20, `target_param2` = 0 WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` = 1 AND `target_type` = 18;
