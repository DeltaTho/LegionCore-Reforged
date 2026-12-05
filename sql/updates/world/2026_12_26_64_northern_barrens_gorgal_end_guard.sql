-- Northern Barrens, King of Centaur Mountain (13995): Gorgal says "Victory!" and "Wait 'til Shoe hears about THIS." whenever
-- Kurak falls while Gorgal lives, however long the fight takes (the end was guarded by his Horde Banner, which despawns
-- 150 s after it is planted, only 73 s after Kurak comes). So that a Gorgal back at his spot never plays the end for a stray
-- Kurak, Kurak now leaves with him: when the 5-minute limit despawns Gorgal or Gorgal dies, he sends Kurak (nearest within
-- 100 yd) data 2 2 and Kurak despawns. Ours (no source for an aborted event).

-- The end needs only a living Gorgal.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 6 AND `SourceEntry` = 34634 AND `SourceId` = 0 AND `ConditionTypeOrReference` = 30 AND `ConditionValue1` = 195148;

-- Gorgal: limit and death take Kurak with them.
UPDATE `smart_scripts` SET `action_type` = 45, `action_param1` = 2, `action_param2` = 2, `target_type` = 19, `target_param1` = 34635, `target_param2` = 100, `target_param3` = 0, `link` = 10,
    `comment` = 'Gorgal Angerscar - On Timed Event 2 (event limit) - Set Data 2 2 on Kurak (he leaves)'
WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 8 AND `event_type` = 59 AND `action_type` IN (41, 45);
UPDATE `smart_scripts` SET `link` = 11 WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 9 AND `event_type` = 6 AND `action_type` = 74;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` IN (10, 11);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34635 AND `source_type` = 0 AND `id` = 4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34634, 0, 10, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Linked - Despawn (respawns at his spot)'),
(34634, 0, 11, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 19, 34635, 100, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Linked (death) - Set Data 2 2 on Kurak (he leaves)'),
(34635, 0, 4, 0, '', 38, 0, 100, 0, 2, 2, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Kurak - On Data 2 2 (Gorgal''s event ended) - Despawn');
