-- Northern Barrens, Who's Shroomin' Who? (13999): Hargash's challenge on the hand-in plays only while Hargash (34656) is alive
-- within 30 yd of Sashya (the range of the list's talk targets). Without him the list's talk rows fell back to Sashya, who
-- then said her Club Foote line "Hahaha, very nice, $N!" (group 0) and logged errors for groups 1-4.
-- Ours: no scene at all while he is dead (he respawns in 120 s).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 34651 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 34651, 0, 0, 29, 1, 34656, 30, 0, 0, 0, '', 'Sashya - 13999 hand-in exchange only with Hargash alive within 30 yd');
