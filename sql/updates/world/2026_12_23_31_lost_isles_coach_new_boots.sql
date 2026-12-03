-- The Lost Isles, Lost Peak (24942 / 24945 / 24946): Coach Crosscheck hands out new Super Booster Rocket Boots, and the
-- boots burn zombies during 24945 / 24946 too.
-- Data half: the boots item 52013 boards the player only with the C++ of event brief L4 EB-L4-1 (section C-L4, which
-- also adds spell_script_names 72891 'spell_lost_isles_super_booster_rocket_boots' with its class).
--
-- 1. Coach Crosscheck 38738 hands out new boots: "Coach, can I get some rocket boots?" (BroadcastText 38719) -> menu
--    11087 "Sure thing, kid!" (BroadcastText 38720), and his SmartAI casts 72948 "Zombies vs. Super Booster Rocket Boots:
--    New Boots from Gossip" (CREATE_ITEM 52013) on the player.
--    Sourced: TDB 12.1 / 4.4.2 gossip_menu_option 11081/0 (-> 11087) and gossip_menu 11087/15427; comments 24945
--    2010-12-28 (+ reply [+4]), 24946 2012-01-29 replies: Coach gives new boots after 24942 is handed in while 24945 /
--    24946 are open. Ours: 38738 opening menu 11081 (neither TDB links a menu to 38738; Legion has gossip_menu_id 0, so
--    his greeting is the default one); 11081's own text 15418 "We're in a pretty tight pickle here, $n." limited to Lost
--    Peak (area 4899) because the template serves his four copies; the option's window (24942 in the log, or 24942
--    rewarded while 24945 or 24946 is not, and no 52013 in bags or bank).
UPDATE `creature_template` SET `gossip_menu_id` = 11081 WHERE `entry` = 38738 AND `gossip_menu_id` = 0;
DELETE FROM `npc_text` WHERE `ID` = 15427;
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES (15427, 1, 38720, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 11087 AND `TextID` = 15427;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (11087, 15427);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11081 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11081, 0, 0, 'Coach, can I get some rocket boots?', 38719, 11087, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14, 15) AND `SourceGroup` = 11081;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 11081, 15418, 0, 0, 23, 0, 4899, 0, 0, 0, 0, '', 'Coach Crosscheck: Lost Peak text only at Lost Peak'),
-- option: 9 QUESTTAKEN (incomplete), 28 QUEST_COMPLETE, 8 QUESTREWARDED, 2 ITEM (count 1, bank 1) negated
(15, 11081, 0, 0, 0, 9, 0, 24942, 0, 0, 0, 0, '', 'Coach boots option: 24942 in the log, incomplete'),
(15, 11081, 0, 0, 0, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach boots option: no Super Booster Rocket Boots (bags or bank)'),
(15, 11081, 0, 0, 1, 28, 0, 24942, 0, 0, 0, 0, '', 'Coach boots option: or 24942 complete'),
(15, 11081, 0, 0, 1, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach boots option: no boots'),
(15, 11081, 0, 0, 2, 8, 0, 24942, 0, 0, 0, 0, '', 'Coach boots option: or 24942 rewarded'),
(15, 11081, 0, 0, 2, 8, 0, 24945, 0, 0, 1, 0, '', 'Coach boots option: and 24945 not rewarded'),
(15, 11081, 0, 0, 2, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach boots option: no boots'),
(15, 11081, 0, 0, 3, 8, 0, 24942, 0, 0, 0, 0, '', 'Coach boots option: or 24942 rewarded'),
(15, 11081, 0, 0, 3, 8, 0, 24946, 0, 0, 1, 0, '', 'Coach boots option: and 24946 not rewarded'),
(15, 11081, 0, 0, 3, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach boots option: no boots');
-- Coach's SmartAI keeps Legion's rows 0-2 (accept lines of 24942 / 24952 / 25201, event 47 QUEST_ACCEPTED); id 3 is new.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38738 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38738, 0, 3, 0, '', 62, 0, 100, 0, 11081, 0, 0, 0, 0, 11, 72948, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Coach Crosscheck - On Gossip Option 0 Selected - Cast New Boots from Gossip on Invoker');
-- The gossip-select event fires before the menu check (NPCHandler.cpp HandleGossipSelectOption -> sGossipSelect), so the
-- SmartAI row carries the option's conditions too (source 22, SourceGroup = id + 1, target 0 = the player).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 4 AND `SourceEntry` = 38738 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 4, 38738, 0, 0, 9, 0, 24942, 0, 0, 0, 0, '', 'Coach new boots: 24942 in the log, incomplete'),
(22, 4, 38738, 0, 0, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach new boots: no boots'),
(22, 4, 38738, 0, 1, 28, 0, 24942, 0, 0, 0, 0, '', 'Coach new boots: or 24942 complete'),
(22, 4, 38738, 0, 1, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach new boots: no boots'),
(22, 4, 38738, 0, 2, 8, 0, 24942, 0, 0, 0, 0, '', 'Coach new boots: or 24942 rewarded'),
(22, 4, 38738, 0, 2, 8, 0, 24945, 0, 0, 1, 0, '', 'Coach new boots: and 24945 not rewarded'),
(22, 4, 38738, 0, 2, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach new boots: no boots'),
(22, 4, 38738, 0, 3, 8, 0, 24942, 0, 0, 0, 0, '', 'Coach new boots: or 24942 rewarded'),
(22, 4, 38738, 0, 3, 8, 0, 24946, 0, 0, 1, 0, '', 'Coach new boots: and 24946 not rewarded'),
(22, 4, 38738, 0, 3, 2, 0, 52013, 1, 1, 1, 0, '', 'Coach new boots: no boots');

-- 2. The boots burn zombies for 24945 / 24946 too (the replacement pair of item 1). 72885 "Damage - Trigger" is gated by
--    spell_area (CheckLocation on every cast): Legion's only row needs 24942 complete or incomplete, so a pair taken from
--    Coach after the hand-in would not burn. One row per quest that gates it (Player::SetQuestUpdate checks only the rows
--    keyed on the quest that changed). Status mask 10 = COMPLETE | INCOMPLETE, as Legion's 24942 row. autocast 0 as
--    Legion's row (the boots AI applies 72885 on boarding).
DELETE FROM `spell_area` WHERE `spell` = 72885 AND `area` = 4720 AND `quest_start` IN (24945, 24946);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(72885, 4720, 24945, 0, 0, 0, 0, 0, 2, 0, 10, 0),
(72885, 4720, 24946, 0, 0, 0, 0, 0, 2, 0, 10, 0);

