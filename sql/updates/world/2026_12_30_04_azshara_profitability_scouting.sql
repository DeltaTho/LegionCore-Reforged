-- Azshara, Profitability Scouting (24452): the scouting credit is given at the statue, not beside the giants.
-- Port of MoP (2026_12_16_24), adapted. The progress texts of 14471, 14472 and 24452 are already in Legion
-- (sniffed, VerifiedBuild 32305) and are not touched.

-- 1. "Heart of Arkkoroc identified" at the statue, for every scout.
--    Legion today: the Heart of Arkkoroc Aura Bunny 37143 is not spawned, and the credit hangs on the Enslaved Son of
--    Arkkoroc 36868 (SmartAI 36868/0: OOC_LOS, hostile unit within 7 yd -> CALL_AREAEXPLOREDOREVENTHAPPENS 24452 on the
--    invoker): the quest completed 7 yd from any of the nine level-18 elite giants, three of which stand on the ramp
--    right below the camp, and only for a player the giant can see - never for one in the quest's stealth (9999).
--    Now, as on MoP: the bunny stands at the statue (mop_world spawn point; DB2 AreaTrigger 5606, the 4.4.2 objective,
--    is 2 yd from it with radius 36.06) and every 2 s credits every player within 36 yd. The call does nothing for a
--    player without the quest and sets its event objective 267397 (Player::AreaExploredOrEventHappens).
--    Sourced: the objective and the place (Wowhead 24452 2010-12-26 [+14], 2010-11-24 [+12]). Ours: the mechanism.
--    modelid 27823: the template's two displays are 17856 (visible) and 27823 (invisible) and it has no TRIGGER flag.
DELETE FROM `creature` WHERE `guid` = 147005000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,
    `position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(147005000, 37143, 1, 16, 1221, 1, 1, '', 27823, 0, 3539.42, -5130.7, 86.5407, 0, 300, 0, 0, 1, 0, 0);
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 37143;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37143 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37143,0,0,0,'',1,0,100,0,1000,1000,2000,2000,0,15,24452,0,0,0,0,0,18,36,0,0,0,0,0,0,0,
 'Heart of Arkkoroc Aura Bunny - OOC every 2 s - Quest credit Profitability Scouting to the players within 36 yd');

--    Legion row removed: smart_scripts 36868/0/0 (the credit at the giants, above). In its place the giant's own
--    ability, as TDB 12.1.0 and mop_world have it (the template already runs SmartAI, so its creature_template_spell
--    entry 81026 was never cast).
--    The Legion row's own condition goes with it (source 22 SMART_EVENT, group = event id + 1: "SAI only if player has
--    quest 24452", entry 36868 event 0): left in place it would gate the Sea Splash row, which takes the same id.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 36868 AND `SourceId` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36868 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36868,0,0,0,'',9,0,100,0,0,8,16000,18000,0,11,81026,0,0,0,0,0,1,0,0,0,0,0,0,0,0,
 'Enslaved Son of Arkkoroc - Within 0-8 Range - Cast Sea Splash');
