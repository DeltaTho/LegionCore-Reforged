-- Searing Gorge, Thorium Point: one Spirit Healer at the graveyard, on the sniffed spot, instead of two 15.8 yd apart.
-- Legion: 178082 stands on the TDB spot (-6439,-1115,312.16) and 179222 15.8 yd away at (-6432.8,-1129.57,316.414), the LoA spot
-- (mop_world has only 371256 there).
-- Sourced: TDB 4.4.2 = 12.1.0 have one healer location at Thorium Point (340866, PhaseId 0, and 259330, PhaseId 169, on the same
-- spot (-6439,-1115)): the Legion spawn on that spot stays. Settles U-D1.
-- Legion row removed: creature 179222 (no addon, pool, game event, formation, linked respawn, guid SmartAI row or condition).
DELETE FROM `creature` WHERE `guid`=179222 AND `id`=6491;
