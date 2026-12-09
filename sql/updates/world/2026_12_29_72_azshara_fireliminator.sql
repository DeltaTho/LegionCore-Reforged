-- Azshara, Secret Lab: the Fireliminator X-21 (item 49132, spell 68283 Extinguish; quests 14308 and 14310).
-- The Fireliminator refuses in animal forms ("Requires Opposable Thumbs"), its spray reaches the lab's fires, interns, core and
-- labgoblin, its backpack shows while 14308 or 14310 is in the log, and Assistant Greely hands out a new one when it is lost.
-- Legion adaptation of MoP (ledger row 128), dossier B4 row 3.
-- Needs the C++ of the same commit (zone_azshara.cpp: spell_azshara_fireliminator).

-- 1. "Requires Opposable Thumbs" in animal forms: Legion's conditions table has no ErrorType, so the custom error 112
--    comes from a SpellScript (event brief E3).
DELETE FROM `spell_script_names` WHERE `spell_id` = 68283;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68283,'spell_azshara_fireliminator');

-- 2. Whom the spray reaches. Effect 0 is an area dummy (TARGET_UNIT_DEST_AREA_ENTRY) with no condition; without one
--    Legion filters every unit through SpellInfo::CheckTarget, with one the condition alone decides
--    (WorldObjectSpellTargetCheck). The fires become not selectable and immune (F2 draft 66, TDB flags), so name the
--    entries that react to it: fires, interns, the Azsharite Core, the Hulking Labgoblin of 14310 and Legion's standing
--    Hulking Labgoblin 36958 (guid 98279, TDB 12.1 284799), whose SPELLHIT 68283 rows say the sniffed "hosed" lines.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 68283;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68283,0,0,31,0,3,36025,0,0,0,'','Extinguish reaches Secret Lab Fires'),
(13,1,68283,0,1,31,0,3,36061,0,0,0,'','Extinguish reaches Research Interns'),
(13,1,68283,0,2,31,0,3,36105,0,0,0,'','Extinguish reaches the Azsharite Core'),
(13,1,68283,0,3,31,0,3,36136,0,0,0,'','Extinguish reaches the Hulking Labgoblin'),
(13,1,68283,0,4,31,0,3,36958,0,0,0,'','Extinguish reaches the standing Hulking Labgoblin (its own hosed lines, Legion SmartAI ids 5-6)');

-- 3. The backpack: 69635 Fire Extinguisher Aura while 14308 or 14310 is in the log (incomplete 8 + complete 2), in
--    Azshara. Inferred id, as on MoP. Legion's spell_area follows TrinityCore (SpellMgr.cpp 1184).
DELETE FROM `spell_area` WHERE `spell` = 69635;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(69635,16,14308,0,0,0,0,0,2,1,10,11),
(69635,16,14310,0,0,0,0,0,2,1,10,11);

-- 4. A lost Fireliminator: option 1 of Assistant Greely's menu 10797 (option 0 and SmartAI ids 0-2 are the shrink of
--    14388, scope B6's, not touched). MoP's QUESTSTATE condition does not exist in Legion: one ElseGroup per state.
--    OptionNpc 0 (1 is a vendor option in Legion).
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10797 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10797,1,0,'So I uh, lost my Fireliminator X-21. Can I get a new one?',50759,0,0,0,0,NULL,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10797 AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10797,1,0,0,9,0,14308,0,0,0,0,'','Greely option new Fireliminator - When Science Attacks taken'),
(15,10797,1,0,0,2,0,49132,1,1,1,0,'','Greely option new Fireliminator - none in bags or bank'),
(15,10797,1,0,1,28,0,14308,0,0,0,0,'','Greely option new Fireliminator - When Science Attacks complete'),
(15,10797,1,0,1,2,0,49132,1,1,1,0,'','Greely option new Fireliminator - none in bags or bank'),
(15,10797,1,0,2,9,0,14310,0,0,0,0,'','Greely option new Fireliminator - Segmentation Fault taken'),
(15,10797,1,0,2,2,0,49132,1,1,1,0,'','Greely option new Fireliminator - none in bags or bank'),
(15,10797,1,0,3,28,0,14310,0,0,0,0,'','Greely option new Fireliminator - Segmentation Fault complete'),
(15,10797,1,0,3,2,0,49132,1,1,1,0,'','Greely option new Fireliminator - none in bags or bank');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36077;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36077 AND `source_type` = 0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36077,0,3,4,62,0,100,0,10797,1,0,0,56,49132,1,0,0,0,0,7,0,0,0,0,0,0,0,'Assistant Greely - On Gossip Select 10797/1 - Give a Fireliminator X-21'),
(36077,0,4,0,61,0,100,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Assistant Greely - Linked - Close Gossip');
-- the SmartAI row carries the option's conditions too (SourceGroup = id + 1, target 0 = the player)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 4 AND `SourceEntry` = 36077 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,36077,0,0,9,0,14308,0,0,0,0,'','Assistant Greely - new Fireliminator only on the quest'),
(22,4,36077,0,0,2,0,49132,1,1,1,0,'','Assistant Greely - new Fireliminator only when none is left'),
(22,4,36077,0,1,28,0,14308,0,0,0,0,'','Assistant Greely - new Fireliminator only on the quest'),
(22,4,36077,0,1,2,0,49132,1,1,1,0,'','Assistant Greely - new Fireliminator only when none is left'),
(22,4,36077,0,2,9,0,14310,0,0,0,0,'','Assistant Greely - new Fireliminator only on the quest'),
(22,4,36077,0,2,2,0,49132,1,1,1,0,'','Assistant Greely - new Fireliminator only when none is left'),
(22,4,36077,0,3,28,0,14310,0,0,0,0,'','Assistant Greely - new Fireliminator only on the quest'),
(22,4,36077,0,3,2,0,49132,1,1,1,0,'','Assistant Greely - new Fireliminator only when none is left');
