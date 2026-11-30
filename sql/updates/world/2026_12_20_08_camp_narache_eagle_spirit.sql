-- Rite of the Winds 24215: the Eagle Spirit carries the player to Bloodhoof on its own.
--
-- Legion: Eagle Spirit 36790 has VehicleId 411, whose only seat (7.3.5 VehicleSeat 4246, flags 0xE2102A09) has CAN_CONTROL
-- (0x800) and CAN_ENTER_OR_EXIT (0x2000000). Water of Vision 69340 summons the eagle (SummonProperties 161, Control 4 = vehicle:
-- Spell::EffectSummonType casts 46598 Ride Vehicle Hardcoded for the drinker); its SmartAI starts path 36790 on Just Summoned,
-- then the boarding charms it (Vehicle.cpp ~1118: CAN_CONTROL -> Unit::SetCharmedBy(CHARM_TYPE_VEHICLE), which clears
-- MOTION_SLOT_ACTIVE, where SmartAI::StartPath's MovePoint runs, pauses the idle slot and gives the player client control,
-- Unit.cpp ~22890-22925). The flight never runs; the player sits on an eagle he steers, and can step off anywhere [inferred from
-- the code; to be walked].
-- Sourced: TDB 12.1 = TDB 4.4.2 = MoP creature_template 36790 VehicleId 550, whose seat 6449 (flags 0x40100206: no CAN_CONTROL,
-- no CAN_ENTER_OR_EXIT; DISABLE_GRAVITY, HIDE_PASSENGER, PASSENGER_NOT_SELECTABLE; FlagsB 0x82000000 USABLE_FORCED_4, so
-- Vehicle::GetNextEmptySeat takes it) carries a hidden passenger who can not get off. No other creature uses vehicle 411 in Legion
-- or TDB 12.1.
-- Kept: Legion's SmartAI (path 36790 in `waypoints`, 6 points, Legion's own route; despawn 1 s after the last point, which sets
-- the rider down 4 yd from Ahmo Thunderhorn), its template aura 213677, its Flight movement row.
-- Failsafe (ours): seat 6449 has no CAN_ENTER_OR_EXIT, the summon has no duration, and the eagle lives until its path ends, so a path
-- that never starts or stalls would strand the rider on an unselectable seat. 180 s after the summon (the ride takes about 100 s:
-- ~790 yd of Legion's own route at speed_run 1.14286 = 8 yd/s) an out-of-combat timer removes the eagle's auras and despawns it,
-- which sets the rider down. A delayed despawn would not do: StartPath cancels it. Same pattern as the Wolf Spirit's 2026_12_20_23.
-- Also: Legion's id 0 was a CROSS_CAST with spell 0 ('JS - CrossCast'), a no-op that only linked to the path row; the path row now
-- hangs on JUST_SUMMONED directly (same parameters: run, path 36790, quest 24215, 1 s despawn at the end).
-- Landing: the path row's 1 s despawn hides the eagle (SmartAI::UpdateDespawn SetVisible(false) after 1 s) and removes it ~5 s later,
-- so the rider's client lost the eagle while he was still on it. As in MoP, WAYPOINT_ENDED (58, runs in EndPath before StartDespawn)
-- removes the ride aura 46598 from the eagle (action 28 REMOVEAURASFROMSPELL), which lets the rider off at the landing while the
-- eagle is still visible; the despawn follows as before. The 180 s failsafe is independent of it.
-- Overwrites: creature_template 36790 VehicleId 411 -> 550; smart_scripts 36790 ids 0-1 rewritten (id 0 dropped).
UPDATE `creature_template` SET `VehicleId` = 550 WHERE `entry` = 36790;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 36790 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36790, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 53, 1, 36790, 0, 24215, 1000, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Eagle Spirit - On Just Summoned - Start Path 36790'),
(36790, 0, 1, 2, '', 1, 0, 100, 1, 180000, 180000, 0, 0, 0, 28, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Eagle Spirit - 180 s after the summon (failsafe) - Remove All Auras (sets the rider down)'),
(36790, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Eagle Spirit - Linked - Despawn (failsafe)'),
(36790, 0, 3, 0, '', 58, 0, 100, 0, 0, 0, 0, 0, 0, 28, 46598, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Eagle Spirit - On Waypoint Ended - Remove Aura 46598 (rider is set down at the landing)');
