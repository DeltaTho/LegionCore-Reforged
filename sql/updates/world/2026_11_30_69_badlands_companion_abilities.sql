-- Badlands: Eric "The Swift" 46855 / Amakkar 47021, the companions' leader and the player's pet, carry the six training
-- abilities on the pet bar; each use ticks its training quest's objective and the right companion carries the order out.
--
-- Legion (read 2026-11-22): spell1-8 all 0 on 46855 and 47021; no spell_script_names on the bar spells or on the helpers' order
--   spells. Legion's pet bar casts only spells in creature_template spell1-8 (HandlePetActionHelper -> Creature::HasSpell,
--   m_templateSpells; creature_template_spell does not count). The objectives (quest_objectives ObjectID 46862-46867, Horde
--   Fiery Blast 46865 / Time Warp 46864) had no source.
-- Sourced: the bar spells and what they do (7.3.5 DB2 = 5.4.8 DBC apart from scaled damage on 87276 / 87593 / 87278 / 87608);
--   the layout (annick 2011-02-28: buttons 3-4, 6-7, 9-10); target needed for Charge / Kidney Shot and the shots (Adelorna
--   2010-12-01 [+30]); not while mounted (720258 2010-12-08 [+6]). The bar itself is built in zone_badlands_companions.cpp.
-- Legion rows overwritten: creature_template 46855 / 47021 spell1-6 0 -> the six bar spells (spell7-8 stay 0). Their
--   creature_template_spell lists stay. spell_script_names: none existed for these spells (inserted).

UPDATE `creature_template` SET `spell1` = 87278, `spell2` = 87279, `spell3` = 87281, `spell4` = 87280, `spell5` = 87282, `spell6` = 87283, `spell7` = 0, `spell8` = 0 WHERE `entry` = 46855;
UPDATE `creature_template` SET `spell1` = 87608, `spell2` = 87609, `spell3` = 87612, `spell4` = 87611, `spell5` = 87613, `spell6` = 87614, `spell7` = 0, `spell8` = 0 WHERE `entry` = 47021;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (87278, 87279, 87280, 87281, 87282, 87283, 87608, 87609, 87611, 87612, 87613, 87614, 87277, 87596, 87274, 87606);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87278, 'spell_badlands_companion_charge'),   -- Eric's Charge
(87608, 'spell_badlands_companion_charge'),   -- Amakkar's Kidney Shot
(87279, 'spell_badlands_companion_potion'),   -- Eric's Pocket Potion
(87609, 'spell_badlands_companion_potion'),   -- Amakkar's Pocket Potion
(87281, 'spell_badlands_companion_order'),    -- Baelog's Valhalla Shot
(87280, 'spell_badlands_companion_order'),    -- Baelog's Warcry
(87282, 'spell_badlands_companion_order'),    -- Olaf's Shield Wall
(87283, 'spell_badlands_companion_order'),    -- Olaf's Mighty Shout
(87612, 'spell_badlands_companion_order'),    -- Jurrix's Fiery Blast
(87611, 'spell_badlands_companion_order'),    -- Jurrix's Time Warp
(87613, 'spell_badlands_companion_order'),    -- Gargal's Shield Wall
(87614, 'spell_badlands_companion_order'),    -- Gargal's Mighty Shout
(87277, 'spell_badlands_companion_buff'),     -- Baelog's Warcry (the buff on the three)
(87596, 'spell_badlands_companion_buff'),     -- Jurrix's Time Warp (the buff on the three)
(87274, 'spell_badlands_companion_shout'),    -- Olaf's Mighty Shout (the taunt)
(87606, 'spell_badlands_companion_shout');    -- Gargal's Mighty Shout (the taunt)
