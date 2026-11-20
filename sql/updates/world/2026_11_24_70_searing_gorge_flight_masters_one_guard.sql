-- Searing Gorge, Thorium Point: Lanie Reed (Alliance flight master) summons one Enraged Gryphon and Grisha (Horde) one Enraged
-- Wyvern when attacked, not two each (as Urda in Arathi, 2026_11_18_43, and Gorkas in the Hinterlands, 2026_11_19_07).
-- Legion: smart_scripts 2941 and 3305 id 0 (aggro, summon 9526 / 9297) link to id 1 (an identical summon), which links to id 2
-- (say "Guards!").
-- Sourced: TDB 4.4.2 has one summon on aggro per flight master (id 0, cast 14313 / 14307; neither spell is in 7.3.5, so Legion's
-- SUMMON_CREATURE stays) and the say as id 2, no id 1; MoP's b0a75f5b / 07517d8f did this for Urda and Gorkas (ledger rows 13 and
-- 15). MoP's Thorium Point flight masters still summon two (mop_world 2941/3305 ids 0-1): a back-port lead.
-- Removes Legion's smart_scripts 2941 id 1 and 3305 id 1 (the second summon); id 0 now links straight to id 2. Scope C's MoP
-- port for Grisha's flight gossip (MoP 160a2c97) uses ids 3-4: no overlap.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2941,3305) AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `link`=2 WHERE `entryorguid` IN (2941,3305) AND `source_type`=0 AND `id`=0;
