-- Gathering nodes give their herb (user report B18, 2026-12-06: "When picking peacebloom, peacebloom didn't enter my bags
-- and they were not full. For some reason I have 22 earthroot and no peacebloom or silverleaf").
--
-- Cause: a gathering node (gameobject_template.type 50) is looted from gameobject_loot_template under its Data1
-- (gatheringNode.chestLoot: GameObjectTemplate::GetLootId, GameObjectData.cpp:216; Player::SendLoot, Player.cpp:12003-12050).
-- There is no other source (no DB2 table, no skill table, no fallback). 152 of the 195 loot ids the 233 type-50 templates
-- name have no row at all, Peacebloom's 1415 and Silverleaf's 1414 among them: the node opens, the loot is empty.
--   SELECT COUNT(DISTINCT t.Data1) FROM gameobject_template t WHERE t.type = 50 AND t.Data1 <> 0
--     AND NOT EXISTS (SELECT 1 FROM gameobject_loot_template l WHERE l.Entry = t.Data1);        -- 152
--
-- Fix: the rows of TDB 12.1.0 (TDB_full_world_1210.26091_2026_09_09, gameobject_loot_template) for the 60 of those loot
-- ids it has rows for, copied as they are (ItemType 0 -> Item; chance, quest flag, loot mode, group and counts unchanged).
-- For each of them a TDB gameobject_template row of the same node entry names the same loot id (TDB 12.1 type 50, or
-- TDB 4.4.2 type 3), and every item exists in the 7.3.5 ItemSparse. TDB 4.4.2 holds the same rows, except Fadeleaf
-- (item 3318 there, a typo for 3818). TDB has no conditions on any of these loot ids; Legion has none either.
-- Checked fact: none of the 60 loot ids below has a row today -
--   SELECT COUNT(*) FROM gameobject_loot_template WHERE Entry IN (<the ids below>);              -- 0
-- so each DELETE removes nothing on first apply and only makes the file repeatable. No existing row is touched.
-- Counts: TDB gives the pre-Legion herbs 1-3 on their old loot ids, the pre-6.0 value. Here the main herb of the 17
-- classic, Outland and Northrend nodes below is 1-8 instead (ours, not TDB): archived Wowhead object pages from 7.3.5
-- live (April-June 2018: Earthroot, Peacebloom, Mageroyal, Felweed, Goldclover) show stack 1-8, and Legion's own rows
-- (Earthroot 1619, Fool's Cap 221547) already give 1-8. Retail scaled the count with skill; no source gives the curve.
-- Each block: loot id, then the Legion node templates that use it (entry, name, spawns in world_legion).


-- ---- Classic herbs still on their pre-7.x loot ids ----
-- 1414: 1617 Silverleaf (387 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 1414;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(1414, 765, 0, 0, 100, 0, 1, 0, 1, 8, 'Silverleaf - Silverleaf'),
(1414, 5056, 0, 0, 40, 1, 1, 0, 1, 1, 'Silverleaf - Root Sample');
-- 1415: 1618 Peacebloom (291 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 1415;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(1415, 2447, 0, 0, 100, 0, 1, 0, 1, 8, 'Peacebloom - Peacebloom');
-- 1417: 1620 Mageroyal (251 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 1417;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(1417, 785, 0, 0, 100, 0, 1, 0, 1, 8, 'Mageroyal - Mageroyal'),
(1417, 2452, 0, 0, 20, 0, 1, 0, 1, 2, 'Mageroyal - Swiftthistle');
-- 1418: 1621 Briarthorn (224 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 1418;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(1418, 2450, 0, 0, 100, 0, 1, 0, 1, 8, 'Briarthorn - Briarthorn'),
(1418, 2452, 0, 0, 40, 0, 1, 0, 1, 2, 'Briarthorn - Swiftthistle');
-- 1419: 1622 Bruiseweed (191 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 1419;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(1419, 2453, 0, 0, 100, 0, 1, 0, 1, 8, 'Bruiseweed - Bruiseweed');

-- ---- Classic herbs on the 7.x loot ids (51479-51497) ----
-- 51479: 2045 Stranglekelp (258 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51479;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51479, 3820, 0, 0, 100, 0, 1, 0, 1, 8, 'Stranglekelp - Stranglekelp');
-- 51480: 1628 Grave Moss (34 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51480;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51480, 3369, 0, 0, 100, 0, 1, 0, 1, 8, 'Grave Moss - Grave Moss');
-- 51481: 1623 Wild Steelbloom (113 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51481;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51481, 3355, 0, 0, 100, 0, 1, 0, 1, 8, 'Wild Steelbloom - Wild Steelbloom');
-- 51482: 1624 Kingsblood (150 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51482;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51482, 3356, 0, 0, 100, 0, 1, 0, 1, 8, 'Kingsblood - Kingsblood');
-- 51483: 2041 Liferoot (147 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51483;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51483, 3357, 0, 0, 100, 0, 1, 0, 1, 8, 'Liferoot - Liferoot');
-- 51484: 2042 Fadeleaf (101 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51484;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51484, 3818, 0, 0, 100, 0, 1, 0, 1, 8, 'Fadeleaf - Fadeleaf');
-- 51485: 2046 Goldthorn (107 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51485;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51485, 3821, 0, 0, 100, 0, 1, 0, 1, 8, 'Goldthorn - Goldthorn');
-- 51486: 2043 Khadgar's Whisker (246 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51486;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51486, 3358, 0, 0, 100, 0, 1, 0, 1, 8, 'Khadgar''s Whisker - Khadgar''s Whisker');
-- 51487: 2044 Dragon's Teeth (9 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51487;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51487, 3819, 0, 0, 100, 0, 1, 0, 1, 8, 'Dragon''s Teeth - Dragon''s Teeth');
-- 51488: 2866 Firebloom (103 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51488;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51488, 4625, 0, 0, 100, 0, 1, 0, 1, 8, 'Firebloom - Firebloom');
-- 51490: 142142 Sungrass (291 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51490;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51490, 8838, 0, 0, 100, 0, 1, 0, 1, 8, 'Sungrass - Sungrass');
-- 51491: 142143 Blindweed (74 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51491;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51491, 8839, 0, 0, 100, 0, 1, 0, 1, 8, 'Blindweed - Blindweed');
-- 51492: 142144 Ghost Mushroom (27 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51492;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51492, 8845, 0, 0, 100, 0, 1, 0, 1, 6, 'Ghost Mushroom - Ghost Mushroom');
-- 51493: 142145 Gromsblood (78 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51493;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51493, 8846, 0, 0, 100, 0, 1, 0, 1, 8, 'Gromsblood - Gromsblood');
-- 51494: 176583 Golden Sansam (246 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51494;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51494, 13464, 0, 0, 100, 0, 1, 0, 1, 8, 'Golden Sansam - Golden Sansam');
-- 51495: 176584 Dreamfoil (184 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51495;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51495, 13463, 0, 0, 100, 0, 1, 0, 1, 8, 'Dreamfoil - Dreamfoil');
-- 51496: 176586 Mountain Silversage (154 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51496;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51496, 13465, 0, 0, 100, 0, 1, 0, 1, 8, 'Mountain Silversage - Mountain Silversage');
-- 51497: 176587 Sorrowmoss (30 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51497;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51497, 13466, 0, 0, 100, 0, 1, 0, 1, 8, 'Sorrowmoss - Sorrowmoss');

-- ---- Outland herbs ----
-- 18009: 181166 Bloodthistle (47 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 18009;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(18009, 22710, 0, 0, 100, 0, 1, 0, 1, 8, 'Bloodthistle - Bloodthistle');
-- 18114: 181276 Flame Cap (29 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 18114;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(18114, 22788, 0, 0, 100, 0, 1, 0, 1, 3, 'Flame Cap - Flame Cap'),
(18114, 22794, 0, 0, 2, 0, 1, 0, 1, 1, 'Flame Cap - Fel Lotus'),
(18114, 35229, 0, 0, 25, 1, 1, 0, 1, 1, 'Flame Cap - Nether Residue');
-- 51499: 181271 Dreaming Glory (292 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51499;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51499, 22575, 0, 0, 15, 0, 1, 0, 1, 3, 'Dreaming Glory - Mote of Life'),
(51499, 22786, 0, 0, 100, 0, 1, 0, 1, 8, 'Dreaming Glory - Dreaming Glory'),
(51499, 22794, 0, 0, 3, 0, 1, 0, 1, 4, 'Dreaming Glory - Fel Lotus'),
(51499, 35229, 0, 0, 40, 1, 1, 0, 1, 1, 'Dreaming Glory - Nether Residue');
-- 51500: 181270 Felweed (413 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51500;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51500, 22575, 0, 0, 15, 0, 1, 0, 1, 2, 'Felweed - Mote of Life'),
(51500, 22785, 0, 0, 100, 0, 1, 0, 1, 8, 'Felweed - Felweed'),
(51500, 22794, 0, 0, 2, 0, 1, 0, 1, 1, 'Felweed - Fel Lotus'),
(51500, 24401, 0, 0, 10, 0, 1, 0, 1, 3, 'Felweed - Unidentified Plant Parts');
-- 51501: 181277 Terocone (107 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51501;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51501, 22575, 0, 0, 15, 0, 1, 0, 1, 3, 'Terocone - Mote of Life'),
(51501, 22789, 0, 0, 100, 0, 1, 0, 1, 8, 'Terocone - Terocone'),
(51501, 22794, 0, 0, 3, 0, 1, 0, 1, 1, 'Terocone - Fel Lotus'),
(51501, 35229, 0, 0, 25, 1, 1, 0, 1, 1, 'Terocone - Nether Residue');
-- 51502: 181275 Ragveil (50 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51502;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51502, 22575, 0, 0, 15, 0, 1, 0, 1, 3, 'Ragveil - Mote of Life'),
(51502, 22787, 0, 0, 100, 0, 1, 0, 1, 8, 'Ragveil - Ragveil'),
(51502, 22794, 0, 0, 2, 0, 1, 0, 1, 1, 'Ragveil - Fel Lotus'),
(51502, 24401, 0, 0, 10, 0, 1, 0, 1, 3, 'Ragveil - Unidentified Plant Parts');
-- 51503: 181278 Ancient Lichen (47 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51503;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51503, 22790, 0, 0, 100, 0, 1, 0, 1, 8, 'Ancient Lichen - Ancient Lichen'),
(51503, 22794, 0, 0, 2, 0, 1, 0, 1, 1, 'Ancient Lichen - Fel Lotus'),
(51503, 35229, 0, 0, 25, 1, 1, 0, 1, 1, 'Ancient Lichen - Nether Residue');
-- 51505: 181279 Netherbloom (68 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51505;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51505, 22576, 0, 0, 15, 0, 1, 0, 1, 3, 'Netherbloom - Mote of Mana'),
(51505, 22791, 0, 0, 100, 0, 1, 0, 1, 8, 'Netherbloom - Netherbloom'),
(51505, 22794, 0, 0, 3, 0, 1, 0, 1, 1, 'Netherbloom - Fel Lotus'),
(51505, 35229, 0, 0, 25, 1, 1, 0, 1, 1, 'Netherbloom - Nether Residue');
-- 51506: 181280 Nightmare Vine (52 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51506;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51506, 22792, 0, 0, 100, 0, 1, 0, 1, 8, 'Nightmare Vine - Nightmare Vine'),
(51506, 22794, 0, 0, 3, 0, 1, 0, 1, 4, 'Nightmare Vine - Fel Lotus'),
(51506, 35229, 0, 0, 40, 1, 1, 0, 1, 1, 'Nightmare Vine - Nether Residue');

-- ---- Northrend herbs ----
-- 25094: 190173 Frozen Herb (135 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 25094;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(25094, 36901, 0, 0, 60, 0, 1, 1, 1, 3, 'Frozen Herb - Goldclover'),
(25094, 36904, 0, 0, 20, 0, 1, 1, 1, 3, 'Frozen Herb - Tiger Lily'),
(25094, 36907, 0, 0, 20, 0, 1, 1, 1, 3, 'Frozen Herb - Talandra''s Rose');
-- 25095: 190175 Frozen Herb (122 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 25095;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(25095, 36901, 0, 0, 60, 0, 1, 1, 1, 4, 'Frozen Herb - Goldclover'),
(25095, 36904, 0, 0, 20, 0, 1, 1, 1, 4, 'Frozen Herb - Tiger Lily'),
(25095, 36907, 0, 0, 20, 0, 1, 1, 1, 4, 'Frozen Herb - Talandra''s Rose');
-- 51507: 189973 Goldclover (199 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51507;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51507, 36901, 0, 0, 100, 0, 1, 0, 1, 8, 'Goldclover - Goldclover'),
(51507, 36908, 0, 0, 5, 0, 1, 0, 1, 1, 'Goldclover - Frost Lotus'),
(51507, 37704, 0, 0, 20, 0, 1, 0, 1, 3, 'Goldclover - Crystallized Life'),
(51507, 37921, 0, 0, 35, 0, 1, 0, 1, 3, 'Goldclover - Deadnettle');
-- 51508: 190170 Talandra's Rose (71 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51508;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51508, 36907, 0, 0, 100, 0, 1, 0, 1, 8, 'Talandra''s Rose - Talandra''s Rose'),
(51508, 36908, 0, 0, 5, 0, 1, 0, 1, 1, 'Talandra''s Rose - Frost Lotus'),
(51508, 37704, 0, 0, 20, 0, 1, 0, 1, 3, 'Talandra''s Rose - Crystallized Life'),
(51508, 37921, 0, 0, 35, 0, 1, 0, 1, 3, 'Talandra''s Rose - Deadnettle');
-- 51509: 190169 Tiger Lily (134 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51509;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51509, 36904, 0, 0, 100, 0, 1, 0, 1, 8, 'Tiger Lily - Tiger Lily'),
(51509, 36908, 0, 0, 5, 0, 1, 0, 1, 1, 'Tiger Lily - Frost Lotus'),
(51509, 37704, 0, 0, 20, 0, 1, 0, 1, 3, 'Tiger Lily - Crystallized Life'),
(51509, 37921, 0, 0, 35, 0, 1, 0, 1, 3, 'Tiger Lily - Deadnettle');
-- 51511: 191019 Adder's Tongue (78 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51511;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51511, 36903, 0, 0, 100, 0, 1, 0, 1, 8, 'Adder''s Tongue - Adder''s Tongue'),
(51511, 36908, 0, 0, 5, 0, 1, 0, 1, 1, 'Adder''s Tongue - Frost Lotus'),
(51511, 37704, 0, 0, 25, 0, 1, 0, 1, 3, 'Adder''s Tongue - Crystallized Life');
-- 51512: 190172 Icethorn (142 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51512;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51512, 36906, 0, 0, 100, 0, 1, 0, 1, 8, 'Icethorn - Icethorn'),
(51512, 36908, 0, 0, 5, 0, 1, 0, 1, 3, 'Icethorn - Frost Lotus'),
(51512, 37704, 0, 0, 25, 0, 1, 0, 1, 3, 'Icethorn - Crystallized Life');
-- 51513: 190171 Lichbloom (173 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51513;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51513, 36905, 0, 0, 100, 0, 1, 0, 1, 8, 'Lichbloom - Lichbloom'),
(51513, 36908, 0, 0, 5, 0, 1, 0, 1, 1, 'Lichbloom - Frost Lotus'),
(51513, 37704, 0, 0, 25, 0, 1, 0, 1, 3, 'Lichbloom - Crystallized Life');

-- ---- Cataclysm herbs ----
-- 34868: 206085 Frozen Herb (20 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 34868;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(34868, 785, 0, 0, 33.4, 0, 1, 1, 1, 3, 'Frozen Herb - Mageroyal'),
(34868, 2450, 0, 0, 33.35, 0, 1, 1, 1, 3, 'Frozen Herb - Briarthorn'),
(34868, 2453, 0, 0, 33.35, 0, 1, 1, 1, 3, 'Frozen Herb - Bruiseweed');
-- 51514: 202747 Cinderbloom (131 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51514;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51514, 52329, 0, 0, 25, 0, 1, 0, 1, 4, 'Cinderbloom - Volatile Life'),
(51514, 52983, 0, 0, 100, 0, 1, 0, 2, 4, 'Cinderbloom - Cinderbloom'),
(51514, 63122, 0, 0, 10, 0, 1, 0, 1, 1, 'Cinderbloom - Lifegiving Seed');
-- 51515: 202749 Azshara's Veil (44 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 51515;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(51515, 52329, 0, 0, 25, 0, 1, 0, 1, 4, 'Azshara''s Veil - Volatile Life'),
(51515, 52985, 0, 0, 100, 0, 1, 0, 2, 4, 'Azshara''s Veil - Azshara''s Veil'),
(51515, 63122, 0, 0, 10, 0, 1, 0, 1, 1, 'Azshara''s Veil - Lifegiving Seed');

-- ---- Pandaria herbs ----
-- 40321: 209349 Green Tea Leaf (2065 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 40321;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(40321, 72234, 0, 0, 100, 0, 1, 0, 1, 8, 'Green Tea Leaf - Green Tea Leaf'),
(40321, 72238, 0, 0, 1.1, 0, 1, 0, 1, 2, 'Green Tea Leaf - Golden Lotus'),
(40321, 89640, 0, 0, 10, 0, 1, 0, 2, 3, 'Green Tea Leaf - Life Spirit'),
(40321, 89641, 0, 0, 8, 0, 1, 0, 1, 1, 'Green Tea Leaf - Water Spirit');
-- 40325: 209350 Silkweed (306 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 40325;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(40325, 72235, 0, 0, 100, 0, 1, 0, 1, 4, 'Silkweed - Silkweed'),
(40325, 72238, 0, 0, 1.1, 0, 1, 0, 1, 2, 'Silkweed - Golden Lotus'),
(40325, 89640, 0, 0, 10, 0, 1, 0, 2, 3, 'Silkweed - Life Spirit'),
(40325, 89641, 0, 0, 8, 0, 1, 0, 1, 1, 'Silkweed - Water Spirit');
-- 44457: 214510 Sha-Touched Herb (84 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 44457;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(44457, 72234, 0, 0, 33, 0, 1, 1, 1, 9, 'Sha-Touched Herb - Green Tea Leaf'),
(44457, 79010, 0, 0, 17, 0, 1, 1, 1, 9, 'Sha-Touched Herb - Snow Lily'),
(44457, 79011, 0, 0, 17, 0, 1, 1, 1, 9, 'Sha-Touched Herb - Fool''s Cap'),
(44457, 89639, 0, 0, 33, 0, 1, 1, 1, 7, 'Sha-Touched Herb - Desecrated Herb');

-- ---- Draenor herbs ----
-- 52208: 228571 Frostweed (86 spawns); 233117 Frostweed (81 spawns); 237398 Frostweed (0 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 52208;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(52208, 109124, 0, 0, 100, 0, 1, 0, 1, 8, 'Frostweed - Frostweed'),
(52208, 116053, 0, 0, 35, 0, 1, 0, 1, 3, 'Frostweed - Draenic Seeds'),
(52208, 120945, 0, 0, 10, 0, 1, 0, 1, 3, 'Frostweed - Primal Spirit');

-- ---- Quest plants and objects (every row QuestRequired: only a player on the quest gets the item; the node now lights up for him, GameObject.cpp:1456) ----
-- 1699: 321 Tear of Tilloa (1 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 1699;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(1699, 2779, 0, 0, 100, 1, 1, 0, 1, 1, 'Tear of Tilloa - Tear of Tilloa');
-- 2765: 11713 Death Cap (0 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 2765;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(2765, 5270, 0, 0, 100, 1, 1, 0, 1, 1, 'Death Cap - Death Cap');
-- 2772: 13891 Serpentbloom (24 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 2772;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(2772, 5339, 0, 0, 100, 1, 1, 0, 1, 1, 'Serpentbloom - Serpentbloom');
-- 9604: 152094 Hyacinth Mushroom (0 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 9604;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(9604, 10639, 0, 0, 100, 1, 1, 0, 1, 1, 'Hyacinth Mushroom - Hyacinth Mushroom');
-- 18443: 181680 Drycap Mushroom (4 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 18443;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(18443, 23753, 0, 0, 100, 1, 1, 0, 1, 1, 'Drycap Mushroom - Drycap Mushroom');
-- 22355: 186423 Witchbane (38 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 22355;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(22355, 33112, 0, 0, 100, 1, 1, 0, 1, 1, 'Witchbane - Witchbane');
-- 22367: 186463 Wyrmtail (70 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 22367;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(22367, 33175, 0, 0, 100, 1, 1, 0, 1, 1, 'Wyrmtail - Wyrmtail');
-- 23169: 187902 Bloodspore Carpel (25 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 23169;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(23169, 34974, 0, 0, 100, 1, 1, 0, 1, 1, 'Bloodspore Carpel - Bloodspore Carpel');
-- 24301: 190399 Muddlecap Fungus (35 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 24301;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(24301, 38326, 0, 0, 100, 1, 1, 0, 1, 1, 'Muddlecap Fungus - Muddlecap Fungus');
-- 27751: 201737 Budding Flower (79 spawns); 201738 Budding Flower (33 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 27751;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(27751, 49815, 0, 0, 100, 1, 1, 0, 1, 1, 'Budding Flower - Unusual Flower Bud');
-- 31797: 205060 Plague Tangle (0 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 31797;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(31797, 60679, 0, 0, 100, 1, 1, 0, 1, 1, 'Plague Tangle - Plague Tangle');
-- 35356: 206387 Water Bucket (0 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 35356;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(35356, 62508, 0, 0, 100, 1, 1, 0, 1, 1, 'Water Bucket - Wildhammer Water Bucket');
-- 39847: 209059 Blood Nettle (0 spawns)
DELETE FROM `gameobject_loot_template` WHERE `Entry` = 39847;
INSERT INTO `gameobject_loot_template` (`Entry`, `Item`, `Currency`, `Reference`, `Chance`, `QuestRequired`, `LootMode`, `GroupId`, `MinCount`, `MaxCount`, `Comment`) VALUES
(39847, 71035, 0, 0, 100, 1, 1, 0, 1, 1, 'Blood Nettle - Blood Nettle');

-- Reach beyond the type-50 nodes: loot id 2772 is also named by the type-3 chests 13874 Serpentbloom (3 spawns) and 204960
-- Test Chest (0 spawns), which get the quest-only Serpentbloom row; loot id 1415 is also named by the unspawned fishing
-- hole 180184 "(TESTING) School of Fish".
-- Not in this file:
--   * 190176 Frost Lotus (loot id 24228, 3 spawns): TDB's rows hang on reference_loot_template 12009, which Legion lacks.
--   * 91 more loot ids (106 node templates, 4787 spawns) that neither TDB has rows for: Snow Lily 40326, Rain Poppy 40327,
--     Golden Lotus 40328, Fool's Cap 40329, Mana Thistle 51504, Stormvine/Heartblossom/Whiptail/Twilight Jasmine
--     51516-51519, the Draenor herbs but Frostweed, and the Legion herbs, seams and caches (Starlight Rose 62237, ...).
--   * 1619 Earthroot keeps its existing row (loot id 1619, item 2449, 1-8), although TDB names loot id 1416 (1-3) for it.
