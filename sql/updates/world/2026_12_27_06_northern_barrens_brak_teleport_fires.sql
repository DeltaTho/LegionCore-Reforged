-- Northern Barrens: Brak Blusterpipe's teleport to Wenikee (29026) fires.
-- 2026_12_27_01 linked Brak's gossip chain close -> say -> Shoot Gun 45761 -> People-Ported 66002. 45761 has a 5 yd minimum range
-- (RangeIndex 54), so it fails at gossip distance every time, and a failed SMART_ACTION_CAST returns before the link: People-Ported
-- never ran (review S11 B1). Now People-Ported is cast right after the line and the gun is dropped; Brak's line carries an
-- exclamation emote instead (ours, cosmetic). Only rows of this section's own 2026_12_27_01 change; no Legion row is touched.
UPDATE `creature_text` SET `Emote` = 5 WHERE `CreatureID` = 34674 AND `GroupID` = 0 AND `ID` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34674 AND `source_type` = 0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34674, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 66002, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Brak Blusterpipe - Linked - Cast People-Ported (to Wenikee)');
