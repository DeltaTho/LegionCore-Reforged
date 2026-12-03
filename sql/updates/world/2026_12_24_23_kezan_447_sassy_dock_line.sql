-- Kezan: 447 (14125) and Life Savings (14126) - from 447 on, Sassy Hardwrench's gossip says "We gotta finish up here and get
-- you to the dock..." instead of "Hey there, boss. I trust that you're enjoying your new promotion?".
--
-- Legion: Sassy 34668 uses menu 10547 with text 14590 only; text 17576 (BroadcastText 49363) exists on menu 12494, which no
-- creature uses.
-- Sourced: menu 10547 = Sassy's menu in TDB 4.4.2 and 12.1 (creature_template_gossip); 17576 = TDB menu 12494's text (BT 49363,
-- frFR in broadcast_text_locale). Ours (MoP): when it shows - 447 taken, complete or rewarded (MoP's
-- QUESTSTATE written as Legion's QUESTTAKEN 9 / QUEST_COMPLETE 28 / QUESTREWARDED 8 ElseGroups).
-- Ours (as MoP, which keyed it on the HQ copy's guid): not on the yacht copy (146993308, Gallywix 189977 8 yd away);
-- Legion's condition 31 has no guid parameter, so a negated NEAR_CREATURE Gallywix 35222 within 20 yd of Sassy herself
-- (ConditionTarget 1 = the gossip source); the HQ-outside copy 189840 is 41 yd from the nearest Gallywix 189842.
-- Legion rows kept: menu 10547 text 14590 (shown before 447, and on the yacht). Idempotent.
DELETE FROM `gossip_menu` WHERE `MenuID`=10547 AND `TextID`=17576;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10547,17576);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10547 AND `SourceEntry`=17576;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10547,17576,0,0,9,0,14125,0,0,0,0,'','Sassy Hardwrench: "We gotta finish up here..." - 447 taken'),
(14,10547,17576,0,1,28,0,14125,0,0,0,0,'','Sassy Hardwrench: "We gotta finish up here..." - 447 complete'),
(14,10547,17576,0,2,8,0,14125,0,0,0,0,'','Sassy Hardwrench: "We gotta finish up here..." - 447 rewarded'),
(14,10547,17576,0,0,29,1,35222,20,0,1,0,'','Sassy Hardwrench: "We gotta finish up here..." - not on the yacht (no Trade Prince Gallywix within 20 yd)'),
(14,10547,17576,0,1,29,1,35222,20,0,1,0,'','Sassy Hardwrench: "We gotta finish up here..." - not on the yacht (no Trade Prince Gallywix within 20 yd)'),
(14,10547,17576,0,2,29,1,35222,20,0,1,0,'','Sassy Hardwrench: "We gotta finish up here..." - not on the yacht (no Trade Prince Gallywix within 20 yd)');
