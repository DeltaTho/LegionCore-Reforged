-- Burning Steppes: the Worgsaw cuts only a dead Giant Ember Worg, and the carcass is gone after the cut.
--
-- What was wrong in Legion: Worgsaw 89776 (A Heap of Delicious Worg 28313 / 28445; effect 0 SCRIPT_EFFECT on TARGET_UNIT_TARGET_ANY,
-- effect 1 creates 3-5 Worg Cutlets on the caster) had no condition and the worg no reaction: it could be used on a living worg or
-- on any creature, and one carcass gave cutlets for ever (40 needed).
-- What the player sees now: the saw works only on a dead Giant Ember Worg 9697 (anything else: an invalid-target error); the
-- carcass disappears at the cut, so loot it first.
-- Sourced: Wowhead comments on 28313 [+4] x2 ("loot the worg first: cutting despawns the corpse"; MoP research evidence
--   quest_28313.md); comment 2012-04-11 [+2] "3-5 cutlets per worg"; mop_world conditions 17/89776 and 9697's SmartAI.
-- Legion translation: MoP's third condition (101 SAI_PHASE, "not in phase 1") does not exist in Legion; the despawn on the hit
--   does the same (no second cut on one carcass). Conditions source 17 are checked in Spell::CheckCast with target 1 = the
--   explicit target (Spell.cpp ~6895).
-- Scope G: 9697 has AIName SmartAI and no rows in Legion, so it casts neither Rend 13443 nor Furious Howl 3149 (its
--   creature_template_spell list is ignored by SmartAI); TDB 12.1 has those two rows (ids 0, 1). This file uses id 10 only.
-- Legion-only finding (no MoP commit for it in the ledger).
-- Legion rows removed or overwritten: none (no conditions for 89776, no smart_scripts for 9697; AIName is already SmartAI).
-- Idempotent: DELETE + INSERT.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 89776;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 89776, 0, 0, 31, 1, 3, 9697, 0, 0, 0, '', 'Worgsaw - target must be a Giant Ember Worg'),
(17, 0, 89776, 0, 0, 36, 1, 0, 0, 0, 1, 0, '', 'Worgsaw - target must be dead');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 9697 AND `source_type` = 0 AND `id` = 10;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(9697, 0, 10, 0, '', 8, 0, 100, 0, 89776, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Giant Ember Worg - On Spellhit Worgsaw - Despawn (one cut per carcass)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 9697 AND `ScriptName` = '';
