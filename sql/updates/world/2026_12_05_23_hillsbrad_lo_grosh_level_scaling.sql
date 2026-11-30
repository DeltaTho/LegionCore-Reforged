-- Hillsbrad Foothills (Alterac Mountains): the rare Lo'Grosh 2453 scales with the player like the other Alterac rares instead of
-- keeping level 27.
-- Cause: no creature_template_scaling row, so Creature::SelectLevel keeps the template level (see 2026_12_05_20).
-- Source: not sniffed (TDB 12.1.0: ContentTuningID 0). The other rares of the zone are sniffed 15-60, delta +2 (VerifiedBuild 25996:
-- Gravis Slipknot 14221, Araga 14222, Cranky Benj 14223, Tamra Stormpike 14275, Scargil 14276, Creepthess 14279, Big Samras 14280,
-- Jimmy the Bleeder 14281); 2026_11_16_88 gave Maggarrak 2258 and Ro'Bark 14278 the same. Insert-only.
-- Left as it is: his faction 32 (neutral prey; mop_world and the Crushridge ogres have 45, hostile). Not a scaling matter.
DELETE FROM `creature_template_scaling` WHERE `Entry`=2453;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(2453,15,60,2,2,0); -- Lo'Grosh (rare)
