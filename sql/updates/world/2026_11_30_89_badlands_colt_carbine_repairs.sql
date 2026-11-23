-- Fuselight: Colt Carbine, the gun merchant, opens his shop on a click and repairs.
-- Legion (read 2026-11-22): creature_template 49920 npcflag 131 (gossip, quest giver, vendor) with gossip_menu_id 0 and no quest
--   (no creature_queststarter / questender row): a click opens a gossip window (menu 0) instead of his shop, and he does not
--   repair.
--   His spawn 123001 has npcflag 0 (the template's counts).
-- Sourced: TDB 12.1.0 creature_template npcflag 4224 (vendor 128 + repair 4096); mop_world 4224 (MoP
--   7a2943ef took his Vashj'ir quests and the quest-giver bit off; Legion never had the quests).
-- Overwrites: creature_template 49920 npcflag 131 -> 4224 (his three npc_vendor rows stay).
UPDATE `creature_template` SET `npcflag`=4224 WHERE `entry`=49920 AND `npcflag`=131;
