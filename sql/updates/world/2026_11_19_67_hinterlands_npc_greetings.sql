-- The Hinterlands: eight NPCs greet the player with their own words instead of the generic line: Gryphon Master Talonaxe 5636,
-- Kerr Ironsight 43108, Dron Blastbrew 43109, Gilda Cloudcaller 43200 (Aerie Peak quest givers), Drakk Stonehand 11097 (trainer),
-- Ambassador Rualeth 17223, Bitsy 43739 (Stormfeather innkeeper) and the Hinterlands Flame Keeper 25944 (Midsummer).
-- Legion: their creature_template.gossip_menu_id is 0 although Legion holds each menu and its npc_text (BroadcastTextID set,
-- localized by the client data). Sourced: TDB 4.4.2 = 12.1.0 creature_template_gossip (VerifiedBuild 48676).
-- Options checked in Player::PrepareGossipMenu: a creature's own menu with no option rows falls back to menu 0's default
-- options, as menu 0 does today (Talonaxe, Kerr, Dron, Gilda, Rualeth, the Flame Keeper: npcflag 3, no option applies either
-- way); 4243 has "Train me." (trainer 3) as menu 0 gives Drakk today; 11764 has "Make this inn your home." and "Let me browse
-- your goods." as menu 0 gives Bitsy today. Quests stay (PrepareQuestMenu runs before the options).
-- Left out: Killium Bouldertoe 10061 and Roslyn Paxton 43766 (TDB menu 9821): Legion's 9821 lacks TDB's "I'd like to stable my
-- pet here." row, so their menu would drop the stable option menu 0 gives them today.
-- Overwrites Legion rows: creature_template.gossip_menu_id 0 -> the TDB menu of the eight entries.
UPDATE `creature_template` SET `gossip_menu_id`=11714 WHERE `entry`=5636;
UPDATE `creature_template` SET `gossip_menu_id`=11687 WHERE `entry`=43108;
UPDATE `creature_template` SET `gossip_menu_id`=11771 WHERE `entry`=43109;
UPDATE `creature_template` SET `gossip_menu_id`=11772 WHERE `entry`=43200;
UPDATE `creature_template` SET `gossip_menu_id`=4243 WHERE `entry`=11097;
UPDATE `creature_template` SET `gossip_menu_id`=12091 WHERE `entry`=17223;
UPDATE `creature_template` SET `gossip_menu_id`=11764 WHERE `entry`=43739;
UPDATE `creature_template` SET `gossip_menu_id`=9278 WHERE `entry`=25944;
