-- Northern Barrens: The Escape (863) - the stolen shredder's third line no longer sends the player on to Ratchet.
-- Legion: npc_wizzlecrank_shredder says script_texts -1000304 (SAY_PROGRESS_3) after the ambush, "...it's still a ways to
-- Ratchet!", although 863 is handed in at Sputtervalve at Nozzlepot's Outpost, a few yards on (the pilot's lines were already
-- fixed in 2026_12_27_00). Sourced: 7.3.5 BroadcastText 1041 "That was a close one! Well, let's get going, we're almost there."
-- (hotfixes_legion broadcast_text, as MoP 5.4.8 creature_text 3439/5 uses), and its frFR text from broadcast_text_locale 1041
-- into content_loc2 (the row had no locale text). The script reads script_texts by entry, so the row is changed in place.
UPDATE `script_texts` SET `content_default` = 'That was a close one! Well, let''s get going, we''re almost there.', `content_loc2` = 'On l’a échappé belle ! Bien, continuons notre route, nous y sommes presque !' WHERE `entry` = -1000304;
