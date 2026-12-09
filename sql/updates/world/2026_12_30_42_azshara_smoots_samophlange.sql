-- Azshara, Smoot's Samophlange (26361): Smoot 42644 runs around town with his samophlange and drops it when tackled
-- (data half of npc_azshara_smoot, zone_azshara.cpp).
-- world_legion: one static Smoot at the TDB spot; the click (79936 Slam Smoot) stunned him and nothing else; four
-- static Induction Samophlanges 204091 (in neither TDB: the object is the 20 s summon of 79948) gave the part at 61 %.

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_smoot' WHERE `entry` = 42644;

-- He runs (the 7.3.5 quest text: "He's running all over town with it like a goblin possessed"; Wowhead 2011-01-24,
-- 2013-08-24: the hill, the flight master, the Navy dock, at full speed). The route is MoP's 44 points (the only
-- source: both TDBs have him static, caught at one spot), ordered here as a loop from his sniffed spot on the hill:
-- down the hill (MoP points 43-36), the dock loop (1-35), back up (36-44). Ours: the order; MoP went from the hilltop
-- straight back to the dock (71 yd across the slope) and repeated its last point. Every leg is under 18 yd.
-- Path id = guid, as the zone's other paths. The spawn addon replaces the template addon whole: it repeats its
-- bytes2 257 and aura 79919 Carrying a Samophlange.
UPDATE `creature` SET `MovementType` = 2, `spawndist` = 0 WHERE `guid` = 100969 AND `id` = 42644;
DELETE FROM `creature_addon` WHERE `guid` = 100969;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES (100969,100969,0,0,257,0,'79919');
DELETE FROM `waypoint_data` WHERE `id` = 100969;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(100969,1,3537.05,-6481.21,39.2676,0,0,1,0,100,42644,0),
(100969,2,3535.36,-6474.91,36.0766,0,0,1,0,100,42644,0),
(100969,3,3540.32,-6468.03,33.2831,0,0,1,0,100,42644,0),
(100969,4,3533.82,-6460.29,30.7689,0,0,1,0,100,42644,0),
(100969,5,3529.18,-6453.58,28.7345,0,0,1,0,100,42644,0),
(100969,6,3533.57,-6447.28,25.7248,0,0,1,0,100,42644,0),
(100969,7,3530.57,-6442.81,23.2185,0,0,1,0,100,42644,0),
(100969,8,3539.38,-6434.42,21.0531,0,0,1,0,100,42644,0),
(100969,9,3546.59,-6421.67,21.1345,0,0,1,0,100,42644,0),
(100969,10,3547.55,-6421.96,21.1345,0,0,1,0,100,42644,0),
(100969,11,3550.6,-6415.53,20.6367,0,0,1,0,100,42644,0),
(100969,12,3563.39,-6409.13,17.1139,0,0,1,0,100,42644,0),
(100969,13,3567.52,-6401.6,13.2086,0,0,1,0,100,42644,0),
(100969,14,3578.85,-6400.02,11.5058,0,0,1,0,100,42644,0),
(100969,15,3584.93,-6389.92,10.7844,0,0,1,0,100,42644,0),
(100969,16,3594.55,-6390.13,8.0462,0,0,1,0,100,42644,0),
(100969,17,3601.11,-6383.82,3.33704,0,0,1,0,100,42644,0),
(100969,18,3611.6,-6388.11,1.132,0,0,1,0,100,42644,0),
(100969,19,3619.78,-6381.43,0.7548,0,0,1,0,100,42644,0),
(100969,20,3626.44,-6368.18,3.93174,0,0,1,0,100,42644,0),
(100969,21,3638.67,-6367.76,4.35387,0,0,1,0,100,42644,0),
(100969,22,3642.12,-6355.95,4.37298,0,0,1,0,100,42644,0),
(100969,23,3653.75,-6354.43,4.39343,0,0,1,0,100,42644,0),
(100969,24,3659.58,-6344.22,4.41453,0,0,1,0,100,42644,0),
(100969,25,3669.76,-6344.32,4.43081,0,0,1,0,100,42644,0),
(100969,26,3675.94,-6338.1,4.44789,0,0,1,0,100,42644,0),
(100969,27,3683.18,-6334.4,4.46379,0,0,1,0,100,42644,0),
(100969,28,3681.27,-6327.5,4.46864,0,0,1,0,100,42644,0),
(100969,29,3673.46,-6329.96,4.45325,0,0,1,0,100,42644,0),
(100969,30,3671.75,-6339.49,4.43957,0,0,1,0,100,42644,0),
(100969,31,3663.6,-6346.04,4.41892,0,0,1,0,100,42644,0),
(100969,32,3650.94,-6349.99,4.39401,0,0,1,0,100,42644,0),
(100969,33,3644.85,-6361.62,4.37086,0,0,1,0,100,42644,0),
(100969,34,3634.57,-6363.81,4.35181,0,0,1,0,100,42644,0),
(100969,35,3627.15,-6374.68,2.92497,0,0,1,0,100,42644,0),
(100969,36,3617.54,-6380.15,0.7548,0,0,1,0,100,42644,0),
(100969,37,3601.77,-6387.86,4.71166,0,0,1,0,100,42644,0),
(100969,38,3589.07,-6388.15,9.43216,0,0,1,0,100,42644,0),
(100969,39,3580.27,-6396.49,11.4886,0,0,1,0,100,42644,0),
(100969,40,3568.65,-6403.52,13.4552,0,0,1,0,100,42644,0),
(100969,41,3561.17,-6407.71,17.0767,0,0,1,0,100,42644,0),
(100969,42,3555.86,-6414.56,19.7438,0,0,1,0,100,42644,0),
(100969,43,3551.33,-6421.93,20.9524,0,0,1,0,100,42644,0),
(100969,44,3539.38,-6434.42,21.0531,0,0,1,0,100,42644,0),
(100969,45,3530.57,-6442.81,23.2185,0,0,1,0,100,42644,0),
(100969,46,3533.57,-6447.28,25.7248,0,0,1,0,100,42644,0),
(100969,47,3529.18,-6453.58,28.7345,0,0,1,0,100,42644,0),
(100969,48,3533.82,-6460.29,30.7689,0,0,1,0,100,42644,0),
(100969,49,3540.32,-6468.03,33.2831,0,0,1,0,100,42644,0),
(100969,50,3535.36,-6474.91,36.0766,0,0,1,0,100,42644,0),
(100969,51,3537.05,-6481.21,39.2676,0,0,1,0,100,42644,0),
(100969,52,3534.24,-6491.62,41.0882,0,0,1,0,100,42644,0);

