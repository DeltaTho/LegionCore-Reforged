-- Badlands: the static Lost Vikings at Dragon's Mouth (Eric 46852, Baelog 46853, Olaf 46854) and the static Bad Dogs in the New
-- Kargath inn (Amakkar 47011, Gargal 47013, Jurrix 47018) are hidden exactly while the player's own three companions follow him
-- (2026_11_30_67), and are back once the companions leave (The Hidden Clutch handed in, or every training quest abandoned).
--
-- Legion (read 2026-11-22): the six statics carry no invisibility (creature_template_addon auras ''; spawns 123983 / 123976 /
--   123977 in area 5564, 250441 / 250442 / 250440 in area 5565, no creature_addon rows); no spell_area row on 49417 or 87403 in
--   zone 3 or its areas. With the companions the player would see two Erics, two Baelogs, two Olafs.
-- Sourced: Generic Quest Invisibility 2 49415 (type 8, amount 100) on the Alliance three in both TDBs (4.4.2, 12.1) and on MoP;
--   the Badlands' own detection "See Quest Invis 2" 87403 (type 8, amount 1000, AreaGroup 2770 = Badlands; 7.3.5 DB2 = 5.4.8);
--   the companions stay until The Hidden Clutch is handed in (wiki 27832 / 27897).
-- Ours (MoP 2026_11_20_24): the statics are seen while the player does not hold that faction's companion aura (87262 / 87589).
--   Horde statics: 49415 is MoP's (the TDBs do not spawn them); the Horde row uses Generic Quest Invisibility Detection 2 49417,
--   which no other zone-3 row uses. Each row needs a detection no other row of the player's area uses: an aura-keyed row strips
--   its spell when the aura lands or goes and the row no longer fits (Aura::HandleAuraSpecificMods, SpellAuras.cpp:1926-1942).
--   Reserved for scope E (plan.md): 87403 in 5564 and 49417 in 5565.
-- Legion rows overwritten: creature_template_addon auras '' -> '49415' on 46852, 46853, 46854, 47011, 47013, 47018 (path, mount,
--   bytes and emote unchanged). spell_area: none existed for these keys (inserted).

UPDATE `creature_template_addon` SET `auras` = '49415' WHERE `entry` IN (46852, 46853, 46854, 47011, 47013, 47018);

DELETE FROM `spell_area` WHERE `spell` IN (49417, 87403) AND `area` IN (5564, 5565);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(87403, 5564, 0, 0, -87262, 0, 0, 0, 2, 1, 0, 0),  -- Dragon's Mouth: the static vikings while the Lost Vikings are not with you
(49417, 5565, 0, 0, -87589, 0, 0, 0, 2, 1, 0, 0);  -- New Kargath: the static Bad Dogs while the Bad Dogs are not with you
