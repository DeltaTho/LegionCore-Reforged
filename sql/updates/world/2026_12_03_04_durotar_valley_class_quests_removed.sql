-- Durotar, Valley of Trials: the class letters and practice quests removed in 7.0.3 lose their givers, as Deathknell's did
-- (1c873bad). Master 8b5a6328 disabled 13 of the 14 (2383 3087 3088 3089 3090 25138 31156, 25139 25141 25143 25145 25147
-- 25149) but left their starter and ender rows; the monk practice quest 31157 Tiger Palm was not disabled (unreachable only
-- because 31156 is). Sourced: warcraft.wiki.gg "Patch 7.0.3: Removed." on Etched, Encrypted, Glyphic and Rune-Inscribed
-- Parchment; 7.3.5 spell data no longer fits them (Steady Shot 56641 and Tiger Palm 100787 are not in the 7.3.5 Spell DB2,
-- 2098 is the Outlaw-only level-10 Run Through, Primal Strike 73899 has no SkillLineAbility row, Frost Nova is level 5).
-- No live quest is gated on any of them (quest_template_addon and RewardNextQuest checked).
-- Removes Legion's creature_queststarter rows (3143: 2383 3087 3088 3089 3090 25138 31156; 39214 25139, 3155 25141,
-- 3157 25143, 3156 25145, 3153 25147, 39206 25149, 63296 31157). The enders stay: a character that took one of these
-- before it was disabled can still hand it in (a disabled quest is not removed from the log), and an ender shows no
-- marker for a quest nobody holds.
DELETE FROM `creature_queststarter` WHERE `quest` IN (2383,3087,3088,3089,3090,25138,31156,25139,25141,25143,25145,25147,25149,31157);
DELETE FROM `disables` WHERE `sourceType` = 1 AND `entry` = 31157;
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(1, 31157, 0, '', '', 'Obsolete quest: Tiger Palm');
