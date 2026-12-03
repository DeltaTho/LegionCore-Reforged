-- The Lost Isles (25110 / 25122 / 25184): Assistant Greely, Ace, Izzy and Gobber follow the player through the Gallywix Labor
-- Mine, Sky Falls and the lumber yard (AreaGroup 2533 = 4923 / 4924 / 4951) and come back when he returns there, after a death
-- or a relog; a freed goblin's kneeling mine copy is gone for that player only (it used to despawn for everyone).
-- Greely: 73607 "On First Summons Of Assistant Greely" (1 s, ticks 73631 -> spell_kcgyi_assistant_greely -> 73603 when she is
-- missing) had only Legion's zone row, cast on zone change, login and resurrection; her summon is dropped outside the area
-- group and nothing brought her back on re-entry. Area rows (looked up on every area change) with the zone row's window.
-- Ace / Izzy / Gobber: their controllers 73633 / 73635 / 73637 (DB2: periodic 1 s, AreaGroup 2533) had no script and no rows;
-- spell_lost_isles_mine_follower_controller re-summons the missing follower (Resummon 73608 / 73610 / 73612) and checks the
-- freed objective. 25122 taken, complete or rewarded (74) until 25184 is done (end status 9 = none or incomplete).
-- Mine copies (Ace 242637, Izzy 242630, Gobber 242628, area 4924): Quest Invisibility types 7 / 8 / 9 (49414 / 65317 / 65758),
-- seen through 73593 / 73595 / 73597 from 25110 rewarded until 25122 is rewarded and while the player lacks that goblin's
-- controller; the Freed spells (73602 / 73613 / 73614) take the detection away. 73617 Intimidated as TDB 12.1 (394492 /
-- 394452 / 394469), with TDB's VisFlags 1 / SheathState 1 (bytes1 65536, bytes2 1). Same rows as MoP's (2026_12_12).

-- Greely: the zone row 73607/4720 (Legion's, 64/41) stays; the same window on the three areas.
DELETE FROM `spell_area` WHERE `spell` = 73607 AND `area` IN (4923, 4924, 4951);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(73607,4923,25110,25184,0,0,0,0,2,1,64,41),
(73607,4924,25110,25184,0,0,0,0,2,1,64,41),
(73607,4951,25110,25184,0,0,0,0,2,1,64,41);

-- Ace / Izzy / Gobber controllers.
DELETE FROM `spell_area` WHERE `spell` IN (73633, 73635, 73637) AND `area` IN (4923, 4924, 4951);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(73633,4923,25122,25184,0,0,0,0,2,1,74,9),
(73633,4924,25122,25184,0,0,0,0,2,1,74,9),
(73633,4951,25122,25184,0,0,0,0,2,1,74,9),
(73635,4923,25122,25184,0,0,0,0,2,1,74,9),
(73635,4924,25122,25184,0,0,0,0,2,1,74,9),
(73635,4951,25122,25184,0,0,0,0,2,1,74,9),
(73637,4923,25122,25184,0,0,0,0,2,1,74,9),
(73637,4924,25122,25184,0,0,0,0,2,1,74,9),
(73637,4951,25122,25184,0,0,0,0,2,1,74,9);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (73633, 73635, 73637) AND `ScriptName` = 'spell_lost_isles_mine_follower_controller';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(73633,'spell_lost_isles_mine_follower_controller'),
(73635,'spell_lost_isles_mine_follower_controller'),
(73637,'spell_lost_isles_mine_follower_controller');

-- Detection of the mine copies: 25110 rewarded (64) until 25122 rewarded (end status 11 = none, complete or incomplete),
-- and not while the player has that goblin's controller (aura_spell negative).
DELETE FROM `spell_area` WHERE `spell` IN (73593, 73595, 73597) AND `area` IN (4923, 4924);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(73593,4923,25110,25122,-73633,0,0,0,2,1,64,11),
(73593,4924,25110,25122,-73633,0,0,0,2,1,64,11),
(73595,4923,25110,25122,-73635,0,0,0,2,1,64,11),
(73595,4924,25110,25122,-73635,0,0,0,2,1,64,11),
(73597,4923,25110,25122,-73637,0,0,0,2,1,64,11),
(73597,4924,25110,25122,-73637,0,0,0,2,1,64,11);

-- The mine copies (no addon row in Legion before).
DELETE FROM `creature_addon` WHERE `guid` IN (242637, 242630, 242628);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(242637,0,0,65536,1,0,'73617 49414'),
(242630,0,0,65536,1,0,'73617 65317'),
(242628,0,0,65536,1,0,'73617 65758');
