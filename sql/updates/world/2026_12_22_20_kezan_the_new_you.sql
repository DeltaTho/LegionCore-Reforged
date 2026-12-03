-- Kezan: The New You (14109 male / 14110 female) and Off to the Bank hand-off (triage KB1, drafts KB1-D1).
--
-- 1. Chain and gender (Legion-only fault). Legion: 14109 PrevQuestID 24520 + NextQuestID 14153 + accept condition gender 1
--    (female); 14110 PrevQuestID 26712 + NextQuestID 14113 + gender 0 (male). The bank quests offer the other gender's copy
--    (RewardNextQuest 26712 -> 14109 is refused for a male), so a male takes 14110 and hands the outfit to Chip, a female
--    takes 14109 and hands it to Candy. Sourced: TDB 12.1 / 4.4.2 quest_template_addon 14109 prev 26712, 14110 prev 26711,
--    NextQuestID 0; enders Candy 35053 (14109, male's girlfriend) / Chip 35054 (14110); Legion's own quest_poi turn-in
--    points (14109 at Candy, 14110 at Chip); Wowhead NPC comments (Candy = male's girlfriend, Chip = female's boyfriend).
UPDATE `quest_template_addon` SET `PrevQuestID`=26712, `NextQuestID`=0 WHERE `ID`=14109;
UPDATE `quest_template_addon` SET `PrevQuestID`=26711, `NextQuestID`=0 WHERE `ID`=14110;
UPDATE `conditions` SET `ConditionValue1`=0 WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=14109 AND `ConditionTypeOrReference`=20 AND `ConditionValue1`=1;
UPDATE `conditions` SET `ConditionValue1`=1 WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=14110 AND `ConditionTypeOrReference`=20 AND `ConditionValue1`=0;

-- 2. The buy options (Legion-only fault, BLOCKS both quests). Legion: each merchant option has QUESTTAKEN 14109 AND
--    QUESTTAKEN 14110 in one ElseGroup (nobody has both), so no option is ever shown and no piece can be bought.
--    Now: quest in the log (male or female copy) and the piece not owned yet (MoP 2026_12_11_19 KB-4b; a second buy fails on
--    max count 1). The option texts were machine translations: now the broadcast texts (BT 35354 / 35363 / 35383).
--    The same conditions gate the SmartAI select rows (sGossipSelect runs before the menu check).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (10620,10622,10624) AND `SourceEntry`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (35126,35128,35130) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10620,0,0,0,9,0,14109,0,0,0,0,'','Gappy Silvertooth: buy option while The New You (male) is in progress'),
(15,10620,0,0,0,2,0,47045,1,1,1,0,'','Gappy Silvertooth: buy option only without Shiny Bling'),
(15,10620,0,0,1,9,0,14110,0,0,0,0,'','Gappy Silvertooth: buy option while The New You (female) is in progress'),
(15,10620,0,0,1,2,0,47045,1,1,1,0,'','Gappy Silvertooth: buy option only without Shiny Bling'),
(15,10622,0,0,0,9,0,14109,0,0,0,0,'','Szabo: buy option while The New You (male) is in progress'),
(15,10622,0,0,0,2,0,47046,1,1,1,0,'','Szabo: buy option only without Hip New Outfit'),
(15,10622,0,0,1,9,0,14110,0,0,0,0,'','Szabo: buy option while The New You (female) is in progress'),
(15,10622,0,0,1,2,0,47046,1,1,1,0,'','Szabo: buy option only without Hip New Outfit'),
(15,10624,0,0,0,9,0,14109,0,0,0,0,'','Missa Spekkies: buy option while The New You (male) is in progress'),
(15,10624,0,0,0,2,0,47047,1,1,1,0,'','Missa Spekkies: buy option only without Cool Shades'),
(15,10624,0,0,1,9,0,14110,0,0,0,0,'','Missa Spekkies: buy option while The New You (female) is in progress'),
(15,10624,0,0,1,2,0,47047,1,1,1,0,'','Missa Spekkies: buy option only without Cool Shades'),
(22,1,35126,0,0,9,0,14109,0,0,0,0,'','Gappy Silvertooth: sell only during The New You (male)'),
(22,1,35126,0,0,2,0,47045,1,1,1,0,'','Gappy Silvertooth: sell only without Shiny Bling'),
(22,1,35126,0,1,9,0,14110,0,0,0,0,'','Gappy Silvertooth: sell only during The New You (female)'),
(22,1,35126,0,1,2,0,47045,1,1,1,0,'','Gappy Silvertooth: sell only without Shiny Bling'),
(22,1,35128,0,0,9,0,14109,0,0,0,0,'','Szabo: sell only during The New You (male)'),
(22,1,35128,0,0,2,0,47046,1,1,1,0,'','Szabo: sell only without Hip New Outfit'),
(22,1,35128,0,1,9,0,14110,0,0,0,0,'','Szabo: sell only during The New You (female)'),
(22,1,35128,0,1,2,0,47046,1,1,1,0,'','Szabo: sell only without Hip New Outfit'),
(22,1,35130,0,0,9,0,14109,0,0,0,0,'','Missa Spekkies: sell only during The New You (male)'),
(22,1,35130,0,0,2,0,47047,1,1,1,0,'','Missa Spekkies: sell only without Cool Shades'),
(22,1,35130,0,1,9,0,14110,0,0,0,0,'','Missa Spekkies: sell only during The New You (female)'),
(22,1,35130,0,1,2,0,47047,1,1,1,0,'','Missa Spekkies: sell only without Cool Shades');
UPDATE `gossip_menu_option` SET `OptionText`='Set me up with the phattest, shiniest bling you got!', `OptionBroadcastTextID`=35354 WHERE `MenuID`=10620 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionText`='Szabo, I need a hip, new outfit for the party I''m throwing!', `OptionBroadcastTextID`=35363 WHERE `MenuID`=10622 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionText`='I need some cool shades. What will two stacks of macaroons get me?', `OptionBroadcastTextID`=35383 WHERE `MenuID`=10624 AND `OptionID`=0;

