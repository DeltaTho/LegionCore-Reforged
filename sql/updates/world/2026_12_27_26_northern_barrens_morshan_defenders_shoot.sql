-- Northern Barrens: the Mor'shan Defenders on the rampart shoot at range and cleave in melee, like the Horde Guards.
-- Their 17 SmartAI rows existed but never ran (AIName '', no ScriptName; dormant SmartAI, plan ruling 12; dossier A-C
-- leaves 33201 to the ambient scope). They are UWOW's ranged-guard set, the one 2026_12_27_12 switched on for 3501 /
-- 14717 / 14893 / 34504 and that 104 live Legion templates run: on aggro stop, Shoot 95826 and phase 1; Shoot every
-- 2.3-3.9 s at 5-30 yd; close in and melee beyond 30 yd or within 10 yd; hold at 11-25 yd; Cleave 40505 within 5 yd every
-- 12-16 s; sheath follows range; on evade melee sheath and phase 0. TDB 12.1 / 4.4.2 give 33201 the same two spells
-- (Shoot in combat with cast flag 64, Cleave at 0-5 yd); the range logic is UWOW's. Equipment 1: 12285 + bow 5260.
-- Before: generic AI, Cleave from creature_template_spell and melee only.
-- Spawns: 10, all area 1703 (zone 17); no guid SmartAI on any (checked).
-- Fix: id 16 (Cleave) was linked to id 5 (SET_SHEATH ranged), so every Cleave drew the bow; the link is cleared.
-- Overwrites Legion smart_scripts 33201 id 16 link 5 -> 0; no row removed.
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 33201 AND `source_type` = 0 AND `id` = 16 AND `action_type` = 11 AND `action_param1` = 40505;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 33201 AND `ScriptName` = '';
