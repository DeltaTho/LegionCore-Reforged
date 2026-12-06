-- The Lost Isles, Kaja'mite Cavern: the 19 Frightened Miners 36344 stood in the cave at mask 14 (all three quest states), so
-- a player on Miner Troubles (state 1, mask 2) met them standing around. TDB 12.1: 21 spawns, every one in phase 171 only
-- (Legion mask 4 = the state after 14237 Forward Movement is accepted, spell_area 67852, until 14326; 14238 Infrared = Infradead
-- is taken in it) and every one with aura 68327 "Infrared = Infradead: Heat Signature Aura - Humanoid (80%)" (7.3.5 DB2: a
-- self-target dummy aura, no stealth or invisibility effect, so nobody is hidden from a player without goggles by it).
-- Now: the 19 are at mask 4 and carry 68327. Positions kept (Legion's own sniff, 3-20 yd from TDB's; 18 of 21 TDB spots have
-- a Legion spawn within 15 yd, the other 2-3 are not imported: no 1:1 match without doubling a miner).
-- Sourced: TDB 12.1 phase and addon. Ours: mask 4 as the zone's 170/171/172 -> 2/4/8 translation (2026_12_23_78).
UPDATE `creature` SET `phaseMask` = 4 WHERE `map` = 648 AND `id` = 36344 AND `phaseMask` = 14
  AND `guid` IN (190056,190190,190191,190192,190193,190194,190195,190196,190197,190198,190199,190200,190201,190202,190203,190204,190205,190206,190207);
DELETE FROM `creature_addon` WHERE `guid` IN (190056,190190,190191,190192,190193,190194,190195,190196,190197,190198,190199,190200,190201,190202,190203,190204,190205,190206,190207);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(190056,0,0,0,1,0,'68327'),(190190,0,0,0,1,0,'68327'),(190191,0,0,0,1,0,'68327'),(190192,0,0,0,1,0,'68327'),
(190193,0,0,0,1,0,'68327'),(190194,0,0,0,1,0,'68327'),(190195,0,0,0,1,0,'68327'),(190196,0,0,0,1,0,'68327'),
(190197,0,0,0,1,0,'68327'),(190198,0,0,0,1,0,'68327'),(190199,0,0,0,1,0,'68327'),(190200,0,0,0,1,0,'68327'),
(190201,0,0,0,1,0,'68327'),(190202,0,0,0,1,0,'68327'),(190203,0,0,0,1,0,'68327'),(190204,0,0,0,1,0,'68327'),
(190205,0,0,0,1,0,'68327'),(190206,0,0,0,1,0,'68327'),(190207,0,0,0,1,0,'68327');
