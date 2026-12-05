-- Northern Barrens / Ashenvale border: Gorat's Vengeance (13621) - the spirit's flare arrow, the hidden target bunny and the
-- progress text.
-- Legion before: at the end of his walk the spirit of Gorat 33304 said "Show yourself, elf-coward!" and summoned Captain
-- Elendilad (62814) with no visible signal; Gorat's Target Bunny 33336 on the island showed its visible model at random
-- (the L11 display pair 16480 / 19595); the quest had no progress text (Kadrak's window was empty before the turn-in).
-- Now: with the line the spirit shoots a flare arrow onto the island (62792 Gorat's Bowshot, dummy, TARGET_UNIT_NEARBY_ENTRY 38,
-- aimed at the bunny by a source-13 row) as the captain appears; the bunny uses its invisible model; the progress text is
-- "What have you learned, $r?".
-- Removed / overwritten Legion rows (reason):
--   smart_scripts (33304,0,3) link 4 -> 6: the new row 6 (cast 62792, triggered) runs before row 4 (Legion's cast 62814,
--   kept) and links on to it.
--   creature 111676 (33336, Legion's spawn on the island) modelid 0 -> 19595.
-- Kept: the spirit's path, texts and every other row, spell_target_position 62772 / 62814, condition 17/0/62772, Captain
-- Elendilad's rows (Bladestorm, Commanding Shout: as both TDBs) and his summon duration (62814 DurationIndex 6, 10 min:
-- MoP's 3-minute despawn is not needed here).
-- Sourced: the flare (comments 2010-07-09 "shoots a flare arrow onto the island", 2011-12-02); 62792 (7.3.5 = 5.4.8); the
-- progress text (TDB 4.4.2 quest_request_items 13621, VerifiedBuild 59297; no frFR source, none added).
-- Ours (as MoP 292f3aa6): the flare as the spirit's cast at the bunny.

UPDATE `smart_scripts` SET `link`=6 WHERE `entryorguid`=33304 AND `source_type`=0 AND `id`=3;

DELETE FROM `smart_scripts` WHERE `entryorguid`=33304 AND `source_type`=0 AND `id`=6;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33304,0,6,4,'',61,0,100,0,0,0,0,0,0,11,62792,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spirit of Gorat - Linked - Cast Gorat''s Bowshot (flare at the target bunny)');

-- Gorat's Bowshot (effect 0, TARGET_UNIT_NEARBY_ENTRY): OBJECT_ENTRY 31, TYPEID_UNIT 3, Gorat's Target Bunny 33336
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=62792;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,62792,0,0,31,0,3,33336,0,0,0,'','Gorat''s Bowshot - at Gorat''s Target Bunny');

UPDATE `creature` SET `modelid`=19595 WHERE `id`=33336 AND `guid`=111676;

DELETE FROM `quest_request_items` WHERE `ID`=13621;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(13621,0,0,0,0,'What have you learned, $r?',0);
