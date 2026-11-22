-- Swamp of Sorrows: one Spirit Healer at the Stonard graveyard and one at the southern (Misty Reed) graveyard, not two standing
-- 7-8 yd apart.
-- Legion (read 2026-11-22): Stonard 145968 (600 s) stands on TDB 12.1.0's spot (259372, 0.0 yd) and 145927 (60 s) 7.2 yd west of
-- it; the southern graveyard's 145969 (600 s) is on TDB 259371 (0.0 yd) and 367058 (600 s) 8.0 yd off. Legion's zone-8 spawns are
-- otherwise the sniff (966 of 1092 within 1 yd of a TDB 12.1.0 spot; the rest holiday and battle content): these two are not.
-- Ours: the copies off the TDB spot go (as BS 2026_11_27_81 and SG 2026_11_24_64 did). Cosmetic: a ghost sees two healers.
-- Legion rows removed: creature 145927, 367058 (6491). No addon, event, pool, formation, linked_respawn or guid SmartAI row.
DELETE FROM `creature` WHERE `guid` IN (145927,367058) AND `id`=6491;