-- 3. Merchant greetings (MoP 2026_12_11_19 KB-4a + 2026_12_11_92, adapted). Legion menus have the greeting only. Added:
--    can't-afford text with fewer macaroons than the price (Gappy npc_text 14699 = BT 35356, new; Szabo 14701 BT 35362 and
--    Missa 14704 BT 35382 exist in Legion but are in no menu), and an "already bought" text (BT 35397 / 35400 / 35399,
--    npc_text ids ours, above every other id of the menu: Player::GetGossipTextId keeps the last row that passes).
DELETE FROM `npc_text` WHERE `ID` IN (14699,1469924,1469925,1469926);
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`) VALUES (14699,1,35356),(1469924,1,35397),(1469925,1,35400),(1469926,1,35399);
DELETE FROM `gossip_menu` WHERE (`MenuID`=10620 AND `TextID` IN (14699,1469924)) OR (`MenuID`=10622 AND `TextID` IN (14701,1469925)) OR (`MenuID`=10624 AND `TextID` IN (14704,1469926));
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10620,14699),(10620,1469924),(10622,14701),(10622,1469925),(10624,14704),(10624,1469926);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup` IN (10620,10622,10624) AND `SourceEntry` IN (14699,14701,14704,1469924,1469925,1469926);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10620,14699,0,0,2,0,47044,5,0,1,0,'','Gappy Silvertooth: can''t-afford text with fewer than 5 Stack of Macaroons'),
(14,10622,14701,0,0,2,0,47044,3,0,1,0,'','Szabo: can''t-afford text with fewer than 3 Stack of Macaroons'),
(14,10624,14704,0,0,2,0,47044,2,0,1,0,'','Missa Spekkies: can''t-afford text with fewer than 2 Stack of Macaroons'),
(14,10620,1469924,0,0,2,0,47045,1,1,0,0,'','Gappy Silvertooth: already sold you the Shiny Bling'),
(14,10622,1469925,0,0,2,0,47046,1,1,0,0,'','Szabo: already made you the Hip New Outfit'),
(14,10624,1469926,0,0,2,0,47047,1,1,0,0,'','Missa Spekkies: already sold you the Cool Shades');

