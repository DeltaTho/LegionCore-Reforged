-- Gilneas, Duskhaven: the fork's smoke-tested scenes (#439, import 38c50133), adapted to Legion.
-- NEEDS the C++ of the same change: npc_krennan_aranas_pillory, spell_gilneas_forcecast_worgen_intro_completion,
-- npc_drowning_watchman, npc_stout_mountain_horse (ported from MoP zone_gilneas.cpp). spell_gen_launch is Legion's own.

-- 14375 Last Chance at Humanity (fork 2026_10_09_12): entering Duskhaven after Last Stand curses the player into the
-- pillory (68630: teleport, linked 68631 stun + invisibility, 69123 personal Krennan); Krennan's AI plays the four lines
-- and leaves when the curse goes; the 14375 reward 68639 removes the curse (script) and teleports to the release point.
-- Legion had none of it: no spell_area, and the C++ that cast 68630 (npc_lord_darius_crowley_c3::OnQuestComplete)
-- never runs (the core never calls CreatureScript::OnQuestComplete).
-- End status in the TC allowed-set convention: 14375 NONE|COMPLETE|INCOMPLETE (11). 68630 has no other spell_area row.
DELETE FROM `spell_area` WHERE `spell` = 68630 AND `area` = 4786;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(68630, 4786, 14222, 14375, 0, 0, 0, 0, 2, 1, 64, 11);
UPDATE `creature_template` SET `ScriptName` = 'npc_krennan_aranas_pillory' WHERE `entry` = 36331;
DELETE FROM `spell_script_names` WHERE `spell_id` = 68639 AND `ScriptName` = 'spell_gilneas_forcecast_worgen_intro_completion';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (68639, 'spell_gilneas_forcecast_worgen_intro_completion');
-- Legion's static Krennan 36331 and Godfrey 36330 at the pillory (mask 0x400) double the personal summons; the sniff
-- (TDB 4.4.2 / 12.1.0) has no static copy of either. King Genn 36332 (guid 148973) stays: he is the quest giver.
-- 69123 (summon Krennan, triggered by the curse) targets DEST_NEARBY_ENTRY with no range, condition or position, and
-- Legion's fallback (Spell.cpp:703-744) finds no destination, so the summon failed: it now lands on the spot of Legion's
-- old static Krennan 148791 (removed below), 2.8 yd from where he waits.
DELETE FROM `spell_target_position` WHERE `id` = 69123;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(69123, 654, -1819.15, 2291.99, 42.177, 2.23092);
DELETE FROM `creature` WHERE `guid` = 148791 AND `id` = 36331;
DELETE FROM `creature` WHERE `guid` = 148793 AND `id` = 36330;
-- King Genn at the pillory (Legion guid 148973, the 14375 giver) detects the cursed player's invisibility (fork
-- 2026_10_29_999, gate G1): 68631 makes the player invisible (type 9, 100) and an invisible player sees only units that
-- detect type 9 (WorldObject::CanDetectInvisibilityOf); 60922 = detect type 9, 100. Without it the player cannot see,
-- take or hand in the quest. Legion has no creature_addon for 148973 and no template addon for 36332.
DELETE FROM `creature_addon` WHERE `guid` = 148973;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(148973, 0, 0, 0, 1, 0, '60922');

-- 14382 Two By Sea (fork 2026_10_04_30, TCPP npc_gilneas_forsaken_catapult): kill the machinist, board the catapult,
-- Launch 68659 throws the rider onto the ships. Legion has the Forsaken Machinist accessory (seat 2) and unit_flags 16384.
-- * Action bar: Legion builds a vehicle's bar from creature_template.spell1-8 (m_templateSpells), not from
--   creature_template_spell (Legion's 36283 rows there: 66251, 68659, the creature's own cast list): spell1 was 0, the bar
--   empty. spell1 = 68659 (TDB 4.4.2 creature_template_spell index 0).
-- * 68659 -> spell_gen_launch, Legion's own class for this spell shape (bound to IoC 66218; effect 1 FORCE_CAST on
--   TARGET_UNIT_PASSENGER_0 = seat 0, the player's).
-- * 36283 -> npc_forsaken_catapult_duskhaven: unselectable while its machinist sits in it, friendly (35) once he is gone,
--   despawns 9 s after the player leaves (TCPP). The template keeps the sniffed faction 1735.
UPDATE `creature_template` SET `spell1` = 68659, `ScriptName` = 'npc_forsaken_catapult_duskhaven' WHERE `entry` = 36283;
DELETE FROM `spell_script_names` WHERE `spell_id` = 68659 AND `ScriptName` = 'spell_gen_launch';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (68659, 'spell_gen_launch');
-- The six static machinists stand on the catapults' spots (two on one spot) and double the accessory.
DELETE FROM `creature` WHERE `id` = 36292 AND `guid` IN (149158, 149175, 149177, 149180, 149181, 149200);

