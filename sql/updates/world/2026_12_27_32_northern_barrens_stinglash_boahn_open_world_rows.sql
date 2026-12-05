-- Northern Barrens: Deviate Stinglash and Boahn in the hollow outside the Wailing Caverns use their abilities.
-- Their smart_scripts rows have Difficulties '1,3' (instance normal / heroic) and event flag 0x2; SmartScript::FillScript
-- drops a row whose list lacks the map's difficulty, and map 1 is difficulty 0, so they ran nothing (smoke run 1, Z2:
-- "Entry 3631 has events but no events added to list because of instance flags"). Same fix as 2026_12_27_22: Difficulties
-- '' and the deprecated difficulty flags cleared (the loader rejects 0x2 with an empty list, SmartScriptMgr.cpp ~463).
--   3631 Deviate Stinglash: 6 spawns, all map 1 zone 17 (none in the instance): id 0 Lash 6607 every 12-20 s (flags 2 -> 0).
--        TDB 12.1 / 4.4.2 have the same Lash row (6 s, then 17-20 s) with no difficulty limit; MoP's row has flags 0.
--   3672 Boahn: 1 spawn, map 1 area 6511: Legion's 15-row caster set (Lightning Bolt 9532 on aggro and every 3.4-4.7 s
--        within 40 yd, hold at range, walk in at 15% mana, Healing Touch 23381 once at 30%, flee for help at 15%), flags
--        3 -> 1 / 2 -> 0. TDB gives him the same three spells' behaviour (bolt in combat, Healing Touch at 40%, flee at 15%);
--        the range logic is Legion's. id 13 (say group 0 at 15%) is removed: no creature_text 3672 in Legion, TDB or MoP.
-- 7.3.5 spells (spell_diff, area 17): none missing or area-limited (9532 / 23381 scale up in 7.3.5).
-- No guid SmartAI on these spawns. Overwrites Legion smart_scripts 3631 id 0 and 3672 ids 0-12, 14 (Difficulties,
-- event_flags); removes 3672 id 13.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3672 AND `source_type` = 0 AND `id` = 13 AND `action_type` = 1;
UPDATE `smart_scripts` SET `Difficulties` = '', `event_flags` = `event_flags` & ~0x1E WHERE `entryorguid` IN (3631, 3672) AND `source_type` = 0;
