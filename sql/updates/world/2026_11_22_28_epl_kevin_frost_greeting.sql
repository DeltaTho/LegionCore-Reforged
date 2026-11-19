-- Eastern Plaguelands, the Plaguewood fork: Crusader Kevin Frost (45831, giver of Scourged Mass, Defenders of Darrowshire, Add 'em
-- to the Pile and The Corpsebeasts) greets with his own words instead of the generic greeting.
--
-- Legion before: gossip_menu_id 0, although Legion has his menu (gossip_menu 12061 -> npc_text 16909, broadcast text 45928).
-- Sourced: both TDBs, creature_template_gossip (45831, 12061), sniffed (VerifiedBuild 48676); MoP's template has 12061.
-- Overwrites creature_template 45831 gossip_menu_id 0 -> 12061.

UPDATE `creature_template` SET `gossip_menu_id`=12061 WHERE `entry`=45831;
