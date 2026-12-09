-- Azshara: the Reprogrammed Shredder's buttons follow the quests while seated (14134 The Captain's Logs, 14135 Up a Tree,
-- 14146 Defend the Gates!, 14155 Arborcide). MoP: (2026_12_14_34) and the bar rows of (2026_12_14_23),
-- final state; the refresh in the seat is C++ (npc_azshara_reprogrammed_shredder, zone_azshara.cpp).
--
-- Legion before this file (verified 2026-12-09): all five buttons from the first second (no source-21 rows), Gather Lumber on
-- key 1, no shredder lines.
-- What the player sees now: Gather Lumber (3) only while The Captain's Logs is in the log; Buzzsaw (1) and Fling Blade (2)
-- from Up a Tree on, with "Shredder Blades Activated."; the Grenade Launcher (4) from Defend the Gates! on, with "Grenade
-- Launcher Armed."; Recharge (6) for Arborcide, with "Emergency Power Reserves Online.". The bar changes in the seat when a
-- quest is taken, done, handed in or abandoned; handing in Arborcide sets the pilot down.
-- Sourced: the three broadcast texts (35398, 35416, 35443; frFR in broadcast_text_locale); the buttons per quest (quest texts);
-- "press 1 at the sapling / under the Ancient" for Buzzsaw (Wowhead 14135 2010-11-27 [+20], 14155 2010-11-26 [+83]); MoP's
-- (LoA base) bar order. Ours: the lines as a whisper of the shredder to its pilot (no source shows their chat type).
-- "In the log" = QUESTTAKEN 9 (incomplete) or QUEST_COMPLETE 28 (MoP's QUESTSTATE 47 is TERRAIN_SWAP in Legion).

-- Legion row overwritten: creature_template 35129 spell1-6 66795 66811 66868 66893 66937 0 (UWOW's order; spell lists are not
-- sniffed, neither TDB has one) -> Buzzsaw first.
UPDATE `creature_template` SET `spell1` = 66811, `spell2` = 66868, `spell3` = 66795, `spell4` = 66893, `spell5` = 0, `spell6` = 66937 WHERE `entry` = 35129;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 21 AND `SourceGroup` = 35129 AND `SourceEntry` IN (66795, 66811, 66868, 66893, 66937);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
    `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(21, 35129, 66795, 0, 0, 9, 0, 14134, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Gather Lumber with The Captain''s Logs in progress'),
(21, 35129, 66795, 0, 1, 28, 0, 14134, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Gather Lumber with The Captain''s Logs complete'),
(21, 35129, 66811, 0, 0, 9, 0, 14135, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Buzzsaw with Up a Tree in progress'),
(21, 35129, 66811, 0, 1, 28, 0, 14135, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Buzzsaw with Up a Tree complete'),
(21, 35129, 66811, 0, 2, 9, 0, 14146, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Buzzsaw with Defend the Gates! in progress'),
(21, 35129, 66811, 0, 3, 28, 0, 14146, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Buzzsaw with Defend the Gates! complete'),
(21, 35129, 66811, 0, 4, 9, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Buzzsaw with Arborcide in progress'),
(21, 35129, 66811, 0, 5, 28, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Buzzsaw with Arborcide complete'),
(21, 35129, 66868, 0, 0, 9, 0, 14135, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Fling Blade with Up a Tree in progress'),
(21, 35129, 66868, 0, 1, 28, 0, 14135, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Fling Blade with Up a Tree complete'),
(21, 35129, 66868, 0, 2, 9, 0, 14146, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Fling Blade with Defend the Gates! in progress'),
(21, 35129, 66868, 0, 3, 28, 0, 14146, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Fling Blade with Defend the Gates! complete'),
(21, 35129, 66868, 0, 4, 9, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Fling Blade with Arborcide in progress'),
(21, 35129, 66868, 0, 5, 28, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Fling Blade with Arborcide complete'),
(21, 35129, 66893, 0, 0, 9, 0, 14146, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Grenade Launcher with Defend the Gates! in progress'),
(21, 35129, 66893, 0, 1, 28, 0, 14146, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Grenade Launcher with Defend the Gates! complete'),
(21, 35129, 66893, 0, 2, 9, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Grenade Launcher with Arborcide in progress'),
(21, 35129, 66893, 0, 3, 28, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Grenade Launcher with Arborcide complete'),
(21, 35129, 66937, 0, 0, 9, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Recharge with Arborcide in progress'),
(21, 35129, 66937, 0, 1, 28, 0, 14155, 0, 0, 0, 0, '', 'Reprogrammed Shredder - Recharge with Arborcide complete');

-- The three lines, a raid-boss whisper (type 42) to the pilot; Legion has no creature_text for 35129.
DELETE FROM `creature_text` WHERE `CreatureID` = 35129 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
    `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35129, 0, 0, 'Shredder Blades Activated.', 42, 0, 100, 0, 0, 0, 35398, 0, 0, 0, 'Reprogrammed Shredder - to its pilot on taking 14135 Up a Tree'),
(35129, 1, 0, 'Grenade Launcher Armed.', 42, 0, 100, 0, 0, 0, 35416, 0, 0, 0, 'Reprogrammed Shredder - to its pilot on taking 14146 Defend the Gates!'),
(35129, 2, 0, 'Emergency Power Reserves Online.', 42, 0, 100, 0, 0, 0, 35443, 0, 0, 0, 'Reprogrammed Shredder - to its pilot on taking 14155 Arborcide');
