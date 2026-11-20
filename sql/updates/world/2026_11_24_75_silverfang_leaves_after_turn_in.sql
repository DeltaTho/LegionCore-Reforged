-- Val'sharah, Silverfang (41479 / 41480 / 41485, Moonwhisper Matriarch 103809): the Silverfang a turn-in summons leaves after a
-- minute instead of standing beside the player for good.
-- Legion: the three quests carry QUEST_FLAGS_PLAYER_CAST_ON_COMPLETE; since the core commit honours it, the player casts
-- 209422 Summon Silverfang (SummonProperties 3463: wild, personal; SpellDuration 21 = -1, no duration), so the summon is a
-- TEMPSUMMON_DEAD_DESPAWN creature that never goes away: a passive, unscripted Silverfang (no AIName, no ScriptName) beside the
-- player, one per quest (up to three). Before the core commit the giver owned her and nobody saw her. TDB 12.1.0 (retail data
-- of TrinityCore master, which casts the same way) has no smart_scripts for 103809 and no spawn: TrinityCore shows the same.
-- Ours: SmartAI on 103809 despawns her 60 s after she is summoned (time for Solendra's two lines, giver SmartAI 10357101).
-- Legion rows overwritten: creature_template 103809 AIName '' -> SmartAI (no Legion smart_scripts row existed for 103809, no
-- spawn of 103809 exists).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=103809 AND `AIName`='' AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=103809 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(103809,0,0,0,'',54,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Silverfang - Just Summoned - Despawn In 60 s (turn-in summon of 41479/41480/41485)');
