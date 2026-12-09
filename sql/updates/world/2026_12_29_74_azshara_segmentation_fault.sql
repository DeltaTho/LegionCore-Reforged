-- Azshara, Secret Lab: Segmentation Fault: Core Dumped (14310). Dossier B4 row 5.
-- Player sees: pull the lever, 3 s later a Hulking Labgoblin appears and says he must push the cart; a cart with the
-- Azsharite Core on it rolls out 5 s after, the core overheats (centre-screen warnings) and must be cooled with the
-- Fireliminator along the way; at the far end the quest is credited and the interns admire the core. Source: MoP
-- and its pre-pass rows (play-tested on MoP), route = MoP's 47 nodes, the same road as UWOW's own sniffed
-- 17 nodes of the dead 36958 chain (within 3 yd). The three actors are active objects so the event does not freeze
-- when the player falls more than ~90 yd behind (SET_ACTIVE, action 48).
-- Legion had nothing behind the Reactor Control Console 195683: no event_scripts row for its event 22314, no SmartAI
-- on the Hulking Labgoblin 36136, the Automated Lab Transport 36098 (VehicleId 0, no path) or the Azsharite Core 36105,
-- no spell_target_position for the two DEST_DB summons. The quest could not be done. This is MoP's whole chain (its
-- rows from before the pass plus, ledger row 130), adapted:
--  * Legion's FORCE_DESPAWN ignores its target list (SmartScript.cpp, it always despawns the script's owner), so the
--    melted core tells the cart by SET_DATA 1 1 and the cart despawns itself.
--  * the cart's two displays (37144, and 29985 with no geometry) are picked at random in Legion: the summon morphs
--    to 37144.
--  * the event script casts 69661 triggered (dataint 1), so a mounted or shapeshifted player still gets his labgoblin.
--  * WP_START's quest parameter (14310 on MoP) is 0: the credit is the cart's own cast, no escort rule is wanted.
--  * MoP's parked cart (a static 36098 that the lever sends away) is not ported: neither TDB dump spawns one and
--    Legion keeps TDB's two static hazard lights 36125 where it would stand (dossier U-5).

-- lever 195683 (goober, Data2 event 22314): 3 s later the player casts 69661 -> forced 68374 Summon Hobgoblin Pusher
DELETE FROM `event_scripts` WHERE `id` = 22314;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES (22314,3,15,69661,1,1,0,0,0,0);
DELETE FROM `spell_target_position` WHERE `id` IN (68348, 68374);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68348,1,2548.5,-5797.08,77.2476,1.5708),
(68374,1,2543.36,-5801.18,77.0676,0);

