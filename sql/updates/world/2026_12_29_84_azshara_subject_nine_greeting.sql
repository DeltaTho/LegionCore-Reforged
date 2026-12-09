-- Azshara, Subject Nine (36500): she greets with the sniffed menu 10806, and her text follows the player's progress.
-- Legion had gossip_menu_id 0 on the template and only text 14982 in the menu, so she showed no greeting text at all.
-- npc_text 14983, 15002, 15079 exist (BroadcastText 36455, 36486, 36833, French in broadcast_text_locale).
-- Sourced: 15079 ("<The raptor peers at you ...> it appears to be an un-augmented clone") is what she shows after
-- she has left on the rocket (Wowhead 2012-08-05). Ours (as on MoP): the windows of 14983 and 15002, read off
-- their wording. The windows exclude each other (Player::GetGossipTextId keeps the last text whose conditions pass).
-- QUESTTAKEN is "incomplete" only in Legion, so the complete state has its own ElseGroup.
UPDATE `creature_template` SET `gossip_menu_id` = 10806 WHERE `entry` = 36500;
DELETE FROM `gossip_menu` WHERE `MenuID` = 10806 AND `TextID` IN (14983,15002,15079);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10806,14983),(10806,15002),(10806,15079);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10806 AND `SourceEntry` IN (14982,14983,15002,15079);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10806,14982,0,0,14,0,14408,0,0,0,0,'','Subject Nine - text 14982 until Nine''s Plan is taken'),
(14,10806,14983,0,0, 9,0,14408,0,0,0,0,'','Subject Nine - text 14983 while Nine''s Plan is incomplete (ours)'),
(14,10806,14983,0,1,28,0,14408,0,0,0,0,'','Subject Nine - text 14983 while Nine''s Plan is complete, not handed in (ours)'),
(14,10806,15002,0,0, 8,0,14408,0,0,0,0,'','Subject Nine - text 15002 after Nine''s Plan (ours)'),
(14,10806,15002,0,0, 8,0,14422,0,0,1,0,'','Subject Nine - text 15002 until Raptor Raptor Rocket is rewarded'),
(14,10806,15079,0,0, 8,0,14422,0,0,0,0,'','Subject Nine - clone text 15079 after Raptor Raptor Rocket');
