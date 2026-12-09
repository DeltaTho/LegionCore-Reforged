-- Azshara, Raptor Raptor Rocket (14422): the opened cages give baby raptors that ride the player to the rocket, where
-- they fly off and credit; Nine leaves on the rocket at the hand-in. Data half of the event; the scripts are in
-- zone_azshara.cpp in the same commit.
-- Legion today: nothing answers the cage's cue (68796 -> 68801 has no handler, 36509 has no AI, the cage no script),
-- so the quest cannot be done; the Velocistar has no spawn.

-- 1. Script bindings (Legion had none of these; no SmartAI rows exist for 196486 or 36509, nothing is removed).
UPDATE `gameobject_template` SET `ScriptName` = 'go_azshara_specimen_cage' WHERE `entry` = 196486;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_experimental_raptor' WHERE `entry` = 36509;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_nines_baby_raptor' WHERE `entry` = 36984;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_velocistar' WHERE `entry` = 36527;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_subject_nine' WHERE `entry` = 36500;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (69704,68823,68836);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69704,'spell_azshara_babysitting_raptors'),
(68823,'spell_azshara_cue_from_player_to_raptors'),
(68836,'spell_azshara_cancel_player_vehicle_aura');

-- 2. Implicit targets (7.3.5 DB2 as 5.4.8). 68801 Raptor Cage: Cue from Player (dummy, 10 yd, one target): caged
--    Experimental Raptors only. 69704 Babysitting Raptors effect 1 summons the baby at TARGET_DEST_NEARBY_ENTRY: an
--    Experimental Raptor (without a condition Legion fails such a spell with BAD_IMPLICIT_TARGETS).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (68801,69704);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68801,0,0,31,0,3,36509,0,0,0,'','Raptor Cage: Cue from Player - Experimental Raptor only'),
(13,2,69704,0,0,31,0,3,36509,0,0,0,'','Babysitting Raptors - baby appears at an Experimental Raptor');

-- 3. Line of sight (MoP, found by its smoke test): the raptor casts 69707 Unleash the Raptor from inside its
--    Specimen Cage (display 676, a closed collision box) and 69704 puts the baby on the raptor's spot inside it.
--    Neither has SPELL_ATTR2_CAN_TARGET_NOT_IN_LOS in 7.3.5 (SpellMisc Attributes_2 = 0 for both; the rest of the
--    chain has 0x4). Flags 64 = SPELL_DISABLE_LOS: only the line-of-sight test is skipped (Spell.cpp:7038, 7060).
DELETE FROM `disables` WHERE `sourceType` = 0 AND `entry` IN (69707,69704);
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES
(0,69707,64,'','','Ignore LOS - Unleash the Raptor (14422): cast from inside a Specimen Cage'),
(0,69704,64,'','','Ignore LOS - Babysitting Raptors (14422): the baby appears inside a Specimen Cage');

-- 4. Nine's lines (BroadcastText 36487, 36489, 36490; wiki notes; Wowhead 2010-11-23 reply, 2012-03-01).
DELETE FROM `creature_text` WHERE `CreatureID` = 36500;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36500,0,0,'My sweet, adorable progeny!',12,0,100,0,0,0,36487,0,0,0,'Subject Nine - a player carrying baby raptors comes near'),
(36500,1,0,'Farewell, Azeroth. I leave behind a world steeped in filth and wracked by cataclysm.',12,0,100,0,0,0,36489,0,0,0,'Subject Nine - Raptor Raptor Rocket rewarded'),
(36500,2,0,'Let''s light this candle!',12,0,100,0,0,0,36490,0,0,0,'Subject Nine - at the rocket');

-- 5. The Velocistar 36527, the rocket beside Nine (Wowhead: turn-in "at the big red rocket", 42,76): Legion has the
--    template (STUNNED, template aura 31539 Self Stun Forever, which stays: one parked spawn) and no spawn. Position
--    from MoP's parked spawn (consistency ruling 1); neither TDB spawns it or Nine. Speeds as both TDBs (Legion's 1/1
--    is the UWOW base value). The Flight row is for the launch: Creature::UpdateMovementFlags undoes scripted flight
--    on a creature without one (parked on the ground it changes nothing).
UPDATE `creature_template` SET `speed_walk` = 2.8, `speed_run` = 2 WHERE `entry` = 36527;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 36527;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES
(36527,1,0,1,0,0,NULL);
DELETE FROM `creature` WHERE `guid` = 147004001;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`) VALUES
(147004001,36527,1,16,4829,1,1,'',0,0,2595.4,-5704.25,111.057,5.41,300,0,0,1,0,0,0,0,0,0);
