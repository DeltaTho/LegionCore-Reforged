-- Northern Barrens, Club Foote (14034): knocking Chief Engineer Foote out in the Broken Keel tavern, Ratchet.
-- What the player sees: with the quest in progress, "<Club him unconscious.>" (BT 35012): you punch him, the window closes,
-- Foote lies asleep on the floor with Zzz over him, Sashya laughs "Hahaha, very nice, <name>!" naming you, and two Theramore
-- Deck Hands appear and attack (Foote summons them himself since 2026_12_26_86). Talking to him again reads "<The Engineer slumbers fitfully on
-- the floor.>" (npc_text 14616, BT 35019) with "<Rifle through his pockets.>" (BT 35020), which gives Foote's Schematics.
-- He gets back up (seated, as before) after 60 s.
-- Sourced: the two options and their order (both TDBs, Legion's menu 10556 and its option conditions), the knocked-out text,
-- Sashya's line (BT 35013; Wowhead 2010-12-08 reply [+3]), the item from his pockets (item comments 2010-12-31 [+6],
-- 2012-01-12 [+1]), the bar fight (beta comment 2010-07-07 [+18]).
-- Ours (as MoP's tested 2026_11_29_41/_80): the 60 s, the sleep stand state with Cosmetic - Sleep Zzz Breakable 55701 as the
-- marker the options and text read. Legion's option conditions read Permanent Feign Death 58951, which nothing casts on
-- Foote; its AuraScript (spell_creature_permanent_feign_death) sets DYNFLAG_DEAD, which would draw him as a corpse. The two
-- aura condition rows move to 55701.
-- Replaces Legion's smart_scripts 34754 ids 1-3 (add the schematics at once and kill Foote, so the rifle option never showed
-- and a dead Foote could not be talked to; id 3's Sashya signal moves into the link chain unchanged) and Sashya 34651 ids 0-1
-- (her laugh named her last invoker, which her Who's Shroomin' Who? scene leaves set, not the clubber; the deck hand list
-- 3465100 is still called). Keeps Foote's id 0 (the player's punch emote), option 2 (Blingtron, 40880), list 3465100.

-- Option texts: the club option had a typo and no broadcast text
UPDATE `gossip_menu_option` SET `OptionText` = '<Club him unconscious.>', `OptionBroadcastTextID` = 35012 WHERE `MenuID` = 10556 AND `OptionID` = 0;

-- Option conditions: the aura rows read 55701 (the knock-out marker) instead of 58951; the quest rows stay
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10556 AND `SourceEntry` IN (0, 1) AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` IN (58951, 55701);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10556, 0, 0, 0, 1, 1, 55701, 0, 0, 1, 0, '', 'Chief Engineer Foote - club only while he is awake (no knock-out marker)'),
(15, 10556, 1, 0, 0, 1, 1, 55701, 0, 0, 0, 0, '', 'Chief Engineer Foote - rifle only while he is knocked out (knock-out marker)');

-- The knocked-out text while he is down (the last text of a menu whose conditions hold is shown, Player::GetGossipTextId)
DELETE FROM `gossip_menu` WHERE `MenuID` = 10556 AND `TextID` = 14616;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (10556, 14616);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10556 AND `SourceEntry` = 14616;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 10556, 14616, 0, 0, 1, 1, 55701, 0, 0, 0, 0, '', 'Chief Engineer Foote - "slumbers fitfully on the floor" while knocked out');

-- Foote: club -> knock-out, Sashya's laugh and signal, wake in 60 s; rifle -> schematics.
-- The addon seats him (bytes1 stand state 4); SET_UNIT_FIELD_BYTES_1 ORs the byte, so the old state is removed first.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34754 AND `source_type` = 0 AND `id` BETWEEN 1 AND 10;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34754, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 55701, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Cast Cosmetic - Sleep Zzz Breakable on self (knock-out marker)'),
(34754, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 91, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Remove stand state sit (low chair)'),
(34754, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 90, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Stand state sleep'),
(34754, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 34651, 15, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Sashya (closest, 15 yd) says "Hahaha, very nice" naming the clubber'),
(34754, 0, 5, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 11, 34651, 20, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Set data 1 1 on Sashya (the deck hands)'),
(34754, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 60000, 60000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Wake up in 60 s'),
(34754, 0, 7, 0, '', 62, 0, 100, 0, 10556, 1, 0, 0, 0, 56, 46827, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - On gossip option 1 (rifle) - Add Foote''s Schematics'),
(34754, 0, 8, 9, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 28, 55701, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - On timed event 1 - Remove the knock-out marker'),
(34754, 0, 9, 10, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 91, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Remove stand state sleep'),
(34754, 0, 10, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 90, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Engineer Foote - Linked - Stand state sit (low chair) again');

-- Gossip select runs before the menu check (NPCHandler.cpp): gate both options on the quest and the marker here too.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (1, 8) AND `SourceEntry` = 34754 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 34754, 0, 0, 9, 0, 14034, 0, 0, 0, 0, '', 'Chief Engineer Foote - club only with Club Foote in progress'),
(22, 1, 34754, 0, 0, 1, 1, 55701, 0, 0, 1, 0, '', 'Chief Engineer Foote - club only while he is awake'),
(22, 8, 34754, 0, 0, 9, 0, 14034, 0, 0, 0, 0, '', 'Chief Engineer Foote - rifle only with Club Foote in progress'),
(22, 8, 34754, 0, 0, 1, 1, 55701, 0, 0, 0, 0, '', 'Chief Engineer Foote - rifle only while he is knocked out');

-- Sashya: the signal now only calls the deck hand list (her laugh is spoken from Foote's row 4 with the clubber's name)
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34651 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34651, 0, 0, 0, '', 38, 0, 100, 0, 1, 1, 0, 0, 0, 80, 3465100, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Sashya - On data 1 1 (Foote clubbed) - Run Script (two Theramore Deck Hands)');
