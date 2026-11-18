-- The Hinterlands, Revantusk Village: Lard, Otho, Slagtree, Katoom, Malcom Fendelson and Elder Torntusk greet players with their own
-- lines ("Lard keep peace here. Lard also sell fish. Want fish?", "If it's broke, Slagtree can fix it!", ...) instead of the default.
-- Legion: creature_template.gossip_menu_id is 0 on all six although Legion has the menus: 6059 -> npc_text 7211 (BroadcastText 9926),
-- 6083 -> 7237 (9975), 6085 -> 7239 (9977), 6087 -> 7241 (9979), 11643 -> 16264 (42482), 11644 -> 16265 (42485), all in
-- hotfixes_legion. The window takes the template's menu (NPCHandler.cpp:328, QuestHandler.cpp:101), as Arathi's 2026_11_18_05.
-- The vendor and trainer options of 6083/6085/6087 (OptionNpc 1 vendor, 3 trainer) replace menu 0's generic ones; no conditions.
-- Lard's npc_innkeeper builds its own options and sends GetGossipTextId (his menu's text).
-- Sourced: TDB 12.1.0 creature_template_gossip (the same six pairs). Left out: Gorkas (6023 -> text 7175 -> BroadcastText 9863
-- "Can't you see I'm fishing here!", not a flight master's line), Yayo'jin (6086 -> 7240 has no BroadcastText), Markhor (TDB 15131
-- does not exist in Legion; 6088 has no options, so his vendor and stable options of menu 0 would go), Primal Torntusk (scope B).
-- Overwrites Legion rows: creature_template gossip_menu_id 0 -> the menu for 14731, 14738, 14737, 14740, 42612, 42613.
UPDATE `creature_template` SET `gossip_menu_id`=6059 WHERE `entry`=14731;  -- Lard
UPDATE `creature_template` SET `gossip_menu_id`=6083 WHERE `entry`=14738;  -- Otho Moji'ko
UPDATE `creature_template` SET `gossip_menu_id`=6085 WHERE `entry`=14737;  -- Smith Slagtree
UPDATE `creature_template` SET `gossip_menu_id`=6087 WHERE `entry`=14740;  -- Katoom the Angler
UPDATE `creature_template` SET `gossip_menu_id`=11643 WHERE `entry`=42612; -- Malcom Fendelson
UPDATE `creature_template` SET `gossip_menu_id`=11644 WHERE `entry`=42613; -- Elder Torntusk
