-- Creatures: spawns with their own creature_addon row get the PvP flag (bytes2 byte 1, bit 0x01) of their template.
-- A creature_addon row replaces the template addon whole, so these spawns stood unflagged next to flagged siblings.
-- Each entry's template addon carries PvPFlags bit 1 in TDB 12.1.0 or 4.4.2; TDB 12.1.0's 103 spawn addons of these
-- entries all carry it. Bit-only and idempotent: sheath and other bits stay. 104 spawns, guids as in world_legion.
-- Left out (75): spawns of entries no TDB has (Draenor map 1116: 66, Broken Isles 1220: 8, 1448: 1), UWOW's own data.
UPDATE `creature_addon` SET `bytes2` = `bytes2` | 0x100 WHERE `guid` IN (
  5243,266087,266089,266108, -- 68 Stormwind City Guard
  1821821, -- 821 Captain Danuvin
  1878878, -- 878 Scout Galiaan
  38684, -- 956 Dorin Songblade
  102184,102263,102350,102742, -- 1423 Stormwind Guard
  265269, -- 1432 Renato Gallina
  266022, -- 1477 Christoph Faral
  266023, -- 1478 Aedis Brom
  135747, -- 2492 Lexington Mortaim
  135692, -- 2802 Susan Tillinghast
  134976, -- 2934 Keeper Bel'dugur
  93809, -- 2988 Morin Cloudstalker
  93288, -- 3084 Bluffwatcher
  94436, -- 3447 Pawe Mistrunner
  265278, -- 3518 Thomas Miller
  266026, -- 3520 Ol' Emma
  134961, -- 3547 Hamlin Atkins
  265917, -- 3626 Jenn Langston
  102203, -- 3937 Kira Songshine
  135219, -- 4488 Parqual Fintallas
  135014, -- 4612 Boyle
  135223, -- 4616 Lavinia Crowe
  135327, -- 5624 Undercity Guardian
  135290, -- 5668 Mattie Alred
  135289, -- 5670 Edrick Killian
  135026, -- 5696 Gerard Abernathy
  135027, -- 5698 Joanna Whitehall
  135029, -- 5699 Leona Tharpe
  135492, -- 5701 Selina Pickman
  135491, -- 5706 Davitt Hickson
  135493, -- 5707 Reginald Grimsford
  135478, -- 5731 Apothecary Vallia
  135278, -- 5732 Apothecary Katrina
  135019, -- 5733 Apothecary Lycanus
  135571, -- 5744 Cedric Stumpel
  135474, -- 5747 Hepzibah Sedgewick
  265276, -- 6174 Stephanie Turner
  264947, -- 7790 Orokk Omosh
  134975,135326,135366, -- 7980 Deathguard Elite
  135292, -- 10879 Harbinger Balthazad
  93352, -- 10881 Bluff Runner Windstrider
  265270, -- 12481 Justine Demalier
  264882, -- 13842 Frostwolf Ambassador Rokhstrom
  264505, -- 14376 Scout Manslayer
  94352, -- 14442 Hunter Thunderhorn
  9265, -- 15371 Sunstrider Guardian
  12568, -- 16923 Novice Ranger
  17546,17547, -- 18038 Azuremyst Peacekeeper
  23635, -- 19558 Amilya Airheart
  135297, -- 23713 Kraxx
  56025, -- 26790 Taunka'le Longrunner
  264453, -- 30611 Greela "The Grunt" Crankchain
  1329691, -- 32969 Lor'danel Sentinel
  1329780, -- 32978 Tharnariun Treetender
  146731858, -- 33451 Ashenvale Nightsaber
  135472,135736, -- 36213 Undercity Guardian
  135003, -- 36224 Dark Ranger Clea
  135584, -- 36225 Dark Ranger Anya
  135331, -- 36226 Dark Ranger Cyndia
  265262,265903, -- 37944 Stormwind City Patroller
  1420471, -- 42047 Masha Cliffwalker
  106034,106057, -- 42309 Stormwind Investigator
  96911,96912,230989,265048,265055,265056,265058,265063,265064,265067, -- 42650 Goblin Siegeworker
  265047, -- 42671 Chief Engineer
  96910, -- 42672 Foreman Glibbs
  135341,135342, -- 44004 Gilnean Envoy
  14208078, -- 45552 Pezik Lockfast
  14208077, -- 45566 Tanzi
  131511,131513, -- 47214 Dreadguard
  135222, -- 47587 Archmage Pratt
  94316, -- 51372 Thunder Bluff Wind Rider
  134974,135063, -- 51384 Forsaken Bat
  135006, -- 52317 Mahala Cloudsong
  135008, -- 52319 Mala Skywatcher
  14672564, -- 55522 Sergeant Gorrok
  265927, -- 61837 Leria Nightwind
  220702,220730, -- 67267 Brawl'gar Arena Grunt
  230988, -- 72501 Kor'kron Guard
  351738 -- 81347 Sammy Schrimsher
);
