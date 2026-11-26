-- Silverpine Forest: The Warchief Cometh (26965) is played by Grand Executor Mortuus' script (npc_silverpine_grand_executor_mortuus,
-- ported from MoP), not by Legion's SmartAI chain Mortuus -> Sylvanas data 1 -> action list 4436500 -> Garrosh/elite/portal rows,
-- under which Garrosh never came in playtest.
-- Kept: Agatha's raise (44608 data 2 2 -> 4460800), the fallen humans' rows (44592/44593 data 3 3 / 4 4), Cromush's
-- just-summoned walk to his post (44640, waypoints 45612) and the portal's camera shake (44630, also used by Stonetalon's 4210600).

-- Mortuus: script instead of SmartAI (his two rows started and replayed the scene)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_grand_executor_mortuus' WHERE `entry` = 44615;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44615 AND `source_type` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 44615 AND `SourceId` = 0;

-- Sylvanas: the data 1 event that ran the scene, and its action list (her C++ AI stays SmartAI-based for her other hooks)
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44365 AND `source_type` = 0 AND `id` = 1 AND `event_type` = 38 AND `action_type` = 80;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4436500 AND `source_type` = 9;

-- Garrosh and his elites (summoned only by this scene): the script moves, turns and despawns them
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` IN (44629, 44636);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (44629, 44636) AND `source_type` = 0;
DELETE FROM `waypoints` WHERE `entry` = 44629;
