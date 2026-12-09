-- Azshara: 14155 Arborcide, the Talrendis Ancient 35198 stands friendly until a shredder cuts him with Buzzsaw, then turns,
-- yells and fights rooted on his spot; his Victory Aura credits the other players on the quest; he is back a minute after he
-- falls. MoP: (2026_12_14_26), (spell script), 29027623 (2026_12_17_94), final state; the SmartAI parts MoP
-- could not express in Legion (event phase kept through resets, SET_CORPSE_DELAY) are C++ (npc_azshara_talrendis_ancient,
-- spell_azshara_victory_aura, zone_azshara.cpp). Buzzsaw reaches him through 2026_12_29_02's source-13 rows on 66811.
--
-- Legion before this file (verified 2026-12-09): faction 14 (hostile from the start, killed at range with grenades), npcflag 2,
-- unit_flags 4; on aggro he said text group 0, his Alliance greeting (BroadcastText 35480, his gossip line); nothing cast
-- 66993; spawn 98125 respawned after 120 s plus the 120 s corpse of an open-world elite.
-- What the player sees now: a friendly Ancient (gossip flag, as TDB 12.1); Buzzsaw (key 1) under him makes him yell "Keep your
-- machines away from me, $r! You'll be cleansed from this land like the weeds you are!" (once per spawn life) and fight:
-- Boulder at 5-30 yd, Entangling Roots, Smash, the howls at 70 % and 40 % (rows 1-5, kept). He does not leave his spot. A lost
-- or left fight makes him friendly again. When he dies, every player within 100 yd with Arborcide unfinished is credited,
-- with no hour-long buff; he lies 30 s and stands again 30 s later.
-- Sourced: Wowhead 2010-11-26 [+83], 2011-01-15 [+9] and reply, 2010-12-17 reply ("he can't move"), 2010-11-27 [+9]; the
-- wiki; TDB 12.1 template (faction 35, npcflag 1, unit_flags 64, rows 1-5); BroadcastText 35481 (frFR in
-- broadcast_text_locale); DB2 66993. Ours: turning on the first cut, the once-per-life yell, the root, the 30 + 30 s.

-- Legion rows overwritten: creature_template 35198 faction 14 -> 35, npcflag 2 -> 1, unit_flags 4 -> 64 (TDB 12.1), ScriptName
-- '' -> npc_azshara_talrendis_ancient (derived from SmartAI: rows 1-5 keep running; his hostile faction is the script's).
UPDATE `creature_template` SET `faction` = 35, `npcflag` = 1, `unit_flags` = 64, `ScriptName` = 'npc_azshara_talrendis_ancient' WHERE `entry` = 35198;

-- He does not leave his spot (no row in Legion).
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 35198;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(35198, 1, 0, 0, 1, 0, NULL);

-- Legion rows removed: smart_scripts 35198 id 0 (On Aggro - Say Line 0, the greeting); creature_text 35198 group 0 (the
-- greeting 'Why, what brings you all the way over here, young $r? ...', no BroadcastTextID) and its frFR copy in
-- creature_text_locale. Group 1 (the howl 35470) stays. The yell is said by the script.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35198 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 35198 AND `GroupID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 35198 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
    `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35198, 0, 0, 'Keep your machines away from me, $r! You''ll be cleansed from this land like the weeds you are!', 14, 0, 100, 0, 0, 0,
    35481, 0, 0, 0, 'Talrendis Ancient - on the first Buzzsaw cut (once per spawn life)');

-- 66993 Quest Phase - Victory Aura: only players with Arborcide unfinished, no aura left behind.
DELETE FROM `spell_script_names` WHERE `spell_id` = 66993 AND `ScriptName` = 'spell_azshara_victory_aura';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (66993, 'spell_azshara_victory_aura');

-- Legion row overwritten: creature 98125 spawntimesecs 120 -> 30 (the script sets a 30 s corpse).
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `guid` = 98125 AND `id` = 35198;
