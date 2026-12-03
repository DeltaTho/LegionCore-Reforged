-- Kezan: Hired Looters (35234) run over by the Hot Rod during Robbing Hoods (14121) put their Stolen Loot straight into
-- the driver's bags; pushed outside the quest, they let the car go. Script npc_kezan_hired_looter (kezan.cpp) derives from
-- SmartAI, so the template's SmartAI row 0 (Torch Toss 6257, TDB) keeps running; AIName stays SmartAI.
-- Overwrites creature_template 35234 ScriptName '' (Legion had no script for the looters).
UPDATE `creature_template` SET `ScriptName` = 'npc_kezan_hired_looter' WHERE `entry` = 35234;
