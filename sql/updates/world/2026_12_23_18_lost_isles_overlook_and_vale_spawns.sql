-- The Lost Isles, L2 second pass (hand-offs from L1 and LS):
--  * Bastia 36578 in the Vicious Vale (guid 190103, beside Kilag 35893) stands with Kilag while he is there (mask 2 = TDB 170),
--    instead of appearing in the empty vale after he has left (mask 12);
--  * the 26 withered Poison Spitters 35929 (Permanent Feign Death) show only once the vale is cleared (mask 4 = TDB 171), not
--    beside the living plants during Weed Whacker (mask 14 included 2);
--  * Scout Brax 39067 (the later Brax, phases 183-185) can be clicked: npcflag GOSSIP as in both TDBs (no menu: default greeting);
--  * Geargrinder Gizmo 36600 stands at the Wild Overlook landing with the rest of the landing cast (TDB 12.1 391455, phase 179 =
--    Legion mask 1024); Legion had no Gizmo there;
--  * ten dead SI:7 Operatives 36348 lie on the Lost Isles shore after Thrall is freed (TDB 12.1 391363-391379, phase 179 =
--    mask 1024; the template already carries Permanent Feign Death 29266 and its unselectable flags).
-- Sourced: TDB 12.1 spawns and phases (4.4.2 identical); npcflag 1 of 39067 in TDB 12.1 and 4.4.2.
-- Ours: no creature_addon on the Gizmo (Legion's other Gizmos have none; TDB's 68327 heat aura shows only under infrared).
UPDATE `creature` SET `phaseMask` = 2 WHERE `guid` = 190103 AND `id` = 36578;
UPDATE `creature` SET `phaseMask` = 4 WHERE `map` = 648 AND `id` = 35929 AND `guid` BETWEEN 190835 AND 190860;
UPDATE `creature_template` SET `npcflag` = 1 WHERE `entry` = 39067;
DELETE FROM `creature` WHERE `guid` BETWEEN 146993700 AND 146993710;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(146993700,36600,648,4720,4781,1,1024,'',0,0,871.962,2740.74,123.275,0.767945,120,0,0,1,0,0),
(146993701,36348,648,4720,4783,1,1024,'',0,0,909.137,3325.04,9.38984,4.62512,120,0,0,1,0,0),
(146993702,36348,648,4720,4783,1,1024,'',0,0,952.991,3328.63,2.25749,5.16617,120,0,0,1,0,0),
(146993703,36348,648,4720,4783,1,1024,'',0,0,877.305,3328.66,9.6463,5.98648,120,0,0,1,0,0),
(146993704,36348,648,4720,4783,1,1024,'',0,0,872.844,3315.45,10.4427,5.49779,120,0,0,1,0,0),
(146993705,36348,648,4720,4783,1,1024,'',0,0,885.877,3292.36,12.3133,0.0523599,120,0,0,1,0,0),
(146993706,36348,648,4720,4783,1,1024,'',0,0,913.892,3293.89,11.8143,5.16617,120,0,0,1,0,0),
(146993707,36348,648,4720,4783,1,1024,'',0,0,938.911,3287.89,14.4514,0.0523599,120,0,0,1,0,0),
(146993708,36348,648,4720,4783,1,1024,'',0,0,889.32,3273.17,13.5608,5.49779,120,0,0,1,0,0),
(146993709,36348,648,4720,4783,1,1024,'',0,0,920.99,3262.95,15.3371,5.49779,120,0,0,1,0,0),
(146993710,36348,648,4720,4783,1,1024,'',0,0,944.472,3260.51,20.9239,0.15708,120,0,0,1,0,0);
