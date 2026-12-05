-- Northern Barrens: Witchwing Roguefeather says "My talons will shred your puny body, <race>." when she is attacked
-- (3 times in 4), to her attacker, as both TDBs have it (4.4.2 and 12.1: On Aggro, chance 75, target invoker), instead of
-- Legion's unsourced line at 15% health (which 2026_12_26_63 had pointed at the nearest player).
UPDATE `smart_scripts` SET `event_type` = 4, `event_chance` = 75, `event_flags` = 0, `event_param1` = 0, `event_param2` = 0, `target_type` = 7, `target_param1` = 0,
    `comment` = 'Witchwing Roguefeather - On Aggro - Say Line 0 (75%)'
WHERE `entryorguid` = 3277 AND `source_type` = 0 AND `id` = 3 AND `event_type` IN (2, 4) AND `action_type` = 1;
