-- Northern Barrens: Kala'ma (Waptor Twapping 14068, near Ratchet) greets the player with his own line instead of the default one.
-- Legion: creature_template 34828 gossip_menu_id 0 (npcflag 3), no gossip_menu 10590 rows, although npc_text 14649
-- (BT 35111) and 14652 (BT 35122) exist (VerifiedBuild -14007, the same 4.0.6 import as MoP's).
-- Source: MoP mop_world gossip_menu 10590 = (14649, 14652), VerifiedBuild 14007 (4.0.6 sniff), no conditions, and MoP
-- creature_template 34828 gossip_menu_id 10590 (that link is MoP fb1dfdb4's inference, "the link is ours"). TDB 12.1 and 4.4.2 have no menu for him (no creature_template_gossip row
-- for 34828, no gossip_menu 10590). Wowhead 2011-01-27 [+37] quotes his greeting as BT 35122 "Be caweful with the waptors...".
-- Which text shows: Player::GetGossipTextId keeps the LAST row whose conditions pass; GossipDataStoreMgr::LoadGossipMenu
-- reads gossip_menu with no ORDER BY (InnoDB primary key order MenuID, TextID) into a multimap that keeps insertion order,
-- so with no conditions the player always sees 14652 = the line the witness quotes. 14649 stays in the menu as sniffed.
-- Changes Legion creature_template 34828 gossip_menu_id 0 -> 10590; adds gossip_menu 10590 rows (none existed; no other
-- template uses menu 10590; no gossip_menu_option rows). Texts exist: no new text, no locale rows.
DELETE FROM `gossip_menu` WHERE `MenuID` = 10590 AND `TextID` IN (14649, 14652);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(10590, 14649),
(10590, 14652);
UPDATE `creature_template` SET `gossip_menu_id` = 10590 WHERE `entry` = 34828;
