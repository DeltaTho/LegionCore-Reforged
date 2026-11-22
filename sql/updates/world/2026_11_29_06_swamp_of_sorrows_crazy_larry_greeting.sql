-- Swamp of Sorrows, Bogpaddle: Crazy Larry greets you in his own words.
--
-- What was wrong in Legion [V world_legion]: Crazy Larry 45948 had gossip_menu_id 0 ("Greetings, $N") although his menu 12102
--   (npc_text 16990, BroadcastText 46350 "Oh man, I'm glad someone is here! Things are CRAZY down here!") is in world_legion.
--   The realm-wide gossip commits (2026_11_28_10..12) did not take him: no TDB names his menu.
-- What the player sees now: Larry's own greeting above his quests (Crazy Larry 27597 ender; Kill Gil, Can't Take It With Them,
--   In With a Bang, Baba Bogbrew giver); the menu has no options, so nothing else changes.
-- Sourced: the menu and its text (Legion's own rows; the text is his). Ours: the menu id on the template (MoP's choice, no TDB).
-- Legion rows overwritten (reason): creature_template 45948 gossip_menu_id 0 -> 12102. Nothing deleted.
-- Idempotent: absolute UPDATE.

UPDATE `creature_template` SET `gossip_menu_id` = 12102 WHERE `entry` = 45948;
