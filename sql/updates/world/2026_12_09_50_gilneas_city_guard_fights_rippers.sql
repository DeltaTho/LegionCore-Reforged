-- Gilneas City: the Gilneas City Guards (35504) at the Military District barricade shoot the Bloodfang Rippers (35505)
-- instead of standing beside them. Legion had no AIName and no smart_scripts for 35504 (left out of 2026_11_14_98 because
-- MoP's Shoot 67595 is INSTAKILL in 7.3.5).
-- MoP (mop_world) rows ported, translated by name: id 0 UPDATE_IC 0/0, 2000/2000 - CAST Shoot at VICTIM (flag 64
-- COMBAT_MOVE, same value in both cores); id 1 UPDATE_OOC 2000/2000, 2000/2000 - ATTACK_START on the Ripper within 20 yd
-- (MoP target 11 CREATURE_RANGE entry 35505 / 20 yd -> Legion 19 CLOSEST_CREATURE entry 35505, 20 yd, alive only).
-- Shot: 67595 -> 95826 'Shoot' (7.3.5: one effect, 31 WEAPON_PERCENT_DAMAGE 100 %, physical, range 155 = 0-45 yd, no
-- cast time): one ranged weapon hit from the creature's own base damage, as asked ("normal damage"). Not 6660 (flat
-- 133-161 school damage, which kills a level 2-3 Ripper in one shot). 95826 is the Cata-era guard shot already used by
-- the Stormwind Guard 1423, Northshire Guard 1642 and Deathguard rows in world_legion; 35504 carries a ranged item (52052) in creature_equip_template.
-- Phase/faction: all 9 guards and all 67 Rippers are phaseMask 4 on map 654; FactionTemplate 2173 and 2179 are hostile
-- to each other both ways. The Rippers (AIName '', generic AI with Enrage 8599 from creature_template_spell) fight back.
-- Checked on world_legion 2026-11-30: 35504 has ScriptName '', no creature_template_spell, no creature_addon or
-- template addon, no per-guid smart_scripts, and no other row targets it.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35504 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35504 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35504, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2000, 2000, 0, 11, 95826, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Gilneas City Guard - In Combat - Cast ''Shoot'''),
(35504, 0, 1, 0, '', 1, 0, 100, 0, 2000, 2000, 2000, 2000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 35505, 20, 0, 0, 0, 0, 0, 0, 'Gilneas City Guard - Out of Combat - Attack Closest ''Bloodfang Ripper''');
