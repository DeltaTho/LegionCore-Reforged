-- Swamp of Sorrows: Baba Bogbrew and Lord Itharius greet the player with their own lines instead of "Greetings, $N".
--
-- Both have creature_template.gossip_menu_id 0 in Legion while their menus are in world_legion, unattached: 12111 -> npc_text
-- 17006 (BroadcastText 46412 "I've been mixing potions since before the cartel wars...") and 12119 -> npc_text 17019
-- (BroadcastText 46462 "Greetings, $r. I am Lord Itharius of the Green Dragonflight...", VerifiedBuild 19116). Neither menu has
-- options or conditions, and no other creature uses them. Sourced: wiki Baba_Bogbrew and Lord_Itharius "Gossip" (the same
-- texts). The neither-TDB case of the 2026_11_28_10..12 gossip sweep (its sources are TDB creature_template_gossip only).
-- Quests stay listed; npcflag 3 on both keeps gossip and quest giver.
--
-- Overwrites (Legion values): creature_template 46172 / 46071 gossip_menu_id 0. Idempotent: guarded UPDATEs.

UPDATE `creature_template` SET `gossip_menu_id` = 12111 WHERE `entry` = 46172 AND `gossip_menu_id` = 0; -- Baba Bogbrew
UPDATE `creature_template` SET `gossip_menu_id` = 12119 WHERE `entry` = 46071 AND `gossip_menu_id` = 0; -- Lord Itharius
