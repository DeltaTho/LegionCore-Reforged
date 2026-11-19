-- Eastern Plaguelands, Light's Hope Chapel: the two flight masters each serve their own side.
--  * Khaelyn Steelwing 12617 (Gryphon Master) and Georgia 12636 (Bat Handler) stand side by side and both offered a flight to
--    players of either side: the taxi option was unconditioned and ObjectMgr::GetNearestTaxiNode picks the node by the player's
--    team (67 Alliance, 68 Horde in TaxiNodes, Flags 1 / 2), so each side got its own node from either master.
--  * Khaelyn's template pointed at 6944, a menu shared with Thysta, Urda and other flight masters whose extra options (Dustwallow
--    Marsh flight after 26702, Hardwrench, Revantusk) are not hers; both TDBs and MoP give her 12236, the menu of her own text.
--  * Sourced: the refusal texts 17187 "I'm afraid I cannot help you, $r, but I am sure Khaelyn Steelwing can." (broadcast
--    47419, already in Georgia's menu 12237 in Legion) and 17188 "I'm afraid I cannot assist you, $r, but I am certain Georgia
--    can." (broadcast 47420, npc_text missing here); TDB 4.4.2 / 12.1.0 creature_template_gossip 12617 -> 12236, 12636 -> 12237.
--  * Inferred: Khaelyn's refusal 17188 in her menu 12236 (the dumps' 12236 holds 7778 + npc_text 27697, absent here; no dump
--    links 17188 to 12236; broadcast 47420 is the counterpart of Georgia's 17187).
--  * Ours: the condition rows (no TDB dump has conditions for these menus). Same rows the MoP user test confirmed (report 10).
-- Legion rows overwritten: creature_template 12617 gossip_menu_id 6944 -> 12236. Inserted: npc_text 17188, gossip_menu
-- (12236,17188), conditions 14/15 on 12236 and 12237 (none existed). Menu 6944 itself is untouched (other masters use it).
-- Ported-from: MoP 5.4.8 2a9217ca.
UPDATE `creature_template` SET `gossip_menu_id`=12236 WHERE `entry`=12617 AND `gossip_menu_id`=6944;

DELETE FROM `npc_text` WHERE `ID`=17188;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`) VALUES (17188,1,47420);
DELETE FROM `gossip_menu` WHERE `MenuID`=12236 AND `TextID`=17188;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (12236,17188);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14,15) AND `SourceGroup` IN (12236,12237);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12236, 7778,0,0,6,0,469,0,0,0,0,'','Khaelyn Steelwing - flight greeting for the Alliance'),
(14,12236,17188,0,0,6,0, 67,0,0,0,0,'','Khaelyn Steelwing - sends the Horde to Georgia'),
(15,12236,    0,0,0,6,0,469,0,0,0,0,'','Khaelyn Steelwing - flight option for the Alliance'),
(14,12237, 7778,0,0,6,0, 67,0,0,0,0,'','Georgia - flight greeting for the Horde'),
(14,12237,17187,0,0,6,0,469,0,0,0,0,'','Georgia - sends the Alliance to Khaelyn Steelwing'),
(15,12237,    0,0,0,6,0, 67,0,0,0,0,'','Georgia - flight option for the Horde');
