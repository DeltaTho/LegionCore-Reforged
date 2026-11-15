-- Hillsbrad Foothills: a blessed Hill Fawn (A Fighting Chance 28495) that leaves its fight more than once before it dies keeps its
-- Blessing every time.
-- 2026_11_16_43 marks the wand's blessing with event phase 1, and id 9 casts Duskingdawn's Blessing 90685 again on each evade in
-- that phase. Since "Core/SmartAI: creatures that walk home after an evade are reset ..." the fawn's SmartAI is reset when it is back
-- home, and the reset clears the phase. A second evade within the 20 s before it dies then no longer re-casts the Blessing, and the
-- wand could bless and credit the same fawn again.
-- Ours: when the fawn gets home still carrying the Blessing (id 9 put it back at the evade), the phase is set again. REACHED_HOME
-- runs right after the reset.
-- Event 21 REACHED_HOME; action 22 SET_EVENT_PHASE; target 1 SELF. Condition source 22 SMART_EVENT (group = id + 1, entry,
-- source type 0), type 1 AURA (spell, effect index 0) on target 1, the fawn itself.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48187;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48187 AND `source_type`=0 AND `id`=10;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48187,0,10,0,'',21,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hill Fawn - Reached home still blessed - Set Event Phase 1');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=11 AND `SourceEntry`=48187 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,11,48187,0,0,1,1,90685,0,0,0,0,'','Hill Fawn - reached home only while it has Duskingdawn''s Blessing');
