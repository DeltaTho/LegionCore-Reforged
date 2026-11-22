-- Burning Steppes, Chiselgrip: John J. Keeshan 48109, Colonel Troteman 48110 and Eitrigg 48568 greet with their sniffed texts
-- instead of the generic greeting. Before: gossip_menu_id 0 on all three (Keeshan npcflag 15, the others 3, so the core sent menu
-- 0). Now their own menus: Troteman 12434 (text 17485 "This all feels like a long shot..."), Eitrigg 12447 (17504 "The Blackrock
-- orcs are my kin..."), Keeshan 12435 (17486 "I won't let those damned orcs invade Redridge again!"). TDB 12.1 gives 12434 /
-- 12435 to the Morgan's Vigil copies 48307 / 48306 and nothing to these; mop_world links 48110 -> 12434 and 48568 -> 12447; Keeshan's
-- 12435 follows his Vigil copy (owner ruling 2026-11-22: link the Chiselgrip copies to their sniffed menus). The menus' rows are
-- not touched: section D's disguise option on 12434 / 12447 is gated to the Vigil / Flame Crest copies 48307 / 48569.
-- Legion-only (R3: the Chiselgrip copies' template rows are this section's).
UPDATE `creature_template` SET `gossip_menu_id`=12434 WHERE `entry`=48110;
UPDATE `creature_template` SET `gossip_menu_id`=12447 WHERE `entry`=48568;
UPDATE `creature_template` SET `gossip_menu_id`=12435 WHERE `entry`=48109;
