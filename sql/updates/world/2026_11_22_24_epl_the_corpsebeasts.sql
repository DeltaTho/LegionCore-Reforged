-- Eastern Plaguelands, The Corpsebeasts (27530): offered after all three of Kevin Frost's quests; three lightwells sparking into one
-- hulk destroy it at once, one or two only spark; a lightwell within 10 yd of another is refused with the game's own message; the
-- lightwells' sparks go only into the hulks; spent lightwells vanish; the cultists channel into the hulks and stop when attacked.
--
-- Legion before:
--  * any one of Scourged Mass, Defenders of Darrowshire, Add 'em to the Pile unlocked The Corpsebeasts (ExclusiveGroup 0);
--  * a hulk went when three lightwells' 10 yd glows (85591) lay on it: about 30 yd away with both combat reaches, sparking or not;
--    the two Dog hulks (45893: no AIName, faction 974) never went;
--  * Light Barrage 85593, its visual 85601 and Holy Overload 85594 had no target conditions: the barrage then kept only what the
--    lightwell (a player's guardian, the player's faction) may attack, so it never reached the NOT_SELECTABLE hulks; overloaded
--    lightwells stayed (the lightwell ran PetAI);
--  * the spacing was a "no lightwell within 6 yd" spell condition, measured with both combat reaches (about 22 yd), with a generic
--    refusal;
--  * the cultists (45897) only cast Shadow Shock (generic AI); the hulks wore 85550 on themselves (kept).
-- Sourced: "All of the following, in any order ... then The Corpsebeasts" (wiki); "Place three or more Argent Lightwells around the
--   corpsebeast", "Must be 10 yards apart" (objectives); "you need to put 3 Lightwells around each body" (2010-11-25 [+153]);
--   "Must be 10 yards apart" refusal = SPELL_CUSTOM_ERROR_TOO_CLOSE_ARGENT_LIGHTWELL 124 (2011-05-13 [+9]); "a well close enough
--   will start shooting sparks; too far and it just sits there" (wiki notes); cultists channelling into the hulks (description,
--   2011-01-10 [+25]); Shadow Shock row 0 (TDB 4.4.2). The 85593 / 85601 / 85594 / 85550 target conditions and the lightwell's
--   despawn on Holy Overload are mop_world's rows (LoA's data, in neither TDB).
-- Ours (as MoP c66a7d14): the 1.5 s window of the three-lightwell count (C++ npc_epl_corpsebeast), the exact 2D 10 yd from the new
--   lightwell's spot (C++ spell_epl_summon_argent_lightwell), the cultists' channel timing and its stop on aggro.
-- Replaces Legion's smart_scripts 45886 / 45893 / 45895 rows 0-1 (HAS_AURA 85591 x3 -> Holy Overload, despawn) by
--   npc_epl_corpsebeast, and Legion's condition (17,0,85590) NEAR_CREATURE 45921 6 yd by spell_epl_summon_argent_lightwell.
-- Overwrites quest_template_addon ExclusiveGroup 0 -> -27528 (27528, 27529, 27539); AIName of 45886 / 45895 (SmartAI -> ''),
--   45921 / 45897 ('' -> SmartAI). Keeps the hulks' unit_flags (NOT_SELECTABLE already), their addon auras 29266 85550, the
--   cultists' addon auras 85850 86137, 27530's PrevQuestID 27539.

-- Order
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-27528 WHERE `ID` IN (27528,27529,27539);

-- Three lightwells (C++ counts the distinct lightwells whose barrage hit the hulk in the last 1.5 s)
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_corpsebeast' WHERE `entry` IN (45886,45893,45895);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45886,45893,45895) AND `source_type`=0;

-- The sparks and the overload: only the hulks; the overload credits players and ends the lightwells
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (85593,85594,85601);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85593,0,0,31,0,3,45886,0,0,0,'','Light Barrage - a Corpsebeast'),
(13,1,85593,0,1,31,0,3,45893,0,0,0,'','Light Barrage - a Corpsebeast'),
(13,1,85593,0,2,31,0,3,45895,0,0,0,'','Light Barrage - a Corpsebeast'),
(13,1,85601,0,0,31,0,3,45886,0,0,0,'','Light Barrage Visual - a Corpsebeast'),
(13,1,85601,0,1,31,0,3,45893,0,0,0,'','Light Barrage Visual - a Corpsebeast'),
(13,1,85601,0,2,31,0,3,45895,0,0,0,'','Light Barrage Visual - a Corpsebeast'),
(13,1,85594,0,0,31,0,4,0,0,0,0,'','Holy Overload - credit to players'),
(13,2,85594,0,0,31,0,3,45921,0,0,0,'','Holy Overload - ends the Argent Lightwells');

-- Spent lightwells vanish (Legion: no AI rows; glow from the template addon, unmovable by unit_flags)
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=45921;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45921 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(45921,0,0,0,54,0,100,0,0,0,0,0,8,0,0,0,1,'Argent Lightwell - On Just Summoned - Set Passive'),
(45921,0,1,0,8,0,100,0,85594,0,0,0,41,0,0,0,1,'Argent Lightwell - On Spellhit Holy Overload - Despawn');

-- Spacing: 10 yd, the game's message (C++)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=85590;
DELETE FROM `spell_script_names` WHERE `spell_id`=85590;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85590,'spell_epl_summon_argent_lightwell');

-- The cultists channel into the hulks, and stop when attacked
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=85550;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85550,0,0,31,0,3,45886,0,0,0,'','Reanimate Corpsebeast - a Corpsebeast'),
(13,1,85550,0,1,31,0,3,45893,0,0,0,'','Reanimate Corpsebeast - a Corpsebeast'),
(13,1,85550,0,2,31,0,3,45895,0,0,0,'','Reanimate Corpsebeast - a Corpsebeast');
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=45897;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45897 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(45897,0,0,0,0,0,100,0,5000,5000,12000,13000,11,16583,0,0,2,'Plaguewood Reanimator - In Combat - Cast Shadow Shock'),
(45897,0,1,0,1,0,100,1,1000,3000,0,0,11,85550,0,0,1,'Plaguewood Reanimator - Out of Combat - Channel Reanimate Corpsebeast (once per spawn or evade)'),
(45897,0,2,0,4,0,100,0,0,0,0,0,92,0,85550,0,1,'Plaguewood Reanimator - On Aggro - Stop channelling Reanimate Corpsebeast');
