-- Northern Barrens / Ashenvale border: To the Rescue! (13712) - Kadrak rides the player on Brutusk III to Splintertree Post.
-- Legion before: Kadrak 8582's only option was the reins (13628); 34007 "Brutusk" (the objective "Splintertree Post Siege
-- Broken") had no vehicle and nothing gave its credit: 13712 could not be completed.
-- Now: option 10411/1 "I am ready to accompany you to Splintertree, Kadrak!" (BT 34040) while 13712 is in the log; it starts
-- npc_nb_kadrak's ride (zone_northern_barrens_s3.cpp): a private Kadrak 34006 and Brutusk III 34007 (VehicleId 366: Kadrak
-- in seat 0, the player behind him in seat 1), four groups of private elves along the road, the gate scene with private
-- guards, skirmishers and a Raging Ancient, Brutusk's fall and the credit to that player after "The siege is broken... for
-- now. Follow me to Splintertree." Kadrak 33837 in Splintertree (Ashenvale, not ported) ends 13712; he is not touched.
-- No wind-rider fallback (plan ruling 7: the ride itself completes).
-- Removed / overwritten Legion rows (reason):
--   creature_template 34007 VehicleId 0 -> 366 (ours, as MoP; no TDB gives 34007 a vehicle), ScriptName '' ->
--     npc_nb_brutusk_rescue; 34006 / 34052 / 34124 / 34126 / 34136 ScriptName '' -> npc_nb_morshan_actor (no spawns; 34052's
--     16 dormant smart_scripts rows stay, AIName stays '').
-- Kept: Kadrak's option 0 and its SmartAI rows, every faction, everything of 33837.
-- Spell conditions (as MoP 0d8a510b): Brutusk Chain Lightning 64327 (effect 0) and Kodo Stomp 64400 (effects 0-1) are area
-- spells on enemies (TARGET_UNIT_SRC_AREA_ENEMY 22/7): only the ride's scene entries may be hit, so no player or live mob
-- near the road is struck or pulled. The actors are immune to creatures, so nothing is hit at all: the casts are the visual,
-- the script kills the actors.

UPDATE `creature_template` SET `VehicleId`=366, `ScriptName`='npc_nb_brutusk_rescue' WHERE `entry`=34007;
UPDATE `creature_template` SET `ScriptName`='npc_nb_morshan_actor' WHERE `entry` IN (34006,34052,34124,34126,34136);

DELETE FROM `gossip_menu_option` WHERE `MenuID`=10411 AND `OptionID`=1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10411,1,0,'I am ready to accompany you to Splintertree, Kadrak!',34040,0,0,0,0,'',0,0);

-- Shown while 13712 is taken (QUESTTAKEN 9 = incomplete)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10411 AND `SourceEntry`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10411,1,0,0,9,0,13712,0,0,0,0,'','Kadrak - ride to Splintertree while To the Rescue! is taken');

-- OBJECT_ENTRY 31, TYPEID_UNIT 3: one ElseGroup per scene entry
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=64327;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=3 AND `SourceEntry`=64400;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,64327,0,0,31,0,3,34012,0,0,0,'','Brutusk Chain Lightning - only the ride''s scene actors'),
(13,1,64327,0,1,31,0,3,34013,0,0,0,'','Brutusk Chain Lightning - only the ride''s scene actors'),
(13,1,64327,0,2,31,0,3,34101,0,0,0,'','Brutusk Chain Lightning - only the ride''s scene actors'),
(13,1,64327,0,3,31,0,3,34117,0,0,0,'','Brutusk Chain Lightning - only the ride''s scene actors'),
(13,1,64327,0,4,31,0,3,34126,0,0,0,'','Brutusk Chain Lightning - only the ride''s scene actors'),
(13,3,64400,0,0,31,0,3,34012,0,0,0,'','Kodo Stomp - only the ride''s scene actors'),
(13,3,64400,0,1,31,0,3,34013,0,0,0,'','Kodo Stomp - only the ride''s scene actors'),
(13,3,64400,0,2,31,0,3,34101,0,0,0,'','Kodo Stomp - only the ride''s scene actors'),
(13,3,64400,0,3,31,0,3,34117,0,0,0,'','Kodo Stomp - only the ride''s scene actors'),
(13,3,64400,0,4,31,0,3,34126,0,0,0,'','Kodo Stomp - only the ride''s scene actors');

-- Lines (BroadcastText; every line goes to the one player through TalkToPlayer)
DELETE FROM `creature_text` WHERE `CreatureID`=8582 AND `GroupID`=1;
DELETE FROM `creature_text` WHERE `CreatureID`=34006 AND `GroupID` BETWEEN 0 AND 11;
DELETE FROM `creature_text` WHERE `CreatureID` IN (34052,34136) AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(8582,1,0,'Now... witness the power of a war kodo in the hands of a master!',12,0,100,0,0,0,34047,0,0,0,'Kadrak - To the Rescue! start'),
(34006,0,0,'To Splintertree!',14,0,100,0,0,0,34049,0,0,0,'Kadrak (rider) - ride starts'),
(34006,1,0,'Make ''em pay, Brutusk!',12,0,100,0,0,0,34160,0,0,0,'Kadrak (rider) - group 1'),
(34006,2,0,'Teach them the meaning of blood and thunder!',12,0,100,0,0,0,34087,0,0,0,'Kadrak (rider) - group 1'),
(34006,3,0,'Lok''tar Ogar!!',14,0,100,0,0,0,34094,0,0,0,'Kadrak (rider) - group 2'),
(34006,4,0,'Not far now....',12,0,100,0,0,0,34111,0,0,0,'Kadrak (rider) - near the Barrow Den'),
(34006,5,0,'Splintertree...',12,0,100,0,0,0,34112,0,0,0,'Kadrak (rider) - Splintertree in sight'),
(34006,6,0,'We must break the siege!',12,0,100,0,0,0,34113,0,0,0,'Kadrak (rider) - group 4'),
(34006,7,0,'For the Horde!!',14,0,100,0,0,0,34114,0,0,0,'Kadrak (rider) - charge'),
(34006,8,0,'Open the gates brothers! Let us welcome our visitors in true Horde fashion!',14,0,100,0,0,0,34117,0,0,0,'Kadrak (rider) - at the gate'),
(34006,9,0,'Drive them back! Back to Darnassus!',14,0,100,0,0,0,34165,0,0,0,'Kadrak (rider) - gate scene'),
(34006,10,0,'Brutusk... NOOOOOO!!',14,0,100,0,0,0,34171,0,0,0,'Kadrak (rider) - Brutusk falls'),
(34006,11,0,'The siege is broken... for now. Follow me to Splintertree.',12,0,100,0,0,0,34182,0,0,0,'Kadrak (rider) - siege broken'),
(34052,0,0,'Blood and Thunder!',14,0,100,0,0,0,34164,0,0,0,'Splintertree Guard (scene) - out of the gate'),
(34052,1,0,'For the Horde!!',14,0,100,0,0,0,34114,0,0,0,'Splintertree Guard (scene) - out of the gate'),
(34136,0,0,'Blood and Thunder!',14,0,100,0,0,0,34164,0,0,0,'Splintertree Guard (scene) - out of the gate'),
(34136,1,0,'For the Horde!!',14,0,100,0,0,0,34114,0,0,0,'Splintertree Guard (scene) - out of the gate');
