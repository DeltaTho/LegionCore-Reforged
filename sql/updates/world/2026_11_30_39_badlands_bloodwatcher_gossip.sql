-- Badlands, Bloodwatcher Point: High Examiner Tae'thelan Bloodwatcher 46757 shows his own greeting again.
--
-- Legion before: gossip_menu_id 0 (UWOW), although Legion holds his sniffed menu 12203 (npc_text 17142, BroadcastText 47179), so a
--   click showed the generic greeting above his quest list. MoP (= the TDB, no tdb-diff row) has 12203. Legion-only.
-- Legion rows overwritten: creature_template.gossip_menu_id 0 of 46757.

UPDATE `creature_template` SET `gossip_menu_id` = 12203 WHERE `entry` = 46757;
