-- Starting zones split off from their parent zone: a ghost is sent to the zone's graveyard instead of staying at its corpse.
--
-- Map::GetZoneId returns the area's ParentAreaID (one level, no subzone-flag check), so a player dying in Deathknell
-- (area 154, parent 6454) is in zone 6454, not 85. game_graveyard_zone had no row for any of these zones:
-- ObjectMgr::GetClosestGraveYard logged "does not have a linked graveyard" (DBErrors.log has it for 6454) and returned
-- nothing, and the ghost was left at its corpse with the starting area's Spirit Healer out of reach.
--
-- Sourced: both TDBs (4.4.2 and 12.1) link these graveyards to these ghost zones; the faction is TDB 12.1's graveyard
-- condition (CONDITION_TEAM 469 / 67), which matches Legion's own row for the same graveyard in the parent zone except
-- Anvilmar (100), which Legion links to Dun Morogh with faction 0 (that row is not touched).
--   105 Elwynn Forest, Northshire       -> 6170 Northshire       Alliance
--   100 Dun Morogh, Anvilmar            -> 6176 Coldridge Valley Alliance
--    93 Teldrassil, Aldrassil GY        -> 6450 Shadowglen       Alliance
--    34 Mulgore, Red Cloud Mesa GY      -> 6452 Camp Narache     Horde
--    94 Tirisfal Glades, Deathknell     -> 6454 Deathknell       Horde
--   912 Eversong Woods, Sunstrider Isle -> 6455 Sunstrider Isle  Horde
--   918 Azuremyst Isle, Ammen Vale      -> 6456 Ammen Vale       Alliance
-- Ours: 6457 New Tinkertown (the gnome start: Brewnall Village, Frostmane Hold, Iceflow Lake, Chill Breeze Valley, the
-- Toxic Airfield) has no link in either TDB. It gets two Dun Morogh graveyards, with the faction Legion's own zone-1 rows
-- give them: 1471 Iceflow Lake (any; it stands inside 6457, its Spirit Healer in area 801 Chill Breeze Valley) and
-- 1881 Gnomeregan (Micro) GY (Alliance; it stands at Gnomeregan's door in area 5495, which belongs to Dun Morogh itself,
-- just outside 6457 next to the Toxic Airfield and Crushcog's Arsenal). The closest is picked as for the parent zone.
-- 6451 (Valley of Trials) and 6453 (Echo Isles) are linked by the Durotar port's own files.
DELETE FROM `game_graveyard_zone` WHERE (`id`, `ghost_zone`) IN
    ((105, 6170), (100, 6176), (93, 6450), (34, 6452), (94, 6454), (912, 6455), (918, 6456), (1471, 6457), (1881, 6457));
INSERT INTO `game_graveyard_zone` (`id`, `ghost_zone`, `faction`) VALUES
(105, 6170, 469),
(100, 6176, 469),
(93, 6450, 469),
(34, 6452, 67),
(94, 6454, 67),
(912, 6455, 67),
(918, 6456, 469),
(1471, 6457, 0),
(1881, 6457, 469);
