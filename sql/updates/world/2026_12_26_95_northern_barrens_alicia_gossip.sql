-- Mutiny, Mon! (14063): Alicia Cuthbert (34782) answers a click before the duel with "Do not trifle with me, <race>."
-- Sourced: comment 2011-03-29 [+4]; both TDBs give 34782 npcflag 1 (gossip); Legion's own sniffed npc_text 14631 (BT 35077,
-- VerifiedBuild 16135) holds the line but no gossip_menu uses it. Ours: the menu id (34782, the entry, as Legion's Aubrey 38619).
-- zone_northern_barrens_s10.cpp clears the gossip flag when she turns on Tony (then faction 14, hostile anyway).
UPDATE `creature_template` SET `npcflag`=1, `gossip_menu_id`=34782 WHERE `entry`=34782;

DELETE FROM `gossip_menu` WHERE `MenuID`=34782 AND `TextID`=14631;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (34782,14631);
