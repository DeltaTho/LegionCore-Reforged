-- The Lost Isles, 14243 Warchief's Revenge: Thrall calls the storm with all six of his lines.
-- Legion's Thrall 36161 already yells one of two storm lines every 30 s and casts his chain lightnings at the ships (UWOW, kept).
-- Added: the other two storm lines (36201, 36202) to that group, and one of the two summoning lines (36198, 36200) to the player
-- who accepts the quest.
-- Sourced: wiki Warchief's Revenge notes (the six yells, BroadcastText 36198-36203); sounds 20141/20143/20144/20145 as TDB 12.1
-- (36198, 36200) and MoP's final rows (all four). Ours: the accept lines as a random pick.
DELETE FROM `creature_text` WHERE `CreatureID` = 36161 AND ((`GroupID` = 0 AND `ID` IN (2,3)) OR `GroupID` = 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36161,0,2,'Speed of the storm, heed my call!',14,0,100,0,0,20144,36201,0,0,0,'Thrall - Warchief''s Revenge storm'),
(36161,0,3,'Winds of boundless fury, unleash your tempest upon the Alliance!',14,0,100,0,0,20145,36202,0,0,0,'Thrall - Warchief''s Revenge storm'),
(36161,1,0,'Spirits of the sea, rise and lay waste to my enemies!',14,0,100,0,0,20141,36198,0,0,0,'Thrall - Warchief''s Revenge accepted'),
(36161,1,1,'Children of the watery depths, lay waste to those who foul your realm!',14,0,100,0,0,20143,36200,0,0,0,'Thrall - Warchief''s Revenge accepted');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36161 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36161,0,3,0,'',47,0,100,0,14243,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thrall - On Quest Warchief''s Revenge Accepted - Say Line 1');
