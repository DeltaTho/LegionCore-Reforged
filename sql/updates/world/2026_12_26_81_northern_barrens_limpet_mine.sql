-- Northern Barrens, Love it or Limpet (14038): the Limpet Mine counts down and explodes at the Theramore ship's hull.
-- What the player sees: after planting the mine on the Thinnest Part of the Hull (the credit comes at once, as before), a
-- Limpet Mine ("Swim Away!") appears at the hull and the planter alone gets "Limpet Mine Planted! Detonation in:"
-- "...5..." ... "...1..." in the middle of the screen, one a second; then it explodes (Explosion 66168, 200-300 damage to
-- everything within its radius) and is gone. Swim away or take the hit.
-- Sourced: Plant Limpet Mine 66165 (7.3.5 SpellEffect: effect 0 SEND_EVENT 21873, effect 1 KILL_CREDIT2 34764 on the caster),
-- NPC 34767 "Limpet Mine" / "Swim Away!", BT 35042-35047 (the countdown; the wiki shows them as boss emotes), 66168, unit_flags
-- 768 on 34767 (both TDBs), Wowhead comments 2010-12-16 [+9] ("swim away"), 2011-07-18 [+6], 2013-05-10 [+10].
-- Ours (as MoP's 2026_11_29_42): the spot (MoP's static copy's sniffed position, 5 yd from the hull object), 1 s per step, the
-- 9 s backstop despawn, faction 14 and passive on summon so the blast's area effect counts players as targets, the countdown
-- as a raid boss whisper (seen by the planter only; two planters get two mines and each sees his own countdown).
-- Legion had no event 21873 rows, no 34767 spawn and no AI on 34767: removes or overwrites no Legion row but 34767's AIName
-- ('' -> SmartAI) and unit_flags (0 -> 768).

DELETE FROM `event_scripts` WHERE `id` = 21873;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(21873, 0, 10, 34767, 9000, 0, -1457.18, -3970.81, -4.50941, 0);

UPDATE `creature_template` SET `AIName` = 'SmartAI', `unit_flags` = 768 WHERE `entry` = 34767;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34767 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3476700 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34767, 0, 0, 1, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 2, 14, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - Just summoned - Faction 14 (the blast counts the players round it)'),
(34767, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - Linked - Passive'),
(34767, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3476700, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - Linked - Run Script (countdown and blast)'),
(3476700, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Talk 0 (Planted! Detonation in:) to the planter'),
(3476700, 9, 1, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Talk 1 (...5...)'),
(3476700, 9, 2, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Talk 2 (...4...)'),
(3476700, 9, 3, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Talk 3 (...3...)'),
(3476700, 9, 4, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Talk 4 (...2...)'),
(3476700, 9, 5, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Talk 5 (...1...)'),
(3476700, 9, 6, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 11, 66168, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Cast Explosion'),
(3476700, 9, 7, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Limpet Mine - On Script - Despawn in 1 s');

DELETE FROM `creature_text` WHERE `CreatureID` = 34767 AND `GroupID` BETWEEN 0 AND 5;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34767, 0, 0, 'Limpet Mine Planted! Detonation in:', 42, 0, 100, 0, 0, 0, 35042, 0, 0, 0, 'Limpet Mine - to the planter (Love it or Limpet)'),
(34767, 1, 0, '...5...', 42, 0, 100, 0, 0, 0, 35043, 0, 0, 0, 'Limpet Mine - to the planter (Love it or Limpet)'),
(34767, 2, 0, '...4...', 42, 0, 100, 0, 0, 0, 35044, 0, 0, 0, 'Limpet Mine - to the planter (Love it or Limpet)'),
(34767, 3, 0, '...3...', 42, 0, 100, 0, 0, 0, 35045, 0, 0, 0, 'Limpet Mine - to the planter (Love it or Limpet)'),
(34767, 4, 0, '...2...', 42, 0, 100, 0, 0, 0, 35046, 0, 0, 0, 'Limpet Mine - to the planter (Love it or Limpet)'),
(34767, 5, 0, '...1...', 42, 0, 100, 0, 0, 0, 35047, 0, 0, 0, 'Limpet Mine - to the planter (Love it or Limpet)');
