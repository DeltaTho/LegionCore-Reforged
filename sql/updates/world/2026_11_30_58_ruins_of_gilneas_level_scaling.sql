-- Ruins of Gilneas (zone 4706): the zone's quest NPCs and named mobs scale with the player like the rest of the zone (10-60).
-- Playtest report: Master Sergeant Pietro Zaren stayed level 15 while the Worgen Rushers, 7th Legion Submariners, Bloodfang
-- Scouts etc. around him scale 10-60. In this core only creature_template_scaling makes a creature level-scale
-- (Creature::SelectLevel via CreatureTemplate::levelScaling); SandboxScalingID is only sent to the client.
-- Evidence that 7.3.5 scaled these too:
-- * Retail 7.3.x sniffs (TrinityCore creature_template_scaling, builds 25996-27980) give scaled Cataclysm zones one range for
--   hostile mobs and quest NPCs alike: Silverpine 10-60 (17 sniffed templates, e.g. 45198, 45711, 46483), Hillsbrad 15-60
--   for quest givers (Warden Stillwater 47781, Apothecary Underhill 47432, Captain Keyton 47554 ...), Gilneas 5-20 for
--   quest givers (Gwen Armstead 34571, Krennan Aranas 36132, Prince Liam 36190 ...). Templates without a row in those zones
--   are unsniffed, not unscaled. Legion's own 4706 rows already put the zone's other mobs at 10-60.
-- * TDB 12.1 (retail 12.x): these six share ContentTuningID 7 with the Worgen Rushers (45375) and 7th Legion Submariners
--   (45403/45539) on difficulty 1, i.e. Blizzard tunes them with the zone.
-- Left fixed (lead): Forward Commander Onslaught 45315/45534 (75), High Commander Halford Wyrmbane 45425 (80-81), Bat Handler
-- Doomair 45479 (flight master, -1 rule), Lord Hiram Creed 57802 (85), bunnies/triggers and the Docile Sheep.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (44369, 45312, 45314, 45389, 45405, 45532);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(44369, 10, 60, 0, 0, 0, NULL), -- Lord Godfrey (quest 27406 spellclick credit)
(45312, 10, 60, 0, 0, 0, NULL), -- Deathstalker Commander Belmont (quest giver)
(45314, 10, 60, 0, 0, 0, NULL), -- Arthura
(45389, 10, 60, 0, 0, 0, NULL), -- Captain Rutsak (quest giver)
(45405, 10, 60, 0, 0, 0, NULL), -- Master Sergeant Pietro Zaren (hostile, Vengeance for Our Soldiers)
(45532, 10, 60, 0, 0, 0, NULL); -- Forsaken Vanguard (second template; 45280 is already 10-60)
