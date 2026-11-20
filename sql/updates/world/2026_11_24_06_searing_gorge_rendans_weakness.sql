-- Searing Gorge, Lunk's Adventure: Rendan's Weakness 28034: the dancing Lunk follows while the quest is in the log in Searing Gorge
-- (spell_area 88450, C++ follower); each Iron Summit Guard picked ("Care to join our dance?") leaves his post and dances in a line
-- behind the player, the third completes the quest; the player dances too near Lunk; Lunk and the dancers go at the turn-in, on
-- abandon, outside Searing Gorge or at logout (C++ npc_sg_lunk_follower, npc_sg_iron_summit_dancer, spell_sg_summon_dancer,
-- spell_sg_lunks_infectious_dance, player_sg_lunk_dancers_login: same commit).
-- Kept from Legion: gossip menu 47434 with its three aura-gated options and the guards' SmartAI (invoker casts Summon Dancer 1-3,
-- closes the gossip, the guard despawns and respawns 300 s later); Wowhead 28034 2014-01-13 [+1] (guards gone and respawning).
-- Sourced: the dancer spells and 88460's credit (DB2), "every character you approach joins in" (2011-02-20 [+9]), Lunk and the
-- guards dancing (screenshots 202159 / 202161), the player dancing near Lunk (2011-02-20, 2011-02-27 [+15], 2011-08-23 [+5]).
-- Ours: the dancers' line, passive and unattackable dancers, the emote-state dance, the gossip text.
-- Legion rows removed: smart_scripts 47429 ids 0-1 (accepting 28034 made the player cast 88450 once, a follower nothing took away,
-- and through id 0's link 88586, whose client visual - AnimKit 1048, the dance - made the player dance until Rendan's reward row
-- 47393 removed it; spell_area now casts 88450 for the quest's span and the player dances through 88451's same visual near Lunk,
-- and through 88586 near his dancers, whose template aura it is; id 1 is reachable only through id 0's link), 47430 id 0 (follow
-- the invoker; the C++ follower replaces it).
-- Overwritten: creature_template 47430 AIName SmartAI -> '' / ScriptName npc_sg_lunk_follower; 47435 / 47436 / 47437 ScriptName
-- '' -> npc_sg_iron_summit_dancer (were AnyPetAI: aggressive guardians that joined the player's fights and did not dance).
-- New: spell_area 88450/51, spell_script_names x5, creature_text 47430 g10, gossip_menu (47434, 17227) - the menu had no text
-- row (menu 12265's text, npc_text 17227, BroadcastTexts 47604-47606). Idempotent.

DELETE FROM `smart_scripts` WHERE `entryorguid`=47429 AND `source_type`=0 AND `id` IN (0,1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47430 AND `source_type`=0 AND `id`=0;

DELETE FROM `spell_area` WHERE `spell`=88450 AND `area`=51;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88450,51,28034,28034,0,0,0,0,2,1,74,11);

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_lunk_follower' WHERE `entry`=47430;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_iron_summit_dancer' WHERE `entry` IN (47435,47436,47437);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (88450,88451,88457,88459,88460);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(88450,'spell_sg_lunk_summon'),
(88451,'spell_sg_lunks_infectious_dance'),
(88457,'spell_sg_summon_dancer'),
(88459,'spell_sg_summon_dancer'),
(88460,'spell_sg_summon_dancer');

DELETE FROM `creature_text` WHERE `CreatureID`=47430 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47430,10,0,'Why you do that?  Why you kill?',12,0,100,0,0,0,47698,0,0,0,'Lunk - kill scold'),
(47430,10,1,'You stop killing now!  Lunk doesn''t like!',12,0,100,0,0,0,47699,0,0,0,'Lunk - kill scold'),
(47430,10,2,'No!  No kill!',12,0,100,0,0,0,47700,0,0,0,'Lunk - kill scold'),
(47430,10,3,'You hurt Lunk''s feelings when you kill.',12,0,100,1,0,0,47701,0,0,0,'Lunk - kill scold'),
(47430,10,4,'Please, no kill when Lunk is around.',12,0,100,0,0,0,47702,0,0,0,'Lunk - kill scold'),
(47430,10,5,'Oh no!  Why do you kill it?',12,0,100,0,0,0,47703,0,0,0,'Lunk - kill scold');

DELETE FROM `gossip_menu` WHERE `MenuID`=47434 AND `TextID`=17227;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (47434,17227);
