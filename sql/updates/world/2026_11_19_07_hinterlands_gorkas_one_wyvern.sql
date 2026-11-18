-- The Hinterlands, Revantusk Village: Gorkas summons one Enraged Wyvern when attacked, not two (as Urda in Arathi's 2026_11_18_43).
-- Legion: smart_scripts 4314 id 0 (aggro, summon 9297) links to id 1 (an identical summon), which links to id 2 (yell "Guards!").
-- Sourced: TDB 4.4.2 and 12.1.0 have one summon on aggro (cast 14307, in neither 5.4.8 nor 7.3.5, so Legion's SUMMON_CREATURE
-- 9297 stays) and the yell as id 2, no id 1; MoP 07517d8f.
-- Removes Legion's smart_scripts 4314 id 1 (the second summon); id 0 now links straight to id 2.
DELETE FROM `smart_scripts` WHERE `entryorguid`=4314 AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `link`=2 WHERE `entryorguid`=4314 AND `source_type`=0 AND `id`=0;
