-- Azshara, Nine's Plan (14408): the buzzer rings through its spell, the director brings his tentacles, the buzzer
-- sparkles while it is needed, and the Emergency Hatch Release lets a shut-in player out.
-- Ships with go_azshara_secret_lab_archives (zone_azshara.cpp) in the same commit.

-- 1. Door Buzzer 36472: the sniffed menu. 10801 (text 14977 "Please ring buzzer for service", option 0
--    "<Ring the Buzzer>", BroadcastText 36427) exists in Legion but no template used it; the template pointed at a
--    UWOW menu 36472 (= entry) with no text and no condition, so anybody could ring, quest or not.
UPDATE `creature_template` SET `gossip_menu_id` = 10801 WHERE `entry` = 36472;
--    UWOW's menu 36472 (a copy of option 10801/0, no text row) is used by no other template: removed with its locale.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 36472;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 36472;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10801 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10801,0,0,0,9,0,14408,0,0,0,0,'','Door Buzzer - <Ring the Buzzer> only while Nine''s Plan is incomplete');

-- 2. The ring is spell 68752 Ring Buzzer (1.3 s cast; 7.3.5 DB2 as 5.4.8: SEND_EVENT 22597, KILL_CREDIT 52041,
--    REMOVE_AURA 96302). UWOW's rows gave the credit and summoned the director straight from the gossip click, with
--    summon type 8 / duration 0 (never despawns unless killed: one more director per click), and never cast the spell,
--    so nothing could take the sparkles of block 4 away. Replaced by the spell chain; the director comes from event
--    22597 (MapScripts.cpp:631-653: TIMED_OR_DEAD_DESPAWN, dataint 0 = visible to all), at Legion's own spot and facing, 120 s.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36472 AND `source_type` = 0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36472,0,0,1,'',62,0,100,0,10801,0,0,0,0,85,68752,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Door Buzzer - On Gossip Select - Invoker Cast Ring Buzzer'),
(36472,0,1,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Door Buzzer - Linked - Close Gossip');
--    sGossipSelect runs before the menu check: the row is gated like the option.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 36472 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,36472,0,0,9,0,14408,0,0,0,0,'','Door Buzzer - ring only while Nine''s Plan is incomplete');
DELETE FROM `event_scripts` WHERE `id` = 22597;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
(22597,1,10,36156,120000,0,2571.84,-5907.56,96.95,6.1);

