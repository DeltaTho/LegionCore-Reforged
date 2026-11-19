-- Western Plaguelands, the Writhing Haunt, Combat Training (Alliance) 27174: Gory is a friendly abomination the player challenges
-- from his menu, four Provincial Minutemen fight beside the player, and Gory gives up near the end instead of dying.
-- Lands in the same commit as its C++ (npc_wpl_gory, npc_wpl_provincial_minuteman, spell_wpl_combat_training_minutemen in
-- zone_wpl_felstone_hearthglen.cpp): without it the ScriptNames below point at nothing.
-- Before (Legion): Gory 45212 was hostile (faction 974), had no npcflag (his sniffed menu 11953 never showed) and no AI; 27174 was
-- "kill Gory" alone. Nothing summoned the minutemen 45231-45234 (spells 84452/84456-84458 cast by nothing, no spell_area 84460).
-- Sourced: both TDBs give Gory faction 35 and npcflag 1 (menu 11953, npc_text 16780 "Gory always wanted to be a farmer.");
-- Legion's own sniffed option 11953/0 (BroadcastText 45364 "If you really want to benefit, you can help me and my friends gain
-- combat experience.", kept: MoP had to invent its option text, back-port lead L-C1); Legion's creature_text 45212 groups 1
-- (45366 "You want to fight?  Alright, Gory fight.") and 4 (45367 "Gory give up!  You farmers fight more good!"), kept (the C++
-- talks groups 1 and 4); 7.3.5 DB2: 84460 Combat Training (dummy aura), 84452 Summon Provincial Minuteman 1 (Pet, SummonProperties
-- 3039 control 2) and 84456-84458 (2341, control 1): the C++ summons the four with these SummonProperties directly (no spell); warcraft.wiki.gg: "Accepting the quest makes four Provincial Minutemen
-- (farmers) appear. You control them with a basic pet interface", "When defeated, he gives up and tells the farmers they fight well".
-- Ours: the option's condition (27174 in progress: CONDITION_QUESTTAKEN 9 = incomplete in Legion), the 84460 bounds (the Writhing
-- Haunt, area 202, while 27174 is in the log: quest_start_status 10 = complete|incomplete), the give-up at 10 % (C++).
-- Legion rows changed: creature_template 45212 faction 974 -> 35, npcflag 0 -> 1, ScriptName '' -> npc_wpl_gory; 45231-45234
-- ScriptName '' -> npc_wpl_provincial_minuteman. No row removed.
-- Ported-From: MoP 5.4.8 99257715 "Scripts/WesternPlaguelands: Let players challenge Gory with Thurman's settlers"
UPDATE `creature_template` SET `faction`=35, `npcflag`=1, `AIName`='', `ScriptName`='npc_wpl_gory' WHERE `entry`=45212;
UPDATE `creature_template` SET `ScriptName`='npc_wpl_provincial_minuteman' WHERE `entry` IN (45231,45232,45233,45234);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11953 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11953,0,0,0,9,0,27174,0,0,0,0,'','Gory - challenge option while Combat Training is in progress');
DELETE FROM `spell_area` WHERE `spell`=84460 AND `area`=202;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84460,202,27174,0,0,0,0,0,2,1,10,0);
DELETE FROM `spell_script_names` WHERE `spell_id`=84460;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84460,'spell_wpl_combat_training_minutemen');
