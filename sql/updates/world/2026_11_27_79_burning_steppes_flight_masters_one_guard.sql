-- Burning Steppes: Borgus Stoutarm (Morgan's Vigil, Alliance flight master) summons one Enraged Gryphon and Vahgruk (Flame Crest,
-- Horde) one Enraged Wyvern when attacked, not two each (as Urda in Arathi, Gorkas in the Hinterlands and Lanie Reed / Grisha at
-- Thorium Point in the Legion ports 2026_11_18_43, 2026_11_19_07, 2026_11_24_70).
-- Legion: smart_scripts 2299 and 13177 id 0 (aggro, summon 9526 / 9297) link to id 1 (an identical summon), which links to id 2
-- (yell "Guards!", creature_text group 0, BroadcastText 4583).
-- Sourced: TDB 4.4.2 has one summon on aggro per flight master (id 0, cast 14313 / 14307; neither spell is in 7.3.5, so Legion's
-- SUMMON_CREATURE stays) and the yell as id 2, no id 1; MoP's b0a75f5b / 07517d8f (ledger rows 13, 15) fixed Urda and Gorkas the same way.
-- MoP's Borgus / Vahgruk rows: see backport-leads (Scope G).
-- Legion rows removed: smart_scripts 2299 id 1 and 13177 id 1 (the second summon); id 0 now links straight to id 2.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2299,13177) AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `link`=2 WHERE `entryorguid` IN (2299,13177) AND `source_type`=0 AND `id`=0;
