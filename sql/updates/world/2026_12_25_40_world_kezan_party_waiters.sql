-- Kezan: KTC waiters and waitresses carry drink trays through Life of the Party (14113/14153) and the pirate attack (14115).
-- Legion spawns no waiter in Kezan and has no accessory rows for them, so the HQ party had no drinks at all. The drinks are
-- not statics on retail: Drink Tray 48340 and Goblin Cocktails 48341-48343 ride the waiters as vehicle accessories
-- (vehicle 1351 / 1322, five seats; TDB 12.1 and 4.4.2 vehicle_template_accessory and npc_spellclick_spells, identical).
-- Spawns from TDB 12.1 (positions, orientation, wander 10, respawn 120):
--   retail 379 (the party) -> Legion bit 2 (aura 59073, KTC HQ 4765): KTC Waiter 48719 x3 (252247, 252311, 252343);
--   retail 380 (pirate attack) -> Legion bit 4 (aura 59074): TDB stacks 11 x 48805 and 8 x 48806 on 6 spots (several sniffs
--   of one spawn point each); one spawn per spot, the entry most often seen there (ties alternate): 48805 x3, 48806 x3.
-- Accessories are seated through HandleSpellClick (Vehicle::InstallAccessory, no RecAura), so the waiters get TDB's
-- 46598 click row; add_npc_flag 0 keeps them unclickable for players (all five seats are taken anyway).
-- The 380 spawns get IMMUNE_TO_NPC on the spawn (template | 0x200: 48805 0 -> 512, 48806 32768 -> 33280; a spawn's
-- unit_flags replace the template's) like the Kezan Partygoers 35202 beside them (TDB 512): faction 1770 and the Pirate
-- Party Crashers' 2102 are enemies, and the pirates would leave the players to kill the waiters (ours; TDB lists 0).
-- 48805 gets TDB's template aura 90909 (Drink Tray, the tray-carrying pose) as 48719 already has; 48806 has 89842.
-- No Legion row is removed: Legion has no accessory, click or 48805 addon rows and no 48719/48805/48806 spawn anywhere.
-- Not changed (lead): the cocktails' own click (89908, creates item 63530) - Legion's 48342/48343 rows have cast_flags 0
-- and the templates npcflag 0, TDB 1 / 16777216; those templates are shared with Legion's Azshara statics.
DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` IN (48719,48805,48806) AND `seat_id` BETWEEN 0 AND 4;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`,`accessory_entry`,`seat_id`,`offsetX`,`offsetY`,`offsetZ`,`offsetO`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(48719,48340,0,0,0,0,0,1,'KTC Waiter - Drink Tray',8,0),
(48719,48341,1,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48719,48341,2,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48719,48342,3,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48719,48343,4,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48805,48340,0,0,0,0,0,1,'KTC Waiter - Drink Tray',8,0),
(48805,48341,1,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48805,48341,2,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48805,48342,3,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48805,48343,4,0,0,0,0,1,'KTC Waiter - Goblin Cocktail',8,0),
(48806,48340,0,0,0,0,0,1,'KTC Waitress - Drink Tray',8,0),
(48806,48341,1,0,0,0,0,1,'KTC Waitress - Goblin Cocktail',8,0),
(48806,48341,2,0,0,0,0,1,'KTC Waitress - Goblin Cocktail',8,0),
(48806,48342,3,0,0,0,0,1,'KTC Waitress - Goblin Cocktail',8,0),
(48806,48343,4,0,0,0,0,1,'KTC Waitress - Goblin Cocktail',8,0);

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (48719,48805,48806) AND `spell_id`=46598;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(48719,46598,1,0,0),
(48805,46598,1,0,0),
(48806,46598,1,0,0);

DELETE FROM `creature_template_addon` WHERE `entry`=48805;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(48805,0,0,0,1,0,'90909');

DELETE FROM `creature` WHERE `guid` BETWEEN 146995900 AND 146995908;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`,`AiID`,`MovementID`,`MeleeID`,`isActive`,`skipClone`,`personal_size`,`isTeemingSpawn`,`unit_flags3`) VALUES
(146995900,48719,648,4737,4765,1,2,'',0,0,-8453.31,1347.03,102.124,5.08593,120,10,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0,0),
(146995901,48719,648,4737,4765,1,2,'',0,0,-8502.1,1320.74,101.822,4.78122,120,10,0,1,0,1,0,0,0,0,0,0,0,0,0,0,0,0),
(146995902,48719,648,4737,4765,1,2,'',0,0,-8515,1304.99,101.843,0.698132,120,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0),
(146995903,48805,648,4737,4765,1,4,'',0,0,-8521.72,1367.73,101.804,0,120,10,0,1,0,1,0,0,512,0,0,0,0,0,0,0,0,0),
(146995904,48805,648,4737,4765,1,4,'',0,0,-8443.53,1316.26,102.369,2.84489,120,10,0,1,0,1,0,0,512,0,0,0,0,0,0,0,0,0),
(146995905,48805,648,4737,4765,1,4,'',0,0,-8517.72,1312.55,102.111,0.401426,120,10,0,1,0,1,0,0,512,0,0,0,0,0,0,0,0,0),
(146995906,48806,648,4737,4765,1,4,'',0,0,-8478.79,1383.27,101.781,0,120,10,0,1,0,1,0,0,33280,0,0,0,0,0,0,0,0,0),
(146995907,48806,648,4737,4765,1,4,'',0,0,-8483.06,1310.71,101.78,0,120,10,0,1,0,1,0,0,33280,0,0,0,0,0,0,0,0,0),
(146995908,48806,648,4737,4765,1,4,'',0,0,-8452,1376.19,102.355,4.18879,120,10,0,1,0,1,0,0,33280,0,0,0,0,0,0,0,0,0);
