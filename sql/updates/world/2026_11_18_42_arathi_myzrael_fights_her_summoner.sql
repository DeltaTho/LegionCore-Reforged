-- Arathi Highlands, The Princess Unleashed (Horde 26912, Alliance 26049): Myzrael, called up at the Shards of Myzrael with the
-- Scroll of Myzrael, turns to the player who read it and speaks three lines ("What? <name>, you served me well, but..." 3 s after she
-- appears, then 3 s and 5 s apart), cannot be attacked until the third, then attacks that player. In the fight she casts Earthquake,
-- and calls one Prismatic Exile below 75 % and 50 % health and five below 25 %; the Exiles fight whoever she fights (her target, a
-- pet included), shield themselves with Lightning Shield and cast Fireball and Frost Nova. Out of combat she stays 10 minutes, so a
-- player who dies can run back and try again; while she is up, another player's scroll within 30 yd is refused (Legion's condition
-- 17/4141, no error text), now for up to 10 minutes instead of 3.
-- Legion before: Myzrael 2755 had no AI (the generic AI cast all three of her spells on a timer at any health, so Exiles came from
-- full health), no texts, unit_flags 0 (the player could open on her at once), and event 420 kept her 3 minutes: a player who died
-- and ran back found her gone and needed a new scroll (the scroll is used up). The Exiles 2887 had no AIName and ran AnyPetAI
-- (CreatureAISelector: isAnySummons), which attacks the owner's target but casts nothing (it only casts for pet_stats casters).
-- Sourced: TDB 4.4.2/12.1 unit_flags 256 (IMMUNE_TO_PC) and action list 275500 (3 s, face the summoner and line 0, 3 s line 1, 5 s
-- line 2, remove the flag, attack the summoner); 600000 ms in event 420 (both TDBs); her abilities as both TDBs (Earthquake 4938
-- every 10-15 s, Summon Prismatic Exile 10388 below 75 % and 50 %, Summon Prismatic Exiles 4937 below 25 %, each every 60-90 s);
-- her lines are broadcast 842-844 (enUS and frFR in hotfixes_legion); the Exile rows as both TDBs (Fireball 34083 every 3.4-4.7 s
-- standing still to cast, Frost Nova 11831 at 0-8 yd every 15-25 s, also on Wowhead's Abilities tab, Lightning Shield 12550 on
-- itself out of combat and whenever it is missing); Wowhead comments say the Exiles fight beside her ("they will always aggro
-- your pet"). The spells exist in 7.3.5 with the same effects (damage scaled).
-- Ours: the speech is a timed event plus a TEXT_OVER chain instead of the action list (same timings); the Exiles' C++ AI
-- npc_arathi_prismatic_exile (SmartAI plus "attack the unit Myzrael fights", as AnyPetAI did).
-- Legion numbers: event 54 JUST_SUMMONED, 59 TIMED_EVENT_TRIGGERED (id), 61 LINK, 52 TEXT_OVER (group, entry), 0 UPDATE_IC,
-- 2 HEALTH_PCT, 1 UPDATE_OOC, 9 RANGE, 16 FRIENDLY_MISSING_BUFF; actions 67 CREATE_TIMED_EVENT (id, min, max), 1 TALK (group,
-- duration), 66 SET_ORIENTATION, 19 REMOVE_UNIT_FLAG, 49 ATTACK_START, 11 CAST (cast flag 0x40 COMBAT_MOVE); target 23
-- OWNER_OR_SUMMONER (TempSummon::GetSummoner, so the delayed rows need no stored invoker).
-- Overwrites Legion's creature_template 2755 unit_flags 0 and AIName '', 2887 AIName '' and ScriptName '', and event_scripts 420
-- datalong2 180000.
UPDATE `creature_template` SET `unit_flags` = 256, `AIName` = 'SmartAI' WHERE `entry` = 2755;
UPDATE `event_scripts` SET `datalong2` = 600000 WHERE `id` = 420 AND `command` = 10 AND `datalong` = 2755;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2755 AND `source_type` = 0 AND `id` BETWEEN 0 AND 10;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2755,0,0,0,'',0,0,100,0,5000,5000,10000,15000,0,11,4938,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - In Combat - Cast ''Myzrael Earthquake'''),
(2755,0,1,0,'',2,0,100,0,0,75,60000,90000,0,11,10388,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - Between 0-75% Health - Cast ''Summon Prismatic Exile'''),
(2755,0,2,0,'',2,0,100,0,0,50,60000,90000,0,11,10388,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - Between 0-50% Health - Cast ''Summon Prismatic Exile'''),
(2755,0,3,0,'',2,0,100,0,0,25,60000,90000,0,11,4937,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - Between 0-25% Health - Cast ''Summon Prismatic Exiles'''),
(2755,0,4,0,'',54,0,100,1,0,0,0,0,0,67,1,3000,3000,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - On Just Summoned - Create Timed Event 1 in 3 s'),
(2755,0,5,0,'',61,0,100,1,0,0,0,0,0,66,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Myzrael - Linked - Face the summoner'),
(2755,0,10,5,'',59,0,100,1,1,0,0,0,0,1,0,3000,0,0,0,0,23,0,0,0,0,0,0,0,0,'Myzrael - On Timed Event 1 - Say Line 0 (to the summoner)'),
(2755,0,6,0,'',52,0,100,1,0,2755,0,0,0,1,1,5000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - On Text 0 Over - Say Line 1'),
(2755,0,7,8,'',52,0,100,1,1,2755,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - On Text 1 Over - Say Line 2'),
(2755,0,8,9,'',61,0,100,1,0,0,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Myzrael - Linked - Remove Unit Flag Immune To PC'),
(2755,0,9,0,'',61,0,100,1,0,0,0,0,0,49,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Myzrael - Linked - Attack the summoner');
DELETE FROM `creature_text` WHERE `CreatureID` = 2755;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2755,0,0,'What?  $n, you served me well, but...',12,0,100,0,0,0,842,0,0,0,'Myzrael'),
(2755,1,0,'Why have you summoned me so soon?  I haven''t yet reached my full power!',12,0,100,0,0,0,843,0,0,0,'Myzrael'),
(2755,2,0,'No matter.  You were a fool to help me, and now you will pay!',12,0,100,0,0,0,844,0,0,0,'Myzrael');
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 2755 AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(2755,0,0,'frFR','Comment ? $n, vous m’avez été bien utile, cependant...'),
(2755,1,0,'frFR','Pourquoi m’avez-vous invoquée si tôt ? Je ne dispose pas encore de tous mes pouvoirs !'),
(2755,2,0,'frFR','Peu importe. Vous avez été assez stupide pour m’aider et maintenant vous allez payer !');
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_arathi_prismatic_exile' WHERE `entry` = 2887;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2887 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2887,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,34083,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Prismatic Exile - In Combat - Cast ''Fireball'''),
(2887,0,1,0,'',1,0,100,0,500,1000,600000,600000,0,11,12550,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Prismatic Exile - Out of Combat - Cast ''Lightning Shield'' on self'),
(2887,0,2,0,'',9,0,100,0,0,8,15000,25000,0,11,11831,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Prismatic Exile - Within 0-8 Range - Cast ''Frost Nova'''),
(2887,0,3,0,'',16,0,100,0,12550,1,15000,30000,0,11,12550,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Prismatic Exile - Lightning Shield missing - Cast ''Lightning Shield'' on self');
