-- Badlands: the Lost Vikings (Eric 46855, Baelog 46856, Olaf 46857) and the Bad Dogs (Amakkar 47021, Jurrix 47024, Gargal 47022)
-- come with the first of their three training quests taken (27828 / 27834 / 27835, 27891 / 27892 / 27893), follow through the
-- arc's areas and stay through The Wrath of a Dragonflight, Their Hunt Continues and The Sorrow and the Fury until The Hidden
-- Clutch (27832 / 27897) is handed in. The pet bar's abilities are 2026_11_30_69.
--
-- Legion (read 2026-11-22): nothing summoned them. No spell_area, quest SourceSpellID, quest_start_scripts, SmartAI or script used
--   87262 / 87589 (or the helpers' 87263 / 87264 / 87590 / 87591); the six companions had AIName '' and ScriptName ''; no
--   spell_linked_spell, no spell_script_names on these spells. The training quests' objectives (credits 46862-46867) had no source,
--   so none could be completed, and The Wrath of a Dragonflight and the rest of the arc were out of reach for both factions.
-- Sourced: all three with the first quest taken (wiki notes of 27828 / 27834 / 27835 / 27891-27893; Adelorna 2010-12-01 [+30]);
--   they stay until The Hidden Clutch is completed (wiki 27832 / 27897); they vanish in Dustbelch Grotto, the Scar and away from
--   the quest area and come back on return (comments on 27825, 27879, 27829, 27894, 27831).
-- Ours (MoP ruling R1 and MoP's area sample): the seven areas (Dragon's Mouth 5564, New Kargath 5565, The Dustbowl 1878, Ruins of
--   Kargath 340, The Hidden Clutch 5592, Mirage Flats 1879, Camp Cagg 344; both factions' rows in each); quest_start_status 74
--   (the training quest complete, incomplete or rewarded) and quest_end_status 11 (The Hidden Clutch not taken, complete or
--   incomplete: until it is rewarded). Every row of one spell and area is keyed on its own training quest: Player::SetQuestUpdate
--   re-checks only the rows of the quest that changed, so an abandoned training quest removes the aura while another is held;
--   spell_badlands_companion_aura puts it back.
-- Not ported from MoP: spell_custom_attribute DONT_SAVE (Legion never saves the aura of a spell with spell_area rows,
--   Aura::CanBeSaved; the table does not exist); spell_linked_spell and SmartAI deletes (Legion has no such rows).
-- C++: zone_badlands_companions.cpp (spell_badlands_companion_summon / _aura / _active_aura, npc_badlands_companion).
-- Legion rows overwritten: creature_template 46855, 46856, 46857, 47021, 47022, 47024 ScriptName '' -> npc_badlands_companion
--   (AIName already ''; before, AggressorAI-type generic AI, never used: nothing spawned or summoned them). Their
--   creature_template_spell rows (Legion's sniffed lists) stay: the ranged helpers use Shoot 6660 / Fireball 34083 from them.
--   spell_area / spell_script_names: none existed for these spells (inserted).

DELETE FROM `spell_area` WHERE `spell` IN (87262, 87589);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`)
SELECT s.`spell`, a.`area`, s.`quest`, s.`quest_end`, 0, 0, 0, 0, 2, 1, 74, 11
FROM (SELECT 87262 AS `spell`, 27828 AS `quest`, 27832 AS `quest_end` UNION ALL SELECT 87262, 27834, 27832 UNION ALL SELECT 87262, 27835, 27832
      UNION ALL SELECT 87589, 27891, 27897 UNION ALL SELECT 87589, 27892, 27897 UNION ALL SELECT 87589, 27893, 27897) s
CROSS JOIN (SELECT 5564 AS `area` UNION ALL SELECT 5565 UNION ALL SELECT 1878 UNION ALL SELECT 340 UNION ALL SELECT 5592
            UNION ALL SELECT 1879 UNION ALL SELECT 344) a;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (87262, 87589, 87391, 87592);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87262, 'spell_badlands_companion_summon'),
(87262, 'spell_badlands_companion_aura'),
(87589, 'spell_badlands_companion_summon'),
(87589, 'spell_badlands_companion_aura'),
(87391, 'spell_badlands_companion_active_aura'),  -- Viking Helmet (no kill-XP cut)
(87592, 'spell_badlands_companion_active_aura');  -- Ex-KEF: Active Aura (no kill-XP cut)

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_companion' WHERE `entry` IN (46855, 46856, 46857, 47021, 47022, 47024);
