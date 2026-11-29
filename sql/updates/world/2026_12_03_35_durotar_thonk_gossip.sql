-- Durotar, Southfury Watershed: Thonk (39323) greets the player with "Hey." when talked to.
-- Legion has his menu 11221 (npc_text 15626 = BroadcastText 39485 "Hey.") but creature_template 39323 gossip_menu_id 0, so it
-- was never shown. Sourced: warcraft.wiki.gg Thonk quotes "Hey." (neither TDB has the menu or a creature_template_gossip row
-- for him; the menu and text are Legion's own). Thonk already has the gossip npcflag (npcflag 3).
-- Overwrites Legion's creature_template 39323 gossip_menu_id 0 -> 11221.
UPDATE `creature_template` SET `gossip_menu_id` = 11221 WHERE `entry` = 39323;
