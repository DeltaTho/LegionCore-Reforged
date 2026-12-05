-- Northern Barrens, King of Centaur Mountain (13995): Gorgal Angerscar stays on the hill and fights Kurak to the end.
-- On accept he runs up the hill as before; at the top he plants his banner and yells "Come get some, you horsefaced maggot
-- farms!", calls "More.... More!" at the second wave and "Ah, there's our target. I can smell him from here." before
-- Kurak comes. When Kurak falls he says "Victory!" and "Wait 'til Shoe hears about THIS." and goes (he is back at his spot,
-- offering the quest, 2 minutes later). If the event never ends (Kurak not killed within 5 minutes of the accept) he goes
-- the same way, and he no longer takes a stale timer into his next life when he dies.
-- Legion: Kurak sent Gorgal his "despawn" signal the moment he was summoned (34635 id 3 linked to JUST_SUMMONED), so
-- Gorgal vanished as Kurak arrived; Gorgal's yell (group 1) was never spoken; his four other lines were missing.
-- Sourced: the lines (BroadcastText 34878, 34879, 34881, 34882, 34893; the wiki's event order; video q1U-6HUmuwg via the
-- MoP research: banner, 2-3 Kolkar at a time, Kurak a few yards downhill, last line after the kill). Ours: the line
-- timings inside Legion's wave timings, the 5-minute limit, leaving by despawn (Legion's own end, kept) instead of MoP's
-- walk back.

-- Gorgal's lines 2-5 (0-1 are Legion's).
DELETE FROM `creature_text` WHERE `CreatureID` = 34634 AND `GroupID` IN (2, 3, 4, 5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34634, 2, 0, 'More.... More!', 12, 0, 100, 0, 0, 0, 34879, 0, 0, 0, 'Gorgal Angerscar - King of Centaur Mountain - second wave'),
(34634, 3, 0, 'Ah, there''s our target. I can smell him from here.', 12, 0, 100, 0, 0, 0, 34881, 0, 0, 0, 'Gorgal Angerscar - King of Centaur Mountain - Kurak comes'),
(34634, 4, 0, 'Victory!', 12, 0, 100, 0, 0, 0, 34882, 0, 0, 0, 'Gorgal Angerscar - King of Centaur Mountain - Kurak dead'),
(34634, 5, 0, 'Wait ''til Shoe hears about THIS.', 12, 0, 100, 0, 0, 0, 34893, 0, 0, 0, 'Gorgal Angerscar - King of Centaur Mountain - leaving');

-- Kurak tells his summoner (Gorgal) when he dies, not when he appears.
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 34635 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 54 AND `action_type` = 49;
UPDATE `smart_scripts` SET `event_type` = 6, `target_type` = 23, `comment` = 'Kurak - On Death - Set Data 1 1 on summoner (Gorgal)'
WHERE `entryorguid` = 34635 AND `source_type` = 0 AND `id` = 3 AND `event_type` IN (61, 6) AND `action_type` = 45;

-- Gorgal: a 5-minute limit from the accept; Kurak's death (while he lives and his banner stands by him) runs his end;
-- the limit ends the event otherwise; his death clears the limit.
UPDATE `smart_scripts` SET `link` = 6 WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 1 AND `event_type` = 61 AND `action_type` = 80;
UPDATE `smart_scripts` SET `action_type` = 80, `action_param1` = 3463402, `action_param2` = 2, `link` = 7,
    `comment` = 'Gorgal Angerscar - On Data 1 1 (Kurak dead) - Run end script'
WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` = 5 AND `event_type` = 38 AND `action_type` IN (41, 80);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34634 AND `source_type` = 0 AND `id` IN (6, 7, 8, 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34634, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 2, 300000, 300000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Linked - Create Timed Event 2 (5 min event limit)'),
(34634, 0, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 74, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Linked - Remove Timed Event 2'),
(34634, 0, 8, 0, '', 59, 0, 100, 0, 2, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Timed Event 2 (event limit) - Despawn (respawns at his spot)'),
(34634, 0, 9, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 74, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - On Death - Remove Timed Event 2');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 6 AND `SourceEntry` = 34634 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 6, 34634, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Gorgal Angerscar - Kurak''s death ends the event only while Gorgal lives'),
(22, 6, 34634, 0, 0, 30, 1, 195148, 20, 0, 0, 0, '', 'Gorgal Angerscar - ... and his Horde Banner stands within 20 yd (he is on the hill, in this event)');

-- The waves (Legion's summons, positions, types and timings unchanged) with his lines.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3463401 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3463401, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Banner planted - Talk 1 (Come get some)'),
(3463401, 9, 1, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 12, 3272, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1183.88, -2923.46, 108.29, 2.319, 'Time 2s - Summon Kolkar Wrangler(1)'),
(3463401, 9, 2, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 3272, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1188.25, -2926.22, 107.943, 2.264, 'Summon Kolkar Wrangler(1)'),
(3463401, 9, 3, 0, '', 0, 0, 100, 0, 25000, 25000, 0, 0, 0, 12, 3272, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1183.88, -2923.46, 108.29, 2.319, 'Time 25s - Summon Kolkar Wrangler(2)'),
(3463401, 9, 4, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 3272, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1188.25, -2926.22, 107.943, 2.264, 'Summon Kolkar Wrangler(2)'),
(3463401, 9, 5, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Talk 2 (More.... More!)'),
(3463401, 9, 6, 0, '', 0, 0, 100, 0, 25000, 25000, 0, 0, 0, 12, 3272, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1183.88, -2923.46, 108.29, 2.319, 'Time 25s - Summon Kolkar Wrangler(3)'),
(3463401, 9, 7, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 12, 3272, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1188.25, -2926.22, 107.943, 2.264, 'Summon Kolkar Wrangler(3)'),
(3463401, 9, 8, 0, '', 0, 0, 100, 0, 20000, 20000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Time 20s - Talk 3 (there''s our target)'),
(3463401, 9, 9, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 12, 34635, 4, 120000, 0, 0, 0, 8, 0, 0, 0, 0, -1183.88, -2923.46, 108.29, 2.319, 'Time 5s - Summon Kurak');

-- His end: the two lines, then he goes (Legion's own end: he respawns at his spot with his quest).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3463402 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3463402, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Talk 4 (Victory!)'),
(3463402, 9, 1, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Time 4s - Talk 5 (Wait til Shoe hears)'),
(3463402, 9, 2, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gorgal Angerscar - Time 3s - Despawn (respawns at his spot)');
