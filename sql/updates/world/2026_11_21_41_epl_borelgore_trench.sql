-- Eastern Plaguelands, Borelgore (The Corpulent One, 27477): he walks his trench out and back from the south end, where he
-- was sniffed, and drops his Slabs of Carrion Worm Meat for Gathering Some Grub(s) (27456) to a player on that quest.
-- Sourced: the corridor (33 Wowhead pins of npc 11896, x 2882..3011, y -4271..-4666), "found wandering in a large trench",
--   "patrolling from west to east and under a bridge" (comment 2011-06-28 [+8], wiki); his spawn (both TDBs and Legion:
--   2928.84 -4617.39, kept); 7-8 slabs from him (Wowhead comment 2012-08-25 [+1] on item 13853; Legion's own row has 7-8).
-- Also: his Virulent Poison Proc 16428 (both TDBs' template addon aura; "constant poison procs", MoP dossier 27477 #3).
-- Ours: the line and heights of the path (MoP 74281fac / 81459c31, begun beside the spawn), the 100 % chance.
-- Overwrites: creature_loot_template 11896 / 13853 Chance 2.6217 -> 100 (count 7-8 and QuestRequired kept). 2.6 % made the
--   comment's drop practically never happen; the user's drop-rate rule (MoP STATE report 7: every chance a quest's progress
--   depends on) takes the less grindy value.
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=127352 AND `id`=11896;
DELETE FROM `creature_addon` WHERE `guid`=127352;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(127352,1273520,0,0,1,0,'16428');                             -- Virulent Poison Proc: both TDBs' template addon (Legion has none); a guid row replaces the template addon, so it is here
DELETE FROM `waypoint_data` WHERE `id`=1273520;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1273520,1,2921.0,-4630.0,79.1,0,0,0,0,100,0),
(1273520,2,2894.0,-4660.0,82.75,0,0,0,0,100,0),
(1273520,3,2921.0,-4630.0,79.1,0,0,0,0,100,0),
(1273520,4,2941.0,-4600.0,73.64,0,0,0,0,100,0),
(1273520,5,2955.0,-4570.0,74.04,0,0,0,0,100,0),
(1273520,6,2971.0,-4540.0,74.22,0,0,0,0,100,0),
(1273520,7,2977.0,-4510.0,75.86,0,0,0,0,100,0),
(1273520,8,2971.0,-4480.0,75.7,0,0,0,0,100,0),
(1273520,9,2968.0,-4450.0,87.89,0,0,0,0,100,0),
(1273520,10,2963.0,-4420.0,95.43,0,0,0,0,100,0),
(1273520,11,2979.0,-4390.0,93.19,0,0,0,0,100,0),
(1273520,12,2977.0,-4360.0,75.06,0,0,0,0,100,0),
(1273520,13,2978.0,-4330.0,78.44,0,0,0,0,100,0),
(1273520,14,2975.0,-4300.0,79.56,0,0,0,0,100,0),
(1273520,15,2978.0,-4330.0,78.44,0,0,0,0,100,0),
(1273520,16,2977.0,-4360.0,75.06,0,0,0,0,100,0),
(1273520,17,2979.0,-4390.0,93.19,0,0,0,0,100,0),
(1273520,18,2963.0,-4420.0,95.43,0,0,0,0,100,0),
(1273520,19,2968.0,-4450.0,87.89,0,0,0,0,100,0),
(1273520,20,2971.0,-4480.0,75.7,0,0,0,0,100,0),
(1273520,21,2977.0,-4510.0,75.86,0,0,0,0,100,0),
(1273520,22,2971.0,-4540.0,74.22,0,0,0,0,100,0),
(1273520,23,2955.0,-4570.0,74.04,0,0,0,0,100,0),
(1273520,24,2941.0,-4600.0,73.64,0,0,0,0,100,0);
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=11896 AND `Item`=13853;
