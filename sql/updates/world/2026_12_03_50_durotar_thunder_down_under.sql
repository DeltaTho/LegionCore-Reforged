-- Durotar, Thunder Ridge lake: Thunder Down Under (25236).
-- Legion already has the right click: npc_spellclick_spells 39464 -> 73945 Attach Tether (1 s cast; SUMMON Hulking Orcish Laborer
-- 39465 at DEST_NEARBY_ENTRY; KILL_CREDIT2 39464 on the caster) and the lizard despawns 5 s after a click (UWOW SmartAI 39464 id 1).
-- Kept as they are. What Legion lacked:
--  - the click had no condition: anyone could click at any time (only the quest's own credit is gated by the quest);
--  - the summon had no target condition: DEST_NEARBY_ENTRY falls back to whatever is nearest (Spell.cpp
--    SelectImplicitNearbyTargets, emergency case); it is now the lizard, as the spell means;
--  - the laborer did nothing (no AI): he now puts his rope (73951 Lift Drowned Thunder Lizard - Effect) on the lizard and goes;
--  - the dead lizards never discharged on their own (UWOW's only cast is in combat, which a friendly carcass never enters).
-- Sourced: comments 2011-08-09 [+8] (cast bar, "the rope is attached"), npc 39465 [+11] (the laborer pulls the lizard out and it
-- despawns), 2010-12-17 [+4] and the wiki notes (they periodically discharge and stun you if close, about 100 nature damage);
-- DBC/DB2 7.3.5 73945, 73951, 73958 (unchanged from 5.4.8, spell_diff).
-- Ours (as MoP's 2026_11_27_77, adapted): the ambient trigger (an out-of-combat self-cast every 15-25 s per lizard; MoP used line
-- of sight, which never reaches a Legion lizard: its Permanent Feign Death 58951 makes it passive, and Legion calls
-- MoveInLineOfSight only for aggressive creatures, GridNotifiers.cpp:31-34), the discharge
-- hitting players only and only above 150 health (100 flat damage: it can never kill), the laborer's 9 s. Not ported: MoP's
-- spell script that moves the laborer to the nearest shore and floats the carcass up (ours on MoP; the DB2 puts him at the lizard).
-- Ported-From: MoP 5.4.8 6e442691.

-- The click only while the quest is in progress (CONDITION_QUESTTAKEN 9 = incomplete); the summon at the clicked lizard
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 39464 AND `SourceEntry` = 73945;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (73945, 73958);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 39464 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 39464, 73945, 0, 0, 9, 0, 25236, 0, 0, 0, 0, '', 'Drowned Thunder Lizard - Attach Tether only while Thunder Down Under is in progress'),
(13, 1, 73945, 0, 0, 31, 0, 3, 39464, 0, 0, 0, '', 'Attach Tether - the laborer appears at the Drowned Thunder Lizard'),
(13, 3, 73958, 0, 0, 32, 0, 16, 0, 0, 0, 0, '', 'Lightning Discharge - players only'),
(13, 3, 73958, 0, 0, 37, 0, 150, 1, 0, 0, 0, '', 'Lightning Discharge - only players above 150 health (never kills; ours)');

-- The lizard: discharges every 15-25 s (its spell's target conditions: players within 8 yd above 150 hp); once clicked (tethered), no more. UWOW's ids 0 (in-combat cast) and 1
-- (despawn 5 s after a click) are kept.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (39464, 39465);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 39464 AND `id` BETWEEN 2 AND 5;
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 39465 AND `id` BETWEEN 0 AND 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39464, 0, 2, 0, '', 1, 1, 100, 0, 15000, 25000, 15000, 25000, 0, 11, 73958, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Drowned Thunder Lizard - Out of Combat every 15-25 s - Cast Lightning Discharge (8 yd, players above 150 hp only; wiki: periodically discharges; ours: timer)'),
(39464, 0, 3, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Drowned Thunder Lizard - On Reset (spawn, respawn) - Phase 1 (lying, discharging)'),
(39464, 0, 4, 5, '', 73, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Drowned Thunder Lizard - On Spellclick (tethered) - Phase 2 (no more discharges)'),
(39464, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Drowned Thunder Lizard - Linked - Interrupt its discharge'),
(39465, 0, 0, 1, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Hulking Orcish Laborer - Just Summoned (Attach Tether) - React passive'),
(39465, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73951, 2, 0, 0, 0, 0, 19, 39464, 10, 0, 0, 0, 0, 0, 0, 'Hulking Orcish Laborer - Linked - Cast Lift Drowned Thunder Lizard - Effect (the rope) on the nearest lizard'),
(39465, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 9000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Hulking Orcish Laborer - Linked - Despawn after 9 s (ours)');
