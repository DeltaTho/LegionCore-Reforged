-- Durotar: Never Trust a Big Barb and a Smile (25165): the Clattering Scorpid warns its victim when it casts Envenom, and the sample
-- is credited only to a victim who placed a Poison Extraction Totem.
-- Legion before: Envenom (id 1: 2-9 s, then every 15-24 s; kept) had no warning (creature_text 3125/0, broadcast 39298, type 42,
-- never said), and the credit (id 2, kept) went to any victim standing within 15 yd of anyone's totem (UWOW condition NEAR_CREATURE).
-- Sourced: the warning text (both TDBs, Legion, mop; wiki notes); the credit condition is both TDBs' (aura 73673 effect 1 on the unit
-- hit = the player's own 15 s totem marker). Ours: the TALK row (no TDB says it; MoP c46b7089 likewise).
-- Replaces Legion's condition 22/3/3125 type 29 (NEAR_CREATURE 39236, 15 yd) with the TDBs' aura condition.
UPDATE `smart_scripts` SET `link` = 3 WHERE `entryorguid` = 3125 AND `source_type` = 0 AND `id` = 1 AND `action_type` = 11 AND `action_param1` = 73672;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3125 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3125,0,3,0,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Clattering Scorpid - Linked To Envenom - Say Line 0 to Victim (%s is poisoning! Now set up your totem!)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 3125 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ScriptName`,`Comment`) VALUES
(22,3,3125,0,0,1,0,73673,1,0,0,'','Clattering Scorpid - Envenom credit only if the unit hit has the Poison Extraction Totem aura');
