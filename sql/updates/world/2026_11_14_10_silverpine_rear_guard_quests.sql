-- Silverpine Forest, Forsaken Rear Guard: Steel Thunder (27069), Lost in the Darkness (27093) and It's Only Poisonous if You
-- Ingest It (27088) get their scripts (zone_silverpine_forest.cpp, ported from MoP b179e298 / TrinityCore): Admiral Hatchet lends
-- an Orc Sea Pup that carries the Sea Dog Crates, cut Webbed Victims free an Orc Sea Dog (or a foe), the bush chicken blows up in
-- the Forest Ettin's mouth; the camp's talks (Hatchet and Torok, Wormcrud and the sea dogs, the two "Salty"s).
-- Legion had none of it: no AI on Hatchet, the pup, the crates, the ettin, the chicken, the webs or the sea dogs; Hatchet had no
-- gossip menu (menu 11901 existed without an option); Pick Up Orc Crate (83838) had no script; the pup and the ettin had no vehicle.
-- Replaces/removes Legion rows: creature_template 44914 VehicleId 0 -> 1060, unit_flags -> 33288; 44367 VehicleId 0 -> 1063;
-- 44916 gossip_menu_id 0 -> 11901; ScriptNames on 44912/44914/44915/44916/44935/44941/44942/44367/45498 (none had an AI);
-- vehicle_template_accessory 44914 -> 44915 seats 0-3 (the pup started with four of its five crates; TDB has none, the quest
-- loads one per pickup); npc_spellclick_spells 44914/46598 (players could ride the crate carrier; TDB has no spellclick on it);
-- creature MovementType 0 -> 2 on the two Forest Ettins 128656/128825 (they stood; quest text "the wandering forest ettin").

-- Vehicles the scripts seat crates/chickens on (Legion had VehicleId 0; TDB 4.4.2 and 12.1.0: 1060 pup, 1063 ettin)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_admiral_hatchet', `gossip_menu_id` = 11901 WHERE `entry` = 44916;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_apothecary_wormcrud' WHERE `entry` = 44912;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_salty_rocka' WHERE `entry` = 45498;
UPDATE `creature_template` SET `AIName` = '', `unit_flags` = 33288, `VehicleId` = 1060, `ScriptName` = 'npc_silverpine_orc_sea_pup' WHERE `entry` = 44914;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_orc_crate' WHERE `entry` = 44915;
UPDATE `creature_template` SET `AIName` = '', `VehicleId` = 1063, `ScriptName` = 'npc_silverpine_forest_ettin' WHERE `entry` = 44367;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_mutant_bush_chicken' WHERE `entry` = 44935;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_webbed_victim' WHERE `entry` = 44941;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_orc_sea_dog' WHERE `entry` = 44942;

-- The pup starts empty: crates board one per pickup (Summon Orc Crate 83835). Legion had four crates as accessories on seats 0-3
-- (TDB has none), and players could ride the pup by spellclick 46598 (TDB has no spellclick on it)
DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 44914 AND `accessory_entry` = 44915;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 44914 AND `spell_id` = 46598;

