-- Azshara, 14190 The Perfect Prism: a rogue can pickpocket the Crystal Pendant from a Talrendis Saboteur 35312.
-- Dossier A2-mountainfoot-and-kalec-crossing, port-table row 82 (MoP).
-- Sourced: Wowhead 2011-06-30 [+7] "It can be pickpocketed from one of the saboteurs". Neither TDB has the row.
-- Ours: the chance, the same quest-only chance as Legion's kill drop (creature_loot_template 35312 / 47819: 20,
-- QuestRequired 1; MoP used its own kill chance, 18.2267).
-- Idempotent: DELETE + INSERT.
DELETE FROM `pickpocketing_loot_template` WHERE `Entry` = 35312 AND `Item` = 47819;
INSERT INTO `pickpocketing_loot_template` (`Entry`,`Item`,`Currency`,`Reference`,`Chance`,`QuestRequired`,`LootMode`,`GroupId`,`MinCount`,`MaxCount`,`Comment`) VALUES
(35312, 47819, 0, 0, 20, 1, 1, 0, 1, 1, 'Talrendis Saboteur - Crystal Pendant (14190 The Perfect Prism)');
