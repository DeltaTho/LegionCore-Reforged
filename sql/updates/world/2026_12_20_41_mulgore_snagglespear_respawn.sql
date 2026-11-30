-- Mulgore: Snagglespear (5786, a rare of Sharing the Land 14438) respawns after an hour instead of every two minutes.
-- Sourced: Wowhead 2010-12-18 [+7] "Spawn: 1-2 hours" (after the 4.0.3a revamp); Legion's 120 s is TDB's default value, not a
-- sniffed timer (both TDBs spawn him once at this spot). 3600 = the short end; no 7.x value was found, so this is ours.
-- Supervisor Fizsprocket's Commanding Shout (the other half of the draft this file replaces) is 2026_12_20_92.
-- Overwrites Legion: the single Snagglespear spawn (-2780.27,-702.809) spawntimesecs 120 -> 3600, matched by entry and
-- position (not by the MoP guid); guarded on the old value so a replay or a later hand edit is not overwritten.
UPDATE `creature` SET `spawntimesecs`=3600
  WHERE `id`=5786 AND `map`=1 AND `spawntimesecs`=120
    AND ABS(`position_x` + 2780.27) < 1 AND ABS(`position_y` + 702.809) < 1;
