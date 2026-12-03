-- The Lost Isles: 25122 Morale Boost is given and taken back by the Assistant Greely who follows you (39199) only, as in
-- TDB 12.1 and MoP. Legion also listed the stationary Greely 38124 (5 spawns, 180-185) for both. The follower already is the
-- only giver of 25123 and ender of 25123 / 25124 (summoned through 73607 from 25110 rewarded).
DELETE FROM `creature_queststarter` WHERE `id` = 38124 AND `quest` = 25122;
DELETE FROM `creature_questender` WHERE `id` = 38124 AND `quest` = 25122;