-- Gate G3, doubled accessory riders (as the fork's 9648ddfb 2026_10_29_1007: a DB spawn of the accessory's entry on the
-- vehicle, same phase, nothing referencing it, and no rider spawned there by TDB 4.4.2 / 12.1.0):
-- * Slowing the Inevitable (24920): seven static Forsaken Invaders 38363 stand 3.05 yd from seven Forsaken Catapults
--   38287 (all 0x80000) whose seat-0 accessory is 38363.
DELETE FROM `creature` WHERE `id` = 38363 AND `guid` IN (148268, 148308, 148309, 148329, 148338, 148339, 148356);
-- * Greymane Manor stagecoach (Exodus 24438, moved to 0x4000 in 87): the Stagecoach Harness 38755 148584 (vehicle 970)
--   spawns two Stagecoach Horses 43338 (seats 0/1) and a Stagecoach Carriage 44928 (seat 2) as accessories on the spots of
--   the static carriage 148523 (0.01 yd) and horses 148526 / 149389 (3.6 yd). The static carriage is the clickable one
--   Legion's Exodus ride uses (spellclick 72767 + SmartAI teleport to Liam), so the harness goes and the statics stay.
DELETE FROM `creature` WHERE `id` = 38755 AND `guid` = 148584;

-- 14395 Gasping for Breath (fork 2026_10_04_36 item 2): click a drowning watchman, he rides you, credit on the shore.
-- Replaces UWOW's shortcut (quest_start_scripts 14395: credit + QUEST_EXPLORED, which completed the quest on accept)
-- and the watchman's SmartAI row that never loaded (AIName '').
-- npcflag 1 (gossip, would open an empty gossip window) -> 16777216 (spellclick only; TDB has 0 and relies on the
-- spellclick row's add_npc_flag; the AI also sets the flag on reset).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_drowning_watchman', `npcflag` = 16777216 WHERE `entry` = 36440;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36440 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `quest_start_scripts` WHERE `id` = 14395;
UPDATE `quest_template` SET `StartScript` = 0 WHERE `ID` = 14395;
UPDATE `quest_template_addon` SET `SpecialFlags` = 0 WHERE `ID` = 14395;

-- 14465 To Greymane Manor (fork 2026_10_04_42, the 14465 part; the 24677 part is C1's): Gwen summons a Stout Mountain
-- Horse (72772, SummonProperties 161 = vehicle) that carries the player to Greymane Manor along path 38765 (MoP waypoints).
-- Legion's 38765 had VehicleId 0, which drops a vehicle summon (port-traps 5); 542 is the 7.3.5 Vehicle with seat 6366.
UPDATE `creature_template` SET `VehicleId` = 542, `AIName` = '', `ScriptName` = 'npc_stout_mountain_horse' WHERE `entry` = 38765;
DELETE FROM `waypoints` WHERE `entry` = 38765;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `point_comment`) VALUES
(38765, 1, -1870.36, 2282.73, 42.32, 'Stout Mountain Horse - 14465'),
(38765, 2, -1852.05, 2302.51, 41.83, ''),
(38765, 3, -1829.29, 2323.74, 37.55, 'gate 1'),
(38765, 4, -1818.32, 2332.8, 36.37, ''),
(38765, 5, -1801.58, 2344.71, 35.77, ''),
(38765, 6, -1792.48, 2352.44, 36.52, ''),
(38765, 7, -1787.74, 2359.6, 38, ''),
(38765, 8, -1781.81, 2383.18, 43.27, ''),
(38765, 9, -1777.55, 2423.56, 55.68, ''),
(38765, 10, -1770.01, 2447.47, 62.25, ''),
(38765, 11, -1754.47, 2464.13, 69.36, ''),
(38765, 12, -1710.82, 2466.15, 82.81, ''),
(38765, 13, -1691.46, 2493.66, 95.2, 'gate 2'),
(38765, 14, -1682.62, 2507.22, 97.79, ''),
(38765, 15, -1669.61, 2519.56, 97.89, 'Greymane Manor');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36452;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36452 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36452, 0, 0, 0, '', 19, 0, 100, 0, 14465, 0, 0, 0, 0, 85, 72772, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Gwen Armstead - On Quest Accept To Greymane Manor - Invoker Cast Summon Stout Mountain Horse');
