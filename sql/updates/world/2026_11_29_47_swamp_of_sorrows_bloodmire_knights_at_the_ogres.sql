-- Swamp of Sorrows, the Bloodmire stage II: a Marshtide Knight at every Stonard Ogre, so the two fight.
--
-- What was wrong in Legion: its seven Bloodmire knights (231021-231027, UWOW pin spots) stand 22-120 yd from the eleven ogres
-- (239655-239665); creature aggro reaches about 15 yd (Creature::GetAttackDistance), so at most one pair could ever engage and
-- the stage-II field showed idle knights and ogres scattered apart.
--
-- Sourced: the knights ride against the ogres ("I've sent in our cavalry ... Our knights are well-matched against the brutes",
-- 27795; Horde progress text of 27854: "without help they will fall to the Alliance riders"); MoP 2247d257 put knights under
-- the pins among its ogres, user-tested.
-- Ours: the count and the spots. MoP's 30 points are not copied: they sat among MoP's 70 ogres, and Legion's 11 ogres stand
-- elsewhere (MoP's nearest knight point is 15.6-87 yd from each Legion ogre), so they would add more idle knights. Instead one
-- knight per Legion ogre, 3.5 yd from it, facing it (the stage-I pairs stand 2.2-3.3 yd apart): the first of 16 bearings from
-- the ogre's facing that is dry, within 1 yd of the ogre's ground height and 3 yd from any other spawn where possible; heights
-- from the terrain (5.4.8 maps, which give each Legion ogre's own z exactly). Stage-II bit 0x20000000 (2026_11_29_40), respawn
-- 300 and default equipment as Legion's knights; the template is the sparring SmartAI of 2026_11_29_41. Legion's seven knights
-- stay. Pairs (knight -> ogre): 146970800 -> 239655, 01 -> 239656, 02 -> 239657, 03 -> 239658, 04 -> 239659, 05 -> 239660,
-- 06 -> 239661, 07 -> 239662, 08 -> 239663, 09 -> 239664, 10 -> 239665.
-- New rows only (guids 146970800-146970810 of this port's range).

DELETE FROM `creature` WHERE `guid` BETWEEN 146970800 AND 146970810;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`,`isActive`) VALUES
(146970800,46414,0,8,5460,1,536870912,'',0,0,-10300.19,-3491.93,22.22,3.9132,300,0,0,2453,0,0,0,0,0,0),
(146970801,46414,0,8,5460,1,536870912,'',0,0,-10331.25,-3506.59,21.97,1.3253,300,0,0,2453,0,0,0,0,0,0),
(146970802,46414,0,8,5460,1,536870912,'',0,0,-10300.04,-3525.40,22.98,2.3102,300,0,0,2453,0,0,0,0,0,0),
(146970803,46414,0,8,5460,1,536870912,'',0,0,-10265.05,-3478.38,18.29,1.8751,300,0,0,2453,0,0,0,0,0,0),
(146970804,46414,0,8,5460,1,536870912,'',0,0,-10327.52,-3575.97,18.22,2.2443,300,0,0,2453,0,0,0,0,0,0),
(146970805,46414,0,8,5460,1,536870912,'',0,0,-10383.59,-3597.49,22.95,2.3691,300,0,0,2453,0,0,0,0,0,0),
(146970806,46414,0,8,5460,1,536870912,'',0,0,-10299.10,-3449.91,20.96,3.1600,300,0,0,2453,0,0,0,0,0,0),
(146970807,46414,0,8,5460,1,536870912,'',0,0,-10247.14,-3420.93,21.22,2.8577,300,0,0,2453,0,0,0,0,0,0),
(146970808,46414,0,8,5460,1,536870912,'',0,0,-10227.22,-3500.34,22.80,3.2401,300,0,0,2453,0,0,0,0,0,0),
(146970809,46414,0,8,5460,1,536870912,'',0,0,-10283.61,-3411.53,20.34,2.4469,300,0,0,2453,0,0,0,0,0,0),
(146970810,46414,0,8,5460,1,536870912,'',0,0,-10182.38,-3424.14,20.72,2.7422,300,0,0,2453,0,0,0,0,0,0);