-- 3. Mutant Goblin 36156 carries two Mutant Tentacles 36157 (wiki "Nine's Plan"; TDB 12.1 and 4.4.2 VehicleId 506,
--    Legion had 0 and no accessories: no tentacles at all). Vehicle 506 = seats 5726/5727, both enterable, passengers
--    selectable. Accessories board through Unit::HandleSpellClick (Vehicle.cpp:459), so the click row is needed; its
--    condition keeps players off a seat whose tentacle died. minion 0: a living tentacle leaves the dead director
--    alive (Unit.cpp:24781-24790 kills minion accessories with their vehicle); TIMED_OR_DEAD 120 s, the director's own
--    lifetime (ours, as on MoP).
UPDATE `creature_template` SET `VehicleId` = 506 WHERE `entry` = 36156;
DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 36156;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`,`accessory_entry`,`seat_id`,`offsetX`,`offsetY`,`offsetZ`,`offsetO`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(36156,36157,0,0,0,0,0,0,'Mutant Tentacle on Mutant Goblin',1,120000),
(36156,36157,1,0,0,0,0,0,'Mutant Tentacle on Mutant Goblin',1,120000);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36156;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(36156,46598,1,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36156 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36156,46598,0,0,31,0,3,36157,0,0,0,'','Mutant Goblin - only Mutant Tentacles ride it');

--    The tentacles are fought: they scale with the zone like the director (10-60), and go for the nearest player.
DELETE FROM `creature_template_scaling` WHERE `Entry` = 36157;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(36157,10,60,0,0,0,NULL);
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36157;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36157 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36157,0,0,0,'',54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,20,0,0,0,0,0,0,0,'Mutant Tentacle - On Summoned - Attack Start closest player');

--    The director: Legion's rows 0-1 stay (on summoned: open the door, then attack the players within 20 yd). Row 1's
--    target 18 PLAYER_RANGE is {minDist, maxDist} in Legion (SmartScriptMgr.h playerRange; the search radius is
--    maxDist): UWOW wrote 20, 0, a radius of 0 that never found anybody. Now 0, 20. Row 0 now
--    opens the door through its script (SetData 1 1): ACTIVATE_GOBJECT sets the door ready and toggles it
--    (SmartScript.cpp:840-841), so a second ring inside the 3 s shut it again. New row 2: the emote
--    (BroadcastText 44536, wiki: "If the tentacles are still alive when the goblin dies") only with a living tentacle
--    near (ConditionTarget 1 = the director; CONDITION_NEAR_CREATURE finds living creatures only).
UPDATE `smart_scripts` SET `action_type` = 45, `action_param1` = 1, `action_param2` = 1, `comment` = 'Mutant Goblin - On Summoned - Open Secret Lab Archives door (Set Data 1 1)' WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `target_param1` = 0, `target_param2` = 20 WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36156 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36156,0,2,0,'',6,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mutant Goblin - On Death - Say Line 0 (only with a living tentacle)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 36156 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,36156,0,0,29,1,36157,8,0,0,0,'','Mutant Goblin - death emote only if a Mutant Tentacle is alive within 8 yd');
DELETE FROM `creature_text` WHERE `CreatureID` = 36156;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36156,0,0,'The mutant goblin''s tentacles break free and slither across the ground!',16,0,100,0,0,0,44536,0,0,0,'Mutant Goblin - dies with a tentacle alive');

-- 4. Buzzer sparkles (the 4.2 hint): Door Buzzer Sparkles 52052 had no spawn, no auras, faction 35 (TDB 12.1 and
--    4.4.2: 114). It carries 49414 Generic Quest Invisibility 1 and the sparkle visual 92406; the detection is 96302
--    See Buzzer Sparkles, which 68752 removes. Given by spell_area in the Secret Lab 4829 while 14408 is incomplete
--    (spell_area auras are never saved; SetQuestUpdate drops it at abandon and completion). Display 16925 forced on
--    the spawn (two displays, no model probabilities in Legion); not selectable (per spawn: it would sit in front of
--    the buzzer's click box).
UPDATE `creature_template` SET `faction` = 114 WHERE `entry` = 52052;
DELETE FROM `creature_template_addon` WHERE `entry` = 52052;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(52052,0,0,0,1,0,'92406 49414');
DELETE FROM `creature` WHERE `guid` = 147004000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`) VALUES
(147004000,52052,1,16,4829,1,1,'',16925,0,2583.38,-5905.86,96.31,6.16,120,0,0,1,0,0,0,0,33555200,0);
DELETE FROM `spell_area` WHERE `spell` = 96302;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(96302,4829,14408,0,0,0,0,0,2,1,8,0);

-- 5. Emergency Hatch Release 201397 inside the archives (Wowhead 2010-11-24 reply: "an emergency button inside which
--    you can press and get out"). A type 1 button only toggles itself: the row opens the door. Its auto-close 3 is
--    read as milliseconds (GameObjectData.cpp:204: / 1000 = 0 = never), so it stayed pressed after one use: 3000.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI', `Data2` = 3000 WHERE `entry` = 201397;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 201397 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(201397,1,0,0,'',70,0,100,0,2,0,0,0,0,45,1,1,0,0,0,0,20,196475,15,0,0,0,0,0,0,'Emergency Hatch Release - On Activated - Open Secret Lab Archives door (Set Data 1 1)');
UPDATE `gameobject_template` SET `ScriptName` = 'go_azshara_secret_lab_archives' WHERE `entry` = 196475;