-- The two Forest Ettins walk their sniffed paths with their log (TDB 12.1.0 paths 25704320 / 25717920; Legion's two spawns stand
-- 10 and 14 yards from them, still)
UPDATE `creature` SET `MovementType` = 2, `spawndist` = 0 WHERE `guid` IN (128656, 128825) AND `id` = 44367;
DELETE FROM `creature_addon` WHERE `guid` IN (128656, 128825);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(128656, 1286560, 0, 0, 1, 0, '88361'),
(128825, 1288250, 0, 0, 1, 0, '88361');
DELETE FROM `waypoint_data` WHERE `id` IN (1286560, 1288250);
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(1286560, 1, 818.707, 1677.33, 25.4968, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 2, 790.498, 1643.38, 28.6994, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 3, 818.707, 1677.33, 25.4968, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 4, 820.25, 1719.55, 24.4255, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 5, 818.189, 1748.84, 20.3942, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 6, 792.821, 1781.75, 15.0938, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 7, 818.189, 1748.84, 20.3942, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 8, 820.25, 1719.55, 24.4255, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 9, 818.707, 1677.33, 25.4968, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1286560, 10, 790.498, 1643.38, 28.6994, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 1, 860.453, 1547.99, 33.5612, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 2, 863.394, 1511.96, 37.0839, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 3, 894.108, 1503.59, 36.8251, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 4, 936.399, 1485.24, 39.629, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 5, 952, 1464.76, 42.6205, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 6, 949.054, 1449.93, 44.4414, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 7, 946.674, 1406.7, 43.8125, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 8, 941.361, 1382.5, 45.4426, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 9, 968.085, 1368.38, 47.3521, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 10, 994.679, 1365.31, 46.4665, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 11, 1022.17, 1371.79, 43.734, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 12, 1044.97, 1385.64, 40.3201, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 13, 1075.88, 1403.13, 38.7894, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 14, 1107.28, 1417.12, 38.9636, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 15, 1126.86, 1437.76, 40.3044, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 16, 1143.65, 1465.56, 36.971, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 17, 1164.7, 1494.21, 36.1424, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 18, 1183.27, 1526.79, 34.5579, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 19, 1191.77, 1562.13, 30.1215, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 20, 1187.24, 1596.82, 25.1679, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 21, 1180.39, 1624.58, 25.2064, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 22, 1172.26, 1657.86, 22.8888, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 23, 1179.45, 1696.03, 16.9141, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 24, 1175.39, 1733.19, 13.2885, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 25, 1174.91, 1766.19, 14.3728, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 26, 1195.94, 1792.24, 17.6807, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 27, 1218.25, 1816.79, 12.9966, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 28, 1225.25, 1859.57, 11.2844, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 29, 1213.59, 1900.01, 11.3662, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 30, 1186.21, 1915.47, 10.1847, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 31, 1152.19, 1941.21, 11.1372, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 32, 1118.33, 1922.58, 16.0625, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 33, 1101.97, 1912.06, 18.0452, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 34, 1084.54, 1921.85, 15.5713, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 35, 1058.26, 1901.42, 9.56639, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 36, 1026.38, 1889.16, 8.24628, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 37, 977.476, 1886.24, 9.11645, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 38, 928.488, 1887.07, 2.63381, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 39, 893.693, 1883.17, 3.13961, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 40, 885.464, 1851.93, 4.2465, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 41, 903.932, 1809.15, 8.93354, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 42, 854.278, 1803.49, 7.93678, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 43, 861.115, 1762.9, 13.0679, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 44, 833.828, 1714.58, 20.2507, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 45, 835.399, 1669.13, 24.0522, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1288250, 46, 847.825, 1630.31, 26.2123, 0, 0, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `areatrigger_scripts` WHERE `entry` = 6222;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES (6222, 'at_silverpine_forsaken_rear_guard');

-- Hatchet's option for a new pup while Steel Thunder is in progress (menu 11901 / text 16702 exist in Legion; option missing)
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11901;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11901, 0, 0, 'I seem to have misplaced my sea pup, admiral. Do you have another that you could lend to me?', 45023, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11901;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11901, 0, 0, 0, 9, 0, 27069, 0, 0, 0, 0, '', 'Admiral Hatchet - Show sea pup option while Steel Thunder is in progress');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (83838, 83903);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 83838, 0, 0, 31, 0, 3, 44914, 0, 0, 0, '', 'Pick Up Orc Crate - Target Orc Sea Pup'),
(13, 5, 83903, 0, 0, 31, 0, 3, 44367, 0, 0, 0, '', 'Bush Chicken Explosion! - Target Forest Ettin');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (83838, 83902, 83919);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(83838, 'spell_silverpine_pick_up_orc_crate'),
(83902, 'spell_silverpine_release_diseased_mutant_bush_chicken'),
(83919, 'spell_silverpine_free_webbed_victim_random');

