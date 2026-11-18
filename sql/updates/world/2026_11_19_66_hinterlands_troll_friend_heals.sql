-- The Hinterlands: Vilebranch Witch Doctors heal a wounded friend with Healing Wave, and Vilebranch Soul Eaters give one their
-- Dark Offering, as in the sniff.
-- Legion: neither does (no row; 2026_11_19_60 gives them their other abilities). TDB's rows use FRIENDLY_HEALTH_PCT (74) with
-- target ACTION_INVOKER (7), which Legion rejected at load and never fired until the SmartAI core fix of this port
-- ("Core/SmartAI: a creature can heal or help the most wounded friend near it in a fight"): load it with that commit.
-- Sourced: TDB 12.1.0 smart_scripts 2640 id 1 and 2647 id 1 (= TDB 4.4.2): in a fight, every 13-17 s the Witch Doctor heals the
-- most wounded non-hostile unit in combat within 40 yd that is at 0-40 % health; every 12-15 s the Soul Eater heals one at
-- 0-70 % within 10 yd. Healing Wave 11986 and Dark Offering 7154 are in 7.3.5 (effect HEAL, target ally; spell_diff --area 47:
-- no area restriction). Ours: the ids (3 and 2, after the rows of 2026_11_19_60).
-- Adds smart_scripts 2640 id 3 and 2647 id 2; no Legion row removed or overwritten (AIName is already SmartAI on both).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2640,2647) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=2640 AND `id`=3) OR (`entryorguid`=2647 AND `id`=2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2640,0,3,0,'',74,0,100,0,0,40,13000,17000,40,11,11986,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vilebranch Witch Doctor - On Friendly Between 0-40% Health - Cast ''Healing Wave'''),
(2647,0,2,0,'',74,0,100,0,0,70,12000,15000,10,11,7154,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vilebranch Soul Eater - On Friendly Between 0-70% Health - Cast ''Dark Offering''');
