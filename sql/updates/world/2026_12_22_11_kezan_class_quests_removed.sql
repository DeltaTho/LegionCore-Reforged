-- Kezan: the goblin trainers' level-3 practice quests 14007-14013 were removed in 7.0.3 (KA1 rows 61, 77, 112; CHANGED).
-- Sourced: warcraft.wiki.gg "Charge (goblin)": "Patch 7.0.3 (2016-07-19): Removed."; retail Wowhead quest=14009 and
-- quest=14013: "This quest was marked obsolete by Blizzard and cannot be obtained or completed." 7.3.5 spell data agrees:
-- 14007 has no learn objective (56641 is not in 7.3.5), 14010 needs 2098 Run Through (Outlaw, level 10), 14008's Frost Nova
-- is level 5. Same treatment as Camp Narache (2026_12_20_01) and the Valley of Trials (2026_12_03_04).
-- Legion: only 14010 was disabled (UWOW base); 14007-14009 and 14011-14013 are offered from level 2 after 24520.
-- No live quest is gated on any of them (quest_template_addon PrevQuestID/NextQuestID, RewardNextQuest and quest conditions
-- checked). Removes Legion's creature_queststarter rows 34673/14007, 34689/14008, 34692/14009, 34693/14010, 34695/14011,
-- 34696/14012, 34697/14013. The enders stay: a character that took one before can still hand it in, and an ender shows no
-- marker for a quest nobody holds. The trainers keep their npcflags.
DELETE FROM `disables` WHERE `sourceType` = 1 AND `entry` IN (14007, 14008, 14009, 14011, 14012, 14013);
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(1, 14007, 0, '', '', 'Quest removed in patch 7.0.3: Steady Shot'),
(1, 14008, 0, '', '', 'Quest removed in patch 7.0.3: Frost Nova'),
(1, 14009, 0, '', '', 'Quest removed in patch 7.0.3: Learning the Word'),
(1, 14011, 0, '', '', 'Quest removed in patch 7.0.3: Primal Strike'),
(1, 14012, 0, '', '', 'Quest removed in patch 7.0.3: Corruption'),
(1, 14013, 0, '', '', 'Quest removed in patch 7.0.3: Charge');
DELETE FROM `creature_queststarter` WHERE `quest` IN (14007, 14008, 14009, 14010, 14011, 14012, 14013);
