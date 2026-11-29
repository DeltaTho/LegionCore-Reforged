-- Durotar, Razorwind Canyon: the Dustwind Savage 3117 fights as both TDBs script it (Mangle, Dustwind below half health, flee
-- at 15 %). Legion has its rows but an empty AIName, so the generic AI cast its creature_template_spell list (Mangle 75930,
-- Dustwind 80215) on cooldown timers at any health and it never fled. Both TDBs and mop_world have AIName SmartAI on 3117; its
-- siblings 3115/3116/3118 already have it. SmartAI ignores the template spell list.
-- Removes UWOW's row 3117/1 ("Say Text at 15% HP", TALK group 0): 3117 has no creature_text and neither TDB has the row, so it
-- would only log a missing text at every flee. Rows 0 (flee), 2 (Mangle) and 3 (Dustwind at 50 %) are the TDBs' and stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3117 AND `source_type` = 0 AND `id` = 1 AND `action_type` = 1;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3117 AND `ScriptName` = '';
