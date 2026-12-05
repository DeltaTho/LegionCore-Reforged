-- Northern Barrens, Echeyakee (881): Sergra Darkthorn yells over the Crossroads when the quest is handed in.
--
-- Sourced: Wowhead 881 comment 2013-11-14 [+78]; BroadcastText 44333 ("Lok'tar ogar! This young $r $c has conquered the
-- great Echeyakee. ..."), already Legion's creature_text 3338 group 0 (type 14 yell); Sergra's SmartAI ids 0-1 (Charge on
-- aggro, Mortal Strike in melee) are both TDBs' rows exactly, and TDB 12.1 has AIName SmartAI on her.
-- Ours: none beyond the event row (MoP's). The yell reaches the yell range of the Crossroads (Legion's SmartAI talk has no
-- zone range; MoP used TextRange 2).

-- Sergra's rows never ran (AIName ''): switching SmartAI on runs her TDB combat rows 0-1 too, in place of the generic
-- AI's creature_template_spell list (5320, 8599, 16856).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 3338 AND `ScriptName` = '';

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3338 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3338, 0, 2, 0, '', 20, 0, 100, 0, 881, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Sergra Darkthorn - On Quest ''Echeyakee'' Rewarded - Yell Line 0');