-- 4. Teller withdrawal (MoP 2026_12_11_75 KB-5, PORT). Legion has the same dead end: abandoning The New You destroys the ten
--    Stack of Macaroons (ItemDrop4, Player::TakeQuestSourceItem on abandon) and 26711/26712 can't be repeated.
--    OURS, inferred (as MoP): option BT 35351, shown only while The New You is in progress and no macaroons are in bags or
--    bank. Legion's teller rows 0-3 stay; ids 4-5 are new.
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10618 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10618,0,0,'I need to make a withdrawal. Ten stacks of macaroons!',35351,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId`=15 AND `SourceGroup`=10618 AND `SourceEntry`=0) OR (`SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=35120 AND `SourceId`=0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10618,0,0,0,9,0,14109,0,0,0,0,'','FBoK Bank Teller: withdrawal while The New You (male) is in progress'),
(15,10618,0,0,0,2,0,47044,1,1,1,0,'','FBoK Bank Teller: withdrawal only without macaroons (bags or bank)'),
(15,10618,0,0,1,9,0,14110,0,0,0,0,'','FBoK Bank Teller: withdrawal while The New You (female) is in progress'),
(15,10618,0,0,1,2,0,47044,1,1,1,0,'','FBoK Bank Teller: withdrawal only without macaroons (bags or bank)'),
(22,5,35120,0,0,9,0,14109,0,0,0,0,'','FBoK Bank Teller: withdrawal (male)'),
(22,5,35120,0,0,2,0,47044,1,1,1,0,'','FBoK Bank Teller: withdrawal only without macaroons'),
(22,5,35120,0,1,9,0,14110,0,0,0,0,'','FBoK Bank Teller: withdrawal (female)'),
(22,5,35120,0,1,2,0,47044,1,1,1,0,'','FBoK Bank Teller: withdrawal only without macaroons');

-- 5. Kezan Citizens comment (MoP, ADAPT from C++ to SmartAI; the nearest 35075 is 4 yd from the teller and 11 yd
--    from Szabo; Legion has no 35063 spawns). BT 40307 (whisper on accept, wiki "On accept") / 40308 (moment ours: Szabo's sale).
DELETE FROM `creature_text` WHERE `CreatureID`=35075 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35075,0,0,'Hey look, it''s $n. I bet $g he''s : she''s; loaded. I hear that $g he''s : she''s; going after the Trade Prince''s job!',15,0,100,0,0,0,40307,0,0,0,'Kezan Citizen - The New You accepted (whisper)'),
(35075,1,0,'Szabo. He''s so hot right now!',12,0,100,0,0,0,40308,0,0,0,'Kezan Citizen - Szabo made the Hip New Outfit');
DELETE FROM `smart_scripts` WHERE `entryorguid`=35120 AND `source_type`=0 AND `id` IN (4,5,6,7);
DELETE FROM `smart_scripts` WHERE `entryorguid`=35128 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35120,0,4,5,'',62,0,100,0,10618,0,0,0,0,56,47044,10,0,0,0,0,7,0,0,0,0,0,0,0,0,'FBoK Bank Teller - On Gossip Option 0 Selected - Add 10 Stack of Macaroons (withdrawal)'),
(35120,0,5,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'FBoK Bank Teller - Linked - Close Gossip'),
(35120,0,6,0,'',19,0,100,0,14109,0,0,0,0,1,0,0,0,0,0,0,19,35075,40,0,0,0,0,0,0,'FBoK Bank Teller - On Quest 14109 Accepted - Closest Kezan Citizen Whispers Line 0'),
(35120,0,7,0,'',19,0,100,0,14110,0,0,0,0,1,0,0,0,0,0,0,19,35075,40,0,0,0,0,0,0,'FBoK Bank Teller - On Quest 14110 Accepted - Closest Kezan Citizen Whispers Line 0'),
(35128,0,1,0,'',62,0,100,0,10622,0,0,0,0,1,1,0,0,0,0,0,19,35075,25,0,0,0,0,0,0,'Szabo - On Gossip Option 0 Selected - Closest Kezan Citizen Says Line 1');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=35128 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,35128,0,0,9,0,14109,0,0,0,0,'','Szabo: citizen line only during The New You (male)'),
(22,2,35128,0,1,9,0,14110,0,0,0,0,'','Szabo: citizen line only during The New You (female)');
