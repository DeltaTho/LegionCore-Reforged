-- Arathi Highlands: the rare Singer scales with the player instead of keeping level 27, so a player above it no longer finds him
-- gray beside Molok, Kovork and Zalas Witherbark, who match his level.
-- Legion: 81 of the zone's spawned templates scale 25-60 with 7.3.x rows (VerifiedBuild 25996), among them the zone's other rares
-- (Kovork 2603, Molok the Crusher 2604, Zalas Witherbark 2605, Nimar the Slayer 2606: 25-60, delta +2; Fozruk 2611 and
-- Lieutenant Valorcall 2612: +1; Ruul Onestone 2602: 0), and the zone's live quests scale to 60. Singer 2600 (rare, faction 16) has no row.
-- Ours, not sniffed (no source gives his 7.3.5 range; TDB 12.1.0 is after the level squish): 25-60, delta +2, as the sniffed rares
-- beside him. Precedent: 2026_11_16_88 (Hillsbrad rares). Insert-only: Singer has no row today.
DELETE FROM `creature_template_scaling` WHERE `Entry`=2600;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(2600,25,60,2,2,0); -- Singer (rare)