-- Automated Lab Transport 36098: vehicle 502 (seat 0 the core, 1-2 the hazard lights of vehicle_template_accessory,
-- 3 the labgoblin), walk speed 2.4 as on MoP (6 yd/s: node 44 after about 67 s, the timers below depend on it).
UPDATE `creature_template` SET `AIName` = 'SmartAI', `VehicleId` = 502, `speed_walk` = 2.4 WHERE `entry` = 36098;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36105, 36136);
-- the core's heat is the script's (68389 after 5-8 s): UWOW's addon started it with a stack at the summon
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 36105;

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (36098, 36105, 36136) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36098,0,0,0,38,0,100,1,1,1,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - On Data 1 1 (its core melted) - Despawn, no credit'),
(36098,0,1,2,54,0,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - On Summoned - Set phase 1'),
(36098,0,2,7,61,0,100,0,0,0,0,0,3,0,37144,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - Linked - The cart display'),
(36098,0,3,0,1,1,100,1,5000,5000,0,0,53,0,36098,0,0,70000,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - 5 s after the summon - Start the path'),
(36098,0,4,5,40,0,100,0,44,36098,0,0,11,68379,3,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - On waypoint 44 - Cast Core Delivery Quest Credit'),
(36098,0,5,6,61,0,100,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - Linked - Despawn after 5 s'),
(36098,0,6,0,61,0,100,0,0,0,0,0,45,1,1,0,0,0,0,11,36061,15,0,0,0,0,0,'q14310 - Automated Lab Transport - Linked - Set Data 1 1 on Research Interns (they admire the core)'),
(36098,0,7,0,61,0,100,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Automated Lab Transport - Linked - Active object while it rolls (its cell updates beyond 90 yd)'),
(36105,0,0,1,54,0,100,0,0,0,0,0,11,46598,3,0,0,0,0,11,36098,10,0,0,0,0,0,'q14310 - Azsharite Core - On Summoned - Ride the Automated Lab Transport'),
(36105,0,1,13,61,0,100,0,0,0,0,0,41,73000,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Despawn after 73 s'),
(36105,0,2,3,1,0,100,1,5000,8000,0,0,11,68389,3,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - After 5-8 s - Cast Periodic Overheat'),
(36105,0,3,7,61,0,100,0,0,0,0,0,102,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - No health regeneration'),
(36105,0,4,5,6,0,100,0,0,0,0,0,45,1,1,0,0,0,0,11,36098,5,0,0,0,0,0,'q14310 - Azsharite Core - On Death - Set Data 1 1 on its cart (despawn, no credit)'),
(36105,0,5,12,61,0,100,0,0,0,0,0,11,68392,3,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Cast Meltdown'),
(36105,0,6,0,8,0,100,0,68283,0,6000,6000,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Spellhit Extinguish while hot - Cools off emote'),
(36105,0,7,0,61,0,100,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Overheating emote'),
(36105,0,8,0,8,0,100,0,68283,0,0,0,28,68380,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Spellhit Extinguish - Remove Overheating'),
(36105,0,9,0,60,0,100,1,1000,1000,1000,1000,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Update at 60 % - Integrity emote'),
(36105,0,10,0,60,0,100,1,1000,1000,1000,1000,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Update at 40 % - Dangerously close emote'),
(36105,0,11,0,60,0,100,1,1000,1000,1000,1000,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Update at 20 % - About to go critical emote'),
(36105,0,12,0,61,0,100,0,0,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Goes critical emote'),
(36105,0,13,14,61,0,100,0,0,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Reactor Core Flushed emote'),
(36105,0,14,0,61,0,100,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Active object while it rides (its cell updates beyond 90 yd)'),
(36136,0,0,1,54,0,100,0,0,0,0,0,11,68348,3,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - On Summoned - Cast Summon Automated Lab Transport'),
(36136,0,1,2,61,0,100,0,0,0,0,0,11,68370,3,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - Linked - Cast Summon Azsharite Core'),
(36136,0,2,3,61,0,100,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - Linked - Say We must push little cart'),
(36136,0,3,9,61,0,100,0,0,0,0,0,45,2,2,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - Linked - Set Data 2 2 on self'),
(36136,0,4,0,38,0,100,0,2,2,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - On Data 2 2 - Set phase 1'),
(36136,0,5,6,1,1,100,1,3000,3000,0,0,11,86319,3,0,0,0,0,11,36098,15,0,0,0,0,0,'q14310 - Hulking Labgoblin - After 3 s - Ride the Automated Lab Transport'),
(36136,0,6,7,61,0,100,0,0,0,0,0,41,70000,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - Linked - Despawn after 70 s'),
(36136,0,7,0,61,0,100,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - Linked - Set phase 2'),
(36136,0,8,0,8,2,100,0,68283,0,8000,8000,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - On Spellhit Extinguish - Hosed line'),
(36136,0,9,0,61,0,100,0,0,0,0,0,48,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'q14310 - Hulking Labgoblin - Linked - Active object while it rides (its cell updates beyond 90 yd)');
-- SourceGroup = event id + 1, ConditionTarget 1 = the core (update events have no invoker); HP_PCT 38 with comparison 4 (lower or equal)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 36105 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,7,36105,0,0,1,1,68380,0,0,0,0,'','Azsharite Core - cools off only when there is heat to take off'),
(22,10,36105,0,0,38,1,60,4,0,0,0,'','Azsharite Core - integrity line at 60 % health or less'),
(22,11,36105,0,0,38,1,40,4,0,0,0,'','Azsharite Core - dangerously close at 40 % health or less'),
(22,12,36105,0,0,38,1,20,4,0,0,0,'','Azsharite Core - about to go critical at 20 % health or less');
DELETE FROM `creature_text` WHERE `CreatureID` IN (36105, 36136);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(36105,0,0,'The Azsharite Core is Overheating - use the Fireliminator to cool it!',41,0,100,0,0,0,36170,'Azsharite Core'),
(36105,1,0,'The Azsharite Core momentarily cools off.',16,0,100,0,0,0,36167,'Azsharite Core'),
(36105,2,0,'Azsharite Core at 60 percent integrity...',41,0,100,0,0,0,36171,'Azsharite Core'),
(36105,3,0,'The Azsharite Core is dangerously close to overheating.',41,0,100,0,0,0,36172,'Azsharite Core'),
(36105,4,0,'The Azsharite Core is about to go critical!',41,0,100,0,0,0,36173,'Azsharite Core'),
(36105,5,0,'%s goes critical!',16,0,100,0,0,0,36176,'Azsharite Core'),
(36105,6,0,'WARNING: Reactor Core Flushed!',41,0,100,0,0,0,36156,'Azsharite Core'),
(36136,0,0,'We must push little cart!',12,0,100,0,0,0,36159,'Hulking Labgoblin'),
(36136,1,0,'You make face soaky.',12,0,100,0,0,0,36814,'Hulking Labgoblin - hosed'),
(36136,1,1,'...Is drink time?',12,0,100,0,0,0,36816,'Hulking Labgoblin - hosed'),
(36136,1,2,'My mouth tastes wet!',12,0,100,0,0,0,36815,'Hulking Labgoblin - hosed'),
(36136,1,3,'Chilly tickles!',12,0,100,0,0,0,36813,'Hulking Labgoblin - hosed');

-- the cart's path: MoP's 47 nodes
DELETE FROM `waypoints` WHERE `entry` = 36098;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`point_comment`) VALUES
(36098,1,2551.86,-5796.87,77.1769,'Automated Lab Transport'),
(36098,2,2564.88,-5796.77,77.1914,'Automated Lab Transport'),
(36098,3,2581.54,-5796.26,77.1134,'Automated Lab Transport'),
(36098,4,2592.18,-5795.93,77.1802,'Automated Lab Transport'),
(36098,5,2594.82,-5796.73,77.1494,'Automated Lab Transport'),
(36098,6,2596.51,-5798.13,77.1494,'Automated Lab Transport'),
(36098,7,2599.97,-5803.1,77.0069,'Automated Lab Transport'),
(36098,8,2600.03,-5806.21,77.0564,'Automated Lab Transport'),
(36098,9,2600.59,-5819.75,77.2967,'Automated Lab Transport'),
(36098,10,2600.58,-5826.54,77.6644,'Automated Lab Transport'),
(36098,11,2600.58,-5830.56,77.9736,'Automated Lab Transport'),
(36098,12,2600.58,-5834.96,78.3561,'Automated Lab Transport'),
(36098,13,2600.07,-5842.27,79.14,'Automated Lab Transport'),
(36098,14,2599.71,-5848.85,79.9908,'Automated Lab Transport'),
(36098,15,2599.35,-5855.44,81.0877,'Automated Lab Transport'),
(36098,16,2598.68,-5867.7,83.4008,'Automated Lab Transport'),
(36098,17,2597.83,-5883.07,86.8025,'Automated Lab Transport'),
(36098,18,2597.94,-5895.23,89.83,'Automated Lab Transport'),
(36098,19,2597.56,-5903.65,93.538,'Automated Lab Transport'),
(36098,20,2597.57,-5912.81,95.872,'Automated Lab Transport'),
(36098,21,2597.68,-5925.88,98.3552,'Automated Lab Transport'),
(36098,22,2597.31,-5935.87,99.4794,'Automated Lab Transport'),
(36098,23,2596.91,-5946.68,100.912,'Automated Lab Transport'),
(36098,24,2597.6,-5955.07,101.074,'Automated Lab Transport'),
(36098,25,2597.81,-5959.47,101.043,'Automated Lab Transport'),
(36098,26,2598.22,-5960.87,101.043,'Automated Lab Transport'),
(36098,27,2600.89,-5963.09,101.115,'Automated Lab Transport'),
(36098,28,2610.77,-5969.44,101.108,'Automated Lab Transport'),
(36098,29,2616.09,-5973.44,101.075,'Automated Lab Transport'),
(36098,30,2617.5,-5975.04,101.044,'Automated Lab Transport'),
(36098,31,2617.93,-5982.33,101.094,'Automated Lab Transport'),
(36098,32,2617.99,-5999.38,101.076,'Automated Lab Transport'),
(36098,33,2618.04,-6013.86,101.088,'Automated Lab Transport'),
(36098,34,2618.09,-6027.61,101.071,'Automated Lab Transport'),
(36098,35,2618.08,-6038.25,101.086,'Automated Lab Transport'),
(36098,36,2618.07,-6049.25,101.088,'Automated Lab Transport'),
(36098,37,2618.05,-6069.05,101.096,'Automated Lab Transport'),
(36098,38,2618.76,-6078.19,101.071,'Automated Lab Transport'),
(36098,39,2619.14,-6085.33,101.059,'Automated Lab Transport'),
(36098,40,2619.94,-6088.09,101.059,'Automated Lab Transport'),
(36098,41,2623.26,-6091.52,101.152,'Automated Lab Transport'),
(36098,42,2630.45,-6097.76,101.139,'Automated Lab Transport'),
(36098,43,2633.6,-6100.07,101.091,'Automated Lab Transport'),
(36098,44,2636.11,-6101.25,101.091,'Automated Lab Transport'),
(36098,45,2639.22,-6101.34,101.127,'Automated Lab Transport'),
(36098,46,2644.72,-6101.49,101.148,'Automated Lab Transport'),
(36098,47,2652.97,-6101.72,100.978,'Automated Lab Transport');

-- Spellclick row (36098, 46598) is Legion's accessory mechanism for the hazard lights and stays; now that the cart is a
-- real vehicle only creatures may click it, so a player cannot take the labgoblin's seat.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36098 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36098,46598,0,0,31,0,3,0,0,0,0,'','Automated Lab Transport - only creatures (the hazard lights) click-board the cart, not players');
