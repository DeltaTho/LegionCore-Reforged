-- Tirisfal Glades: Lieutenant Sanders hangs from his noose at the Scarlet Encampment (A Deadly New Ally / A Daughter's Embrace)
-- Legion had no Lieutenant Sanders' Noose (38936) spawn and its template had no vehicle, so Sanders (13158) was a standalone spawn lying
-- on the ground with Permanent Feign Death, holding a weapon. Retail TDB 12.1.0 and 4.4.2 spawn the noose at this spot, with Sanders as
-- its seat-0 accessory and Sanders Hanging (73443) on both. Legion already has the accessory row (38936 -> 13158, seat 0, minion,
-- summontype 8) and the noose's bytes1 (anim tier 3). Vehicle 659 has one seat (7570) in the 7.3.5 DB2, and that seat leaves its
-- passenger selectable, so Sanders still takes A Deadly New Ally (25010) and gives A Daughter's Embrace (25046): the quest relations are
-- by entry.
UPDATE `creature_template` SET `VehicleId` = 659 WHERE `entry` = 38936;

-- The noose, at the sniffed spot (TDB 12.1.0 guid 327665), hanging still. Guid from scope A's reservation.
DELETE FROM `creature` WHERE `guid` = 146930000;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146930000, 38936, 0, 85, 4918, 1, 1, '', 0, 0, 2533.34, -920.672, 60.9892, 4.53786, 120, 0, 0, 0, 0, 0);

-- Removes Legion's standalone Sanders (guid 146764810, 2531.81 -921.306 56.2797; no addon, SmartAI, formation, pool or event rows): the
-- accessory replaces him; left in place he would be a second Sanders lying under the hanging one.
DELETE FROM `creature_addon` WHERE `guid` = 146764810;
DELETE FROM `creature` WHERE `guid` = 146764810 AND `id` = 13158;

-- Sanders Hanging (73443) as both TDBs, instead of Legion's Permanent Feign Death (29266) on Sanders and nothing on the noose.
-- Overwrites Legion's creature_template_addon auras of 13158 ('29266') and 38936 (NULL).
UPDATE `creature_template_addon` SET `auras` = '73443' WHERE `entry` IN (13158, 38936);

-- A hanging prisoner holds no weapon (neither TDB has an equipment row for him). Removes Legion's creature_equip_template 13158/1 (2809).
DELETE FROM `creature_equip_template` WHERE `CreatureID` = 13158 AND `ID` = 1 AND `ItemID1` = 2809;
