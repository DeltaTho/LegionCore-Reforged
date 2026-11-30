-- Our Tribe, Imprisoned 24852: the brave freed from a Quilboar Cage speaks, runs off and is gone; the cage has a brave again
-- before it closes; the caged braves stand in their cages.
--
-- Legion: Captured Brave 38345 (10 spawns, one per cage at 0.0 yd from TDB 12.1) has no AI, no creature_text, and 6 of the 10
-- wander 3-7 yd (MovementType 1: guids 93501 93664 93706 169830 7 yd, 169785 169831 3 yd), so
-- they walk out through the cage bars; TDB 12.1 and TDB 4.4.2 have all ten idle. Quilboar Cage 202112 (goober, quest 24852,
-- Data3 auto-close 60 s) gives the credit (GameObject::Use goober -> ActivateToQuest -> KillCreditGO) and nothing else.
-- Sourced: warcraft.wiki.gg "After a cage is opened, a Captured Brave will emerge and speak one of the following ... The Captured
-- Brave will then run off and despawn"; Wowhead comment 2012-04-28 [+3] lists the three lines = broadcast 38278-38280 (7.3.5
-- BroadcastText, hotfixes_legion). Neither TDB scripts it.
-- Ours (MoP, mechanism): GameObject::Use (goober) calls SetLootState(GO_ACTIVATED) only after the quest check and the
-- credit; SetLootState -> SmartGameObjectAI::OnStateChanged -> SMART_EVENT_GO_STATE_CHANGED (70) with state 2. The cage sets
-- data 1 1 on the brave within 3 yd; the brave says a random line of group 0 and runs 10 yd ahead (SMART_ACTION_MOVE_FORWARD 46:
-- Legion has no MOVE_OFFSET, its 114 is RISE_UP). It is NOT despawned: Legion's FORCE_DESPAWN has no respawn parameter and its real
-- despawn comes ~5 s after the hide, then the respawn time plus Corpse.Decay.NORMAL (60 s) makes ~2 minutes. Instead a timed action
-- list hides the brave 4 s after the run, sends it home (EVADE -> MoveTargetedHome, unseen) and shows it again 50 s after the
-- opening, so it is back in its cage before the cage closes at 60 s (a goober with no consumable/despawn data loads as no-despawn,
-- GameObject.cpp ~1014: the cage closes and stays).
-- Overwrites: gameobject_template 202112 AIName '' -> SmartGameObjectAI; creature_template 38345 AIName '' -> SmartAI; creature
-- 38345 spawns MovementType/spawndist (1/3 or 1/7 on six) -> 0/0 (matched by entry; spawntimesecs is no longer used).
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 202112;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 202112 AND `source_type` = 1;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38345 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38345 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3834500 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(202112, 1, 0, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 38345, 3, 0, 0, 0, 0, 0, 0, 'Quilboar Cage - On Opened (loot state activated) - Set Data 1 1 on the Captured Brave inside'),
(38345, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - On Data Set 1 1 - Say Line 0 (random)'),
(38345, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - Linked - Set Run'),
(38345, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 46, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - Linked - Move 10 yd forward'),
(38345, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3834500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - Linked - Run timed list 3834500 (hide, go home, show again)'),
(3834500, 9, 0, 0, 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 47, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - 4 s - Set Invisible'),
(3834500, 9, 1, 0, 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - 5 s - Evade (walks home unseen)'),
(3834500, 9, 2, 0, 0, 0, 100, 0, 50000, 50000, 0, 0, 0, 47, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - 50 s - Set Visible');
DELETE FROM `creature_text` WHERE `CreatureID` = 38345;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38345, 0, 0, 'Thank the Earth Mother!', 12, 0, 100, 0, 0, 0, 38278, 0, 0, 0, 'Captured Brave - freed'),
(38345, 0, 1, 'I can move again!', 12, 0, 100, 0, 0, 0, 38279, 0, 0, 0, 'Captured Brave - freed'),
(38345, 0, 2, 'The quilboar will pay!', 12, 0, 100, 0, 0, 0, 38280, 0, 0, 0, 'Captured Brave - freed');
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `id` = 38345 AND `map` = 1 AND `zoneId` = 6452;