-- Texts (all broadcast texts present in hotfixes_legion.broadcast_text; Legion had no texts for these entries). Legion's
-- creature_text has no TextRange: the scripts send the pup's and the freed sea dog's lines to their player only.
DELETE FROM `creature_text` WHERE `CreatureID` IN (45498, 45497, 44916, 44917, 44912, 44913, 44914, 44942);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(45498, 0, 0, 'Hey over there!  Hey!  Hey!  Over there!  How''sh everything going Gororgararar?', 14, 1, 100, 5, 0, 0, 45623, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 1, 0, 'HA! Shows how much you know.  I left the critter back on the third ship!', 14, 1, 100, 5, 0, 0, 45634, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 2, 0, 'Yoo hoo!  "Shmaltzy!"  Hey, why come your shupplies... Whe... Oh... Um... You got lots of boxes to keep track of...', 14, 1, 100, 5, 0, 0, 45624, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 3, 0, 'I didn''t like that pet anyways.  Beshides... People stop by all the time and give me their pets.  If I lost one, it doesn''t matter, I''ve got dozens more to lose!', 14, 1, 100, 5, 0, 0, 45637, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 4, 0, 'Hey over there!  Hey!  Hey!  Over there!  How''sh everything going Gororgararar?', 14, 1, 100, 5, 0, 0, 45623, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 5, 0, 'My pet! Oh no!  Uh... I am shure that pet is around here somewhere...', 14, 1, 100, 5, 0, 0, 45633, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 6, 0, 'Hey, "Salty" when are you going to get a new name? Thish town ain''t big ''nough for two of ussh...', 14, 1, 100, 5, 0, 0, 45621, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 7, 0, 'Wait... Where is my pet?  It''s gone! No need to panic... Just need a quick drink and I can figure out where he went to.', 14, 1, 100, 5, 0, 0, 45636, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 8, 0, '"Malty!"  Hey, "Malty!"  I thought you were going to get us shome more booze!  What''sh the hold up?', 14, 1, 100, 5, 0, 0, 45626, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45498, 9, 0, 'I didn''t like that pet anyways.  Beshides... People stop by all the time and give me their pets.  If I lost one, it doesn''t matter, I''ve got dozens more to lose!', 14, 1, 100, 5, 0, 0, 45637, 0, 0, 0, '"Salty" Rocka - Forsaken Rear Guard'),
(45497, 0, 0, 'Hey, shtop bothering me.  You''re a dishgrace to us all.  You can''t even hold onto your own petsh!', 14, 1, 100, 5, 0, 0, 45631, 0, 0, 0, '"Salty" Gorgar - Forsaken Rear Guard'),
(45497, 1, 0, 'Maybe you should worry about your pet and not me!  I''m taking care of my bushinesh jusht fine!', 14, 1, 100, 5, 0, 0, 45628, 0, 0, 0, '"Salty" Gorgar - Forsaken Rear Guard'),
(45497, 2, 0, 'Hey, shtop bothering me.  You''re a dishgrace to us all.  You can''t even hold onto your own petsh!', 14, 1, 100, 5, 0, 0, 45631, 0, 0, 0, '"Salty" Gorgar - Forsaken Rear Guard'),
(45497, 3, 0, 'It''s "Salty!"  I got here firsht!  I got off the boat and onto land firsht!  I called the name "Salty."  Hey... Where''s your pet at?', 14, 1, 100, 5, 0, 0, 45627, 0, 0, 0, '"Salty" Gorgar - Forsaken Rear Guard'),
(45497, 4, 0, '"Shalty."  That''s my name!  Your name should be "I can''t hold onto petsh."  I can''t believe anyone would trusht you with a beasht.', 14, 1, 100, 5, 0, 0, 45629, 0, 0, 0, '"Salty" Gorgar - Forsaken Rear Guard'),
(44916, 0, 0, 'Who''s not drunk, Torok?', 12, 1, 100, 0, 0, 0, 45018, 0, 0, 0, 'Admiral Hatchet - Forsaken Rear Guard'),
(44916, 1, 0, 'Yes.', 12, 1, 100, 0, 0, 0, 45020, 0, 0, 0, 'Admiral Hatchet - Forsaken Rear Guard'),
(44917, 0, 0, 'Including me?', 12, 1, 100, 0, 0, 0, 45019, 0, 0, 0, 'Warlord Torok - Forsaken Rear Guard'),
(44917, 1, 0, '<hic!> Well... Let''s see... By my count, nobody. The whole crew''s drunk out of their gourds, admiral... ''cept the sea pups... <hic!>', 12, 1, 100, 0, 0, 0, 45021, 0, 0, 0, 'Warlord Torok - Forsaken Rear Guard'),
(44912, 0, 0, 'Touch my chicken and I will kill you in your sleep. Am I understood?', 12, 1, 100, 1, 0, 0, 45069, 0, 0, 0, 'Apothecary Wormcrud - Forsaken Rear Guard'),
(44913, 0, 0, 'What''sh with the huuuuge bush chick-a-doodle?', 12, 1, 100, 1, 0, 0, 45061, 0, 0, 0, 'Orc Sea Dog - Forsaken Rear Guard'),
(44913, 1, 0, 'It''sh makin'' me hungry... why''s it shooo big? You shome kind of idiot or shomething? Makin'' a chicken sho big... Who doesh that?', 12, 1, 100, 1, 0, 0, 45062, 0, 0, 0, 'Orc Sea Dog - Forsaken Rear Guard'),
(44913, 2, 0, 'Forshaken do... that''sh who...It''sh sho big... Look at it''sh big shtupid neck. I jusht want to choke it to death!', 12, 1, 100, 1, 0, 0, 45063, 0, 0, 0, 'Orc Sea Dog - Forsaken Rear Guard'),
(44914, 0, 0, 'Where to going, captain?', 12, 0, 100, 66, 0, 0, 44990, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 1, 0, 'OOF! Maybe trow little softer, captain?', 12, 1, 100, 0, 0, 0, 44992, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 2, 0, 'Heavy... no can see notin.', 12, 1, 100, 0, 0, 0, 44993, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 3, 0, 'Captain, pup need help!', 12, 1, 100, 0, 0, 0, 44996, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 4, 0, 'Please, captain, I can put box down?', 12, 1, 100, 0, 0, 0, 44999, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 5, 0, 'NO MORE! DIS IS MAXI... MAXIMO... ME... DIS TOO MUCH!', 12, 1, 100, 0, 0, 0, 45003, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 6, 0, 'Where to put? Dey falling! HELP!', 12, 1, 100, 0, 0, 0, 45025, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44914, 7, 0, 'OOF!', 12, 1, 100, 0, 0, 0, 45024, 0, 0, 0, 'Orc Sea Pup - Steel Thunder'),
(44942, 0, 0, 'We gotta find the matriarch of this operation and end her!', 12, 1, 100, 5, 0, 0, 45079, 0, 0, 0, 'Orc Sea Dog - Lost in the Darkness'),
(44942, 0, 1, 'Thank you, friend. Let''s kill us some overgrown... spiders. Sounded better in my head.', 12, 1, 100, 5, 0, 0, 45078, 0, 0, 0, 'Orc Sea Dog - Lost in the Darkness'),
(44942, 0, 2, 'I need a drink!', 12, 1, 100, 5, 0, 0, 45080, 0, 0, 0, 'Orc Sea Dog - Lost in the Darkness'),
(44942, 0, 3, 'Welcome to the party, $g pal:lady;!', 12, 1, 100, 5, 0, 0, 45077, 0, 0, 0, 'Orc Sea Dog - Lost in the Darkness');

-- The five Sea Dog Crates of the sniff Legion lacks (TDB 12.1.0 has 16 on the beachhead; Legion's 11 are the other 11, same spots)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25940100 AND 25940104;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(25940100, 205165, 0, 130, 928, 1, 1, '', 871.465, 1811.12, 8.5598, 0, 0, 0, 0, 1, 120, 255, 1),
(25940101, 205165, 0, 130, 928, 1, 1, '', 916.92, 1762.89, 15.9346, 0, 0, 0, 0, 1, 120, 255, 1),
(25940102, 205165, 0, 130, 928, 1, 1, '', 875.01, 1889.36, 1.28359, 0, 0, 0, 0, 1, 120, 255, 1),
(25940103, 205165, 0, 130, 928, 1, 1, '', 966.993, 1792.36, 14.4311, 2.18166, 0, 0, 0.887011, 0.461749, 120, 255, 1),
(25940104, 205165, 0, 130, 928, 1, 1, '', 890.12, 1817.2, 8.80676, 4.7822, 0, 0, -0.681998, 0.731354, 120, 255, 1);
