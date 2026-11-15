-- Hillsbrad Foothills: the rares Maggarrak and Ro'Bark and the Hammerhead Sharks scale with the player instead of keeping a fixed
-- level (28, 22 and 31-32), so a player above it no longer finds them gray beside mobs that match his level.
-- Legion: 116 of the zone's spawned templates scale 15-60 with 7.3.x rows (VerifiedBuild 25996-26365), among them the other
-- Alterac rares (Gravis Slipknot 14221, Araga 14222, Cranky Benj 14223, Tamra Stormpike 14275, Scargil 14276, Creepthess 14279,
-- Big Samras 14280, Jimmy the Bleeder 14281: all 15-60, delta +2), and the zone's quests scale to 60. These three have no row.
-- Ours, not sniffed (no source gives their 7.3.5 range): the two rares follow their Alterac siblings (15-60, +2); the shark has 4
-- of its 5 spawns in the Wetlands, which scale 20-60, and one off the Hillsbrad coast, so it takes 20-60 (no delta). Precedent:
-- 2026_11_13_09 (Tirisfal), 2026_11_14_73 (Silverpine).
-- Also the Water Elemental 46820 (16-17) that a Dalaran Summoner 2358 calls at 40% health (87179, summoned with no level of its
-- own): it takes its summoner's sniffed row (10-60, delta 0/+1) so it is not a gray add beside him. 87179 is cast by nothing
-- else, and 46820 has no spawns. Insert-only: none of the four has a row today.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (2258,5185,14278,46820);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(2258,15,60,2,2,0),  -- Maggarrak (rare)
(5185,20,60,0,0,0),  -- Hammerhead Shark
(14278,15,60,2,2,0), -- Ro'Bark (rare)
(46820,10,60,0,1,0); -- Water Elemental (Dalaran Summoner's summon)
