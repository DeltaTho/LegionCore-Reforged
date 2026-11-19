-- Eastern Plaguelands, Honor and Strength (27449): Vex'tul's test at Light's Shield Tower.
--
-- Before (Legion's own rows): on accept Vex'tul yelled and summoned three Mossflayer Rogues at fixed spots beside himself
-- (smart_scripts 45574 ids 1-3, TIMED_OR_CORPSE_DESPAWN 2 s out of combat, attacking the accepter); he had no greeting
-- (gossip_menu_id 0); a quest shared by a party member brought no rogues (shared accepts reach no creature hook); if the rogues
-- were lost the quest had to be abandoned; and each rogue gave two credits (its SmartAI row 0 called KILLEDMONSTER on death on
-- top of the normal kill credit).
--
-- What the player should see, with the source of each part:
--  * Talking to Vex'tul: "You do not need to fight me, <race>. I mean you no ill will." (sniffed menu 12041 -> npc_text 16871 =
--    broadcast 45709, in Legion and in TDB 12.1; comment 2011-11-27 quotes it) with the quest.
--  * On accept he yells "Now, brothers! Attack the <race>!" (broadcast 45708, Legion's text row kept) and three Mossflayer Rogues
--    appear behind the player and attack him (comment 2010-12-03 [+13]: also when the quest is shared to someone far away; wiki).
--    Spell 85093 "Honor and Strength: Summon Rogues" (7.3.5 DB2 as 5.4.8): 45579 at the caster's back, and 85094 / 85095 at
--    back-left and back-right; SummonProperties 2912. As the quest's SourceSpellID the player casts it after the accept and on a
--    shared accept (QuestHandler.cpp:245, 646).
--  * If the rogues died without credit or are gone: "Can I take your test again, Vex'tul?" (broadcast 45710) brings three more
--    with the yell (comments 2011-02-03 [+2], 2011-05-16 [+2]).
-- Ours (MoP's design):
--  * the rogues attack their summoner when summoned (SummonProperties 2912's flag 1 is not implemented: DBCEnums.h "UNK1");
--  * no new wave while living Mossflayer Rogues are within 50 yd of the player (condition on 85093, on the accept yell and on
--    the retake option), so waves don't stack; another player's live wave nearby also holds it back until it is gone;
--  * the retake option only while 27449 is incomplete.
-- Replaced Legion rows: smart_scripts 45574 ids 0-3 (the accept yell is kept as row 0, now unlinked and conditioned; the three
-- fixed-spot summons go), smart_scripts 45579 id 0 (the double credit; replaced by both TDBs' Sinister Strike row and the
-- attack-summoner row), gossip_menu 12041 -> 3303 and gossip_menu_option 12041/0 "No, Vaelan, I do not." with its frFR locale row
-- (a classic menu under this id, used by nothing in Legion). Vex'tul's npcflag 11 stays (gossip and quest giver included).

UPDATE `quest_template_addon` SET `SourceSpellID` = 85093 WHERE `ID` = 27449;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 85093;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 85093, 0, 0, 29, 0, 45579, 50, 0, 1, 0, '', 'Honor and Strength: Summon Rogues - not while living Mossflayer Rogues are within 50 yd');

-- The rogues: Sinister Strike (both TDBs) and attack the summoner
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45579 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45579, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 14873, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Mossflayer Rogue - In Combat - Cast Sinister Strike'),
(45579, 0, 1, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mossflayer Rogue - Just Summoned - Attack Summoner');

-- Vex'tul: greeting, retake option, yell
UPDATE `creature_template` SET `gossip_menu_id` = 12041, `AIName` = 'SmartAI' WHERE `entry` = 45574;

DELETE FROM `gossip_menu` WHERE `MenuID` = 12041;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (12041, 16871);

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12041;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 12041;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12041, 0, 0, 'Can I take your test again, Vex''tul?', 45710, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12041;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12041, 0, 0, 0, 9, 0, 27449, 0, 0, 0, 0, '', 'Vex''tul - retake the test only while Honor and Strength is incomplete'),
(15, 12041, 0, 0, 0, 29, 0, 45579, 50, 0, 1, 0, '', 'Vex''tul - retake the test only when no living Mossflayer Rogue is within 50 yd');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 45574 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 45574, 0, 0, 29, 0, 45579, 50, 0, 1, 0, '', 'Vex''tul - yell on accept only when the wave comes (no living Mossflayer Rogue within 50 yd of the player)'),
(22, 2, 45574, 0, 0, 9, 0, 27449, 0, 0, 0, 0, '', 'Vex''tul - retake option: quest still incomplete (the select event runs before the menu check)'),
(22, 2, 45574, 0, 0, 29, 0, 45579, 50, 0, 1, 0, '', 'Vex''tul - retake option: no living Mossflayer Rogue within 50 yd');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45574 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45574, 0, 0, 0, '', 19, 0, 100, 0, 27449, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vex''tul - On Quest Honor and Strength Accepted (wave comes) - Yell'),
(45574, 0, 1, 2, '', 62, 0, 100, 0, 12041, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vex''tul - On Gossip Option 0 Selected - Close Gossip'),
(45574, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vex''tul - Linked - Yell'),
(45574, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 85093, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Vex''tul - Linked - Invoker Casts Honor and Strength: Summon Rogues (triggered)');
