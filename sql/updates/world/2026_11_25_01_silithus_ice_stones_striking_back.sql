-- Silithus, Midsummer Fire Festival (Striking Back 11953): the three Ice Stones at the Silithus bonfire summon the Glacial
-- Lieutenant 26215 for a player with 11953 in the log or complete.
-- Legion: 188150 (51533)'s option (menu 9272) is conditioned on 11952, Searing Gorge's Striking Back (whose stones are
-- 188145-188147, menus 9266-9268); menu 9271 (188149, 51532) has no condition; 188149 has no AIName and 188149/188150 have no
-- smart_scripts, so two of the three stones do nothing. 188148 (menu 9269) works (Legion's own rows, kept).
-- Sourced: TDB 12.1 and 4.4.2 conditions 15/9269, 9271, 9272 = quest state 11953 mask 10 ("Striking back /Silithus/"),
-- 15/9266-9268 = 11952 ("/Searing Gorge/"); gameobject_template Data3 9271 = 188149, 9272 = 188150; TDB smart_scripts
-- 188149/188150 -> action lists 18814900/18815000: close gossip, summon 26215 (type 3, 120 s) at (-6424.71 190.183 7.24113
-- 0.689485) / (-6395.99 204.005 4.29302 2.75155). Mask 10 -> QUESTTAKEN 9 or QUEST_COMPLETE 28 (as file 2026_11_24_61).
-- Adapted for Legion: the stone does not despawn (FORCE_DESPAWN is creature-only here); a 120 s event cooldown and Legion's
-- own "no Lieutenant within 50 yd" condition (22/1/188148's) hold it to one at a time, as in file 2026_11_24_61.
-- Legion rows overwritten or removed:
-- - conditions 15/9272/0 (QUESTTAKEN 11952, wrong quest) -> 11953; 15/9269/0 kept, an OR "complete" row is added.
-- - gameobject_template 188149 AIName '' -> SmartGameObjectAI.
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=188149 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (188149,188150) AND `source_type`=1 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(188149,1,0,1,'',62,0,100,0,9271,0,120000,120000,0,12,26215,3,120000,0,0,0,8,0,0,0,0,-6424.71,190.183,7.24113,0.689485,'Ice Stone - On Gossip Option 0 Selected - Summon Glacial Lieutenant (120 s; once per 120 s)'),
(188149,1,1,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - Linked - Close Gossip'),
(188149,1,2,0,'',62,0,100,0,9271,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - On Gossip Option 0 Selected - Close Gossip (also while the summon waits on its cooldown or condition)'),
(188150,1,0,1,'',62,0,100,0,9272,0,120000,120000,0,12,26215,3,120000,0,0,0,8,0,0,0,0,-6395.99,204.005,4.29302,2.75155,'Ice Stone - On Gossip Option 0 Selected - Summon Glacial Lieutenant (120 s; once per 120 s)'),
(188150,1,1,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - Linked - Close Gossip'),
(188150,1,2,0,'',62,0,100,0,9272,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - On Gossip Option 0 Selected - Close Gossip (also while the summon waits on its cooldown or condition)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (9271,9272) AND `SourceEntry`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=9269 AND `SourceEntry`=0 AND `ElseGroup`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,9269,0,0,1,28,0,11953,0,0,0,0,'','Ice Stone - or complete'),
(15,9271,0,0,0,9,0,11953,0,0,0,0,'','Ice Stone - option only with Striking Back (Silithus) in the log'),
(15,9271,0,0,1,28,0,11953,0,0,0,0,'','Ice Stone - or complete'),
(15,9272,0,0,0,9,0,11953,0,0,0,0,'','Ice Stone - option only with Striking Back (Silithus) in the log'),
(15,9272,0,0,1,28,0,11953,0,0,0,0,'','Ice Stone - or complete');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (188149,188150) AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,188149,1,0,29,0,26215,50,0,1,0,'','Ice Stone - summon only if no Glacial Lieutenant within 50 yd'),
(22,1,188150,1,0,29,0,26215,50,0,1,0,'','Ice Stone - summon only if no Glacial Lieutenant within 50 yd');
