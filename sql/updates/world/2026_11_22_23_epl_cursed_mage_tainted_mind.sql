-- Eastern Plaguelands, Add 'em to the Pile (27539): a dying Cursed Mage curses everyone around it with Tainted Mind (-20 % intellect,
-- 10 min).
--
-- Legion before: 8524 has AIName SmartAI and no smart_scripts rows, so it cast nothing at all (SmartAI ignores its
-- creature_template_spell list 16567 / 20829).
-- Sourced: "slap Tainted Mind on you on death", "every time" (Wowhead 2011-04-03 [+7], 2011-01-19, OLD 2006); 16567 is an area aura
-- of 10 yd around its caster (DB2), so the caster casts it on itself.
-- Ours (as MoP 135f7cb7): triggered (a dead caster may cast a triggered spell, Spell.cpp:6681). Id 1 as MoP; id 0 (Arcane Bolt) is
-- left to the zone's abilities pass (scope H).

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=8524;
DELETE FROM `smart_scripts` WHERE `entryorguid`=8524 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(8524,0,1,0,6,0,100,0,0,0,0,0,11,16567,2,0,1,'Cursed Mage - On Death - Cast Tainted Mind (enemies within 10 yd)');
