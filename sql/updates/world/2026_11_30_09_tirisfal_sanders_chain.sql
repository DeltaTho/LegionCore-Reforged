-- Tirisfal Glades: a chain from the Noose Focus above Lieutenant Sanders (13158) down to his foot, at the Scarlet Encampment
-- Ported from MoP 5.4.8 (2026_10_25_44 / 2026_10_26_04, same rows in b179e298 986_07). Not sniffed: in game on
-- MoP the sniffed Sanders Foot Noose (73444) is a chain of fixed length that ends well above his foot, so the Noose Focus above the
-- noose casts a base-to-base chain beam (Ongolongo - Chain Visual, 79807; same effect, target 25, infinite duration and
-- "not in LoS" in 7.3.5) on a second, invisible Noose Focus at his foot. Sanders himself already hangs head down from 2026_11_13_04:
-- he rides seat 7570 of the noose's vehicle 659, whose PassengerPitch is pi (with RideAnimKit 615), identical in 5.4.8 and 7.3.5.
-- Legion's sniffed focus (guid 136244, MoP's 192579, 2533.3 -920.516 67.753) casts it; the foot focus is new, at MoP's spot.
-- Guid 146930001 from Tirisfal scope A's reservation (146930000 is the noose).
DELETE FROM `creature` WHERE `guid` = 146930001;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146930001, 39093, 0, 85, 4918, 1, 1, '', 0, 0, 2533.23, -920.179, 61.0012, 4.53786, 120, 0, 0, 0, 0, 0);

-- Legion SmartAI enums checked: event 1 = UPDATE_OOC, action 11 = CAST (flags 34 = TRIGGERED | AURA_NOT_PRESENT), target 10 =
-- CREATURE_GUID (spawn guid, entry), as MoP. 39093 had no AIName and no scripts in Legion; its only other spawn is 136244.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39093 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (39093, -136244, -146930001) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(-136244, 0, 0, 0, '', 1, 0, 100, 0, 1000, 1000, 5000, 5000, 0, 11, 79807, 34, 0, 0, 0, 0, 10, 146930001, 39093, 0, 0, 0, 0, 0, 0, 'Lieutenant Sanders'' Noose Focus - Out of Combat - Cast ''Ongolongo - Chain Visual'' on the Noose Focus at his foot (Aura Not Present)');
