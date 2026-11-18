-- Arathi Highlands, Breaking the Keystone (26042): handing the quest in at the Keystone brings out Thenan in the Circle of Inner
-- Binding. He attacks the player who handed in and, 2 s later, once the player's client shows him, yells "Stop! Foolish <class>, we
-- cannot let you summon the creature Myzrael!"; he uses Thundering Stomp at close range and leaves 60 s after his fight ends.
-- Legion before: the Keystone 2688 had AIName SmartGameObjectAI and no rows; Thenan 2763 had no AI, no text and no spawn, so
-- nothing happened at the turn-in.
-- Sourced: the summon (spot -1517.45, -2181.3, 17.31, timed-or-dead 60 s) from the TDB 4.4.2/12.1 Keystone row; the event and the
-- yell from warcraft.wiki.gg and Wowhead comments ("When turned in an elemental lvl 29 spawns"); the yell is broadcast 841 (enUS and
-- frFR in hotfixes_legion; the core localizes from it); Thundering Stomp 80835 (0-8 yd, every 15-25 s) from the TDB 12.1 Thenan row
-- and Wowhead's Abilities tab; 80835 is unchanged in 7.3.5.
-- Ours: the quest id 26042 (both TDBs still name the Classic 652, which nobody can hand in) and the attack on the player who handed
-- in, so the fight starts at once; the yell's 2 s delay (a summon's first line said in the update it enters the map can show
-- without its bubble; retail's Myzrael waits 3 s before her first line).
-- Legion: event 20 REWARD_QUEST (quest); action 12 SUMMON_CREATURE (creature, type 1 TIMED_OR_DEAD_DESPAWN, duration, storageID,
-- attackInvoker in action_param5: MoP's param4); target 8 POSITION. Thenan: 4 AGGRO -> 67 CREATE_TIMED_EVENT (id, min,
-- max) -> 59 TIMED_EVENT_TRIGGERED -> 1 TALK on target 1 SELF ($c from the last invoker, the
-- player he attacks; a creature target would become the speaker, so a pet tanking him would lose the line), 9 RANGE (min, max, repeat) -> 11 CAST.
-- Insert-only apart from AIName '' -> SmartAI on 2763 (no Legion rows existed).
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 2688;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2688 AND `source_type` = 1 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2688,1,0,0,'',20,0,100,0,26042,0,0,0,0,12,2763,1,60000,0,1,0,8,0,0,0,0,-1517.45,-2181.3,17.3127,2.72271,'Keystone - On Quest ''Breaking the Keystone'' Rewarded - Summon Creature ''Thenan'' (attacks the player)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 2763;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2763 AND `source_type` = 0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2763,0,0,0,'',4,0,100,1,0,0,0,0,0,67,1,2000,2000,0,0,0,1,0,0,0,0,0,0,0,0,'Thenan - On Aggro - Create Timed Event 1 in 2 s'),
(2763,0,2,0,'',59,0,100,1,1,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thenan - On Timed Event 1 - Say Line 0'),
(2763,0,1,0,'',9,0,100,0,0,8,15000,25000,0,11,80835,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thenan - Within 0-8 Range - Cast ''Thundering Stomp''');
DELETE FROM `creature_text` WHERE `CreatureID` = 2763;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2763,0,0,'Stop!  Foolish $c, we cannot let you summon the creature Myzrael!',14,0,100,0,0,0,841,0,0,0,'Thenan');
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 2763 AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(2763,0,0,'frFR','Stop ! Pauvre $c, nous ne pouvons pas vous laisser invoquer la créature Myzrael !');
