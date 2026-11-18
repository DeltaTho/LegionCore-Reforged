-- Arathi Highlands: Galen Trollbane, Dark Ranger Alina, Deathstalker Maudria and Goutgut at Galen's Fall, Gor'mul at Hammerfall,
-- and Captain Nials and Skuerto at Refuge Pointe greet players with their own lines above their quest lists (Goutgut's
-- "Goutgut very special...", Nials' "We must take what is ours...") instead of the default greeting.
-- Legion: creature_template.gossip_menu_id is 0 on all seven, although Legion has their menus: gossip_menu 11567, 11566, 11584,
-- 11583, 11587, 11881, 11712 -> npc_text 16142, 16140, 16174, 16173, 16181, 16661, 16390 -> BroadcastText 41766, 41761, 41934,
-- 41933, 41991, 44809, 43273 (all in hotfixes_legion). The gossip window takes the template's menu (NPCHandler.cpp:328,
-- QuestHandler.cpp:101), so these texts never showed. All seven have npcflag 3 (gossip + questgiver).
-- Sourced: TDB 12.1.0 creature_template_gossip (the same seven pairs; 4.4.2 has 2700, 2789 and 42130 too); MoP has 11881 on Nials.
-- The menus have no options and no conditions; the texts come from BroadcastText, which carries the frFR locale.
-- Overwrites Legion rows: creature_template gossip_menu_id 0 -> the menu, for 41944, 41949, 41966, 42088, 42130, 2700, 2789.
UPDATE `creature_template` SET `gossip_menu_id`=11567 WHERE `entry`=41944; -- Galen Trollbane
UPDATE `creature_template` SET `gossip_menu_id`=11566 WHERE `entry`=41949; -- Dark Ranger Alina
UPDATE `creature_template` SET `gossip_menu_id`=11584 WHERE `entry`=41966; -- Deathstalker Maudria
UPDATE `creature_template` SET `gossip_menu_id`=11583 WHERE `entry`=42088; -- Goutgut
UPDATE `creature_template` SET `gossip_menu_id`=11587 WHERE `entry`=42130; -- Gor'mul
UPDATE `creature_template` SET `gossip_menu_id`=11881 WHERE `entry`=2700;  -- Captain Nials
UPDATE `creature_template` SET `gossip_menu_id`=11712 WHERE `entry`=2789;  -- Skuerto
