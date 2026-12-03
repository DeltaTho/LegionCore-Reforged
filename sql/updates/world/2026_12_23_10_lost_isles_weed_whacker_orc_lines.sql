-- The Lost Isles, Vicious Vale (14236 Weed Whacker): the orcs and Kilag have their lines.
--  * an Orc Scout freed from a Strangle Vine thanks the player ("Aka'Magosh, goblin!", ...) before he runs to Kilag: Legion's
--    npc_strangle_vine already says group 0 on the freed scout (PassengerBoarded, lost_isles.cpp:812), but 36042 had no text;
--  * the two Orc Scouts the Weed Whacker reward spell brings (68289 -> 68286/68287, entry 35918, 60 s, personal) say one line
--    to the player, then run off towards the Wild Overlook and are gone 20 s later (they stood silent for 60 s);
--  * Kilag in the vale says "I'm leaving for the next rendezvous point in a few seconds." once Weed Whacker is handed in.
-- Sourced: BroadcastText 36599-36603 (36042, wiki Weed Whacker "Freeing an orc scout"), 36109/36110/36113/36116 (wiki Weed
-- Whacker "On completion") and 36111/36115 (TDB creature_text 35918); npc_text 14863 = BroadcastText 36127 (wiki Weed
-- Whacker notes). Ours: the switch point of Kilag's text (14236 rewarded), the run towards Kilag's Overlook spot after 3 s
-- and the 20 s despawn of the two hunters.
DELETE FROM `creature_text` WHERE `CreatureID` = 36042 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36042,0,0,'I give you thanks for my life.',12,0,100,0,0,0,36603,0,0,0,'Orc Scout - freed from a Strangle Vine'),
(36042,0,1,'Throm-Ka, goblin!',12,0,100,0,0,0,36600,0,0,0,'Orc Scout - freed from a Strangle Vine'),
(36042,0,2,'Aka''Magosh, goblin!',12,0,100,0,0,0,36601,0,0,0,'Orc Scout - freed from a Strangle Vine'),
(36042,0,3,'My ribs are broken.',12,0,100,0,0,0,36599,0,0,0,'Orc Scout - freed from a Strangle Vine'),
(36042,0,4,'Lok''tar!',12,0,100,0,0,0,36602,0,0,0,'Orc Scout - freed from a Strangle Vine');

DELETE FROM `creature_text` WHERE `CreatureID` = 35918 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35918,0,0,'$n has cleared a path. We will go ahead.',12,0,100,3,0,0,36110,0,0,0,'Orc Scout - Weed Whacker complete'),
(35918,0,1,'We will scout ahead to the Wild Overlook and see you there, Kilag.',12,0,100,3,0,0,36113,0,0,0,'Orc Scout - Weed Whacker complete'),
(35918,0,2,'We should move now.  See you at the Wild Overlook.',12,0,100,3,0,0,36116,0,0,0,'Orc Scout - Weed Whacker complete'),
(35918,0,3,'We will move ahead, Kilag.',12,0,100,3,0,0,36109,0,0,0,'Orc Scout - Weed Whacker complete'),
(35918,0,4,'Time to go. I hope that we will meet again, $n.',12,0,100,3,0,0,36115,0,0,0,'Orc Scout - Weed Whacker complete'),
(35918,0,5,'Do not wait long, Kilag. We will scout ahead.',12,0,100,3,0,0,36111,0,0,0,'Orc Scout - Weed Whacker complete');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35918 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35918 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35918,0,0,0,'',54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Orc Scout - On Just Summoned - Say Line 0 to the summoner'),
(35918,0,1,0,'',54,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orc Scout - On Just Summoned - Set Run'),
(35918,0,2,0,'',54,0,100,0,0,0,0,0,0,67,1,3000,3000,0,0,100,1,0,0,0,0,0,0,0,0,'Orc Scout - On Just Summoned - Timed Event 1 in 3 s'),
(35918,0,3,0,'',59,0,100,0,1,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,868.8,2820.6,108.8,0,'Orc Scout - On Timed Event 1 - Run towards the Wild Overlook'),
(35918,0,4,0,'',59,0,100,0,1,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orc Scout - On Timed Event 1 - Despawn in 20 s');

DELETE FROM `npc_text` WHERE `ID` = 14863;
INSERT INTO `npc_text` (`ID`,`Probability0`,`Probability1`,`Probability2`,`Probability3`,`Probability4`,`Probability5`,`Probability6`,`Probability7`,`BroadcastTextID0`,`BroadcastTextID1`,`BroadcastTextID2`,`BroadcastTextID3`,`BroadcastTextID4`,`BroadcastTextID5`,`BroadcastTextID6`,`BroadcastTextID7`,`VerifiedBuild`) VALUES
(14863,1,0,0,0,0,0,0,0,36127,0,0,0,0,0,0,0,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10701 AND `TextID` = 14863;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10701,14863);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10701 AND `SourceEntry` IN (14846,14863);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10701,14846,0,0,8,0,14236,0,0,1,0,'','Kilag Gorefang (Vicious Vale): first text until Weed Whacker is rewarded'),
(14,10701,14863,0,0,8,0,14236,0,0,0,0,'','Kilag Gorefang (Vicious Vale): leaving in a few seconds, after Weed Whacker');
