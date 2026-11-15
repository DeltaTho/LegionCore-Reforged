-- Hillsbrad Foothills, Ruins of Southshore: killing an Angry Blight Slime starts Angry Scrubbing Bubbles 28329.
-- Legion had no starter for 28329 at all (Hinott 2391 is its ender only), so the quest could not be had. Wowhead MoP
-- Classic: no Start; warcraft.wiki.gg: "Start: Automatic ... when you kill Angry Blight Slimes"; TDB 442/1210 list the
-- slime 48319 as the starter (a sniffed quest push). 28329 carries QUEST_FLAGS_AUTO_ACCEPT in Legion, so adding it to the
-- killer directly is what the client did with the push; the quest window opens (SmartAI OFFER_QUEST of an auto-accepted
-- quest, core 2c4aec83). The push is ours (no TDB SmartAI). It is handed in from the log (QUEST_FLAGS_AUTOCOMPLETE), which
-- offers Trail of Filth 28330 (RewardNextQuest; QuestHandler: player GUID case).
-- Translated: MoP action 7 ADD_QUEST -> Legion 7 OFFER_QUEST with directAdd 1 (adds the quest without prerequisite checks:
-- the conditions below are the gate); MoP condition 47 QUESTSTATE -> Legion 8/14.
-- The slime had no AI in Legion, so the generic AI cast its creature_template_spell list (Corrosive Ooze 9459); with SmartAI
-- for the push it casts it from row 0 instead (MoP's final row, after TDB 4.4.2: 5-8 s, then every 15-16 s).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 48319 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 48319 AND `source_type` = 0 AND `id` IN (0, 10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48319, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 15000, 16000, 0, 11, 9459, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Angry Blight Slime - In Combat - Cast ''Corrosive Ooze'''),
(48319, 0, 10, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 7, 28329, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Angry Blight Slime - On Death - Add Quest ''Angry Scrubbing Bubbles'' to the killer');
-- Only after Trouble at Southshore 28251 is rewarded (the wiki's previous quest; Horde-only, which also keeps it from
-- Alliance players) and while 28329 was never taken (an abandoned one is pushed again, a rewarded one is not).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 48319 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 48319, 0, 0, 8, 0, 28251, 0, 0, 0, 0, '', 'Angry Blight Slime: push 28329 only after Trouble at Southshore is rewarded'),
(22, 11, 48319, 0, 0, 14, 0, 28329, 0, 0, 0, 0, '', 'Angry Blight Slime: push 28329 only if never taken');
