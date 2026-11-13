-- Tirisfal Glades: Deathguard Simmer, Apothecary Jerrod and Deathguard Burgess greet with their own text; Sevren, Johaan,
-- Abe Winters and the Captured Scarlet Zealot stand as they should
-- Cosmetic. Both TDBs (creature_template_gossip 48676; creature_template_addon) and MoP agree; Legion already has these menus,
-- their npc_text and options, but the NPCs pointed at none (gossip_menu_id 0: the generic greeting) and had emote 0.
-- Not here: High Executor Derrington 10837 / Shadow Priestess Vandis 11055 / Apothecary Dithers 11057 (Bulwark, the Western
-- Plaguelands port's NPCs; Dithers has a C++ gossip script), Provisioner Elda 46271 (Legion's default menu 0 already gives her
-- inn and vendor options).
-- Overwrites Legion's creature_template.gossip_menu_id 0 of 1519 (-> 11145), 38977 (-> 11144, adds "Who's the little guy?"),
-- 1652 (-> 3356, the Undercity guard directions, as 2209/2210 and the other Deathguards).
UPDATE `creature_template` SET `gossip_menu_id` = 11145 WHERE `entry` = 1519 AND `gossip_menu_id` = 0;
UPDATE `creature_template` SET `gossip_menu_id` = 11144 WHERE `entry` = 38977 AND `gossip_menu_id` = 0;
UPDATE `creature_template` SET `gossip_menu_id` = 3356 WHERE `entry` = 1652 AND `gossip_menu_id` = 0;
-- Overwrites Legion's creature_template_addon.emote 0 of 1499 Magistrate Sevren and 1518 Apothecary Johaan (69, use standing),
-- 1931 Captured Scarlet Zealot (431) and 2135 Abe Winters (233). None of the four spawns has a creature_addon row.
UPDATE `creature_template_addon` SET `emote` = 69 WHERE `entry` IN (1499, 1518) AND `emote` = 0;
UPDATE `creature_template_addon` SET `emote` = 431 WHERE `entry` = 1931 AND `emote` = 0;
UPDATE `creature_template_addon` SET `emote` = 233 WHERE `entry` = 2135 AND `emote` = 0;
