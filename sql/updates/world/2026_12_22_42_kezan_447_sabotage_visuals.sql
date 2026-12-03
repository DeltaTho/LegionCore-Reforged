-- Kezan: 447 (14125) - overloading the generator, opening the stove and dropping the cigar show sparks, a gas leak and a
-- smouldering bed at the object for a minute.
--
-- Legion: the goobers 201735/201733/201734 cast 70197/70238/70245 (FORCE_CAST of the 100 ms "Master" markers 70223/70239 and
-- the 70251 missile) on the player; nothing casts 70198/70241/70249, so 37561/37590/37594 are never summoned, and those three
-- have no AIName and no smart_scripts in Legion.
-- Sourced (7.3.5 DB2, identical to 5.4.8): 70198/70241/70249 SUMMON 37561/37590/37594 (SummonProperties 942) at DEST_NEARBY_ENTRY;
-- the helpers' rows (cast 70226/70236/70250 visual on summon, despawn after 60 s, despawn on 70220/70240/70248) are the MoP rows,
-- which match the spell names. Ours (MoP): spell_447_sabotage_visual (C++, kezan.cpp) turns each force cast into the
-- summon cast by the player, once per player while his helper lives. Idempotent.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (70197,70238,70245) AND `ScriptName`='spell_447_sabotage_visual';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70197,'spell_447_sabotage_visual'),
(70238,'spell_447_sabotage_visual'),
(70245,'spell_447_sabotage_visual');

-- DEST_NEARBY_ENTRY of the summons: the sabotaged object itself (CONDITION_OBJECT_ENTRY 31: TypeID 5 = gameobject, entry).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (70198,70241,70249);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,70198,0,0,31,0,5,201735,0,0,0,'','447: Summon Overloaded Generator - at the Defective Generator'),
(13,1,70241,0,0,31,0,5,201733,0,0,0,'','447: Summon Stove Leak - at the Leaky Stove'),
(13,1,70249,0,0,31,0,5,201734,0,0,0,'','447: Summon Smoldering Bed - at the Flammable Bed');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37561,37590,37594) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (37561,37590,37594) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37561,0,0,1,'',54,0,100,0,0,0,0,0,0,11,70226,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Overloaded Generator - Just Summoned - Cast 447: Overloaded Generator Visual'),
(37561,0,1,0,'',61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Overloaded Generator - Linked - Despawn In 60 s'),
(37561,0,2,0,'',8,0,100,0,70220,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Overloaded Generator - On Spellhit 447: Despawn Overloaded Generator - Despawn'),
(37590,0,0,1,'',54,0,100,0,0,0,0,0,0,11,70236,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stove Leak - Just Summoned - Cast 447: Stove Leak Visual'),
(37590,0,1,0,'',61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stove Leak - Linked - Despawn In 60 s'),
(37590,0,2,0,'',8,0,100,0,70240,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stove Leak - On Spellhit 447: Despawn Stove Leak - Despawn'),
(37594,0,0,1,'',54,0,100,0,0,0,0,0,0,11,70250,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smoldering Bed - Just Summoned - Cast 447: Smoldering Bed Visual'),
(37594,0,1,0,'',61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smoldering Bed - Linked - Despawn In 60 s'),
(37594,0,2,0,'',8,0,100,0,70248,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smoldering Bed - On Spellhit 447: Despawn Smoldering Bed - Despawn');
