-- Echo Isles: a Wildmane Cat's Wild Pounce kills the Docile Island Boar it lands on ("There be cats killing our boars").
-- The boar already has the TDB SmartAI rows (38141 ids 0-1: spell hit 71232 -> die, despawn 2 s later), but its AIName was
-- empty, so the core never ran them (a creature with rows and no AIName ignores them). unit_flags is already 32768 in Legion
-- (no IMMUNE_TO_NPC), and the cat's half (38046 id 2) is in place.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38141 AND `ScriptName` = '';
