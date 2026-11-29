-- Echo Isles: Tiki Targets stand still and never hit back (The Basics: Hitting Things).
-- Legion's 38038 had unit_flags 0 and SmartAI with only an out-of-combat emote row, so a hit target fought back and chased the
-- player. Sourced: TDB 12.1.0 creature_template unit_flags 393216 (STUNNED | PACIFIED); TrinityCore master npc_durotar_tiki_target
-- keeps it passive (REACT_PASSIVE).
-- In Legion the template flags alone are not enough: PACIFIED stops the swings (Unit::AttackerStateUpdate), but UNIT_FLAG_STUNNED
-- never becomes UNIT_STATE_STUNNED, and SmartAI::AttackStart still chases. Rooted 1 in creature_template_movement sets
-- UNIT_STATE_ROOT at create (Creature.cpp, IsRooted -> SetControlled ROOT) and again on respawn (b57f2b74); a movement-data
-- root is not lifted by aura ends or scripts. Nothing roots, jumps or moves a tiki. (Ours: the mechanism; TC does it with
-- REACT_PASSIVE in C++.)
-- Combat release (as MoP 4739ec4b's intent: a target hit once and left alive must not hold the player in combat; a rooted
-- target never leaves its home, so the leash never evades it): every hit restarts timed action list 3803800, which evades
-- the target 5 s later (CALL_TIMED_ACTIONLIST overwrites a running list, SmartScript::SetScript9; timer type 1 = in combat
-- only). Evade drops the threat, so the player leaves combat; HomeMovementGenerator finishes at once for a rooted creature.
-- A target left for 5 s heals back to full; the Basics kill credit (by death) is unaffected. Ours (MoP and TC do it in C++).
-- Kept: Legion's SmartAI row (novices beside a target play their attack emote), its auras (71065 visual, 83470 Arcane Missiles
-- Trainer), flags_extra 66 and the kill credit by entry the Basics quests count.
UPDATE `creature_template` SET `unit_flags` = 393216 WHERE `entry` = 38038;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 38038;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(38038, 1, 0, 0, 1, 0, NULL);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38038 AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3803800 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38038, 0, 1, 0, '', 32, 0, 100, 0, 0, 2147483647, 0, 0, 0, 80, 3803800, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - On Damaged - Run Script (restarts the 5 s combat release)'),
(3803800, 9, 0, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Tiki Target - Script - 5 s without a hit - Evade');
