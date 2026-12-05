-- Northern Barrens, A Most Unusual Map (14049): Gazlowe has the first mate's head shaved when it is handed in, Ratchet.
-- What the player sees: on the hand-in Gazlowe calls "Gagsprocket! Shave this for me - pronto!", Gagsprocket (4 yd from him)
-- answers "Sure thing, boss.", and Gazlowe says "Thanks." (about 8 s); Gazlowe's Fortune then opens with "Sink me, you were
-- right! There's a map tattooed on the skull."
-- Sourced: BT 35056 / 35058 / 35057 (in the id block between the Baron's 35052 / 35054 and the treasure's 35059 / 35060), the
-- 14050 quest text that needs the head shaved.
-- Ours (as MoP's tested 2026_11_29_45): the trigger (the reward of 14049), who says which line (by their content), the 1 / 3 / 4 s
-- delays, say type.
-- Legion: Gazlowe 3391 had no AIName, no ScriptName and no smart_scripts rows; Gagsprocket 3495 has no AI (he only speaks as
-- the talk target). Overwrites 3391's AIName ('' -> SmartAI; his creature_template_spell 66180 was only cast in combat by the
-- default AI, and Ratchet's faction 69 keeps him out of fights); removes no Legion row.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3391 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3391 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 339100 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3391, 0, 0, 0, '', 20, 0, 100, 0, 14049, 0, 0, 0, 0, 80, 339100, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gazlowe - On Quest A Most Unusual Map Rewarded - Run Script (the shave)'),
(339100, 9, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gazlowe - On Script - Say Line 0 (Gagsprocket! Shave this)'),
(339100, 9, 1, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 3495, 15, 0, 0, 0, 0, 0, 0, 'Gazlowe - On Script - Gagsprocket Says Line 0 (Sure thing, boss.)'),
(339100, 9, 2, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gazlowe - On Script - Say Line 1 (Thanks.)');

DELETE FROM `creature_text` WHERE `CreatureID` = 3391 AND `GroupID` IN (0, 1);
DELETE FROM `creature_text` WHERE `CreatureID` = 3495 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3391, 0, 0, 'Gagsprocket! Shave this for me - pronto!', 12, 0, 100, 0, 0, 0, 35056, 0, 0, 0, 'Gazlowe - A Most Unusual Map, the head handed in'),
(3391, 1, 0, 'Thanks.', 12, 0, 100, 0, 0, 0, 35057, 0, 0, 0, 'Gazlowe - A Most Unusual Map, the head shaved'),
(3495, 0, 0, 'Sure thing, boss.', 12, 0, 100, 0, 0, 0, 35058, 0, 0, 0, 'Gagsprocket - A Most Unusual Map, shaving the head');
