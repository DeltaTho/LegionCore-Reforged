-- Western Plaguelands: one object or hawk per spot where a second copy stood on it.
-- A second spawn layer (respawn 180 s, guids 115818-115849 and creature 344300) repeats Legion's own 120 s spawns at the same
-- spot (0.0-1.2 yd): the Chillwind Camp chair and two cozy fires, 13 Broken Weapons Crates in the Sorrow Hill Crypt, an Iron
-- Deposit, a Stranglekelp and a Liferoot in Darrowmere Lake, and a Brownfeather Hawk west of the Bulwark. Sourced: both TDBs
-- (4.4.2, 12.1.0) have one spawn at each spot (crates 10 + 5, hawks 15 in the zone), and the 120 s copies are the ones on the
-- TDB spot. None of the removed spawns is pooled, in a game event, or has an addon, a formation or its own SmartAI.
DELETE FROM `gameobject` WHERE `guid` IN (115818,115819,115820) AND `id` IN (3799,3800,170073);
DELETE FROM `gameobject` WHERE `guid` IN (115822,115823,115824,115825,115826,115827,115828,115829,115830,115831,115832,115833,115834) AND `id` IN (205257,205259);
DELETE FROM `gameobject` WHERE (`guid`,`id`) IN ((115835,1735),(115838,2045),(115849,2041));
DELETE FROM `creature` WHERE `guid`=344300 AND `id`=44475;
