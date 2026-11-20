-- Searing Gorge: Overseer Oilfist and Mountain-Lord Rendan greet the player with their own text again.
-- Legion before [V]: gossip_menu_id 0 on 14625 and 47393 although their menus exist in Legion (12293 -> npc_text 17268 "Welcome to
-- Thorium Point", broadcast 47801; 12281 -> 17248, broadcast 47697): the quest window opened with a generic greeting.
-- Sourced: the menu ids as MoP / TDB creature_template (UWOW left 0 on many quest givers, port-traps section 5, Arathi).
-- Replaces: creature_template 14625 / 47393 gossip_menu_id 0.
UPDATE `creature_template` SET `gossip_menu_id`=12293 WHERE `entry`=14625;
UPDATE `creature_template` SET `gossip_menu_id`=12281 WHERE `entry`=47393;
