-- Searing Gorge, Lunk's Adventure: Spider Rider 27959 and Cranky Little Dwarfs 27983: a Glassweb Spider's / Dark Iron Steamsmith's
-- killing blow brings Lunk with the quest to a player who has neither taken nor done it; once accepted, Lunk follows the player
-- (spell_area), scolds kills, and leaves at the log hand-in, on abandon or outside Searing Gorge (C++ npc_sg_lunk_follower,
-- spell_sg_lunk_summon, spell_sg_summon_lunk_giver, player_sg_lunk_kill: same commit).
-- Until now neither quest could be started in Legion: the spiders and steamsmiths have AIName SmartAI and no rows, nothing
-- summoned the giver Lunks 47280 / 47332, and no spell_area summoned a follower.
-- Sourced: the giver / follower spells (DB2 88152, 88291, 88166, 88292), the givers' accept rows (TDB / mop_world 47280 / 47332:
-- remove the giver aura, despawn), the scold lines (BT 47698-47703), the comments of the MoP dossier (log hand-in, scold, relog,
-- every kill brings him, 2012-01-28).
-- Ours (MoP 91dbc4d1): the follower AI and its distances, the 100 % giver, the scold mechanism; both givers personal, following,
-- passive and one at a time (MoP left the steamsmith giver to his spell).
-- Legion rows overwritten: creature_template 47281 / 47333 AIName / ScriptName '' -> npc_sg_lunk_follower (no AI and no rows
-- before; their creature_template_spell 88154 / 88320 are the credit spells, cast by the script); 47280 / 47332 AIName '' ->
-- SmartAI (no creature_template_spell). 5856 / 5840 keep AIName SmartAI; their ability rows are scope D's (ids 8-11), this file
-- adds id 0 only. New: spell_area x2, spell_script_names x4, smart_scripts 5856/5840 id 0 and 47280/47332 ids 0-1, conditions
-- 22/1/5856 and 22/1/5840, creature_text 47281 / 47333 group 10. Idempotent.

-- Followers: summoned while the quest is in the log in Searing Gorge (spell_area auras are never saved: a relog re-casts them)
DELETE FROM `spell_area` WHERE `spell` IN (88166,88292) AND `area`=51;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88166,51,27959,27959,0,0,0,0,2,1,74,11),
(88292,51,27983,27983,0,0,0,0,2,1,74,11);

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_lunk_follower' WHERE `entry` IN (47281,47333);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (88166,88292,88152,88291);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(88166,'spell_sg_lunk_summon'),
(88292,'spell_sg_lunk_summon'),
(88152,'spell_sg_summon_lunk_giver'),
(88291,'spell_sg_summon_lunk_giver');

-- Givers: every killing blow, for a player who has neither taken nor finished that quest (QUEST_NONE is false once rewarded)
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (5856,5840) AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (47280,47332) AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5856,0,0,0,'',6,0,100,0,0,0,0,0,0,85,88152,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Glassweb Spider - On Death - Killer Casts Summon Lunk (Spider Rider giver)'),
(5840,0,0,0,'',6,0,100,0,0,0,0,0,0,85,88291,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Steamsmith - On Death - Killer Casts Summon Lunk (Cranky Little Dwarfs giver)'),
(47280,0,0,1,'',19,0,100,0,27959,0,0,0,0,28,88152,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lunk - On Quest Spider Rider Accepted - Remove Summon Lunk Aura'),
(47280,0,1,0,'',61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lunk - On Quest Spider Rider Accepted - Despawn'),
(47332,0,0,1,'',19,0,100,0,27983,0,0,0,0,28,88291,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lunk - On Quest Cranky Little Dwarfs Accepted - Remove Summon Lunk Aura'),
(47332,0,1,0,'',61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lunk - On Quest Cranky Little Dwarfs Accepted - Despawn');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47280,47332,5856,5840);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (5856,5840) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,5856,0,0,14,0,27959,0,0,0,0,'','Glassweb Spider - Lunk comes only to a killer who has neither taken nor done Spider Rider'),
(22,1,5840,0,0,14,0,27983,0,0,0,0,'','Dark Iron Steamsmith - Lunk comes only to a killer who has neither taken nor done Cranky Little Dwarfs');

-- The scold, one group the C++ says (Legion's own rows stay: groups 0 and 3 hold them mixed with other lines or as timer chatter)
DELETE FROM `creature_text` WHERE `CreatureID` IN (47281,47333) AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47281,10,0,'Why you do that?  Why you kill?',12,0,100,0,0,0,47698,0,0,0,'Lunk - kill scold'),
(47281,10,1,'You stop killing now!  Lunk doesn''t like!',12,0,100,0,0,0,47699,0,0,0,'Lunk - kill scold'),
(47281,10,2,'No!  No kill!',12,0,100,0,0,0,47700,0,0,0,'Lunk - kill scold'),
(47281,10,3,'You hurt Lunk''s feelings when you kill.',12,0,100,1,0,0,47701,0,0,0,'Lunk - kill scold'),
(47281,10,4,'Please, no kill when Lunk is around.',12,0,100,0,0,0,47702,0,0,0,'Lunk - kill scold'),
(47281,10,5,'Oh no!  Why do you kill it?',12,0,100,0,0,0,47703,0,0,0,'Lunk - kill scold'),
(47333,10,0,'Why you do that?  Why you kill?',12,0,100,0,0,0,47698,0,0,0,'Lunk - kill scold'),
(47333,10,1,'You stop killing now!  Lunk doesn''t like!',12,0,100,0,0,0,47699,0,0,0,'Lunk - kill scold'),
(47333,10,2,'No!  No kill!',12,0,100,0,0,0,47700,0,0,0,'Lunk - kill scold'),
(47333,10,3,'You hurt Lunk''s feelings when you kill.',12,0,100,1,0,0,47701,0,0,0,'Lunk - kill scold'),
(47333,10,4,'Please, no kill when Lunk is around.',12,0,100,0,0,0,47702,0,0,0,'Lunk - kill scold'),
(47333,10,5,'Oh no!  Why do you kill it?',12,0,100,0,0,0,47703,0,0,0,'Lunk - kill scold');
