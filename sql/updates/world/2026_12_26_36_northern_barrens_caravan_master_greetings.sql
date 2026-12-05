-- Northern Barrens: Halga Bloodeye 34258 (Far Watch Post, 13949) and Rocco Whipshank 34578 (Grol'dom Farm, 13975) greet the
-- player with their own words instead of the default greeting.
-- Legion before: both use the menu of their own entry (gossip_menu_id 34258 / 34578), which has an option row but no
-- gossip_menu row, so the window showed the default "Greetings, $n" text; the options carry no BroadcastText, so they were
-- not localised. Legion holds the sniffed TDB menus 10514 (npc_text 14545 -> BroadcastText 34627) and 10528 (npc_text 14565 ->
-- BT 34790) unused; TDB 12.1 creature_template_gossip gives exactly these menus to 34258 and 34578 (VerifiedBuild 48676), and
-- the texts are in Legion's 7.x broadcast_text (VerifiedBuild 26124, frFR present in broadcast_text_locale). MoP (ledger 109
-- cf43f632c, 125/126) used menus 10514/10528 directly.
-- Now: the sniffed texts are added to the menus Legion uses (34258 -> npc_text 14545, 34578 -> npc_text 14565), so the
-- conditions and SmartAI GOSSIP_SELECT rows on menus 34258/34578 (2026_12_26_30/31, native ids 34258/0, 34578/0) stay as
-- they are; the two options get their sniffed BroadcastText (10514/0 BT 34629, 10528/0 BT 34817) and lose a trailing space.
-- What the player sees: Halga: "I'm honor-bound to get these supplies to the Crossroads. Pitch in or step aside."; Rocco:
-- "Ho, $n! My brother Balgor tells me you're quite the shot from the back of a kodo. ..." (sourced, TDB sniffs).
-- Adds gossip_menu (34258,14545) and (34578,14565); overwrites gossip_menu_option 34258/0 and 34578/0 OptionText (trailing
-- space) and OptionBroadcastTextID 0 -> 34629 / 34817. Keeps menus 10514/10528 and everything else of the options.
DELETE FROM `gossip_menu` WHERE `MenuID`=34258 AND `TextID`=14545;
DELETE FROM `gossip_menu` WHERE `MenuID`=34578 AND `TextID`=14565;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(34258,14545),
(34578,14565);
UPDATE `gossip_menu_option` SET `OptionText`='Yes, I''m ready. Let''s do this thing!', `OptionBroadcastTextID`=34629 WHERE `MenuID`=34258 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `OptionText`='Bring it on, Rocco.', `OptionBroadcastTextID`=34817 WHERE `MenuID`=34578 AND `OptionID`=0;
