-- Darkhound Pounding (24990): Darkhound Blood (2858) drops on every kill while the quest needs it,
-- as on the MoP server; the 35% from the old sniff data made 5 vials a long grind and no 7.x rate is known.
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Item` = 2858 AND `Entry` IN (1547, 1548, 1549) AND `QuestRequired` = 1;
