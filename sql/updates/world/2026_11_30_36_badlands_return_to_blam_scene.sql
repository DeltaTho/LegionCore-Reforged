-- Badlands, Agmond's End: Return to Blam (27794 Alliance / 27888 Horde) - the data of the purification scene run by
-- npc_badlands_eye_of_the_watchers (zone_badlands_titans.cpp). SHIPS WITH THAT SCRIPT.
--
-- Legion before: the hand-in makes the player cast 87203 Summon Eye (RewardSpell, QUEST_FLAGS_PLAYER_CAST_ON_COMPLETE), and the
--   Eye of the Watchers 46833 (no AIName / ScriptName -> AnyPetAI as a summon) appears in front of him and hovers for ever.
--   Legion holds four of the Eye's seven lines, sniffed, as group-3 timer texts (BroadcastText 46896 at 2.2 s, 46897 at 9.1 s,
--   46898 at 13.1 s, 46899 at 19.2 s after the summon); nothing plays them.
-- What the player sees now: the scene of MoP 681ebd78 - the Eye rises, Blam says "Hey, look! It's flying!" (section B's text),
--   the Eye's seven lines, black smoke over the whelp corpse and both eggs, the Purified Black Dragon Egg appears, the Eye flies
--   off north-east.
-- Sourced: the lines and their order (BroadcastText 46896-46902, comment 2010-11-30, wiki; every locale from the broadcast
--   text), the first four lines' timing (Legion's own sniffed MinTimer, kept in group 3 as evidence and used by the script), the
--   corpse's point (spell_target_position of both TDBs and MoP; 87186 is effect 1 in the TDB, Legion's table has no effect index).
-- Ours: the lines as groups 10-16 (Legion's group 3 holds four lines under ID 0, so Talk(3) would pick one at random), sent to the
--   owner only by the script; NullCreatureAI for the props, the smoke and the purified egg (faction-16 summons with no AI get
--   AnyPetAI here; the script also sets them to faction 35, passive and unselectable).
-- Not ported from the draft: spell_target_position of 87196 / 87197 / 87218 and the conditions 13 of 87207-87209 - the Eye summons
--   the eggs, the smoke and the purified egg itself with the player as viewer (a spell cast by the personal Eye would make them
--   personal to the Eye, seen by nobody).
-- Legion rows overwritten: creature_template ScriptName '' of 46833 (AIName stays ''); AIName '' of 46826, 46828, 46829, 46836,
--   46843 (none of them has a spawn, SmartAI rows or texts, except 46843's static spawn of this section's egg commit). Legion's
--   creature_text group 3 of 46833 stays. No Legion spell_target_position row of 87186 or texts in groups 10-16 exist (checked
--   2026-11-22): the deletes only clear this file's own rows.

DELETE FROM `creature_text` WHERE `CreatureID` = 46833 AND `GroupID` BETWEEN 10 AND 16;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46833, 10, 0, 'Boot-up protocol completed.  Scanning for objective...', 12, 0, 100, 0, 0, 0, 46896, 0, 0, 0, 'Eye of the Watchers - Return to Blam 1'),
(46833, 11, 0, 'Objective identified.  Scanning...', 12, 0, 100, 0, 0, 0, 46897, 0, 0, 0, 'Eye of the Watchers - Return to Blam 2'),
(46833, 12, 0, 'Anomaly detected.  Probable source: Azerothian Old God.  Attempting to excise anomaly...', 12, 0, 100, 0, 0, 0, 46898, 0, 0, 0, 'Eye of the Watchers - Return to Blam 3 (whelp corpse)'),
(46833, 13, 0, 'Anomaly excised.  Repeating sub-protocol...', 12, 0, 100, 0, 0, 0, 46899, 0, 0, 0, 'Eye of the Watchers - Return to Blam 4 (the eggs, twice)'),
(46833, 14, 0, 'Anomaly excised.  Re-assembling remaining material...', 12, 0, 100, 0, 0, 0, 46900, 0, 0, 0, 'Eye of the Watchers - Return to Blam 5'),
(46833, 15, 0, 'Viable subject compiled.  No anomalies detected.', 12, 0, 100, 0, 0, 0, 46901, 0, 0, 0, 'Eye of the Watchers - Return to Blam 6'),
(46833, 16, 0, 'User-objective protocol complete.  Stasis protocol re-enabled.', 12, 0, 100, 0, 0, 0, 46902, 0, 0, 0, 'Eye of the Watchers - Return to Blam 7');

UPDATE `creature_template` SET `ScriptName` = 'npc_badlands_eye_of_the_watchers' WHERE `entry` = 46833;
UPDATE `creature_template` SET `AIName` = 'NullCreatureAI' WHERE `entry` IN (46826, 46828, 46829, 46836, 46843);

DELETE FROM `spell_target_position` WHERE `id` = 87186;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(87186, 0, -7009.21, -3344.54, 241.687, 3.29);
