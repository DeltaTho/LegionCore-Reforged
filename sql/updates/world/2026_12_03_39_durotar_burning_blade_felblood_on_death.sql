-- Durotar: the Burning Blade of Dustwind Cave (The Burning Blade 25232: Thug 3195, Neophyte 3196, Cultist 3199) and of Skull Rock
-- (Skull Rock 25262: Fanatic 3197, Apprentice 3198) burst into Felblood 80174 when they die (3 times in 4): 7 fire damage to every
-- enemy within 10 yd of the corpse and a stack of Felblood (+3 fire and shadow damage taken, 60 s, up to 5) within 6 yd. Five stacks
-- turn a player or pet into a demon (Fel-Infused 77647): that half is spell_durotar_felblood(_aura), file _40 + C++, same batch.
-- Before: each cast Felblood on a combat timer (3195/3196/3199 at 6-8 s then every 60-65 s, as both TDBs; 3197 at 6 s then every 20 s,
-- 3198 at 3 s then every 14 s: UWOW's own timers, Spanish comments), so a burst came from the living cultist and five stacks were rare.
-- Replaces Legion's smart_scripts 3195/1, 3196/15, 3199/15, 3197/1, 3198/1 (the Felblood timer rows); every other row of the five
-- stays (MoP's ids 3 for 3196/3199 are Shadow Bolt / Incinerate in Legion and are not touched). AIName is already SmartAI on all five.
-- Sourced: wiki The_Burning_Blade_(quest) and Skull_Rock_(quest) Notes ("a high chance of inflicting Felblood on the player upon their
-- death"); Wowhead 25232 2011-07-10 [+5] ("when you kill these mobs, you recieve a debuff called Felblood"). DB2 80174 (7.3.5 = 5.4.8):
-- TARGET_SRC_CASTER + UNIT_SRC_AREA_ENEMY, CumulativeAura 5. Ours (MoP): the 75 % chance. Triggered, so the dead caster passes
-- Spell::CheckCast (Spell.cpp:6728). Ported-from MoP f8a70cef, fa59d5fd.
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` IN (3195, 3197, 3198) AND `id` = 1) OR (`entryorguid` IN (3196, 3199) AND `id` = 15));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3195, 0, 1, 0, '', 6, 0, 75, 0, 0, 0, 0, 0, 0, 11, 80174, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Burning Blade Thug - On Death - Cast Felblood (triggered)'),
(3196, 0, 15, 0, '', 6, 0, 75, 0, 0, 0, 0, 0, 0, 11, 80174, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Burning Blade Neophyte - On Death - Cast Felblood (triggered)'),
(3199, 0, 15, 0, '', 6, 0, 75, 0, 0, 0, 0, 0, 0, 11, 80174, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Burning Blade Cultist - On Death - Cast Felblood (triggered)'),
(3197, 0, 1, 0, '', 6, 0, 75, 0, 0, 0, 0, 0, 0, 11, 80174, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Burning Blade Fanatic - On Death - Cast Felblood (triggered)'),
(3198, 0, 1, 0, '', 6, 0, 75, 0, 0, 0, 0, 0, 0, 11, 80174, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Burning Blade Apprentice - On Death - Cast Felblood (triggered)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (3195, 3196, 3197, 3198, 3199) AND `ScriptName` = '';
