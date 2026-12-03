-- The Lost Isles (25184 Wild Mine Cart Ride): accepting the quest at the Mine Cart (39341) seats the player in a mine cart
-- (39329) that rolls down the 13-point track to the lumber yard with his labor-mine followers in the back seats and throws him
-- out at the end of the line, where the credit comes (npc_lost_isles_mine_cart / npc_lost_isles_mine_cart_vehicle).
-- Legion before: Mine Cart 39341's SmartAI id 0 teleported the accepting player to 2359.14, 1930.9, 24.06 and the quest's
-- StartScript 25184 (quest_start_scripts command 8) gave the 39335 credit at once: no ride. Sourced: quest text ("jump in"),
-- comment 2014-07-19 [+1] (blown out of the cart against the tarp), DB2 73746 "Wild Mine Cart Ride: Summon Mine Cart"
-- (summons 39329, SummonProperties 827 = vehicle, ride 73747 "Riding Mine Cart"), Vehicle 688 (seats 7625-7629).
-- Removed Legion rows (replaced by the ride): smart_scripts 39341/0 id 0 (teleport), quest_start_scripts 25184 (credit on
-- accept) and quest_template.StartScript 25184.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39341 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 62;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_lost_isles_mine_cart' WHERE `entry` = 39341;
DELETE FROM `quest_start_scripts` WHERE `id` = 25184 AND `command` = 8 AND `datalong` = 39335;
UPDATE `quest_template` SET `StartScript` = 0 WHERE `ID` = 25184 AND `StartScript` = 25184;

-- The ride vehicle 39329 (Legion: VehicleId 0, no script; MoP 688). Its only Legion spawn 190188 (mask 1, Kezan 501,2978) gets
-- the same AI, which never starts without a rider.
UPDATE `creature_template` SET `VehicleId` = 688, `ScriptName` = 'npc_lost_isles_mine_cart_vehicle' WHERE `entry` = 39329;

-- 73746 summons at DEST_NEARBY_ENTRY (range 100): the cart at the top of the track.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 73746;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,73746,0,0,31,0,3,39341,0,0,0,'','Wild Mine Cart Ride: Summon Mine Cart - at the Mine Cart at the top of the track');

-- The track, as MoP's script_waypoint 39329 (13 points; point 0 = TDB 12.1's Mine Cart spot 2058.64, 1841.99, 139.985).
DELETE FROM `script_waypoint` WHERE `entry` = 39329;
INSERT INTO `script_waypoint` (`entry`,`pointid`,`location_x`,`location_y`,`location_z`,`waittime`,`point_comment`) VALUES
(39329,0,2058.63,1841.98,139.98,2000,'Wild Mine Cart Ride - top of the track'),
(39329,1,2078.8,1848.5,138.05,0,''),
(39329,2,2111.78,1857.47,127.66,0,''),
(39329,3,2147.27,1868.17,127.27,0,''),
(39329,4,2166.08,1875.21,119.73,0,''),
(39329,5,2196.36,1884.54,92.42,0,''),
(39329,6,2209.92,1888.56,73.5,0,''),
(39329,7,2241.64,1897.91,57.52,0,''),
(39329,8,2279.63,1907.49,38.2,0,''),
(39329,9,2323.75,1922.29,29.68,0,''),
(39329,10,2339.92,1928.17,26.91,0,''),
(39329,11,2351.48,1929.54,25.42,0,''),
(39329,12,2371.15,1934.53,21.01,0,'Wild Mine Cart Ride - end of the line (riders thrown out)');
