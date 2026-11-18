-- The Hinterlands, Jintha'Alor and Hiri'watha (Horde): Eliza Darkgrin, Primal Torntusk, Darkcleric Marnal and the Deathstalker
-- Lookout greet the player with their own text again instead of the generic one.
-- Legion before: creature_template.gossip_menu_id 0 on all four, although Legion holds their menus and texts (gossip_menu 11646 ->
-- npc_text 16269, 11685 -> 16362, 12452 -> 17514, 12647 -> 16378, each with its broadcast text).
-- Sourced: TDB 4.4.2 and 1210 creature_template_gossip (42622 11646, 42642 11685, 42898 12452, 43299 12647). Kotonga's 11649 is
-- set by 2026_11_19_28.
-- Overwrites Legion's creature_template gossip_menu_id (0) of 42622, 42642, 42898, 43299.
UPDATE `creature_template` SET `gossip_menu_id`=11646 WHERE `entry`=42622;
UPDATE `creature_template` SET `gossip_menu_id`=11685 WHERE `entry`=42642;
UPDATE `creature_template` SET `gossip_menu_id`=12452 WHERE `entry`=42898;
UPDATE `creature_template` SET `gossip_menu_id`=12647 WHERE `entry`=43299;
