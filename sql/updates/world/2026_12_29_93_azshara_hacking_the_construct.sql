-- Azshara B6 draft 93 (Legion): Hacking the Construct (14430). Legion's own event (path 36599, two blasts) stays.
-- Fixed: credit came only at the last waypoint to players within 100 yd of it, 112 yd from where the phrase is spoken.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 36599 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,36599,0,0,0,9,0,14430,0,0,0,0,'','Arcane Construct - the command phrase only while Hacking the Construct is in progress');
UPDATE `creature_text` SET `Text` = 'The %s surges with uncontrolled arcane energies.', `Type` = 16, `BroadcastTextID` = 36535, `comment` = 'Arcane Construct - hacked' WHERE `CreatureID` = 36599 AND `GroupID` = 0 AND `ID` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 68998;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68998,0,0,31,0,3,36592,0,0,0,'','Arcane Chaos - Apprentice Investigator'),
(13,1,68998,0,1,31,0,3,36593,0,0,0,'','Arcane Chaos - Apprentice Illuminator');
UPDATE `smart_scripts` SET `link` = 11 WHERE `entryorguid` = 36599 AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36599 AND `source_type` = 0 AND `id` IN (11, 12, 13, 14);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36599,0,11,12,'',61,0,100,0,0,0,0,0,0,26,14430,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Arcane Construct - Linked - Group Event Happens 14430 (speaker and party in range)'),
(36599,0,12,13,'',61,0,100,0,0,0,0,0,0,15,14430,0,0,0,0,0,17,0,30,0,0,0,0,0,0,'Arcane Construct - Linked - Event Happens 14430 (players within 30 yd)'),
(36599,0,13,0,'',61,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Linked - Remove Gossip Flag (back on respawn)'),
(36599,0,14,0,'',25,0,100,0,0,0,0,0,0,82,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - On Reset (spawn, respawn, evade) - Add Gossip Flag back');
DELETE FROM `quest_request_items` WHERE `ID` = 14430;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(14430, 0, 0, 0, 0, 'Did it work? Tell me everything! Describe the looks on their faces!', 0);
