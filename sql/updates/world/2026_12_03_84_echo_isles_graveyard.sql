-- Echo Isles: a player who dies on the isles is sent to the Echo Isles graveyard.
-- Legion linked graveyard 1700 (Durotar, Echo Isles GY) only to ghost zone 14 (faction 67); the isles are their own runtime zone
-- 6453, which had no game_graveyard_zone row, so ObjectMgr::GetClosestGraveYard returned no graveyard (ObjectMgr.cpp
-- ~4766-4775) and Player::RepopAtGraveyard left the ghost at its corpse.
-- Sourced: TDB 4.4.2 and 12.1.0 graveyard_zone (1700, 6453); 1700 is the graveyard Legion itself already uses for these isles
-- (its zone-14 row). Faction 0 as the TDB rows (no team column there). (1700, 14, 67) is kept.
-- The Spirit Healer at this graveyard is scope F's draft 2026_12_03_61 (guid 146975200, TDB spot); not repeated here.
DELETE FROM `game_graveyard_zone` WHERE `id` = 1700 AND `ghost_zone` = 6453;
INSERT INTO `game_graveyard_zone` (`id`, `ghost_zone`, `faction`) VALUES (1700, 6453, 0);
