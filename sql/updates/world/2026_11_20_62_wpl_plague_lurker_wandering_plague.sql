-- Western Plaguelands, A New Era for the Plaguelands (26999): Plague Lurkers 1824 carry Wandering Plague.
--  * Sourced: creature_template_addon of both TDBs: 1824 auras '8247'. 8247 (same effects in 7.3.5) procs 3436, a 30 s disease
--    that spreads itself through 3439. Legion's template addon had no aura and no 1824 spawn has a creature_addon row.
-- Ported-From: MoP 5.4.8 ecbf3b9c (DB/Creature: Give the Plague Lurkers their Wandering Plague)
UPDATE `creature_template_addon` SET `auras` = '8247' WHERE `entry` = 1824;
