-- The Lost Isles, 14244 Up, Up & Away!: Gallywix takes off on his own Sling Rocket.
-- After his three yells (2026_12_23_15) Trade Prince Gallywix 36513 runs to the Rocket Sling; 7 s later he casts 68819
-- "Force Cast from Trade Prince Gallywix", which makes him cast 68817: his Sling Rocket 36514 appears above the sling
-- (sniffed spot, TDB 12.1 and 4.4.2; orientation MoP's). npc_lost_isles_gallywix_sling_rocket seats him on it, climbs about
-- 90 yd and flies off south-southeast; both are gone at the end of the course (about 13 s).
-- Was: nothing cast 68819 (no spell_target_position for 68817, 36514 VehicleId 0, no script), so no rocket.
-- Replaces action list 3651300 id 5 of 2026_12_23_15 (his despawn 8 s after the run): the rocket now despawns him at the
-- end of its course, and his 60 s summon (68815) ends him if anything fails.
-- 36514: VehicleId 525 (MoP's; both TDBs 0; 7.3.5 Vehicle 525 / seat 6028 are the twins of the player's rocket 36505's
-- 524 / 6026), the flight row of 36505 (Ground 0, Flight 1) so it stays where it is summoned.
DELETE FROM `spell_target_position` WHERE `id` = 68817;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68817,648,878.42,2740.18,130.784,4.91261);

UPDATE `creature_template` SET `VehicleId` = 525, `ScriptName` = 'npc_lost_isles_gallywix_sling_rocket' WHERE `entry` = 36514;

DELETE FROM `creature_template_movement` WHERE `CreatureId` = 36514;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES
(36514,0,0,1,0,0,NULL);

DELETE FROM `smart_scripts` WHERE `entryorguid` = 3651300 AND `source_type` = 9 AND `id` = 5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3651300,9,5,0,'',0,0,100,0,7000,7000,0,0,0,11,68819,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Cast Force Cast from Trade Prince Gallywix (his Sling Rocket takes him away)');
