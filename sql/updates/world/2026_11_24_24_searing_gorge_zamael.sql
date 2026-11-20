-- Searing Gorge: Zamael Lunthistle 8436 appears in his cage only from Dark Ministry on, offers Lunthistle's Tale only then, and tells
-- his whole tale.
-- Legion before [V]: Zamael had gossip_menu_id 0, so talking to him showed only his quests, never his greeting or story (menu 1285
-- -> 1287 -> 1286 -> 1285 is complete in Legion, npc_text 1920-1922 with broadcast texts 4407/4409/4411, frFR options present); the
-- option "I wish to hear your tale." was also hidden by condition 15/1285/0 "quest 3377 in the log" (3377 is retired: no starter);
-- his two SmartAI rows (gossip -> credit 3377 + close) never ran (AIName empty) and serve only 3377. He was visible to everyone and
-- offered 27984 from the zone's start. 27984 carries LAUNCH_GOSSIP_ACCEPT (Flags 0x20000000, 7.x data): after accepting, the default
-- menu reopens (QuestHandler.cpp), so from now on the player lands on the greeting with the story option.
-- Sourced: the pages and their order (Wowhead 27984 2012-12-10 [+8]); 49415 Generic Quest Invisibility 2 on 8436 (both TDBs); 88474
-- See Quest Invis 2 is the zone's type-8 detection (AreaGroup 2804 = zone 51, 7.3.5 DB2, unchanged from 5.4.8).
-- Ours (MoP 1b4c69eb / 04a1825d / b7edcc68): the window opening when Dark Ministry is accepted (the sources disagree: 27979
-- 2011-11-14 [+12] "the ! may be visible on your minimap as you leave Thorium Point" fits accept, 27984 2012-10-06 "only had the
-- quest available ... after completing Dark Ministry" fits completion); the spell_area rows and 27984's conditions (Dark Ministry taken, complete or rewarded:
-- MoP's QUESTSTATE mask 74, which Legion lacks, as QUESTTAKEN / QUEST_COMPLETE / QUESTREWARDED else-groups). The spell_area rows are
-- cross-keyed here (each row's quest_end is the other quest with any status, 107) because Player::SetQuestUpdate re-checks only rows
-- keyed on the changed quest: abandoning 27979 with 27984 taken keeps Zamael in sight.
-- Replaces: creature_template 8436 gossip_menu_id 0 (-> 1285); creature_template_addon 8436 auras '' (-> 49415); deletes condition
-- 15/1285/0/0 (QUESTTAKEN 3377) and smart_scripts 8436 ids 0-1 (inert, retired 3377 only). No spell_area or source-19 rows existed.
UPDATE `creature_template` SET `gossip_menu_id`=1285 WHERE `entry`=8436;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=1285 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=3377;
DELETE FROM `smart_scripts` WHERE `entryorguid`=8436 AND `source_type`=0 AND `id` IN (0,1);

UPDATE `creature_template_addon` SET `auras`='49415' WHERE `entry`=8436;
DELETE FROM `spell_area` WHERE `spell`=88474 AND `area`=51;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88474,51,27979,27984,0,0,0,0,2,1,74,107),
(88474,51,27984,27979,0,0,0,0,2,1,74,107);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27984;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27984,0,0,9,0,27979,0,0,0,0,'','Lunthistle''s Tale - Dark Ministry in the log'),
(19,0,27984,0,1,28,0,27979,0,0,0,0,'','Lunthistle''s Tale - or Dark Ministry complete'),
(19,0,27984,0,2,8,0,27979,0,0,0,0,'','Lunthistle''s Tale - or Dark Ministry rewarded');
