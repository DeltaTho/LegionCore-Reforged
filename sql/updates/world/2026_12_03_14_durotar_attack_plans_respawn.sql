-- Durotar, Northwatch Foothold: the three attack plans of The War of Northwatch Aggression (25169) respawn after about 10 s.
-- Legion before: 120 s (consumable goobers, one spawn each: a crowd waits two minutes per plan).
-- Sourced: Wowhead 25169 2014-01-28 [+3] "respawn about 10 seconds after another player burned one" (MoP 0dda9cfa); the TDBs' 120
-- is TC's default for unsniffed objects. Legion guids matched by entry (one spawn each).
UPDATE `gameobject` SET `spawntimesecs` = 10 WHERE `guid` IN (20284, 20286, 20287) AND `id` IN (3189, 3190, 3192);
