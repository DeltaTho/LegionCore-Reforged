-- Durotar, Unbidden Visitors (25194): the Wayward Plainstrider gives its credit between 1 and 30 % health, as on 5.4.8
-- (it was 0-15 %: a hit from above 15 % straight to death skipped the credit). The 13 spawns run per-spawn scripts
-- (2026_12_27_35), so the entry script upstream widened in 2026_11_21_01 does not reach them.
UPDATE `smart_scripts` SET `event_param1` = 1, `event_param2` = 30 WHERE `source_type` = 0 AND `id` = 2 AND `event_type` = 2 AND `entryorguid` IN (-79804, -79831, -79838, -79850, -79851, -81768, -81773, -81779, -81780, -81800, -81804, -81806, -81822);
