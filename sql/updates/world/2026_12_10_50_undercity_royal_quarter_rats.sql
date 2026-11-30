-- Undercity: three Undercity Rats (49965) scurry about the Royal Quarter's lower ring again.
-- Cause: Legion has 27 of the 30 Undercity Rat spawns that TDB 4.4.2 and TDB 12.1 sniffed (map 0); those 27 sit on the TDB
-- spots to the hundredth of a yard (134913..135780). The three missing ones are TDB 12.1 guids 331011, 331662 and 331709 in the
-- Royal Quarter (zone/area 1497), identical in TDB 4.4.2, so the Cataclysm layout had them and retail still has them. No Legion
-- spawn of any entry stands within 30 yd of them (Sylvanas 10181 is at 1290,316,-57 as in the sniffs; Royal Dreadguard 129349 is
-- the nearest, 30 yd). MoP has a rat within 4-28 yd of each.
-- Movement: TDB 4.4.2 and 12.1 have all 30 static (MovementType 0, wander 0, no addon/path), like Legion's 27, so these are too.
-- The other 27 and the Tirisfal (zone 85) one are left as they are.
-- Not a gap: 10716 Belfry Bat. Legion's two Brill spawns (135368, 135372) are TDB 4.4.2's and 12.1's only two, on the same spots;
-- MoP's 12 / AzerothCore's 12 are the pre-Cataclysm belfry layout.
-- Row shape from the neighbouring rat 135242 (zone/area 1497, spawnMask 1, phaseMask 1, respawn 120 as in TDB). Guids from an
-- unused block above every pending sql/updates guid (146980279).
DELETE FROM `creature` WHERE `guid` BETWEEN 146985050 AND 146985052 AND `id` = 49965;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146985050, 49965, 0, 1497, 1497, 1, 1, '', 0, 0, 1308.36, 277.547, -62.8359, 6.04107, 120, 0, 0),
(146985051, 49965, 0, 1497, 1497, 1, 1, '', 0, 0, 1254.39, 307.8, -63.7102, 0.5068, 120, 0, 0),
(146985052, 49965, 0, 1497, 1497, 1, 1, '', 0, 0, 1276.47, 350.87, -65.0274, 3.94447, 120, 0, 0);
