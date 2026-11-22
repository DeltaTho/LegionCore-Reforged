-- Burning Steppes: Gorzeeki Wildeyes (14437) greets with his own text and offers "Gorzeeki, I wish to make a purchase."; Stebben
-- Oreknuckle (48033) greets with his own text at Chiselgrip.
-- Legion before [V]: both had gossip_menu_id 0 (the generic greeting and default options) although their sniffed menus exist:
-- gossip_menu 5818 -> npc_text 6991 (BroadcastText 9585) with option 0 "Gorzeeki, I wish to make a purchase." (vendor, broadcast
-- 9586; Gorzeeki is npcflag 131 with 4 npc_vendor rows), and 12437 -> npc_text 17487 (BroadcastText 48746).
-- Sourced: TDB 12.1.0 creature_template_gossip (14437, 5818) and (48033, 12437); npc_text 6991 / 17487 are 7.3.5 sniffs
-- (VerifiedBuild 25961 in TDB). Not changed: Keeshan 47811 / Ariok 48559 (menu 0; their menus 12435 / 12448 belong to other
-- Keeshan / Ariok entries in TDB, e.g. 48306).
-- Replaces: creature_template.gossip_menu_id 0 of 14437 and 48033 (UWOW left them unset).
UPDATE `creature_template` SET `gossip_menu_id`=5818 WHERE `entry`=14437;
UPDATE `creature_template` SET `gossip_menu_id`=12437 WHERE `entry`=48033;
