-- Eastern Plaguelands, Ix'lar the Underlord (27487): Ix'lar walks his loop through Ix'lar's Domain, yells on the pull and
-- keeps his kit; Ix'lar follows Argent Call: Northdale and Impatience follows Ix'lar.
-- Sourced: the loop (TDB 4.4.2 path 25596000 of the same spawn, 27 points; MoP 162a11b6), begun here at the point next to
--   Legion's own spawn spot (2749.96 -4704.23, between the TDB points 16 and 17, facing north: Legion's sniffed spot is kept);
--   the yell (broadcast 50350; Wowhead comment 2011-11-21 [+10] on aggro); the kit and its timers (both TDBs' SmartAI,
--   as MoP d012613c: Blinding Swarm 50284, Mandible Crush 90908, Summon Carrion Scarab 17169 below 40 %); the chain (wiki
--   infoboxes: 27487 previous 27466, 27488 previous 27487).
-- Replaces: nothing. Legion 45744 had neither AIName nor ScriptName (the generic AI cast its creature_template_spell list,
--   50283 / 50284 / 17169 / 90908, on cd..2cd at any health): with SmartAI that list is ignored, so the three casts are
--   rows here. Ours: the talk targets the speaker (target 1, not 7, so a pet's pull cannot make the pet the talker).
UPDATE `quest_template_addon` SET `PrevQuestID`=27466 WHERE `ID`=27487;
UPDATE `quest_template_addon` SET `PrevQuestID`=27487 WHERE `ID`=27488;

-- the walk (Legion spawn 127423; path id = guid * 10 as the other Legion ports)
UPDATE `creature` SET `MovementType`=2,`spawndist`=0 WHERE `guid`=127423 AND `id`=45744;
DELETE FROM `creature_addon` WHERE `guid`=127423;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(127423,1274230,0,0,1,0,'');                                    -- bytes2 1 as his template addon (a guid row replaces it)
DELETE FROM `waypoint_data` WHERE `id`=1274230;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`,`wpguid`) VALUES
(1274230,1,2750.93,-4698.12,78.9586,0,0,0,0,100,0),
(1274230,2,2760.24,-4670.02,80.0269,0,0,0,0,100,0),
(1274230,3,2770.4,-4660.86,86.9222,0,0,0,0,100,0),
(1274230,4,2783.42,-4664.73,92.6719,0,0,0,0,100,0),
(1274230,5,2797.51,-4678.94,95.491,0,0,0,0,100,0),
(1274230,6,2809.22,-4682.13,95.9214,0,0,0,0,100,0),
(1274230,7,2826.65,-4680.09,90.4176,0,0,0,0,100,0),
(1274230,8,2838.29,-4692.48,93.1768,0,0,0,0,100,0),
(1274230,9,2853.44,-4706.6,89.9358,0,0,0,0,100,0),
(1274230,10,2861.5,-4729.15,82.2275,0,0,0,0,100,0),
(1274230,11,2855.89,-4746.56,81.9898,0,0,0,0,100,0),
(1274230,12,2845.47,-4767.62,84.6052,0,0,0,0,100,0),
(1274230,13,2854.41,-4778.39,91.9647,0,0,0,0,100,0),
(1274230,14,2862.23,-4789.15,95.0908,0,0,0,0,100,0),
(1274230,15,2856.74,-4803.69,94.6798,0,0,0,0,100,0),
(1274230,16,2842.84,-4805.25,97.0197,0,0,0,0,100,0),
(1274230,17,2833.87,-4790.56,96.8413,0,0,0,0,100,0),
(1274230,18,2825.65,-4788.4,99.6292,0,0,0,0,100,0),
(1274230,19,2812.69,-4791.82,95.803,0,0,0,0,100,0),
(1274230,20,2805.72,-4798.94,90.9042,0,0,0,0,100,0),
(1274230,21,2795.53,-4802.25,85.2129,0,0,0,0,100,0),
(1274230,22,2783.56,-4801.21,83.1404,0,0,0,0,100,0),
(1274230,23,2768.65,-4800.15,79.3376,0,0,0,0,100,0),
(1274230,24,2755.91,-4794.9,76.572,0,0,0,0,100,0),
(1274230,25,2747,-4777.48,76.4895,0,0,0,0,100,0),
(1274230,26,2748.14,-4746.14,76.9713,0,0,0,0,100,0),
(1274230,27,2747.03,-4722.73,74.8358,0,0,0,0,100,0);

-- the yell and the kit
DELETE FROM `creature_text` WHERE `CreatureID`=45744;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(45744,0,0,'The Scourge will rise again, under a dark new master... Ix''lar!',14,0,100,0,0,0,50350,0,0,0,'Ix''lar the Underlord - aggro');
UPDATE `creature_template` SET `AIName`='SmartAI',`ScriptName`='' WHERE `entry`=45744;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45744 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45744,0,0,0,'',0,0,100,0,5000,8000,18000,25000,0,11,50284,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ix''lar the Underlord - In Combat - Cast Blinding Swarm'),
(45744,0,1,0,'',0,0,100,0,10000,10000,18000,18000,0,11,90908,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ix''lar the Underlord - In Combat - Cast Mandible Crush'),
(45744,0,2,0,'',2,0,100,0,0,40,22000,25000,0,11,17169,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ix''lar the Underlord - Below 40% HP - Cast Summon Carrion Scarab'),
(45744,0,3,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ix''lar the Underlord - On Aggro - Say Line 0');
