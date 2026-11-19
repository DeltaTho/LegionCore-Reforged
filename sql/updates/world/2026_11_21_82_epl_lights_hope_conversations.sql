-- Eastern Plaguelands, Light's Hope Chapel and Tyr's Hand: four residents' conversations, as both TDBs.
--  * Legion left creature_template.gossip_menu_id 0 on Crusade Commander Korfax 16112, Rimblat Earthshatter 16134, Archmage
--    Angela Dosantos 16116 and Lord Raymond George 49856, so none of them showed their own menu although the menus exist here
--    (7099, 7103, 7096, 12530). Sourced: TDB 4.4.2 and 12.1.0 creature_template_gossip (16112 -> 7099, 16116 -> 7096,
--    49856 -> 12530, VerifiedBuild 48676) and both TDBs' gossip_menu 7103 (Rimblat's texts 8357 / 16964).
--  * Korfax, menu 7099: Legion has only option 1 "Korfax, where can I find Dark Iron scraps?". Both TDBs add option 0 "What is
--    Dreadnaught armor?" (broadcast 11960) -> 7106 (npc_text 8363) -> "Continue please." (11962) -> 7107 (8364) -> "Anything
--    else?" (11964) -> 7108 (8365).
--  * Rimblat, menu 7103: "What brings a tauren to the Plaguelands?" (11983) -> 7113 (8371) -> "Continue please." (11985) -> 7114
--    (8372) -> "Continue please." -> 7115 (8373).
--  * Angela's Atiesh story (7127-7135) holds each option once in Legion already (MoP had them twice: nothing to remove here).
--  * npc_text: 8363 and 8364 exist with probability 0 (set to 1); 8365 and 8371-8373 are new, text from the broadcast rows.
--    Options and texts carry their BroadcastTextID, so the client's broadcast locale (frFR included) is used.
-- Legion rows overwritten: creature_template.gossip_menu_id of 16112, 16116, 16134, 49856 (0 -> menu); npc_text 8363, 8364
-- Probability0 0 -> 1. Nothing deleted that this file does not insert back.
-- Ported-from: MoP 5.4.8 b7c8ca0f; LEGION-ONLY for the four menu ids.
UPDATE `creature_template` SET `gossip_menu_id`=7099  WHERE `entry`=16112 AND `gossip_menu_id`=0;
UPDATE `creature_template` SET `gossip_menu_id`=7103  WHERE `entry`=16134 AND `gossip_menu_id`=0;
UPDATE `creature_template` SET `gossip_menu_id`=7096  WHERE `entry`=16116 AND `gossip_menu_id`=0;
UPDATE `creature_template` SET `gossip_menu_id`=12530 WHERE `entry`=49856 AND `gossip_menu_id`=0;

DELETE FROM `gossip_menu_option` WHERE (`MenuID`,`OptionID`) IN ((7099,0),(7106,0),(7107,0),(7103,0),(7113,0),(7114,0));
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(7099,0,0,'What is Dreadnaught armor?',11960,7106,0,0,0,'',0,0),
(7106,0,0,'Continue please.',11962,7107,0,0,0,'',0,0),
(7107,0,0,'Anything else?',11964,7108,0,0,0,'',0,0),
(7103,0,0,'What brings a tauren to the Plaguelands?',11983,7113,0,0,0,'',0,0),
(7113,0,0,'Continue please.',11985,7114,0,0,0,'',0,0),
(7114,0,0,'Continue please.',11985,7115,0,0,0,'',0,0);

DELETE FROM `gossip_menu` WHERE (`MenuID`,`TextID`) IN ((7106,8363),(7107,8364),(7108,8365),(7113,8371),(7114,8372),(7115,8373));
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(7106,8363),(7107,8364),(7108,8365),(7113,8371),(7114,8372),(7115,8373);

UPDATE `npc_text` SET `Probability0`=1 WHERE `ID`=8363 AND `BroadcastTextID0`=11961;
UPDATE `npc_text` SET `Probability0`=1 WHERE `ID`=8364 AND `BroadcastTextID0`=11963;
DELETE FROM `npc_text` WHERE `ID` IN (8365,8371,8372,8373);
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`) VALUES
(8365,1,11965),(8371,1,11984),(8372,1,11986),(8373,1,11987);
