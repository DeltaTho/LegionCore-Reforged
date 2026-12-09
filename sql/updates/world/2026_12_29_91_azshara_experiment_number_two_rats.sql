-- Azshara B6 draft 91 (Legion): Azsharite Experiment Number Two (14388) - SQUEAK only from a rat, the rider's own rat is stomped.
-- Spellclick 46598 -> 68726 Riding a Rat (TDB 12.1 and MoP): its effect 1 is a dummy aura on the rider = "is riding a rat".
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36437;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES (36437, 68726, 1, 0, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36437;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36437,68726,0,0,9,0,14388,0,0,0,0,'','Rocketway Rat spellclick - Experiment Number Two in progress'),
(18,36437,68726,0,1,28,0,14388,0,0,0,0,'','Rocketway Rat spellclick - Experiment Number Two complete');
-- (the "clicker is Shrunkified" condition ships only with the C++ of the event brief: the click flag is not re-sent when an aura lands)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10780 AND `SourceEntry` = 2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10780,2,0,0,9,0,14388,0,0,0,0,'','Gormungan SQUEAK - Experiment Number Two in progress'),
(15,10780,2,0,0,1,0,68710,0,0,0,0,'','Gormungan SQUEAK - Shrunkified'),
(15,10780,2,0,0,1,0,68726,1,0,0,0,'','Gormungan SQUEAK - riding a Rocketway Rat');
-- Gormungan ids 4-10 (id 11, the Azsharite Core remark, stays). Text groups are Legion's: 1 EeeeEEEEEEKK!, 2 Oh, $n.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36297 AND `source_type` = 0 AND `id` BETWEEN 4 AND 10;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36297,0,4,5,'',62,0,100,0,10780,2,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10780/2 (SQUEAK) - Store the squeaker'),
(36297,0,5,6,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Close Gossip'),
(36297,0,6,7,'',61,0,100,0,0,0,0,0,0,1,1,3000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gormungan - Linked - Say Line 1 (EeeeEEEEEEKK!)'),
(36297,0,7,8,'',61,0,100,0,0,0,0,0,0,11,68747,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Cast Giant Forcecast on the squeaker (he stomps his own rat; credit)'),
(36297,0,8,9,'',61,0,100,0,0,0,0,0,0,33,36438,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Quest Credit Gormungan Scared (also if the cast failed)'),
(36297,0,9,0,'',61,0,100,0,0,0,0,0,0,28,68710,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Remove Shrunkified from the squeaker'),
(36297,0,10,0,'',52,0,100,0,1,36297,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Gormungan - On Text Over Line 1 - Say Line 2 (Oh, $n, it was just you) to the squeaker');
-- Rocketway Rat (AIName SmartAI already, no rows): stomped by its own rider it stuns him (68749 hits passenger 0) and throws him off; riderless it leaves.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36437 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36437,0,0,1,'',8,0,100,0,68746,0,0,0,0,11,68749,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - On Spellhit Giant Stomp - Cast Stun (hits its rider)'),
(36437,0,1,0,'',61,0,100,0,0,0,0,0,0,28,68726,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - Linked - Remove Riding a Rat (throws the rider off)'),
(36437,0,2,0,'',28,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - On Passenger Removed - Despawn after 1 s (respawns at the terminus)'),
(36437,0,3,0,'',28,0,100,0,0,0,0,0,0,28,68726,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Rocketway Rat - On Passenger Removed - Remove Riding a Rat from the ex-rider (its dummy half has no duration and would stay)');
