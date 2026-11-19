-- Western Plaguelands, The Farmers' Militia (27084, Horde): an Ebon Gargoyle swoops on each Provincial Minuteman caught by the
-- collar, carries him up and drops him; he dies where he lands and the gargoyle flies off.
-- Legion before: the collar (Release Ebon Gargoyle 84009, item 60815) made every unit in its circle summon a gargoyle (44955), which
-- then stood there for good (no AI, VehicleId 0, so the ride could not seat anyone); no Provincial Minuteman 44944 was spawned at
-- all (2026_11_20_27 spawns 11). The credit (effect 1, 84289 on the player) came on every use and still does.
-- Sourced (5.4.8 and 7.3.5 DB2, unchanged): Summon Ebon Gargoyle 83994 (in front of the caster), Forcecast Ride Gargoyle 84007
-- (FORCE_CAST 84006 on its target) and Ride Gargoyle 84006 (CONTROL_VEHICLE on TARGET_UNIT_NEARBY_ENTRY) are the gargoyle's boarding
-- chain; Vehicle 1068 (seat 8436, flags 0x100007: no CAN_ENTER_OR_EXIT) is 44955's in both TDBs' VehicleId; quest text and Wowhead
-- guide: the collar is used "in the vicinity of one of the Provincial Minutemen".
-- Ours (as MoP b32b316a): npc_wpl_ebon_gargoyle (board, climb, drop, kill on landing, despawn), spell_wpl_ride_gargoyle (each
-- minuteman boards his own gargoyle), spell_wpl_ride_gargoyle_seat (seat 0), the target conditions (only Provincial Minutemen 44944
-- call a gargoyle; only effect 0 is limited, so the credit still comes on every use).
-- Overwrites creature_template 44955 VehicleId 0 -> 1068 and ScriptName '' -> 'npc_wpl_ebon_gargoyle' (no AIName: generic AI before,
-- no spells; it never moved). Inserts conditions 13 on 84006 / 84009 and spell_script_names 84006 (none existed).
UPDATE `creature_template` SET `VehicleId`=1068, `ScriptName`='npc_wpl_ebon_gargoyle' WHERE `entry`=44955;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (84006,84009);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,84006,0,0,31,0,3,44955,0,0,0,'','Ride Gargoyle - target Ebon Gargoyle'),
(13,1,84009,0,0,31,0,3,44944,0,0,0,'','Release Ebon Gargoyle - only Provincial Minutemen call a gargoyle');

DELETE FROM `spell_script_names` WHERE `spell_id`=84006 AND `ScriptName` IN ('spell_wpl_ride_gargoyle','spell_wpl_ride_gargoyle_seat');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84006,'spell_wpl_ride_gargoyle'),
(84006,'spell_wpl_ride_gargoyle_seat');
