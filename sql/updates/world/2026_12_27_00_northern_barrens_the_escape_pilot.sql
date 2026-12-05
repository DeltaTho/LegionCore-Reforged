-- Northern Barrens: The Escape (863) - Pilot Wizzlecrank says his two lines when he climbs out of the wrecked shredder.
-- Legion: the shredder's script (npc_wizzlecrank_shredder) summons Pilot Wizzlecrank 3451 at the end of the escort, but 3451
-- has no creature_text and no AI, so he stands there silent. Sourced: BroadcastText 1045 and 1046 (the Cataclysm lines; the wiki
-- and MoP 5.4.8 ae392284), the timings 1.5 s and 5.5 s after he appears (TDB 4.4.2 / 12.1 actionlist 345100, whose texts
-- are the Classic ones). 863 is still handed in at Sputtervalve 3442 (both TDBs: creature_questender 3442/863; the pilot is no ender in either), as his second line says.
-- frFR: both lines carry their BroadcastTextID, whose frFR text the core sends (broadcast_text_locale 1045 / 1046).
DELETE FROM `creature_text` WHERE `CreatureID` = 3451 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3451, 0, 0, 'Oh boy. Do you suppose Sputtervalve will mind if the shredder is just a little bit ... inoperable?', 12, 0, 100, 0, 0, 0, 1045, 0, 0, 0, 'Pilot Wizzlecrank - The Escape ended'),
(3451, 1, 0, 'I''ll try to get it started again. You go ahead. I''ll find my way back on my own.', 12, 0, 100, 0, 0, 0, 1046, 0, 0, 0, 'Pilot Wizzlecrank - The Escape ended');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3451 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3451 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3451, 0, 0, 0, '', 1, 0, 100, 1, 1500, 1500, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Pilot Wizzlecrank - Out of Combat 1.5 s (once) - Say Line 0'),
(3451, 0, 1, 0, '', 1, 0, 100, 1, 5500, 5500, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Pilot Wizzlecrank - Out of Combat 5.5 s (once) - Say Line 1');
