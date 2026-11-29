-- Hillsbrad Foothills, Welcome to the Machine (28096): Johnny Awesome (47442) now finishes his walk before he turns and makes his
-- rude gesture.
-- What was wrong (in game 2026-11-29): his last emote (14, ONESHOT_RUDE) did not play. After the gossip, his timed list 4791642
-- walks him from pos1 (-576.8, 426.3) to pos2 (-584.7, 413.1), about 15.4 yd, which takes ~6.2 s at his walk speed (1.0 = 2.5 yd/s).
-- The turn (id 5, SET_ORIENTATION) fired 5 s after the move began: Unit::SetFacingTo launches a spline in place, which cut his walk
-- short, and the gesture 0.5 s later went out while he was still moving, so the client did not show it.
-- Now the turn waits 7.5 s after the move begins, so he has arrived. The kill credit and his departure come 2.5 s later than before.
-- Legion's own rows (not touched by the Hillsbrad port).
UPDATE `smart_scripts` SET `event_param1` = 7500, `event_param2` = 7500
WHERE `entryorguid` = 4791642 AND `source_type` = 9 AND `id` = 5;
