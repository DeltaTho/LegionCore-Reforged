-- Durotar (14) + Valley of Trials (6451) + Echo Isles (6453): the 11 dormant SmartAI templates of
-- internal notes zone-14.md, decided one by one (report: internal notes ported-zones-kalimdor.md).
-- Fault: creature_template.AIName '' (no ScriptName), so the source-0 smart_scripts rows never run (CreatureAISelector.cpp
-- selectAI). Meanwhile AggressorAI casts the creature_template_spell list on its cooldown timer at any health; SmartAI
-- ignores that list. No guid rows on any spawn of these entries.
--
-- ENABLE (Legion rows = TDB 12.1 rows, spells in 7.3.5 as named; MoP mop_world the same unless noted):
--   3098  Mottled Boar               IC 2-4.5 s, every 12-15 s: Angry Snort 79581 on the victim (VoT, 42 spawns).
--   3102  Felstalker                 at 0-40 % health, every 18-24 s: Drain Life 79616 on the victim (VoT, 15).
--   3107  Mature Surf Crawler        IC 4-5 s, every 17-22 s: Bubblebeam 78744 on the victim (Durotar 31, Echo Isles 7).
--                                    MoP's extra 15 % Flee For Assist row is MoP-only (in no TDB), not added.
--   39603 Swollen Voidwalker         IC 4-8 s, every 19-25 s: Unbound Darkness 80132 on the victim (Durotar 9).
--   39215 Captured Northwatch Scout  IC 2-4.5 s, every 12-20 s: Fisticuffs 75356 (VoT 4; immune to players and NPCs
--                                    here, so it never fights). TDB's data-set 1 1 attack rows have no sender in Legion.
--   38326 Darkspear Shaman           Legion's 11-row caster set (same as the live 38301 Spitescale Siren next to them):
--                                    on aggro stand and Lightning Bolt 73212 every 3.4-4.7 s within 40 yd, walk in when
--                                    out of range or under 15 % mana, Chain Heal 72014 on self at 40 % health (Echo Isles 10,
--                                    fighting the Spitescale naga). MoP: bolt + heal + OOC attack 38300; TDB 12.1: bolt.
-- FIX + ENABLE:
--   49998 Gusini                     Legion's only row (id 16, on spawn: Summon Imp 44163 -> 24656 Fizzle, a pet-category
--                                    guardian) is in neither TDB 12.1 nor MoP; replaced by TDB 12.1's row: out of combat
--                                    every 3-5 s, random emote talk (1) / exclamation (5). Removes Legion row 49998/0/16.
-- LEAVE (not changed here):
--   3172  Dhugru Gorelust, 42618 Voldreka, 45138 Unjari Feltongue: only the same Summon Imp on spawn row, in neither TDB
--         12.1 nor MoP (TDB AIName '' for 3172; 42618 is TDB's C++ npc_voldreka; 45138's TDB row is Shadow Channelling,
--         which Legion's creature_template_addon aura 45104 already gives). Player sees them as now: no imp.
--   122067 Silgryn: one orphan LINK row (id 4, no parent: it can never fire); TDB AIName ''. Nothing to enable.
-- Guarded (AIName '' AND ScriptName ''); the row fix is DELETE + INSERT. Replay safe.

DELETE FROM `smart_scripts` WHERE `entryorguid` = 49998 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
  `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
  `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
  `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`,
  `target_o`, `comment`) VALUES
(49998, 0, 0, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 5000, 0, 10, 1, 5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
 'Gusini - Out of Combat - Play Random Emote (1, 5)');

UPDATE `creature_template` SET `AIName` = 'SmartAI'
WHERE `entry` IN (3098, 3102, 3107, 38326, 39215, 39603, 49998)
  AND `AIName` = '' AND `ScriptName` = '';
