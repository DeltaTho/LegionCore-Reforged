-- Northern Barrens: Through Fire and Flames (13878), freeing the Trapped Wolves 34285 in the burning stables at Dorak's farm.
-- Legion before: clicking a Wolf Chains spike (195001 / 195003 / 195004, SmartGameObjectAI) sent data 1 1 to the nearest wolf,
-- which hopped free and gave "Wolves Freed" to every player within 7 yd of the wolf (SMART_TARGET_PLAYER_DISTANCE), not to the
-- player who clicked: a bystander was credited, and the clicker himself missed out when he stood more than 7 yd from the wolf (the
-- spike stands 4-6 yd from it, on its far side). One click also reaches the object's GOSSIP_HELLO twice (open-lock loot,
-- Spell::SendLoot, and the client's report-use, HandleGameobjectReportUse), so a freed wolf could be credited twice. The Chain
-- Origin bunnies 34287 that hold the chain beam could be selected and targeted (unit_flags 0).
-- Now:
--   * the spike stores the clicker and hands him to its wolf (SEND_TARGET_TO_TARGET) before the data, and the wolf credits that
--     player only;
--   * a wolf breaks free once per spawn (its data row is not repeatable until it respawns, 3 s later; the respawn resets the row as
--     it already resets the chain-beam row 4), so the second GOSSIP_HELLO of the same click does nothing;
--   * the Chain Origin bunnies cannot be selected: unit_flags 0x02000300 (NOT_SELECTABLE, IMMUNE_TO_PC, IMMUNE_TO_NPC), as the
--     TDB 12.1 template (legion_lint L15); the beam itself, cast by the bunny through the wolf's own row 4, is unchanged.
-- Kept (native): the hop to the stable door, the aura removal, the 2 s despawn and 1 s respawn, the chain beam 65072, Dorak's quest.
-- Overwrites Legion's smart_scripts 195001/195003/195004 id 0 (SET_DATA, now the last step of a three-row chain ids 0-2),
-- 34285 id 0 (event_flags 0 -> 1, not repeatable; same jump), 34285 id 1 (credit target PLAYER_DISTANCE 7 -> the stored clicker;
-- comment corrected: Legion's comments on ids 1 and 3 were swapped) and creature_template 34287 unit_flags 0 -> 33555200.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (195001,195003,195004) AND `source_type`=1 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(195001,1,0,1,'',64,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Wolf Chains - On gossip hello - Store the clicker as target 1'),
(195001,1,1,2,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,34285,6,0,0,0,0,0,0,'Wolf Chains - Linked - Send target 1 to the nearest Trapped Wolf'),
(195001,1,2,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,34285,6,0,0,0,0,0,0,'Wolf Chains - Linked - Set data 1 1 on the nearest Trapped Wolf'),
(195003,1,0,1,'',64,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Wolf Chains - On gossip hello - Store the clicker as target 1'),
(195003,1,1,2,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,34285,5,0,0,0,0,0,0,'Wolf Chains - Linked - Send target 1 to the nearest Trapped Wolf'),
(195003,1,2,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,34285,5,0,0,0,0,0,0,'Wolf Chains - Linked - Set data 1 1 on the nearest Trapped Wolf'),
(195004,1,0,1,'',64,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Wolf Chains - On gossip hello - Store the clicker as target 1'),
(195004,1,1,2,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,34285,6,0,0,0,0,0,0,'Wolf Chains - Linked - Send target 1 to the nearest Trapped Wolf'),
(195004,1,2,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,34285,6,0,0,0,0,0,0,'Wolf Chains - Linked - Set data 1 1 on the nearest Trapped Wolf');

DELETE FROM `smart_scripts` WHERE `entryorguid`=34285 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34285,0,0,1,'',38,0,100,1,1,1,0,0,0,97,5,5,0,0,0,0,8,0,0,0,0,-3.65623,-3627.58,27.314,0.901354,'Trapped Wolf - On data 1 1 (once per spawn) - Jump out of the stable'),
(34285,0,1,2,'',61,0,100,0,0,0,0,0,0,33,34285,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Trapped Wolf - Linked - Wolves Freed credit for the player who clicked the chains (target 1)');

UPDATE `creature_template` SET `unit_flags`=33555200 WHERE `entry`=34287;
