-- Echo Isles (Proving Pit): the Captive Spitescale Scout says one of its four lines when the jailor lets it out.
-- Sourced: warcraft.wiki.gg Captive Spitescale Scout "Quotes"; broadcast_text 39089-39092 hold exactly them.
-- Legion had no script on 38142 (no AIName, no ScriptName) and only one line, as group 3 timer chatter. The jailor's SmartAI
-- (39062 id 3) summons the scout; the scout now speaks on that summon. Legion's group 3 row is kept. SmartAI replaces the
-- generic AI (AnyPetAI for the summoned scout, a TempSummon; AggressorAI for the two caged spawns): the scout still attacks
-- and melees (SmartAI::MoveInLineOfSight / AttackStart). Frost Shock as TrinityCore master npc_captive_spitescale_scout: one
-- cast at the victim 2-4 s after engaging (UPDATE_IC timers only run in combat; NOT_REPEATABLE, cleared on reset). Before,
-- the summoned scout never cast its creature_template_spell 15089 (AnyPetAI casts only for pet_stats casters).
-- If scope H later rebuilds the Proving Pit from TC master, that rebuild keeps this group 0 (hand-off H-1).
DELETE FROM `creature_text` WHERE `CreatureID` = 38142 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38142, 0, 0, 'I sshal ssslaughter you, Darksspear runt!', 12, 0, 100, 0, 0, 0, 39089, 0, 0, 0, 'Captive Spitescale Scout - leaves the cage'),
(38142, 0, 1, 'The Sssea Witch will kill you all.', 12, 0, 100, 0, 0, 0, 39090, 0, 0, 0, 'Captive Spitescale Scout - leaves the cage'),
(38142, 0, 2, 'They sssend you to your death, youngling.', 12, 0, 100, 0, 0, 0, 39091, 0, 0, 0, 'Captive Spitescale Scout - leaves the cage'),
(38142, 0, 3, 'I sshal tasste your blood, landling.', 12, 0, 100, 0, 0, 0, 39092, 0, 0, 0, 'Captive Spitescale Scout - leaves the cage');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38142 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38142 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38142, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - On Just Summoned - Say Line 0'),
(38142, 0, 1, 0, '', 0, 0, 100, 1, 2000, 4000, 0, 0, 0, 11, 15089, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Captive Spitescale Scout - In Combat 2-4 s - Cast Frost Shock on Victim (once)');
