-- Kezan KTC HQ: Foreman Dampwick and the seven class trainers greet with their own texts (KA1 second pass, H-6).
--
-- 1. Gossip menus. Legion: gossip_menu_id 0 on 34872 and on all seven trainers, so they greet with the default text. The menus
--    and texts are in Legion already (gossip_menu 10613 -> 14684/14731, 10675, 10681, 10683, 10684, 10685, 10686, 10821; npc_text
--    rows present) [V]. Sourced: TDB 12.1 creature_template_gossip (34872 10613, 34673 10675, 34689 10683, 34692 10685,
--    34693 10686, 34695 10684, 34696 10681, 34697 10821); MoP has the same trainer menus. Sassy 34668 keeps Legion's 10547
--    (= TDB 4.4.2/12.1; KB3 draft 43 adds its 447/yacht text and option to 10547).
--    Trainer options in 10681/10683/10684/10821 stay hidden: Player::PrepareGossipMenu drops GossipOptionNpc::Trainer when
--    Creature::isCanTrainingOf fails, and these seven have no npc_trainer rows [V]; 10683's stray exorcism option needs quest
--    10935 taken (conditions 15/10683) [V].
--    Neither TDB conditions these texts, and Player::GetGossipTextId keeps the last text whose conditions hold, so some would
--    greet the wrong players. Ours (class masks, CONDITION_CLASS 15):
--    - Dampwick 14731 "Thanks again for the help with these lazy cretins" needs 14069 Good Help is Hard to Find rewarded
--      (else 14684 "This batch of troll slaves has got to go").
--    - Bamm 14796 "you're not a hunter, you're a $c" not for hunters; Fizz 14805 "I can't train you in the ways of magic" not
--      for mages; Evol 14595 "you're not a warlock" not for warlocks (those three see the default greeting).
--    - Maxx 10684: 14808 "What shall I teach you today?" for shamans only, 14807 "Keep up the good work" for the rest.
--    - Warrior-Matic 10821: TDB 4.4.2 / 12.1 have 15000 (BT 36481 "Warrior-Matic NX-01 is currently offline.") and 15001
--      ("online. Please insert coins for training."); Legion's menu lacks 15000 (npc_text 15000 is there). 15000 added,
--      15001 for warriors only.
--    Sister 14601 ("You don't have to be a priest to tithe") and Slinky 14811 ("You can see me?") fit everyone.
--    Not changed: the trainers' npcflag 51 (gossip, questgiver, trainer, class trainer). TDB 12.1 and MoP have 3, but TDB 12.1
--    is post-8.0, TDB 4.4.2 has 51, and every other class trainer of the starting zones in Legion has 51 (Harutt Thunderhorn
--    3059, Frang 3153, Sergeant Cleese 35839, Shoyu 63327, ...): no 7.3.5 source for 3.
UPDATE `creature_template` SET `gossip_menu_id` = 10613 WHERE `entry` = 34872;
UPDATE `creature_template` SET `gossip_menu_id` = 10675 WHERE `entry` = 34673;
UPDATE `creature_template` SET `gossip_menu_id` = 10683 WHERE `entry` = 34689;
UPDATE `creature_template` SET `gossip_menu_id` = 10685 WHERE `entry` = 34692;
UPDATE `creature_template` SET `gossip_menu_id` = 10686 WHERE `entry` = 34693;
UPDATE `creature_template` SET `gossip_menu_id` = 10684 WHERE `entry` = 34695;
UPDATE `creature_template` SET `gossip_menu_id` = 10681 WHERE `entry` = 34696;
UPDATE `creature_template` SET `gossip_menu_id` = 10821 WHERE `entry` = 34697;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10613 AND `SourceEntry` = 14731;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14, 10613, 14731, 0, 0, 8, 0, 14069, 0, 0, 0, 0, '', 'Foreman Dampwick - thanks text after Good Help is Hard to Find rewarded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND ((`SourceGroup` = 10675 AND `SourceEntry` = 14796) OR (`SourceGroup` = 10683 AND `SourceEntry` = 14805)
  OR (`SourceGroup` = 10681 AND `SourceEntry` = 14595) OR (`SourceGroup` = 10684 AND `SourceEntry` = 14808) OR (`SourceGroup` = 10821 AND `SourceEntry` = 15001));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14, 10675, 14796, 0, 0, 15, 0, 4, 0, 0, 1, 0, '', 'Bamm Megabomb - "you''re not a hunter" text not for hunters'),
(14, 10683, 14805, 0, 0, 15, 0, 128, 0, 0, 1, 0, '', 'Fizz Lighter - "can''t train you in the ways of magic" text not for mages'),
(14, 10681, 14595, 0, 0, 15, 0, 256, 0, 0, 1, 0, '', 'Evol Fingers - "you''re not a warlock" text not for warlocks'),
(14, 10684, 14808, 0, 0, 15, 0, 64, 0, 0, 0, 0, '', 'Maxx Avalanche - "What shall I teach you today?" text for shamans'),
(14, 10821, 15001, 0, 0, 15, 0, 1, 0, 0, 0, 0, '', 'Warrior-Matic NX-01 - "online" text for warriors');
DELETE FROM `gossip_menu` WHERE `MenuID` = 10821 AND `TextID` = 15000;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10821, 15000);
