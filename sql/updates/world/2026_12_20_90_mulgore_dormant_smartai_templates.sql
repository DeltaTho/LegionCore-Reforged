-- Mulgore, ledger rows 4 / 7 / 38 (MoP PR-15 ability waves 6d8f6c15 / d9db430a, restore d012613c): 13 SPAWNED Legion creature
-- templates whose smart_scripts rows never run because creature_template.AIName is '' (SmartAI::Permissible() is true only for
-- AIName 'SmartAI', CreatureAISelector.cpp selectAI; no ScriptName on any of them). TDB 12.1 and MoP both have AIName
-- 'SmartAI' on all 13 and the same casts: Bristleback 81653 on spawn (2952 Bristleback Invaders, 132 spawns), Shoot 95826
-- (the eleven named Braves 3210-3214, 3217, 3219-3223: one spawn each), Quillhorn 81691 ("Pokey" Thornmantle 43720).
-- Legion's own rows (UWOW's archer template, live on other entries) are kept as they are; only the flag that lets them run
-- is set. The creature_template_spell lists AggressorAI ran meanwhile stay unused (every list spell has a row, except
-- 43720's Bristleback, which TDB and MoP do not give him in combat either).
-- Guarded (AIName = '' AND ScriptName = ''), so a replay or another section's identical change does nothing.
-- Left out on purpose: 2981 Chief Hawkwind (quest 24861 accept row, scope CN); 10599/10600 (scope D, MoP row 147); and 5787,
-- 36832, 37175, 37178, 43613, which have no Legion spawn (MoP-only Cataclysm leftovers, none in TDB 12.1).
UPDATE `creature_template` SET `AIName` = 'SmartAI'
WHERE `entry` IN (2952, 3210, 3211, 3212, 3213, 3214, 3217, 3219, 3220, 3221, 3222, 3223, 43720)
  AND `AIName` = '' AND `ScriptName` = '';
