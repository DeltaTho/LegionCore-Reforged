-- Western Plaguelands, the Menders' Stead: Field Agent Kaartish 44454 greets players with his menu 11911 (text 16727) again.
--  * Sourced: TDB 12.1.0 creature_template_gossip (44454, 11911); Legion has gossip_menu 11911 -> 16727 but left his gossip_menu_id 0.
UPDATE `creature_template` SET `gossip_menu_id` = 11911 WHERE `entry` = 44454;
