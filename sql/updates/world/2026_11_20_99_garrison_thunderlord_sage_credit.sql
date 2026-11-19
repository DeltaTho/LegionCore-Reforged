-- Frostfire Ridge, Magnarok: Treasure Contract: The Thunderlord Sage (37914) has two objectives, "Find Argoram" (areatrigger
-- 10359, the event objective) and then "Search Argoram for Clues" (kill credit 90192 "Credit Bunny", sequenced). Nothing gives the
-- second one: its credit spell 179789 (SPELL_EFFECT_KILL_CREDIT2 90192) is cast by nothing in world_legion or the core, Argoram
-- 90192 is a credit bunny with no spawn, and TDB 12.1 has no spawn, spellclick or script for either (no sniffed source exists).
-- Until the core's "an event or area credit fills only its own objective", entering 10359 filled the search objective too and
-- completed the quest; after it, the quest stopped at "Find Argoram".
-- Ours (no retail source to follow): reaching Argoram gives both objectives, as the quest played before. Areatrigger 10359 gets a
-- SmartTrigger script: CALL_AREAEXPLOREDOREVENTHAPPENS 37914 sets "Find Argoram" (a SmartTrigger consumes the trigger before
-- HandleAreaTrigger's quest code, so the script must report the event itself), then CALL_KILLEDMONSTER 90192 to the player
-- who stepped in (SmartScript's areatrigger branch) completes the quest. Both are no-ops for a player without 37914 in his log.
-- 10359 has no Legion areatrigger_scripts, smart_scripts, areatrigger_questender, teleport, tavern or condition row; only
-- 37914 uses it.
DELETE FROM `areatrigger_scripts` WHERE `entry` = 10359;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(10359, 'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 10359 AND `source_type` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(10359, 2, 0, 1, '', 46, 0, 100, 0, 10359, 0, 0, 0, 0, 15, 37914, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Argoram - On Trigger - Quest Event ''Treasure Contract: The Thunderlord Sage'' (Find Argoram)'),
(10359, 2, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 33, 90192, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Argoram - On Link - Kill Credit ''Search Argoram for Clues''');
