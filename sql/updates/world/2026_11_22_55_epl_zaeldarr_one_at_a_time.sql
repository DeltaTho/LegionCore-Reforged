-- Eastern Plaguelands, the Undercroft: Zaeldarr the Outcast (12250, Zaeldarr the Outcast 27432) is up once, at one of his two
-- spots.
-- Legion: two spawns at once, 126040 (1597.13 -3254.26) and 126042 (1609.44 -3248.63), 13 yd apart, 120 s, no pool; a player sees
-- two named trolls at the bottom of the crypt, each dropping the head.
-- Sourced: TDB 12.1.0 has both points (one mob seen at two spots); the quest text, the comments (one Zaeldarr; "long respawn" 2013 /
-- "1-2 min" 2014) and MoP's tested state have one. Ours: a pool of max 1 over both spots, respawn kept (120 s); pool entry 700140
-- (free: pool_template max 700074, no pool row and no other section's file uses it).
-- Legion rows: none removed or overwritten (neither spawn is in a pool, has an addon or a linked respawn).
DELETE FROM `pool_creature` WHERE `guid` IN (126040,126042) AND `pool_entry`=700140;
DELETE FROM `pool_template` WHERE `entry`=700140;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (700140,1,'Zaeldarr the Outcast (12250), the Undercroft, Eastern Plaguelands');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(126040,700140,0,'Zaeldarr the Outcast'),(126042,700140,0,'Zaeldarr the Outcast');
