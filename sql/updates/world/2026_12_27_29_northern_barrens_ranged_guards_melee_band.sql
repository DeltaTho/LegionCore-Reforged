-- Northern Barrens: the Horde Guards, Horde Elites, Guard Kurall, the Grol'dom Grunts and the Mor'shan Defenders keep
-- their bow drawn between shots at 5-10 yd, like every other creature that runs UWOW's ranged-guard set.
-- 2026_12_25_47 (origin 3efe98ff) narrowed that set's melee band (id 8, RANGE 0-10 -> SET_SHEATH via link 9) to 0-5 yd on
-- the 104 templates that already ran it: Shoot 95826's 7.3.5 minimum range is 5 yd, and the 0-10 band put the sword back
-- between shots at 5-10 yd. The five entries below were dormant then; Northern Barrens switched them on (2026_12_27_12:
-- 3501, 14717, 14893, 34504; 2026_12_27_26: 33201), so they get the same change. Same guarded UPDATE, five entries.
-- Overwrites Legion smart_scripts 3501/14717/14893/34504/33201 id 8 event_param2 10 -> 5; nothing removed.
UPDATE `smart_scripts` SET `event_param2` = 5
WHERE `source_type` = 0 AND `id` IN (8, 24) AND `event_type` = 9 AND `event_param1` = 0 AND `event_param2` = 10
  AND `event_param3` = 0 AND `event_param4` = 0 AND `action_type` = 21 AND `link` = 9
  AND `entryorguid` IN (3501, 14717, 14893, 34504, 33201);
