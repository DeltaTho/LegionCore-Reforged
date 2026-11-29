-- Durotar: Fizzled (25260). Fizzle Darkclaw's drowned corpse (3203, under the Thunder Ridge lake) now opens his menu: "<Attempt to
-- remove the orb.>" -> second page ("<You grab at the orb, but Fizzle's hand clutches around it even tighter...>") with "<Attempt to
-- remove Fizzle's Hand, then.>" (closes the window, the player casts Remove Fizzle's Hand 74024: 3 s bar, creates Fizzle's Orb 52580)
-- and "<Give up.  This is too scary.>" (closes). The two "attempt" options show only while Fizzled is in progress.
-- Before: the template had no gossip menu (0), so a click showed the default greeting and Legion's SmartAI row 3203/0 (GOSSIP_HELLO ->
-- CROSS_CAST 74024, comment "Orbe de Fizzle") started the cast at once, for anyone, with or without the quest. That row is replaced
-- here (SmartAI is not sniffed data); its spell (74024) and caster (the player, CROSS_CAST caster type 7) are kept in the new row 0.
-- Sourced: warcraft.wiki.gg Fizzled (the two-page dialogue and the cast bar); Wowhead 25260 2011-02-20 reply [+3] ("Give up i'm too
-- afraid"); Legion's own menus 11239/11240, npc_text 15661/15662, option broadcast texts 39581/39583/39584 and their frFR locale rows;
-- DB2 74024 (3 s cast, CREATE_ITEM). Ported-from MoP ada18eb2 (MoP condition 47 QUESTSTATE mask 8 -> Legion 9 QUESTTAKEN).
UPDATE `creature_template` SET `gossip_menu_id` = 11240, `AIName` = 'SmartAI' WHERE `entry` = 3203;
UPDATE `gossip_menu_option` SET `ActionMenuID` = 11239 WHERE `MenuID` = 11240 AND `OptionID` = 0;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (11239, 11240);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 3203 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11240, 0, 0, 0, 9, 0, 25260, 0, 0, 0, 0, '', 'Fizzle Darkclaw - try for the orb only while Fizzled is in progress'),
(15, 11239, 0, 0, 0, 9, 0, 25260, 0, 0, 0, 0, '', 'Fizzle Darkclaw - remove the hand only while Fizzled is in progress'),
(22, 1, 3203, 0, 0, 9, 0, 25260, 0, 0, 0, 0, '', 'Fizzle Darkclaw - Remove Fizzle''s Hand only while Fizzled is in progress');

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 3203 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3203, 0, 0, 1, '', 62, 0, 100, 0, 11239, 0, 0, 0, 0, 86, 74024, 0, 7, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Fizzle Darkclaw - Gossip 11239/0 - Invoker casts Remove Fizzle''s Hand (3 s; creates Fizzle''s Orb)'),
(3203, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Fizzle Darkclaw - Linked - Close gossip'),
(3203, 0, 2, 0, '', 62, 0, 100, 0, 11239, 1, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Fizzle Darkclaw - Gossip 11239/1 (give up) - Close gossip');
