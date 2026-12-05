-- Northern Barrens, King of Centaur Mountain (13995): when Gorgal Angerscar dies in the fight, Kurak stays and the player can
-- still finish him for the quest (2026_12_26_64 despawned Kurak with him). A Kurak that outlives Gorgal tells him of his
-- death only while Gorgal stands within 25 yd of him (on the hill), so a Gorgal respawned at his spot (about 40 yd below)
-- never plays the end lines. The event limit is 6 minutes from the accept (was 5): Kurak comes about 1.5 minutes in, and the
-- limit still takes him away with Gorgal if the event never ends. Ours: the 25 yd guard and the 6 minutes.

-- Gorgal's death no longer sends Kurak away (keeps the removal of the event-limit timer).
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 9 AND `event_type` = 6 AND `action_type` = 74;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 11 AND `event_type` = 61 AND `action_type` = 45;

-- Event limit 6 minutes.
UPDATE `smart_scripts` SET `action_param2` = 360000, `action_param3` = 360000, `comment` = 'Gorgal Angerscar - Linked - Create Timed Event 2 (6 min event limit)'
WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 6 AND `event_type` = 61 AND `action_type` = 67;

-- Kurak's death signal only reaches a Gorgal on the hill beside him.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 4 AND `SourceEntry` = 34635 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 4, 34635, 0, 0, 29, 1, 34634, 25, 0, 0, 0, '', 'Kurak - tell Gorgal of his death only while a living Gorgal is within 25 yd (on the hill, in the event)');

-- Witchwing Roguefeather speaks her aggro line herself (target invoker made a pulling pet the speaker); $r comes from the
-- aggro invoker when it is a player.
UPDATE `smart_scripts` SET `target_type` = 1, `comment` = 'Witchwing Roguefeather - On Aggro - Say Line 0 (75%)'
WHERE `entryorguid` = 3277 AND `source_type` = 0 AND `id` = 3 AND `event_type` = 4 AND `action_type` = 1;
