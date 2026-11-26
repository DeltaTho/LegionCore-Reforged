-- Greater Duskbat (1553) / Vampiric Duskbat (1554): the low-health flee (after Sonic Burst at 15%) runs off silently;
-- a creature fleeing for help shows "%s attempts to run away in fear!" (BROADCAST_TEXT_FLEE_FOR_ASSIST).
UPDATE `smart_scripts` SET `action_param1` = 1 WHERE `entryorguid` IN (1553, 1554) AND `source_type` = 0 AND `id` = 2 AND `action_type` = 25;
