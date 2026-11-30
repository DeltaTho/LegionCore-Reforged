-- Hillsbrad Foothills: the phased copies of three Forsaken quest NPCs show the player's level like the rest of the zone's quest
-- NPCs, instead of a fixed 19-22: Johnny Awesome 47869 and Master Apothecary Lydon 47900 (the pair standing by the Sludge Fields
-- in phases 5000 and 5003 before and after Stillwater's fight) and Dumass 47444 (summoned by the Skeletal Steed 47445's actionlist
-- 4744500 for Dumass' ride, gives kill credit 47444).
-- Cause: no creature_template_scaling row, so Creature::SelectLevel keeps the template level (see 2026_12_05_20).
-- Source: no sniff of these copies (TDB 12.1.0: ContentTuningID 0). Legion's sniffed rows for the zone's friendly Forsaken quest
-- NPCs are all 15-60, delta 0/0 (VerifiedBuild 25996): Dumass' own spawned template 47681, Melisara 2278, Apothecary Underhill
-- 47432, Captain Keyton 47554, Flesh-Shaper Arnauld 47899, Warden Stillwater 47781. None of the three fights. Insert-only.
-- Not changed: Lydon 48020 and Johnny 48021, the helpers spells 89295/89296 bring for the fight, are guardians (SummonProperties
-- 3045, Flags 0x200 -> UNIT_MASK_GUARDIAN in Map::SummonCreature) and take the player's level in Guardian::InitStats.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (47444,47869,47900);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(47444,15,60,0,0,0), -- Dumass (summoned for his ride)
(47869,15,60,0,0,0), -- Johnny Awesome (phases 5000/5003)
(47900,15,60,0,0,0); -- Master Apothecary Lydon (phases 5000/5003)
