-- Durotar: Drowned Thunder Lizard (39464) discharges when a player comes within 8 yd (then not again for 15-25 s), not on a
-- blind 15-25 s timer. The user's choice (2026-12-06) after comparing with MoP (mop_world 39464 id 0: SMART_EVENT_OOC_LOS,
-- NoHostile 1, 8 yd, cooldown 15-25 s). Wiki: "discharges and stuns you if close". Legion's event 10 has the same parameters
-- (SmartScript.cpp SMART_EVENT_OOC_LOS); the lizard (faction 7) is not hostile to players, so NoHostile 1 is the one that fires.
-- Phase 1 only (lying, discharging), as before; the 150-health floor and players-only conditions on 73958 are unchanged.
-- Overwrites smart_scripts 39464 id 2 (event 1 UPDATE_OOC 15-25 s, same action).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39464 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `target_type`, `target_param1`, `target_param2`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39464, 0, 2, 0, 10, 1, 100, 0, 1, 8, 15000, 25000, 11, 73958, 0, 0, 1, 0, 0, 0, 0, 0, 0, 'Drowned Thunder Lizard - Player within 8 yd (out of combat) - Cast Lightning Discharge (players above 150 hp only; then 15-25 s cooldown)');
