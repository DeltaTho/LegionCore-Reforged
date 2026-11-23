-- Camp Kosh: one Dustbelcher ogre sleeps by the camp, not all ten Trainees.
-- Legion (read 2026-11-22): creature_template_addon 46695 (Dustbelcher Trainee) carries aura 78677 Cosmetic - Sleep Zzz Breakable,
--   so all ten Trainees of Camp Kosh lie asleep (the training camp of Gobbles! 27774 and the rods of 27775). TDB 12.1.0 has no
--   aura on any Camp Kosh template or spawn; mop_world has it on one spawn only, the Initiate 162232 at -6256.04 -3714.36, which
--   Legion has as 123272 (Dustbelcher Initiate 46694, on the same spot, 0.0 yd; no creature_addon row today).
-- Sourced: TDB 12.1.0 (no sleepers among the Trainees). Ours (MoP's spawn data, kept for the camp's one sleeper; no sniff shows
--   it): the aura on 123272. Its addon row copies its template's (bytes2 1, the rest 0); 78677 (a DUMMY aura in 7.3.5,
--   AuraInterruptFlags 0x1008: move, melee) ends as soon as the ogre runs at a puller.
-- Overwrites: creature_template_addon 46695 auras '78677' -> NULL. Inserts creature_addon 123272 (none existed).
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=46695 AND `auras`='78677';
DELETE FROM `creature_addon` WHERE `guid`=123272;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(123272,0,0,0,1,0,'78677');
