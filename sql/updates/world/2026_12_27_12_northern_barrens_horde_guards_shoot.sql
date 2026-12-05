-- Northern Barrens: the Horde Guards, Horde Elites, Guard Kurall and the Grol'dom Grunts shoot at range and cleave in melee.
-- Their SmartAI rows existed but never ran (AIName '', no ScriptName; plan ruling 12, dossier K "Dormant SmartAI").
-- Rows switched on (Legion's own, UWOW's ranged-guard set that 104 live Legion templates already run, e.g. the zone's
-- 3265 / 3273 / 3282 / 3384 / 3394): on aggro stop, Shoot 95826 (100% weapon damage) and phase 1; Shoot every 2.3-3.9 s
-- at 5-30 yd; close in and melee beyond 30 yd or within 10 yd; hold at 11-25 yd; Cleave 40505 within 5 yd every 12-16 s;
-- sheath follows range; on evade melee sheath and phase 0. TDB 12.1 / 4.4.2 and MoP give these four the same two
-- spells (Shoot in combat with cast flag 64, Cleave at 0-5 yd), so the abilities are sourced; the range logic is UWOW's.
-- Before: generic AI, melee only (34504's creature_template_spell Cleave was its one ability).
-- Spawns: 3501 39, 14717 8, 14893 1, 34504 4, all in zone 17; no guid SmartAI on any of them (checked).
-- Fix: id 16 (Cleave) was linked to id 5 (SET_SHEATH ranged), so every Cleave in melee drew the bow until the next
-- range check put the axe back; the link is cleared. Overwrites Legion smart_scripts 3501/14717/14893/34504 id 16 link 5 -> 0.
-- Not switched on: Guard Taruc 14859 (both TDBs give him only an out-of-combat eat emote, not this set), Ratchet Bruiser
-- 3502 (guard_generic ScriptName).
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` IN (3501, 14717, 14893, 34504) AND `source_type` = 0 AND `id` = 16 AND `action_type` = 11 AND `action_param1` = 40505;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3501, 14717, 14893, 34504) AND `ScriptName` = '';
