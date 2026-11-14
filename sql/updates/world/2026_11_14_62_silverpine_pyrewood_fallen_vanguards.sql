-- Silverpine Forest, Pyrewood Village: the Forsaken who held the village lie dead in its streets.
-- Of No Consequence (27547) and the Cowering Troopers ("They struck from the shadows. We didn't stand a chance.") tell of a garrison
-- the 7th Legion's scouts wiped out; Lord Walden sends the player after the scouts. Legion had no fallen Forsaken there, but 15 living
-- Forsaken Vanguards of the Ruins of Gilneas entry 45532 (UWOW hand-placed spawns 4553213-4553227, guid = entry*100+n, no addon,
-- SmartAI, formation, pool or event rows; Legion's SmartAI for 45532 makes them wander 15 yd) walking among the scouts. They are
-- replaced by the 17 fallen Forsaken Vanguards 45882 of the MoP layout (LoA guids 312244-312294, no sniff has them), lying in
-- Permanent Feign Death (29266, Legion's spell_creature_permanent_feign_death sets the dead look) and standing still (MovementType 0:
-- the MoP fix, whose UPDATE had nothing to hit in Legion), immune to players and creatures like MoP's template
-- (unit_flags 33536), so the scouts walking among them leave them alone. Legion's 45532 spawns at the Battlefront (area 5456) stay.
DELETE FROM `creature` WHERE `id` = 45532 AND `guid` BETWEEN 4553213 AND 4553227;

DELETE FROM `creature_template_addon` WHERE `entry` = 45882;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(45882, 0, 0, 0, 1, 0, '29266');

DELETE FROM `creature` WHERE `guid` BETWEEN 146943520 AND 146943536;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `unit_flags`) VALUES
(146943520, 45882, 0, 130, 5476, 1, 1, '', 0, 0, -380.286, 1511.19, 18.7412, 2.6529, 300, 0, 0, 0, 0, 0, 33536),
(146943521, 45882, 0, 130, 204, 1, 1, '', 0, 0, -385.345, 1551.56, 18.7411, 3.75246, 300, 0, 0, 0, 0, 0, 33536),
(146943522, 45882, 0, 130, 5476, 1, 1, '', 0, 0, -398.698, 1523.32, 18.7411, 2.68781, 300, 0, 0, 0, 0, 0, 33536),
(146943523, 45882, 0, 130, 204, 1, 1, '', 0, 0, -382.957, 1449.9, 25.7672, 0, 300, 0, 0, 0, 0, 0, 33536),
(146943524, 45882, 0, 130, 204, 1, 1, '', 0, 0, -448.33, 1540.22, 18.6897, 0.20944, 300, 0, 0, 0, 0, 0, 33536),
(146943525, 45882, 0, 130, 204, 1, 1, '', 0, 0, -385.957, 1576.86, 18.7412, 1.20428, 300, 0, 0, 0, 0, 0, 33536),
(146943526, 45882, 0, 130, 204, 1, 1, '', 0, 0, -354.639, 1486.01, 19.2409, 2.75762, 300, 0, 0, 0, 0, 0, 33536),
(146943527, 45882, 0, 130, 5478, 1, 1, '', 0, 0, -386.826, 1600.02, 18.7411, 5.0091, 300, 0, 0, 0, 0, 0, 33536),
(146943528, 45882, 0, 130, 204, 1, 1, '', 0, 0, -369.856, 1586.79, 18.7424, 4.03171, 300, 0, 0, 0, 0, 0, 33536),
(146943529, 45882, 0, 130, 5476, 1, 1, '', 0, 0, -374.045, 1510.02, 18.7412, 0, 300, 0, 0, 0, 0, 0, 33536),
(146943530, 45882, 0, 130, 204, 1, 1, '', 0, 0, -401.964, 1511.75, 18.7411, 0.349066, 300, 0, 0, 0, 0, 0, 33536),
(146943531, 45882, 0, 130, 204, 1, 1, '', 0, 0, -425.674, 1546.26, 18.7395, 0, 300, 0, 0, 0, 0, 0, 33536),
(146943532, 45882, 0, 130, 204, 1, 1, '', 0, 0, -427.024, 1529.37, 18.7411, 1.0821, 300, 0, 0, 0, 0, 0, 33536),
(146943533, 45882, 0, 130, 204, 1, 1, '', 0, 0, -403.201, 1592.39, 18.7411, 5.81195, 300, 0, 0, 0, 0, 0, 33536),
(146943534, 45882, 0, 130, 204, 1, 1, '', 0, 0, -356.271, 1433.56, 26.3628, 0, 300, 0, 0, 0, 0, 0, 33536),
(146943535, 45882, 0, 130, 204, 1, 1, '', 0, 0, -461.168, 1551.77, 18.6593, 5.5676, 300, 0, 0, 0, 0, 0, 33536),
(146943536, 45882, 0, 130, 5477, 1, 1, '', 0, 0, -356.175, 1545.35, 24.1892, 2.49582, 300, 0, 0, 0, 0, 0, 33536);
