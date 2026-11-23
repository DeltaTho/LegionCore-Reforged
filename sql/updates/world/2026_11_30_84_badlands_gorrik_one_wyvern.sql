-- Badlands: Gorrik, New Kargath's wind rider master, calls one Enraged Wyvern when attacked, not two.
-- Gorrik 2861 (Legion read 2026-11-22): aggro row 0 SUMMON_CREATURE 9297 links to row 1, a second identical summon, which links to
--   row 2 (the "Guards!" line): two wyverns per pull. Same fault as Urda 2851 and Gorkas 4314 (MoP b0a75f5b / 07517d8f; Legion
--   fixed those two in 08097013 / f7084f36).
-- Sourced: TDB 4.4.2 and 12.1.0 have one summon on aggro (spell 14307, in neither 5.4.8 nor 7.3.5, so Legion's SUMMON_CREATURE
--   9297 stays, once) and the yell.
-- Enums by name, same numbers in Legion: events AGGRO 4, LINK 61; actions TALK 1, SUMMON_CREATURE 12.
-- Legion rows removed / overwritten: smart_scripts (2861, 0, 1) deleted (the second summon); (2861, 0, 0) link 1 -> 2.
DELETE FROM `smart_scripts` WHERE `entryorguid`=2861 AND `source_type`=0 AND `id`=1 AND `action_type`=12 AND `action_param1`=9297;
UPDATE `smart_scripts` SET `link`=2 WHERE `entryorguid`=2861 AND `source_type`=0 AND `id`=0 AND `action_type`=12;
