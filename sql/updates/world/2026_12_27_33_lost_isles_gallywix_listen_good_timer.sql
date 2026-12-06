-- Lost Isles: Trade Prince Gallywix on the crash-site beach (36403, one spawn, guid 190050) yells "I want you all to listen
-- good... anyone who's not with me can start looking for a new job!" (creature_text 36403/0, voice 19593) from an UPDATE
-- event every 30-60 s, heard 300 yd along the shore (ListenRange.Yell). User request 2026-12-05: keep it a yell, but at
-- about 1/20th of the rate, so every 10-20 min (initial and repeat 600000-1200000 ms instead of 30000-60000).
-- Overwrites Legion smart_scripts 36403/0/0 (event 60) timers; nothing removed.
UPDATE `smart_scripts` SET `event_param1` = 600000, `event_param2` = 1200000, `event_param3` = 600000, `event_param4` = 1200000
WHERE `entryorguid` = 36403 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 60;
