-- Azshara, quest 14226 Trouble Under Foot. Adapted from MoP (2026_12_14_75); Legion keeps its own (UWOW)
-- SmartAI chain "demon hit by Polymorph Insect 67794 -> demon despawns, a Polymorphed Cockroach 35628 stands there".
-- The assistant's C++ (npc_azshara_arcane_assistant, spell_azshara_forcecast_arcane_assistant in zone_azshara.cpp) is
-- event brief E1 of internal notes A4-*.md; statements marked [E1] name those scripts.

-- 1. Return to Camp 68945 (7.3.5: effect 252 TELEPORT_L, master -> DEST_DB) had no destination: the button did nothing.
--    Ours (as on MoP): the camp platform beside the Image of Archmage Xylem.
DELETE FROM `spell_target_position` WHERE `id` = 68945;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(68945, 1, 4609.9, -5970.9, 155.321, 5.5);

-- 2. Image of Archmage Xylem 35187: a lost assistant comes back by talking to the Image again (Wowhead 2013-01-18,
--    2010-12-02). Legion gave one on accept only (id 0: the player casts 67842). Now the Image casts 67843 Forcecast
--    Summon Personal Arcane Assistant on accept (id 11) and on every hello while 14226 is in the log (id 10). The
--    forced 67842 is fully triggered and carries DISMISS_PET, so nothing in Spell::CheckCast stops a second assistant:
--    the 67843 script does (a live one within 100 yd: no cast; a dead or left-behind one is unsummoned first). Legion's id 0 is removed only if it is still the 14226 row: MoP keeps id 0 for 14413 (another scope).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35187 AND `source_type` = 0 AND ((`id` = 0 AND `action_type` = 85 AND `action_param1` = 67842) OR `id` IN (10, 11));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35187, 0, 10, 0, '', 64, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67843, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Image of Archmage Xylem - On Gossip Hello (14226 in the log) - Cast Forcecast Summon Personal Arcane Assistant on Invoker'),
(35187, 0, 11, 0, '', 19, 0, 100, 0, 14226, 0, 0, 0, 0, 11, 67843, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Image of Archmage Xylem - On Quest Trouble Under Foot Accepted - Cast Forcecast Summon Personal Arcane Assistant on Invoker');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 35187 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 35187, 0, 0, 9,  0, 14226, 0, 0, 0, 0, '', 'Image of Archmage Xylem id 10 - invoker has Trouble Under Foot in the log'),
(22, 11, 35187, 0, 1, 28, 0, 14226, 0, 0, 0, 0, '', 'Image of Archmage Xylem id 10 - invoker has Trouble Under Foot complete');

-- 3. [E1] Personal Arcane Assistant 35178 and the hand-out spell get their scripts (passive, leash, gone with the quest).
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_arcane_assistant' WHERE `entry` = 35178;
DELETE FROM `spell_script_names` WHERE `spell_id` = 67843;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(67843, 'spell_azshara_forcecast_arcane_assistant');

-- 4. Legashi demons 6200 / 6201 / 6202. Legion's rows id 0 (hit by 67794 -> despawn) and id 1 (linked: summon 35628)
--    stay. The cockroach was summoned to stay for ever (type 8, manual despawn): now gone after 60 s alive, its corpse
--    kept until it decays (type 1 TIMED_OR_DEAD_DESPAWN, 60000 ms; type 2 would unsummon it at death, before the kill
--    credit KillRewarder gives 50 ms later; 60 s is the duration of 67822 Summon Cockroach, the spell the three demons carry in
--    creature_template_spell).
UPDATE `smart_scripts` SET `action_param2` = 1, `action_param3` = 60000 WHERE `entryorguid` IN (6200, 6201, 6202) AND `source_type` = 0 AND `id` = 1 AND `action_type` = 12 AND `action_param1` = 35628;
--    The two rows were all the demons ran: no casts in a fight. Added after them, the spells of Legion's own
--    creature_template_spell rows with MoP's timers (MoP 2026_10_29_987 abilities; 6202's Hellfire 77428 is not in
--    Legion's list and is left out).
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (6200, 6201, 6202) AND `source_type` = 0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(6200, 0, 2, 0, '', 0, 0, 100, 0, 2000, 2500, 50000, 55000, 0, 11, 80966, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Legashi Satyr - In Combat - Cast Curse of the Legashi'),
(6201, 0, 2, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 32720, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Legashi Rogue - On Aggro - Cast Sprint (No Repeat)'),
(6201, 0, 3, 0, '', 0, 0, 100, 0, 2000, 3500, 12000, 14500, 0, 11, 14873, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Legashi Rogue - In Combat - Cast Sinister Strike'),
(6202, 0, 2, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 9613, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Legashi Hellcaller - In Combat - Cast Shadow Bolt');

-- 5. Polymorphed Cockroach 35628: faction 188 as TDB 12.1 and 4.4.2 (Legion 14, hostile to both teams), and it no
--    longer runs at the nearest player (UWOW row: on summon, attack start): the sources have the player re-target the
--    roach and hit it (Wowhead 2011-02-05). It keeps SmartAI (a summon without AIName gets AnyPetAI) and stands passive.
UPDATE `creature_template` SET `faction` = 188 WHERE `entry` = 35628;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35628 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35628, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Polymorphed Cockroach - On Just Summoned - Set React State Passive');
