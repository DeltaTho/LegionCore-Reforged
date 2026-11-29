-- Echo Isles, Saving the Young: the Bloodtalon Whistle rescues the Lost Bloodtalon Hatchlings again. A whistled hatchling
-- gives credit, follows the player for 80 s and sometimes emotes at him ("%s yips in appreciation." ...).
-- Rows as TDB except id 0's repeat guard: NOT_REPEATABLE (cleared on respawn, SmartAI::JustRespawned -> Reset), as MoP, where
-- the TDB uses an 80 s cooldown; both give one credit per hatchling life. The follow has no end entry as in the TDB: with
-- an end entry, Legion's arrival code credits the player again (RewardPlayerAndGroupAtEvent(0) -> KilledMonsterCredit falls
-- back to the hatchling's own entry, which the quest counts).
-- Legion had UWOW's own version: the hatchlings were quest-giver/gossip NPCs (npcflag 3) that gave credit on a click and
-- vanished, and the whistle (the quest's StartItem 52283 -> 70874) did nothing. Replaced, with reasons:
--  * smart_scripts 39157 ids 0-1 (gossip hello -> credit, despawn): neither TDB has them; both TDBs and MoP credit on the
--    whistle's spell hit. 70874 (7.3.5: DUMMY, dest caster + unit dest area entry, 15 yd, AreaGroup 2528 = the isles) has no
--    target condition, so every unit within 15 yd is hit and only the hatchlings react.
--  * creature_template 39157 npcflag 3 -> 0 (TDB 12.1.0 npcflag 0): without the click rows the menu would be empty.
--  * creature_text 39157 groups 0-1 (two of the seven emotes, German Text column): replaced by the TDB's group 0 ids 0-6
--    (broadcast 37760-37766, type 16); the client shows the broadcast text in its own locale.
-- Sourced: TDB 4.4.2 / 12.1.0 smart_scripts 39157 ids 0-3 and creature_text 39157; warcraft.wiki.gg Saving the Young notes;
-- Wowhead 24623 2010-11-24 ("cute emotes even if you're not on the quest").
UPDATE `creature_template` SET `npcflag` = 0, `AIName` = 'SmartAI' WHERE `entry` = 39157 AND `ScriptName` = '';
DELETE FROM `creature_text` WHERE `CreatureID` = 39157;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(39157, 0, 0, '%s yips in appreciation.', 16, 0, 100, 0, 0, 0, 37760, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player'),
(39157, 0, 1, '%s bounces up and down.', 16, 0, 100, 0, 0, 0, 37761, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player'),
(39157, 0, 2, '%s lets out a little screech.', 16, 0, 100, 0, 0, 0, 37762, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player'),
(39157, 0, 3, '%s waves its horn at you.', 16, 0, 100, 0, 0, 0, 37763, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player'),
(39157, 0, 4, '%s skips after you.', 16, 0, 100, 0, 0, 0, 37764, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player'),
(39157, 0, 5, '%s almost falls on his face in excitement.', 16, 0, 100, 0, 0, 0, 37765, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player'),
(39157, 0, 6, '%s taps his little claws on the ground as he runs to you.', 16, 0, 100, 0, 0, 0, 37766, 0, 0, 0, 'Lost Bloodtalon Hatchling to Player');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39157 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39157, 0, 0, 1, '', 8, 0, 100, 1, 70874, 0, 0, 0, 0, 33, 39157, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lost Bloodtalon Hatchling - On Spellhit Bloodtalon Whistle - Kill Credit'),
(39157, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 29, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lost Bloodtalon Hatchling - Linked - Follow Invoker'),
(39157, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 80000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lost Bloodtalon Hatchling - Linked - Despawn In 80 s'),
(39157, 0, 3, 0, '', 8, 0, 30, 0, 70874, 0, 80000, 80000, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Lost Bloodtalon Hatchling - On Spellhit Bloodtalon Whistle - Say Line 0 to Invoker');
