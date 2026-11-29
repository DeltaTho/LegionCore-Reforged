-- Durotar: The Wolf and The Kodo (25205), the data half of Shin Stonepillar's fable (script: zone_durotar_rides.cpp, event brief
-- in internal notes G-*.md section 3). SHIPS ONLY WITH THE SCRIPT: it removes Shin's SmartAI, today's only way to the wolf.
-- Legion (UWOW) had a SmartAI version: Shin's option made the player summon The Wolf; the wolf told the eight running lines on a
-- 6 s timer; one pair of kodos (visible to everyone) told the rest when a wolf came within 10 yd, felled one kodo, credited and
-- teleported the closest player within 20 yd. Its first row is NOT_REPEATABLE and the kodos never evade or die, so the story ran
-- once per kodo until the grid unloaded: the next player got no credit. Both kodos ran the chain (every line twice).
-- Sourced (as MoP's 2026_11_27_82): Shin's option only with the quest in progress; the lines are boss emotes told to the player
-- (wiki Notes), the running lines one per Dash (comments 2010-12-06, 2012-08-28; wiki); the kodos and the wolf are not seen by
-- others (hotfix 2010-11-24, comments 2011-05-17, 2011-08-16): 73919 Durotar Quest Invis 1 - Wolf and Kodos on the kodos; the
-- six kodos in three facing pairs (Wowhead MoP Classic pins 6; mop_world positions for pairs A and B, Legion guids 146975100-103).
-- Kept from Legion: its sniff-precise kodo pair (146730816/146730818, the pair MoP has 22 yd north-west), its teleport spot
-- (1289.54,-4337.85,34.03, used by the script), The Wolf's vehicle 227 (seat 2227: CAN_CONTROL, HIDE_PASSENGER, CAN_ENTER_OR_EXIT,
-- CAN_CAST) and its bar (spell1 Hunting 73841, spell2 Dash 73851); its kodo texts on 39365 stay (unused).
-- Replaces UWOW's smart_scripts 39380 id 0, 39364 ids 0-8, 39365 ids 0-9 and creature_text 39364 groups 0-8 (the same lines, two
-- without BroadcastTextID, group 3 not the broadcast text) with the script and MoP's thirteen groups (BroadcastTextID 39438-39451).
-- Ours: group 12 (a pair held by another rider).
-- Ported-From: MoP 5.4.8 69e41c9e.

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (39380, 39364, 39365);
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_durotar_shin_stonepillar' WHERE `entry` = 39380;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_durotar_the_wolf' WHERE `entry` = 39364;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_durotar_the_kodo' WHERE `entry` = 39365;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11209 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11209, 0, 0, 0, 9, 0, 25205, 0, 0, 0, 0, '', 'Shin Stonepillar - tell the fable only while The Wolf and The Kodo is in progress');

-- The kodos: invisible to everyone without 73919's detection (the rider gets it from the script), idle in their pairs
DELETE FROM `creature_template_addon` WHERE `entry` = 39365;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(39365, 0, 0, 0, 1, 0, '73919');
DELETE FROM `creature` WHERE `guid` BETWEEN 146975100 AND 146975103;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`,
 `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146975100, 39365, 1, 14, 14, 1, 1, '', 0, 0, 1227.58, -4732.05, 16.9167, 4.5204, 300, 0, 0, 1227, 0, 0),
(146975101, 39365, 1, 14, 14, 1, 1, '', 0, 0, 1227.3, -4738.68, 16.9896, 1.32645, 300, 0, 0, 1227, 0, 0),
(146975102, 39365, 1, 14, 4982, 1, 1, '', 0, 0, 1272.37, -4824.1, 17.7621, 5.77704, 300, 0, 0, 1227, 0, 0),
(146975103, 39365, 1, 14, 4982, 1, 1, '', 0, 0, 1278.48, -4826.69, 17.5388, 2.58309, 300, 0, 0, 1227, 0, 0);
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `id` = 39365;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (73919, 73851) AND `ScriptName` IN ('spell_durotar_wolf_and_kodos_invisibility', 'spell_durotar_wolf_dash');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73919, 'spell_durotar_wolf_and_kodos_invisibility'),
(73851, 'spell_durotar_wolf_dash');

-- The Wolf's lines, told by the script to the rider alone (Legion has no TextRange: the script sends them to the player only)
DELETE FROM `creature_text` WHERE `CreatureID` = 39364;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
 `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(39364, 0, 0, 'One day, The Wolf was very hungry, so he ran east to look for some food.', 41, 0, 100, 0, 0, 0, 39438, 0, 0, 0, 'The Wolf - opening (personal boss emote)'),
(39364, 1, 0, 'The Wolf ran and ran, looking for an easy meal.', 41, 0, 100, 0, 0, 0, 39444, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 2, 0, 'He was hungry for kodo meat.', 41, 0, 100, 0, 0, 0, 39445, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 3, 0, 'The Wolf was lazy, and didn''t want to work for his meal.', 41, 0, 100, 0, 0, 0, 39446, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 4, 0, 'The more he ran, the more his stomach growled.', 41, 0, 100, 0, 0, 0, 39447, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 5, 0, 'The Wolf did not care for raptor meat.', 41, 0, 100, 0, 0, 0, 39448, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 6, 0, 'The Wolf found scorpid meat to be too bitter.', 41, 0, 100, 0, 0, 0, 39449, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 7, 0, 'The Wolf had grown tired of eating boar meat.', 41, 0, 100, 0, 0, 0, 39450, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 8, 0, 'He scoured the sands of Durotar, hunting for his prey.', 41, 0, 100, 0, 0, 0, 39451, 0, 0, 0, 'The Wolf - Dash (personal boss emote)'),
(39364, 9, 0, 'He happened upon a pair of battling kodos.$bClever as he was, The Wolf decided to wait for one to defeat the other.', 41, 0, 100, 0, 0, 0, 39439, 0, 0, 0, 'The Wolf - a free pair of kodos reached (personal boss emote)'),
(39364, 10, 0, 'When the weaker Kodo died, The Wolf approached and tried to eat it.', 41, 0, 100, 0, 0, 0, 39440, 0, 0, 0, 'The Wolf - the weaker kodo falls (personal boss emote)'),
(39364, 11, 0, 'The remaining Kodo, angry at The Wolf''s impetuousness,$bswiftly killed The Wolf before he had a chance to eat.', 41, 0, 100, 0, 0, 0, 39441, 0, 0, 0, 'The Wolf - the wolf is killed (personal boss emote)'),
(39364, 12, 0, 'Another wolf is already watching these kodos. Find another pair, or wait.', 41, 0, 100, 0, 0, 0, 0, 0, 0, 0, 'The Wolf - at a pair another rider holds (ours, no broadcast text; personal boss emote)');

-- French (the Legion project's frFR rows): every line above has its BroadcastTextID, whose frFR text TalkToPlayer sends, except
-- group 12 (ours). Legion's frFR row for the scorpid line was keyed on UWOW's group 3; that line is group 6 now (group 3 is "The
-- Wolf was lazy..."), so the row moves with its line. Its group 0 row is the same line as before and stays.
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 39364 AND `GroupID` IN (3, 6, 12) AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`, `GroupID`, `ID`, `Locale`, `Text`) VALUES
(39364, 6, 0, 'frFR', 'Le Loup trouva la viande de scorpide trop amère.'),
(39364, 12, 0, 'frFR', 'Un autre loup observe déjà ces kodos. Trouvez-en une autre paire, ou attendez.');
