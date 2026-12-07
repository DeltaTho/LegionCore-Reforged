-- Echo Isles: the Spitescale Siren (38301, level 3-4) hits about 30% less hard with Water Bolt and Chain Lightning.
-- The user's own tuning choice, not sourced. Only this creature: the spells and their other casters are untouched.
--
-- Mechanism: SMART_ACTION_CAST (11) becomes SMART_ACTION_CAST_CUSTOM (210: spell, cast flags, damageMin, damageMax).
-- Custom base points are locked in this core (no dice, no SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION scaling) and
-- CalcBaseValue takes 1 off an effect that has DieSides, so the hit is urand(damageMin, damageMax) - 1.
--   Water Bolt 32011      plain cast: 63-74 (level 3), 66-78 (level 4)   now 45-53 at both levels
--   Chain Lightning 15117 plain cast: 76-90 (level 3), 79-94 (level 4)   now 54-64 at both levels, the same on each
--                                                                        of its up to 3 targets (chain amplitude 1)
-- Event, phase, timers, cast flags and target of the three rows stay as they are.

UPDATE `smart_scripts`
SET `action_type` = 210, `action_param3` = 46, `action_param4` = 54, `action_param5` = 0, `action_param6` = 0
WHERE `entryorguid` = 38301 AND `source_type` = 0 AND `id` = 2
  AND `action_type` IN (11, 210) AND `action_param1` = 32011;

UPDATE `smart_scripts`
SET `action_type` = 210, `action_param3` = 55, `action_param4` = 65, `action_param5` = 0, `action_param6` = 0
WHERE `entryorguid` = 38301 AND `source_type` = 0 AND `id` IN (9, 10)
  AND `action_type` IN (11, 210) AND `action_param1` = 15117;