-- The dropped samophlange always holds the part (both TDBs: 58224 at 100 %, quest). The second item of this loot
-- (64584) is left as it is.
UPDATE `gameobject_loot_template` SET `Chance` = 100 WHERE `Entry` = 30087 AND `Item` = 58224;

-- The four static samophlanges go with the script that drops one: they let a player loot the part without ever
-- catching Smoot. Not pooled, not in a game event.
DELETE FROM `gameobject` WHERE `guid` IN (103584, 103585, 103586, 103587) AND `id` = 204091;

-- Texts: 0 the Samophlange lines (broadcast 42782-42788), 1 the tackle emote (42768), 2 the lament (42769).
-- world_legion had none for 42644.
DELETE FROM `creature_text` WHERE `CreatureID` = 42644;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42644,0,0,'All hail Samophlange!',12,0,100,5,0,0,42782,0,0,0,'Smoot - running with the samophlange'),
(42644,0,1,'One Samophlange to rule them all!',12,0,100,5,0,0,42783,0,0,0,'Smoot - running with the samophlange'),
(42644,0,2,'Behold: The Samophlange.',12,0,100,5,0,0,42784,0,0,0,'Smoot - running with the samophlange'),
(42644,0,3,'I have built it. And it is mine. Samophlange!',12,0,100,5,0,0,42785,0,0,0,'Smoot - running with the samophlange'),
(42644,0,4,'Oh, Samophlange. Is there nothing you can''t do?',12,0,100,5,0,0,42786,0,0,0,'Smoot - running with the samophlange'),
(42644,0,5,'I love you, Samophlange!',12,0,100,5,0,0,42787,0,0,0,'Smoot - running with the samophlange'),
(42644,0,6,'And upon the dawn of the first day the Samophlange beheld what it had wrought, and lo, it was good.',12,0,100,5,0,0,42788,0,0,0,'Smoot - running with the samophlange'),
(42644,1,0,'$n stiff-arms Smoot and throws him to the ground.',16,0,100,0,0,0,42768,0,0,0,'Smoot to Player - tackled (emote)'),
(42644,2,0,'Oh samophlange... I have failed you!',12,0,100,18,0,0,42769,0,0,0,'Smoot - drops the samophlange');
