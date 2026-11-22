-- Burning Steppes: Oralius and Kibler greet the player with their own text again.
--
-- What was wrong in Legion: Oralius 9177 (Morgan's Vigil) and Kibler 10260 (Flame Crest) had gossip_menu_id 0; their sniffed
-- menus 12662 / 12663 (npc_text 17804 / 17805) exist in Legion but were never shown.
-- Sourced: TDB 12.1 and 4.4.2 creature_template_gossip (9177 -> 12662, 10260 -> 12663, VerifiedBuild 48676).
-- Legion-only finding (cosmetic). Legion rows overwritten: creature_template.gossip_menu_id of 9177 and 10260 (0).
-- Idempotent: absolute UPDATEs.

UPDATE `creature_template` SET `gossip_menu_id` = 12662 WHERE `entry` = 9177;
UPDATE `creature_template` SET `gossip_menu_id` = 12663 WHERE `entry` = 10260;
