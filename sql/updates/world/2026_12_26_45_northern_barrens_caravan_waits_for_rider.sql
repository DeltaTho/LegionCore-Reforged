-- Northern Barrens: rides 3 and 4 (29109 Mor'shan Caravan Pick-Up, 29111 Mor'shan Caravan Delivery) wait for their rider.
-- Legion before: the start rows 52209 id 1 and 52314 id 1 (PASSENGER_BOARDED -> WP_START) have no filter on who boarded. The
-- accessory Balgor (344310 / 344311) is seated at summon (Creature::AIM_Initialize -> Vehicle::Reset -> InstallAccessory ->
-- HandleSpellClick -> VehicleJoinEvent -> PassengerBoarded), so the kodo set off empty one update after it appeared; a player
-- who boarded late restarted the path or watched it leave without him.
-- Now: the route starts only for a player passenger (CONDITION_TYPE_MASK 32, TYPEMASK_PLAYER 0x10; invoker = the passenger).
-- A kodo nobody boards goes away after 60 s (ours), and Rocco offers no second kodo while a Chief Caravan Kodo 52209 is within
-- 40 yd (as Nagala's gate for 52314), so a waiting kodo cannot be doubled after Calling the Caravan's 35 s run out.
-- Legion rows: none removed or overwritten; adds conditions and smart_scripts 52209 ids 24-26, 52314 ids 17-19.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (2,27) AND `SourceEntry`=52209 AND `SourceId`=0 AND `ConditionTypeOrReference`=32;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (2,20) AND `SourceEntry`=52314 AND `SourceId`=0 AND `ConditionTypeOrReference`=32;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=52220 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=29;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=52220 AND `SourceId`=0 AND `ConditionTypeOrReference`=29;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,52209,0,0,32,0,16,0,0,0,0,'','Chief Caravan Kodo: start the route only for a player passenger, not for its accessory Balgor'),
(22,27,52209,0,0,32,0,16,0,0,0,0,'','Chief Caravan Kodo: a player passenger cancels the unboarded despawn'),
(22,2,52314,0,0,32,0,16,0,0,0,0,'','Master Caravan Kodo: start the route only for a player passenger, not for its accessory Balgor'),
(22,20,52314,0,0,32,0,16,0,0,0,0,'','Master Caravan Kodo: a player passenger cancels the unboarded despawn'),
(15,52220,0,0,0,29,0,52209,40,0,1,0,'','Rocco Whipshank: ride option not while a Chief Caravan Kodo is within 40 yd'),
(22,1,52220,0,0,29,0,52209,40,0,1,0,'','Rocco Whipshank: summon the Chief Caravan Kodo not while one is within 40 yd of the player');

DELETE FROM `smart_scripts` WHERE `entryorguid`=52209 AND `source_type`=0 AND `id` IN (24,25,26);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52314 AND `source_type`=0 AND `id` IN (17,18,19);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52209,0,24,0,'',54,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,100,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On just summoned - Timed event 1 in 60 s'),
(52209,0,25,0,'',59,0,100,0,1,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On timed event 1 (nobody boarded) - Despawn'),
(52209,0,26,0,'',27,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On player boarded - Cancel timed event 1'),
(52314,0,17,0,'',54,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,100,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On just summoned - Timed event 1 in 60 s'),
(52314,0,18,0,'',59,0,100,0,1,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On timed event 1 (nobody boarded) - Despawn'),
(52314,0,19,0,'',27,0,100,0,0,0,0,0,0,74,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On player boarded - Cancel timed event 1');
