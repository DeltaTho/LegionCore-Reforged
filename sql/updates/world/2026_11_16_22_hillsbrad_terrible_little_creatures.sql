-- Hillsbrad Foothills, Nethander Stead: killing a Mudsnout Gnoll or Shaman during Kasha Will Fly Again 28354 starts
-- Terrible Little Creatures 28355. Legion had no starter (the quest could not be had); its flags already carry
-- AUTO_ACCEPT and AUTOCOMPLETE (TDB 442's 1900544), so it is handed in from the log. warcraft.wiki.gg: "gained by
-- killing a Mudsnout Gnoll or Mudsnout Shaman at Nethander Stead during Kasha Will Fly Again"; TDB 442 lists the gnoll
-- 2372 as its starter (the sniffed push). The push is ours (SmartAI); the quest window opens (core 2c4aec83).
-- Ported-From: b179e298 (986_70). Translated: MoP 7 ADD_QUEST -> Legion 7 OFFER_QUEST directAdd 1; MoP QUESTSTATE 28354
-- mask 10 (complete or in progress) -> Legion QUESTTAKEN 9 or QUEST_COMPLETE 28 (two ElseGroups), mask 1 -> QUEST_NONE 14.
-- Legion has no smart_scripts rows for 2372/2373 (AIName already SmartAI); id 10 as on MoP, their abilities are ids 0-1
-- (2026_11_16_29).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (2372, 2373) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2372, 2373) AND `source_type` = 0 AND `id` = 10;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2372, 0, 10, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 7, 28355, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Gnoll - On Death - Add Quest ''Terrible Little Creatures'' to the killer'),
(2373, 0, 10, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 7, 28355, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mudsnout Shaman - On Death - Add Quest ''Terrible Little Creatures'' to the killer');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` IN (2372, 2373) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 2372, 0, 0, 9, 0, 28354, 0, 0, 0, 0, '', 'Mudsnout Gnoll: push 28355 with Kasha Will Fly Again in progress'),
(22, 11, 2372, 0, 0, 14, 0, 28355, 0, 0, 0, 0, '', 'Mudsnout Gnoll: push 28355 only if never taken'),
(22, 11, 2372, 0, 1, 28, 0, 28354, 0, 0, 0, 0, '', 'Mudsnout Gnoll: push 28355 with Kasha Will Fly Again complete'),
(22, 11, 2372, 0, 1, 14, 0, 28355, 0, 0, 0, 0, '', 'Mudsnout Gnoll: push 28355 only if never taken'),
(22, 11, 2373, 0, 0, 9, 0, 28354, 0, 0, 0, 0, '', 'Mudsnout Shaman: push 28355 with Kasha Will Fly Again in progress'),
(22, 11, 2373, 0, 0, 14, 0, 28355, 0, 0, 0, 0, '', 'Mudsnout Shaman: push 28355 only if never taken'),
(22, 11, 2373, 0, 1, 28, 0, 28354, 0, 0, 0, 0, '', 'Mudsnout Shaman: push 28355 with Kasha Will Fly Again complete'),
(22, 11, 2373, 0, 1, 14, 0, 28355, 0, 0, 0, 0, '', 'Mudsnout Shaman: push 28355 only if never taken');
