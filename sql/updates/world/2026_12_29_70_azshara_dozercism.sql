-- Azshara, Rocketway Exchange: Dozercism (14423). The Blessed Flaregun's flare calls a goblin priest who parachutes in beside
-- Clubnik's Dozer, boards it and exorcises it; the dozer turns on the player, and killing it gives the credit.
-- Legion port of MoP (ledger row 126), dossier B4 row 1. Needs the C++ of the same commit (zone_azshara.cpp:
-- npc_azshara_airborne_goblin_priest, spell_azshara_airdrop_a_priest).
-- Replaces UWOW's own approximation: event_scripts 22429 (a 10 minute priest per flare, no guard), the priest's
-- SmartAI text chain (greeting with a hard-coded player name), dozer rows 0 and 2 (faction 14 while still stunned by
-- 67685, never restored). Dozer row 1 (LINK -> ATTACK_START) is left for scope A3 (Gunk in the Trunk owns id 1,
-- list 3552600, text groups 0-1 and the spellclick); after this file nothing links to it.
-- Dozer SmartAI phases: 1 idle (stunned, immune), 3 priest inbound, 2 enraged.

-- TDB 12.1 / MoP: unit_flags 0x40300 (IMMUNE_TO_PC | IMMUNE_TO_NPC | STUNNED), VehicleId 528 (one seat, the priest's). Legion had 0 / 0.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `unit_flags` = 262912, `VehicleId` = 528 WHERE `entry` = 35526;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35526 AND `source_type` = 0 AND `id` IN (0,2,3,4,5,6,7,8,9,10,11,12,13,14,15);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35526,0,0,2,8,1,100,0,68007,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Spellhit Airdrop a Priest (idle) - Store the flare''s user'),
(35526,0,2,3,61,0,100,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set phase 3 (priest inbound)'),
(35526,0,3,0,61,0,100,0,0,0,0,0,12,36552,3,180000,0,0,0,8,0,0,0,2900.53,-5027.48,164.439,5.72,'Clubnik''s Dozer - Linked - Summon Airborne Goblin Priest above the drop point'),
(35526,0,4,5,38,4,100,0,1,1,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Data 1 1 (priest aboard) - Set phase 2 (enraged)'),
(35526,0,5,6,61,0,100,0,0,0,0,0,28,67685,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Remove Mechanical Difficulties'),
(35526,0,6,7,61,0,100,0,0,0,0,0,19,262400,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Remove IMMUNE_TO_PC and STUNNED'),
(35526,0,7,8,61,0,100,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set faction 14'),
(35526,0,8,9,61,0,100,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Emote becomes enraged'),
(35526,0,9,0,61,0,100,0,0,0,0,0,49,0,0,0,0,0,0,12,1,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Attack the flare''s user'),
(35526,0,10,0,6,0,100,0,0,0,0,0,11,68944,2,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Death - Cast Bulldozer Exorcism Kill Credit'),
(35526,0,11,0,35,4,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Summon Despawned (priest never boarded) - Set phase 1'),
(35526,0,12,0,7,0,100,0,0,0,0,0,28,67685,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Evade - Remove Mechanical Difficulties for the way home'),
(35526,0,13,14,25,0,100,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Reset - Default faction'),
(35526,0,14,15,61,0,100,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set IMMUNE_TO_PC'),
(35526,0,15,0,61,0,100,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set phase 1 (idle)');

-- the flare starts the event only on a dozer that stands stunned at home (SourceGroup = event id + 1, target 1 = the dozer)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 35526 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,35526,0,0,1,1,67685,0,0,0,0,'','Clubnik''s Dozer - the flare works while it has Mechanical Difficulties');

-- 68007 effect 1 (dummy, TARGET_UNIT_NEARBY_ENTRY) had no condition: Legion took the nearest unit of any kind.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 68007;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,68007,0,0,31,0,3,35526,0,0,0,'','Airdrop a Priest hits Clubnik''s Dozer');

-- 68007 effect 0 SEND_EVENT 22429: UWOW's row summoned a priest for 10 minutes at every flare. The dozer summons him now.
DELETE FROM `event_scripts` WHERE `id` = 22429;

DELETE FROM `spell_script_names` WHERE `spell_id` = 68007;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68007,'spell_azshara_airdrop_a_priest');

DELETE FROM `creature_text` WHERE `CreatureID` = 35526 AND `GroupID` = 2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(35526,2,0,'%s becomes enraged!',16,0,100,0,0,0,7798,'Clubnik''s Dozer - 14423 enraged');

-- the priest: a summon of the dozer, scripted in C++. Faction 2159 as TDB 12.1 and MoP (Legion had 35).
-- No template addon aura: the script casts the parachute 56093 for the descent (UWOW's addon had the Slow Fall visual 12438 for good).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_airborne_goblin_priest', `faction` = 2159 WHERE `entry` = 36552;
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 36552;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36552 AND `source_type` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 36552;
-- the old greeting's French copy named one player ("frère Gitgudguides"); the new lines carry their broadcast texts, whose locales win
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 36552 AND `GroupID` = 0 AND `ID` = 0 AND `Locale` = 'frFR';
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(36552,0,0,'Praise to the Light, $gbrother:sister; $n! Let''s take a look here...',12,0,100,0,0,0,36503,'Airborne Goblin Priest - 14423 landed'),
(36552,1,0,'Well, there''s your problem! You have what we call a ghost in the machine.',12,0,100,0,0,0,36504,'Airborne Goblin Priest - 14423'),
(36552,2,0,'This calls for an old-fashioned bulldozer exorcism! Give me a hand if she gets uppity, will ya?',12,0,100,0,0,0,36505,'Airborne Goblin Priest - 14423'),
(36552,3,0,'Whoa! We got a live one here!',12,0,100,0,0,0,36506,'Airborne Goblin Priest - 14423 aboard'),
(36552,4,0,'I cast you out! Unclean spirit - Begone!',12,0,100,0,0,0,36507,'Airborne Goblin Priest - 14423'),
(36552,5,0,'The power tools compel you! The power tools compel you!',12,0,100,0,0,0,36508,'Airborne Goblin Priest - 14423'),
(36552,6,0,'I cleanse thee with holy fire!',12,0,100,0,0,0,36509,'Airborne Goblin Priest - 14423'),
(36552,7,0,'I uh - I could use a little help here?',12,0,100,0,0,0,36514,'Airborne Goblin Priest - 14423, dies 4 s later'),
(36552,8,0,'Terrific! That went down nice and clean.',12,0,100,0,0,0,36511,'Airborne Goblin Priest - 14423 dozer killed'),
(36552,9,0,'Let Clubnik know that the priesthood will be sending him a bill. For the Light!',12,0,100,0,0,0,36512,'Airborne Goblin Priest - 14423 dozer killed'),
(36552,10,0,'Hmmm, once again I''ve forgotten who I am and what I''m doing here. Call me back if anything comes up.',12,0,100,0,0,0,36513,'Airborne Goblin Priest - 14423 dozer reset');
