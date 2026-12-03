-- The Lost Isles: no Tranquility glow on the invisible bunnies of the town (181) and the caldera (183).
-- ELM General Purpose Bunny Large 24110 carries UWOW's template aura 46928 Cosmetic - Tranquility on every spawn (152 in the
-- world); TDB 12.1 has it on none of its 211, MoP on none. The 25 Lost Isles spawns get a creature_addon row without it
-- (bytes as the template addon: 0 / 1). The template stays (other zones, zone by zone). None of the 25 had an addon row.
DELETE FROM `creature_addon` WHERE `guid` IN (241170, 241171, 241179, 241180, 241181, 241182, 241190, 241191, 241193, 241195, 242272, 242273, 242275, 242276, 242277, 242278, 242279, 242280, 242340, 242345, 242351, 242362, 242372, 242375, 242381);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(241170,0,0,0,1,0,''),
(241171,0,0,0,1,0,''),
(241179,0,0,0,1,0,''),
(241180,0,0,0,1,0,''),
(241181,0,0,0,1,0,''),
(241182,0,0,0,1,0,''),
(241190,0,0,0,1,0,''),
(241191,0,0,0,1,0,''),
(241193,0,0,0,1,0,''),
(241195,0,0,0,1,0,''),
(242272,0,0,0,1,0,''),
(242273,0,0,0,1,0,''),
(242275,0,0,0,1,0,''),
(242276,0,0,0,1,0,''),
(242277,0,0,0,1,0,''),
(242278,0,0,0,1,0,''),
(242279,0,0,0,1,0,''),
(242280,0,0,0,1,0,''),
(242340,0,0,0,1,0,''),
(242345,0,0,0,1,0,''),
(242351,0,0,0,1,0,''),
(242362,0,0,0,1,0,''),
(242372,0,0,0,1,0,''),
(242375,0,0,0,1,0,''),
(242381,0,0,0,1,0,'');
