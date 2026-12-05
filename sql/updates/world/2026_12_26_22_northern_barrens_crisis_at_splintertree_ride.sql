-- Northern Barrens / Ashenvale border: Crisis at Splintertree (13653) - Gorka rides the player back to Mor'shan on Brutusk II.
-- Legion before: Gorka 33421 had no menu (gossip_menu_id 0) and her SmartAI credited "Gorka accompanied" (33507) to every
-- player within 10 yd the moment anyone opened her window; there was no ride and nobody to accompany.
-- Now: Gorka shows menu 10342 ("Make it quick, $r.") with option 0 "I am ready, Gorka. To Kadrak!" (BT 33592, Legion's rows,
-- frFR present) while 13653 is in the log; choosing it starts npc_nb_gorka's ride (zone_northern_barrens_s3.cpp): a private
-- Gorka 33507 and Brutusk II 33509 (VehicleId 366: Gorka in seat 0, the player behind her in seat 1), the woods actors and
-- the road block (private 34012 / 34117 / 34013), the collapse at Mor'shan and the credit to that player only.
-- Removed / overwritten Legion rows (reason):
--   smart_scripts (33421,0,0) GOSSIP_HELLO -> CALL_KILLEDMONSTER 33507 on PLAYER_DISTANCE 10 (proximity credit; replaced by
--     the ride's credit to the rider), 33421 AIName SmartAI -> ''.
--   creature_template 33421 gossip_menu_id 0 -> 10342 (Legion's own menu, unused), ScriptName '' -> npc_nb_gorka.
--   creature_template 33509 VehicleId 0 -> 366 (ours, as MoP: vehicle 366 has a saddle seat and a seat behind it with a leave
--     button; no TDB gives 33509 a vehicle) and ScriptName '' -> npc_nb_brutusk_crisis; 33507 / 34012 / 34013 / 34117
--     ScriptName '' -> npc_nb_morshan_actor (no spawns: they are only this ride's private actors).
-- Kept: menu 10342 / npc_text 14357 / option text and locale, Gorka's spawn 111860 and her quests, every faction.
-- Sourced: the lines (BT ids below), menu and option (Legion), 63262 Gorka Bowshot (7.3.5 = 5.4.8: dummy, TARGET_UNIT_NEARBY_ENTRY
-- 38, aimed by the source-13 row as MoP 8f6df0d0).

UPDATE `creature_template` SET `gossip_menu_id`=10342, `AIName`='', `ScriptName`='npc_nb_gorka' WHERE `entry`=33421;
UPDATE `creature_template` SET `VehicleId`=366, `ScriptName`='npc_nb_brutusk_crisis' WHERE `entry`=33509;
UPDATE `creature_template` SET `ScriptName`='npc_nb_morshan_actor' WHERE `entry` IN (33507,34012,34013,34117);

DELETE FROM `smart_scripts` WHERE `entryorguid`=33421 AND `source_type`=0 AND `id`=0;

-- Gorka's option while 13653 is taken (QUESTTAKEN 9 = incomplete)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10342 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10342,0,0,0,9,0,13653,0,0,0,0,'','Gorka - ride option while Crisis at Splintertree is taken');

-- Gorka Bowshot (effect 0, TARGET_UNIT_NEARBY_ENTRY) at the leaping skirmisher: OBJECT_ENTRY 31, TYPEID_UNIT 3, 34117
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=63262;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,63262,0,0,31,0,3,34117,0,0,0,'','Gorka Bowshot - at the leaping Ashenvale Skirmisher');

-- Lines (BroadcastText; every line goes to the one player through TalkToPlayer)
DELETE FROM `creature_text` WHERE `CreatureID`=33421 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=33507 AND `GroupID` BETWEEN 0 AND 6;
DELETE FROM `creature_text` WHERE `CreatureID`=34013 AND `GroupID` BETWEEN 0 AND 4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(33421,0,0,'Follow me, $n! Hurry!',12,0,100,0,0,0,33593,0,0,0,'Gorka - Crisis at Splintertree start'),
(33507,0,0,'Gorka calls for Brutusk!',16,0,100,0,0,0,33596,0,0,0,'Gorka (rider) - calls Brutusk'),
(33507,1,0,'To Mor''shan!!',14,0,100,0,0,0,33619,0,0,0,'Gorka (rider) - ride starts'),
(33507,2,0,'Out of our way, fools!',14,0,100,0,0,0,33631,0,0,0,'Gorka (rider) - road block'),
(33507,3,0,'Unghh!',12,0,100,0,0,0,33644,0,0,0,'Gorka (rider) - hit'),
(33507,4,0,'Hurry, Brutusk. I''m wounded!',12,0,100,0,0,0,33645,0,0,0,'Gorka (rider) - wounded'),
(33507,5,0,'I am... finished....',12,0,100,0,0,0,33653,0,0,0,'Gorka (rider) - collapses at Mor''shan'),
(33507,6,0,'$n... You have served the Horde well.$b$bHurry now... speak with Kadrak....$b$bSave Splintertree!!',12,0,100,0,0,0,33654,0,0,0,'Gorka (rider) - last words'),
(34013,0,0,'That''s far enough, orc! Dismount and submit or die!',14,0,100,0,0,0,33630,0,0,0,'Ashenvale Assailant (scene) - road block'),
(34013,1,0,'Kill her!!',14,0,100,0,0,0,33640,0,0,0,'Ashenvale Assailant (scene) - road block'),
(34013,2,0,'Shoot!',14,0,100,0,0,0,33642,0,0,0,'Ashenvale Assailant (scene) - road block'),
(34013,3,0,'Fire!!',14,0,100,0,0,0,33643,0,0,0,'Ashenvale Assailant (scene) - road block'),
(34013,4,0,'Ahhh!',12,0,100,0,0,0,33641,0,0,0,'Ashenvale Assailant (scene) - knocked aside');
