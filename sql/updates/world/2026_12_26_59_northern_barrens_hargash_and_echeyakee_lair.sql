-- Northern Barrens, Who's Shroomin' Who? (13999): Hargash's challenge on the hand-in plays only while Hargash (34656) is alive
-- within 30 yd of Sashya (the range of the list's talk targets). Without him the list's talk rows fell back to Sashya, who
-- then said her Club Foote line "Hahaha, very nice, $N!" (group 0) and logged errors for groups 1-4.
-- Ours: no scene at all while he is dead (he respawns in 120 s).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 34651 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 34651, 0, 0, 29, 1, 34656, 30, 0, 0, 0, '', 'Sashya - 13999 hand-in exchange only with Hargash alive within 30 yd');

-- Hargash stays out of Club Foote's brawl (14034): the two summoned Theramore Deck Hands 34707 (faction 1077, hostile to his
-- 714) appear about 16 yd from him and start their fight by proximity aggro; a level-25 grunt joining it kills them.
-- IMMUNE_TO_NPC (0x200) as MoP's tested 337150d60; both TDBs have unit_flags 0, Legion has 0.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 0x200 WHERE `entry` = 34656;

-- Northern Barrens, Echeyakee (881): the horn works on the quest's map marker as well as at the 5.3 bones. The lair focus
-- 164651 (guid 102971, hidden, at (122.5,-2550.6), where Wowhead puts the bones, 47.8,44.0) had radius 15, and the sniffed POI
-- point for the objective (quest_poi_points 881/1, VerifiedBuild 23877) is (153,-2534), 34.7 yd away: a player standing on the
-- marker got "Requires Echeyakee's Lair". Radius 40 (as Legion's unspawned 147524 "Echeyakee's Lair" and MoP's lair) covers
-- both; the focus and the POI stay where they are. 164651 has this one spawn.
UPDATE `gameobject_template` SET `Data1` = 40 WHERE `entry` = 164651 AND `type` = 8 AND `Data0` = 363;
