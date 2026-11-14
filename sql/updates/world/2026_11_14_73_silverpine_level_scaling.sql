-- Silverpine Forest / Ruins of Gilneas: the zone's hostile mobs that kept a fixed level now scale with the player from 10 to
-- 60, like the 84 Silverpine templates that already have a row (28 of them with a 7.3.x VerifiedBuild, 25996-27980) and like
-- the zone's quests (QuestMaxScalingLevel 60). Without it a player above level 20 finds Ambermill, the rares and the Ruins of
-- Gilneas mobs gray while the wolves and bears around them match his level.
-- Ours, not sniffed: no sniff or TDB gives these entries' 7.3.5 range (TDB 12.1.0 is after the level squish). It follows the
-- zone's own rows and the project's precedent (2026_10_28_08 Sunstrider Isle, 2026_10_28_22 Eversong, 2026_11_13_09 Tirisfal).
-- Also the mobs and soldiers the arc sections spawn: the Forsaken Front (both sides of its fights, the catapults and its
-- provisioner, like Legion's own Forsaken Troopers 44732/44733 and vendors, which scale 10-60), the Ambermill dimension's
-- vanguards, catapults and mages (level 1 and 17-21 today) and the Battlefront's Forsaken Mages and Archmage Ataeric (level 1).
-- Left fixed on purpose: friendly guards (Dark Ranger 44632, Dreadguard 44911 / 51855), Lord Hiram Creed 57802 (level 85 rare),
-- critters; the Battlefront fighters (45532, 45855, 45882, 45883, 45995, 45996, 46057), level 16-20 on both sides of their
-- fight; leaders Legion keeps high (Forward Commander Onslaught 45534 like Legion's 45315, Halford Wyrmbane 45425, Cromush
-- 45593 / 46125, Godfrey 45622), the flight master 45479, the scene actors of the arc scripts (Godfrey, Ashbury, Walden,
-- Agatha, Daschla, Arthura, Torok and Hatchet copies, as Legion keeps its own scene copies 45605-45612 fixed), Master Forteski
-- and his troopers, triggers, bunnies and portals. Insert-only: none of these entries has a row today.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN
(1888, 1889, 1913, 1914, 3577, 3578, 12123, 12431, 12433, 46981, 46992, 47003, 47008, 47009, 47015, 47023,
 45292, 45403, 45481, 45483, 45499, 45536, 45537, 45538,
 45280, 45282, 45301, 45313, 45345, 45374, 45375, 45376, 45484, 45533, 45535, 45539, 51192,
 1920, 45762, 45763, 45777, 45778, 45781, 46048, 46049);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(1888, 10, 60, 0, 0, 0), -- Ambermill Watcher
(1889, 10, 60, 0, 0, 0), -- Ambermill Witchalok
(1913, 10, 60, 0, 0, 0), -- Ambermill Warder
(1914, 10, 60, 0, 0, 0), -- Ambermill Magister
(3577, 10, 60, 0, 0, 0), -- Ambermill Brewmaster
(3578, 10, 60, 0, 0, 0), -- Ambermill Miner
(12123, 10, 60, 0, 0, 0), -- Reef Shark
(12431, 10, 60, 0, 0, 0), -- Gorefang (rare)
(12433, 10, 60, 0, 0, 0), -- Krethis the Shadowspinner (rare)
(46981, 10, 60, 0, 0, 0), -- Nightlash (rare)
(46992, 10, 60, 0, 0, 0), -- Berard the Moon-Crazed (rare)
(47003, 10, 60, 0, 0, 0), -- Bolgaff (rare)
(47008, 10, 60, 0, 0, 0), -- Fenwick Thatros (rare)
(47009, 10, 60, 0, 0, 0), -- Aquarius the Unbound (rare)
(47015, 10, 60, 0, 0, 0), -- Lost Son of Arugal (rare)
(47023, 10, 60, 0, 0, 0), -- Thule Ravenclaw (rare)
(45292, 10, 60, 0, 0, 0), -- Worgen Rebel (Ruins of Gilneas)
(45403, 10, 60, 0, 0, 0), -- 7th Legion Submariner
(45481, 10, 60, 0, 0, 0), -- Bloodfang Scout
(45483, 10, 60, 0, 0, 0), -- Worgen Battlemage
(45499, 10, 60, 0, 0, 0), -- Gilnean Warhound
(45536, 10, 60, 0, 0, 0), -- Bloodfang Scout
(45537, 10, 60, 0, 0, 0), -- Worgen Battlemage
(45538, 10, 60, 0, 0, 0), -- Gilnean Warhound
(45280, 10, 60, 0, 0, 0), -- Forsaken Vanguard (Forsaken Front)
(45282, 10, 60, 0, 0, 0), -- Forsaken Catapult
(45301, 10, 60, 0, 0, 0), -- Korok the Colossus
(45313, 10, 60, 0, 0, 0), -- Deathstalker (Forward Command)
(45345, 10, 60, 0, 0, 0), -- Abomination (Forsaken Front)
(45374, 10, 60, 0, 0, 0), -- Forsaken Blightspreader
(45375, 10, 60, 0, 0, 0), -- Worgen Rusher
(45376, 10, 60, 0, 0, 0), -- Forsaken Sharpshooter
(45484, 10, 60, 0, 0, 0), -- Provisioner Angelus
(45533, 10, 60, 0, 0, 0), -- Forsaken Catapult
(45535, 10, 60, 0, 0, 0), -- Worgen Rusher
(45539, 10, 60, 0, 0, 0), -- 7th Legion Submariner
(51192, 10, 60, 0, 0, 0), -- Forsaken Blightspreader
(1920, 10, 60, 0, 0, 0), -- Ambermill Spellscribe (Ambermill dimension)
(45762, 10, 60, 0, 0, 0), -- Forsaken Vanguard
(45763, 10, 60, 0, 0, 0), -- Forsaken Catapult
(45777, 10, 60, 0, 0, 0), -- Forsaken Vanguard
(45778, 10, 60, 0, 0, 0), -- Forsaken Catapult
(45781, 10, 60, 0, 0, 0), -- Ambermill Mage
(46048, 10, 60, 0, 0, 0), -- Forsaken Mage (Battlefront)
(46049, 10, 60, 0, 0, 0); -- Archmage Ataeric (Battlefront)
