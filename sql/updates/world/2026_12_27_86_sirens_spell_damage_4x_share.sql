-- Echo Isles: the Spitescale Siren (38301, level 3-4) hits for the share of a player's health a 4.x Siren's bolt took.
-- The user's tuning decision of 2026-12-06, not sourced 7.3.5 data. It replaces the 30% reduction of 2026_12_27_77.
-- (The Vashj'elan Siren 38360 of the Lost Isles gets the same share in her C++ script, lost_isles.cpp.)
--
-- The share: on 4.x her Water Bolt hit for about 12 (the user's reading of a 4.x video), and a level 5 troll warlock
-- had 123 health there (4.3.4 gtOCTBaseHPByClass 63 + 24 stamina = 20 + 4 x 10; 108 at level 4): about a tenth per hit.
-- Here the same character has 208 / 221 / 234 health at level 4 / 5 / 6 (13 stamina x HpPerSta 16 / 17 / 18), and her
-- bolt took 45-53 of it, 20-25%; the plain spell 66-78, a third.
--
--   Water Bolt 32011      was 45-53   now 21-24   (10-11% of 208-221 health)
--   Chain Lightning 15117 was 54-64   now 25-29   (12-13%; it keeps its 1.2 ratio to Water Bolt), the same on each of
--                                                 its up to 3 targets (chain amplitude 1)
--
-- Mechanism as before: SMART_ACTION_CAST_CUSTOM (210: spell, cast flags, damageMin, damageMax). Custom base points are
-- locked in this core and CalcBaseValue takes 1 off an effect that has DieSides, so the hit is
-- urand(damageMin, damageMax) - 1, the same at level 3 and 4. Event, phase, timers, cast flags and target stay.
-- Her creature_template_spell row Shoot 6660 is cast by nothing. The spells and their other casters are untouched.

UPDATE `smart_scripts`
SET `action_param3` = 22, `action_param4` = 25
WHERE `entryorguid` = 38301 AND `source_type` = 0 AND `id` = 2
  AND `action_type` = 210 AND `action_param1` = 32011;

UPDATE `smart_scripts`
SET `action_param3` = 26, `action_param4` = 30
WHERE `entryorguid` = 38301 AND `source_type` = 0 AND `id` = 9
  AND `action_type` = 210 AND `action_param1` = 15117;
