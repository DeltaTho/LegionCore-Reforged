-- The Lost Isles (25251 Final Confrontation -> 25265 Victory!): Sassy puts the player out of the uniform at the
-- hand-in and rockets him to Thrall on the docks when he takes Victory! (MoP, adapted).
-- Sourced: 25265's text "Thrall is going to want to speak with you first. I'll rocket you over there."; DBC/DB2 74028
-- "Rockin' Powder Infused Rocket Boots" (JUMP_DEST to spell_target_position 648 2355.3 2483.69 11.17, 4.6 yd from the
-- dock Thrall 243122, and a pacify aura for the flight; Legion has the position row).
-- Legion before: nothing casts 74028, so the player walks the ~250 yd from the overlook Sassy (242898) to Thrall; the
-- 25251 reward spell 74916 removes only the player's own copy of 73989 (the vehicle keeps its CONTROL_VEHICLE aura), so he
-- stays in the uniform.
-- Adapted to Legion's phases: the phase flip to 185 (aura 74025) happens when 25265 is accepted (spell_area 74025 starts at
-- 25265 taken, 73756 ends then), not at the 25251 hand-in as on MoP, so the overlook Sassy stays in view for the pop-up and
-- the jump goes with the accept (MoP's first version), not with the hand-in (, made for MoP's phase flip).
-- Ours: the dismount at the hand-in (Sassy removes 73989 from the invoker's vehicle; the CONTROL_VEHICLE aura going ejects
-- the rider).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38387 AND `source_type` = 0 AND `id` IN (10, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38387, 0, 10, 0, '', 20, 0, 100, 0, 25251, 0, 0, 0, 0, 28, 73989, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Quest 25251 Rewarded - Remove The Ultimate Footbomb Uniform from the invoker''s vehicle (he steps out)'),
(38387, 0, 11, 0, '', 19, 0, 100, 0, 25265, 0, 0, 0, 0, 85, 74028, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Sassy Hardwrench - On Quest 25265 Accepted - Invoker casts Rockin'' Powder Infused Rocket Boots (jump to Thrall at the Gallywix Docks)');
