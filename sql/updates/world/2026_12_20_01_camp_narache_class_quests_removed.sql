-- Camp Narache: the class notes and practice quests removed in 7.0.3 lose their givers, as the Valley of Trials' did (Durotar
-- 2026_12_03_04) and Deathknell's (1c873bad). Master 8b5a6328 disabled only 27066 Learning the Word and 31165 Calligraphed Note
-- of the tauren set and left the other twelve offered: Rohaku Stonehoof 44927 still starts 3092 Etched Note, 27014 Hallowed
-- Note and 27015 Consecrated Note (PrevQuestID 24852), 3091/3093/3094 sit behind the retired 747 (never offered), the trainers
-- start the practice quests, and Shoyu 63327 starts 31166 Tiger Palm although 31165 is disabled.
-- Sourced: warcraft.wiki.gg "Patch 7.0.3: Removed." on Simple Note, Etched Note, Hallowed Note and Consecrated Note; 7.3.5
-- spell data no longer fits the practice quests (Steady Shot 56641, Seal of Command 105361 and Tiger Palm 100787 are not in the
-- 7.3.5 Spell DB2, so 27021, 27023 and 31166 cannot be done; Primal Strike 73899 has no SkillLineAbility row). No live quest is
-- gated on any of them (quest_template_addon PrevQuestID/NextQuestID and RewardNextQuest checked: only the pairs themselves).
-- Removes Legion's creature_queststarter rows: 44927 (3091 3092 3093 3094 27014 27015), 3059 27020, 3060 27067, 3061 27021,
-- 3062 27027, 63327 31166 (27023 has no starter in Legion). The enders stay: a character that took one before can still hand
-- it in, and an ender shows no marker for a quest nobody holds.
DELETE FROM `creature_queststarter` WHERE `quest` IN (3091, 3092, 3093, 3094, 27014, 27015, 27020, 27021, 27023, 27027, 27067, 31166);
DELETE FROM `disables` WHERE `sourceType` = 1 AND `entry` IN (3091, 3092, 3093, 3094, 27014, 27015, 27020, 27021, 27023, 27027, 27067, 31166);
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(1, 3091, 0, '', '', 'Quest removed in patch 7.0.3: Simple Note'),
(1, 3092, 0, '', '', 'Quest removed in patch 7.0.3: Etched Note'),
(1, 3093, 0, '', '', 'Quest removed in patch 7.0.3: Rune-Inscribed Note'),
(1, 3094, 0, '', '', 'Quest removed in patch 7.0.3: Verdant Note'),
(1, 27014, 0, '', '', 'Quest removed in patch 7.0.3: Hallowed Note'),
(1, 27015, 0, '', '', 'Quest removed in patch 7.0.3: Consecrated Note'),
(1, 27020, 0, '', '', 'Quest removed in patch 7.0.3: The First Lesson'),
(1, 27021, 0, '', '', 'Quest removed in patch 7.0.3: The Hunter''s Path'),
(1, 27023, 0, '', '', 'Quest removed in patch 7.0.3: The Way of the Sunwalkers'),
(1, 27027, 0, '', '', 'Quest removed in patch 7.0.3: Primal Strike'),
(1, 27067, 0, '', '', 'Quest removed in patch 7.0.3: Moonfire'),
(1, 31166, 0, '', '', 'Obsolete quest: Tiger Palm');
