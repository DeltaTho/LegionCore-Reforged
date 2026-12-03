-- The Lost Isles, Lost Caldera camp (phase 182): the Volcanoth Priests 38851 cast a single-target Fireball at the player
-- who attacks them, at damage a level-10 character can take, and still do not pull players walking up to the camp.
-- What the player sees: the two priests stand among the camp's goblins without jumping him; hit one and it turns on him,
-- casting Fireball (9053, single target, 3 s cast) every 3.4-4.7 s for 22-28 fire damage while it fights; after an evade
-- it is passive again.
-- Why not 72991 (MoP's and TDB's Fireball): in 7.3.5 it is TARGET_SRC_CASTER + UNIT_SRC_AREA_ENEMY, radius 50 yd, for
-- 272-322: every enemy within 50 yd of the priest, players and the camp's goblins alike, for most of a level-10 player's
-- health. 9053 "Fireball" has the same cast time, range, missile speed and school, one effect, TARGET_UNIT_TARGET_ENEMY
-- (7.3.5 SpellEffect / SpellMisc); creatures 710 and 1536 cast it in world_legion.
-- Damage (user ruling R15, plan.md: such casts stay at damage in line with comparable abilities at that level): Legion
-- applies no level scale to creature spells (Creature::GetSpellDamageScale is 1 while m_spellBaseLevel is 0), so the
-- 7.3.5 base points hit as they are. A level-10 goblin has 17 stamina (player_levelstats) - about 255 health before gear.
-- Benchmark, SmartAI casts of level 8-12 creatures in world_legion (7.3.5 SpellEffect, flat): Rotlimb Marauder / Shambling
-- Horror 3234 11-15, Shorty 16786 16, Deeb 2607 23-25, Greenpaw 2606 56-60, Devlin Agamand 34447 88-105; Kezan's R15 set
-- (level 1-6) 9-20. Most other level 8-12 casters in the data hit 133-322 (Gaahl 12548, Malmo 57780, Scarlet Neophyte
-- 13322), the scale R15 rules out. Chosen: 22-28 per hit (Deeb's range): ten or more casts to kill a fresh level-10 player.
-- SMART_ACTION_CAST_CUSTOM (210) sets effect 0's base points; the effect has DieSides, so the hit is the value minus 1:
-- damageMin/Max 23-29 -> 22-28. Action 210 does not read TDB's combat-move flag: the priest casts where he stands.
-- No sight pull: SmartAI::MoveInLineOfSight skips only REACT_PASSIVE (REACT_DEFENSIVE still pulls), so the priests are
-- passive until damaged, then aggressive and attacking the attacker (as the camp's Champions 38850, 2026_12_23_36). This
-- replaces 2026_12_23_36's ReactorAI for 38851 (ReactorAI could only cast the template spell at its 7.3.5 damage).
-- Sourced: MoP / TDB 4.4.2 timer (In Combat 0-0, repeat 3400-4700). Ours: the spell swap, the damage, the react rules.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38851 AND `AIName` IN ('', 'ReactorAI') AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38851 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38851, 0, 0, 0, '', 37, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Priest - On AI Init - Set Passive'),
(38851, 0, 1, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Priest - On Reset - Set Passive'),
(38851, 0, 2, 3, '', 32, 0, 100, 0, 1, 2147483647, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Priest - On Damaged - Set Aggressive'),
(38851, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Priest - Linked - Attack Invoker'),
(38851, 0, 4, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 210, 9053, 0, 23, 29, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Priest - In Combat - Cast Fireball (custom: 22-28 damage, single target)');
