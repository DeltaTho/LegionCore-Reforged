-- Azshara: the Bilgewater Rocketway ride (Rocket-jockey 43217; Redhound Projectile Transit 43240), scripts in
-- zone_azshara_rocketway.cpp. Ported from MoP 5.4.8 2026_12_18_10_world.sql.
-- Sourced: the ride and its five stations (warcraft.wiki.gg Bilgewater Rocket-jockey, Joy Ride; Horde only), menu 11706's
-- four option rows and their broadcast texts, BT 43249 "Southern Rocketway Terminus, please." (11705's option 0 has it), the
-- five welcome lines BT 43240 / 43257-43260, 80793 summoning 43240 and seating its summoner with 80804, vehicle 939 (MoP's
-- 43240 row; Vehicle 939 with seat 8162 in the 7.3.5 DB2).
-- Ours: option 4 as the Southern Terminus row of 11706; 80793's destination = the nearest jockey; the jockey at the
-- destination says his station's welcome line to the arriving player (speaker and moment are not sourced). The menu is built
-- by npc_azshara_rocketway_jockey (the other four stations from 11706's rows); 43217 keeps its template menu 11705.

-- Legion had no ScriptName on either, and 43240 had VehicleId 0: the summon effect then seats nobody (it returns when the
-- summon is no vehicle). TDB 12.1 has 0 too (post-8.0); MoP's row and the 7.3.5 Vehicle/VehicleSeat data give 939 / 8162.
UPDATE `creature_template` SET `ScriptName`='npc_azshara_rocketway_jockey' WHERE `entry`=43217;
UPDATE `creature_template` SET `ScriptName`='npc_azshara_rocketway_transport', `VehicleId`=939 WHERE `entry`=43240;

DELETE FROM `gossip_menu_option` WHERE `MenuID`=11706 AND `OptionID`=4;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11706,4,0,'Southern Rocketway Terminus, please.',43249,0,0,0,0,'',0,0);

-- The same text as 11705 option 0 (BT 43249), so its locale rows are copied (the broadcast text's locale is shown first anyway)
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID`=11706 AND `OptionID`=4;
INSERT INTO `gossip_menu_option_locale` (`MenuID`,`OptionID`,`Locale`,`OptionText`,`BoxText`)
SELECT 11706, 4, `Locale`, `OptionText`, `BoxText` FROM `gossip_menu_option_locale` WHERE `MenuID`=11705 AND `OptionID`=0;

-- 80793 Summon Rocketway Transport: TARGET_DEST_NEARBY_ENTRY (46) needs its entry; without a row the search takes any object
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=80793;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,80793,0,0,31,0,3,43217,0,0,0,'','Summon Rocketway Transport - at the nearest Bilgewater Rocket-jockey');

-- Legion had no texts for 43217; locales come from the broadcast texts
DELETE FROM `creature_text` WHERE `CreatureID`=43217;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(43217,0,0,'Welcome to the Southern Rocketway Terminus! Home of the world famous Secret Lab!',12,0,100,0,0,0,43260,0,0,0,'Bilgewater Rocket-jockey - Southern Terminus - rider arrives'),
(43217,1,0,'Welcome to the Orgrimmar Rocketway Exchange! You still look to be in one piece.',12,0,100,0,0,0,43240,0,0,0,'Bilgewater Rocket-jockey - Orgrimmar Exchange - rider arrives'),
(43217,2,0,'Welcome to the Gallywix Rocketway Exchange! Debts to pay or get the heck away.',12,0,100,0,0,0,43257,0,0,0,'Bilgewater Rocket-jockey - Gallywix Exchange - rider arrives'),
(43217,3,0,'Welcome to the Northern Rocketway Exchange! We at Rocketway Relations are glad you survived that last turn!',12,0,100,0,0,0,43258,0,0,0,'Bilgewater Rocket-jockey - Northern Exchange - rider arrives'),
(43217,4,0,'Welcome to the Northern Rocketway Terminus! You probably took a wrong turn, but we''re happy to have you anyway!',12,0,100,0,0,0,43259,0,0,0,'Bilgewater Rocket-jockey - Northern Terminus - rider arrives');
