-- Burning Steppes: one Spirit Healer at the Fields of Honor and one at the Valley of Ashes graveyard, not two standing 4-5 yd apart.
-- Legion: 145861 (60 s) and 145974 (600 s) at (-7919,-1354) / (-7924,-1353); 145862 (60 s) and 367064 (600 s) at (-7987,-2369) /
-- (-7988,-2365). The zone's other healers are single: Flame Crest 145929 (60 s, on TDB 12.1.0's spot to 0.0 yd) and the Blackrock
-- Mountain one 367078. TDB 12.1.0 has one healer at each of these graveyards (259345, 259346; PhaseId 169, post-8.0).
-- Ours: the 600 s copies go, the 60 s spawns of the 145xxx band (Flame Crest's band and respawn) stay (145861 is 2.8 yd from TDB's).
-- As SG's 2026_11_24_64 did for the Cauldron healer pair. Cosmetic: a ghost sees two healers.
-- Legion rows removed: creature 145974, 367064 (6491). No addon, event, pool, formation or guid SmartAI row.
DELETE FROM `creature` WHERE `guid` IN (145974,367064) AND `id`=6491;
