-- Eastern Plaguelands, Wretched Hive of Scum and Villainy (27521): Kirkian Dawnshield kneels at Northpass Tower.
-- Sourced: both TDBs' creature_template_addon 45826 (StandState 8 kneel, SheathState 1), as MoP. Legion has no template addon
--   for 45826 and no guid addon on his spawn 126938, so he stood. bytes1 byte 0 = stand state, bytes2 byte 0 = sheath state.
DELETE FROM `creature_template_addon` WHERE `entry`=45826;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(45826,0,0,8,1,0,NULL);
