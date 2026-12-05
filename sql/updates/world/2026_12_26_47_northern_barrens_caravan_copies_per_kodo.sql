-- Northern Barrens: rides 3 and 4 (Mor'shan Caravan Pick-Up 29109, Mor'shan Caravan Delivery 29111), each caravan kodo starts
-- only its own pack kodo and cart.
-- Legion before: Rocco Whipshank 52220 (rows 1-2) and Nagala Whipshank 52207 (rows 1-2) summoned the pack kodo and cart copies
-- (52212 / 52211, 522121 / 522111) as their own summons, and the caravan kodo set them walking with SET_DATA on every copy of
-- that entry within 50 yd (52209 rows 4-5, waypoint 2) or 100 yd (52314 rows 3-4, waypoint 3). Two players riding close
-- together, or a new ride after one whose kodo was never boarded (its copies stand at the column for 5 min), started each
-- other's copies: a copy already on its way was sent back to the start of its route, and a second column walked behind one kodo.
-- Now: the caravan kodo summons its two copies itself when it appears, at Legion's own spots and with Legion's own summon type
-- and lifetime (TIMED_OR_DEAD 300 s), stores each one as it is summoned (SUMMONED_UNIT, stored lists 1 and 2), and starts only
-- those (SET_DATA to the stored lists); a kodo that nobody boards takes its two copies with it when it goes after 60 s
-- (data 9 9 -> despawn). The giver's ride option and quest gates are unchanged (the kodo itself is gated, files 40/41/45).
-- What the player sees: one pack kodo and one cart behind his own caravan kodo, starting when it does, whoever else rides.
-- Ours (no source describes two parallel rides): the mechanism. Kept: the copies' spots, routes, pauses and despawns.
-- Removes Legion's smart_scripts 52220 ids 1-2 and 52207 ids 1-2 (the copy summons, moved to the kodos unchanged) and the four
-- source-22 conditions file 40/41 put on them; overwrites 52207 id 0 (link 1 -> 0, its chain is gone) and the targets of 52209
-- ids 4-5 and 52314 ids 3-4 (CREATURE_DISTANCE 50/100 yd -> STORED 1/2). Adds 52209 ids 32-37, 52314 ids 20-25, 52212 id 3,
-- 52211 id 3, 522121 id 2, 522111 id 2.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (2,3) AND `SourceEntry` IN (52220,52207) AND `SourceId`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1` IN (29109,29111);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (52220,52207) AND `source_type`=0 AND `id` IN (1,2) AND `event_type` IN (61,62) AND `action_type`=12;
UPDATE `smart_scripts` SET `link`=0 WHERE `entryorguid`=52207 AND `source_type`=0 AND `id`=0;
UPDATE `smart_scripts` SET `target_type`=12, `target_param1`=1, `target_param2`=0 WHERE `entryorguid`=52209 AND `source_type`=0 AND `id`=4;
UPDATE `smart_scripts` SET `target_type`=12, `target_param1`=2, `target_param2`=0 WHERE `entryorguid`=52209 AND `source_type`=0 AND `id`=5;
UPDATE `smart_scripts` SET `target_type`=12, `target_param1`=1, `target_param2`=0 WHERE `entryorguid`=52314 AND `source_type`=0 AND `id`=3;
UPDATE `smart_scripts` SET `target_type`=12, `target_param1`=2, `target_param2`=0 WHERE `entryorguid`=52314 AND `source_type`=0 AND `id`=4;
DELETE FROM `smart_scripts` WHERE `entryorguid`=52209 AND `source_type`=0 AND `id` IN (32,33,34,35,36,37);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52314 AND `source_type`=0 AND `id` IN (20,21,22,23,24,25);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (52212,52211) AND `source_type`=0 AND `id`=3;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (522121,522111) AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52209,0,32,0,'',54,0,100,0,0,0,0,0,0,12,52212,1,300000,0,0,0,8,0,0,0,0,-390.455,-2679.86,95.733,6.0427,'Chief Caravan Kodo - On just summoned - Summon its Mor''shan Kodo copy (Legion''s spot)'),
(52209,0,33,0,'',54,0,100,0,0,0,0,0,0,12,52211,1,300000,0,0,0,8,0,0,0,0,-401.512,-2677.94,95.733,6.0796,'Chief Caravan Kodo - On just summoned - Summon its Crossroads Caravan Cart copy (Legion''s spot)'),
(52209,0,34,0,'',17,0,100,0,52212,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On summoned Mor''shan Kodo - Store it (list 1)'),
(52209,0,35,0,'',17,0,100,0,52211,0,0,0,0,64,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On summoned Crossroads Caravan Cart - Store it (list 2)'),
(52209,0,36,0,'',59,0,100,0,1,0,0,0,0,45,9,9,0,0,0,0,12,1,0,0,0,0,0,0,0,'Chief Caravan Kodo - On timed event 1 (nobody boarded) - Set data 9 9 on its kodo copy (despawn)'),
(52209,0,37,0,'',59,0,100,0,1,0,0,0,0,45,9,9,0,0,0,0,12,2,0,0,0,0,0,0,0,'Chief Caravan Kodo - On timed event 1 (nobody boarded) - Set data 9 9 on its cart copy (despawn)'),
(52314,0,20,0,'',54,0,100,0,0,0,0,0,0,12,522121,1,300000,0,0,0,8,0,0,0,0,264.767,-2555.14,91.668,6.261,'Master Caravan Kodo - On just summoned - Summon its kodo copy (Legion''s spot)'),
(52314,0,21,0,'',54,0,100,0,0,0,0,0,0,12,522111,1,300000,0,0,0,8,0,0,0,0,253.623,-2555.14,91.668,6.261,'Master Caravan Kodo - On just summoned - Summon its cart copy (Legion''s spot)'),
(52314,0,22,0,'',17,0,100,0,522121,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On summoned kodo copy - Store it (list 1)'),
(52314,0,23,0,'',17,0,100,0,522111,0,0,0,0,64,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On summoned cart copy - Store it (list 2)'),
(52314,0,24,0,'',59,0,100,0,1,0,0,0,0,45,9,9,0,0,0,0,12,1,0,0,0,0,0,0,0,'Master Caravan Kodo - On timed event 1 (nobody boarded) - Set data 9 9 on its kodo copy (despawn)'),
(52314,0,25,0,'',59,0,100,0,1,0,0,0,0,45,9,9,0,0,0,0,12,2,0,0,0,0,0,0,0,'Master Caravan Kodo - On timed event 1 (nobody boarded) - Set data 9 9 on its cart copy (despawn)'),
(52212,0,3,0,'',38,0,100,0,9,9,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mor''shan Kodo (ride 3 copy) - On data 9 9 (its kodo left unboarded) - Despawn'),
(52211,0,3,0,'',38,0,100,0,9,9,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Crossroads Caravan Cart (ride 3 copy) - On data 9 9 (its kodo left unboarded) - Despawn'),
(522121,0,2,0,'',38,0,100,0,9,9,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kodo copy (ride 4) - On data 9 9 (its kodo left unboarded) - Despawn'),
(522111,0,2,0,'',38,0,100,0,9,9,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cart copy (ride 4) - On data 9 9 (its kodo left unboarded) - Despawn');
