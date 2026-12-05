-- Repel Boarders! (24934, Alliance): Captain Fisher (38622) takes the player back to Northwatch Hold after the fight.
-- Sourced: "you can ask the captain for a ride back when you're done" (comments 2012-05-13 [+10], 2012-02-08 [+1]); the option
-- BT 38581 "Captain, I need a ride back to Northwatch Hold.", Fisher's answer BT 38582 "Godspeed, $c!" and his greeting
-- BT 38580 "All hands topside! Run 'em through!" (npc_text 15397, wiki; all three in hotfixes broadcast_text with frFR).
-- Ours: the same gossip teleport Legion's Admiral Aubrey (38619/0) uses for the way out, not the gryphon flight (deferred:
-- the Northwatch Gryphons 38707 / 38709 have VehicleId 0, F-7); the drop spot is MoP's checked gryphon landing on the tower
-- top (d9842061d GryphonDropOnTower), 7 yd from Aubrey and facing him; the option shown to Alliance players only (team 469).
-- Fisher had no gossip menu, no AIName and no smart_scripts / conditions / creature_text rows: nothing of Legion's is replaced.
UPDATE `creature_template` SET `gossip_menu_id`=38622, `AIName`='SmartAI' WHERE `entry`=38622;

DELETE FROM `npc_text` WHERE `ID`=15397;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (15397,1,38580,0);

DELETE FROM `gossip_menu` WHERE `MenuID`=38622 AND `TextID`=15397;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (38622,15397);

DELETE FROM `gossip_menu_option` WHERE `MenuID`=38622 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(38622,0,0,'Captain, I need a ride back to Northwatch Hold.',38581,0,0,0,0,'',0,0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=38622 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,38622,0,0,0,6,0,469,0,0,0,0,'','Captain Fisher - ride back to Northwatch Hold: Alliance only');

DELETE FROM `creature_text` WHERE `CreatureID`=38622 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(38622,0,0,'Godspeed, $c!',12,0,100,0,0,0,38582,0,0,0,'Captain Fisher - Repel Boarders!, the ride back to Northwatch Hold');

DELETE FROM `smart_scripts` WHERE `entryorguid`=38622 AND `source_type`=0 AND `id` BETWEEN 0 AND 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38622,0,0,1,'',62,0,100,0,38622,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Captain Fisher - On gossip option 0 selected - Say Line 0 (Godspeed)'),
(38622,0,1,2,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Captain Fisher - Linked - Close gossip'),
(38622,0,2,0,'',61,0,100,0,0,0,0,0,0,62,1,0,0,0,0,0,7,0,0,0,0,-2214.5,-3779,131.2,2.93,'Captain Fisher - Linked - Teleport invoker to the Northwatch Hold tower top');
