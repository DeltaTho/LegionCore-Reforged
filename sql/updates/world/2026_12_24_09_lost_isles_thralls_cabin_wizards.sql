-- The Lost Isles: Alliance Wizards 36621 in Thrall's cabin and on the deck beside him (TDB 12.1: one in 172, one in 179;
-- Legion none). Masks: cabin 4 (shown with the cabin Thrall 190106, mask 6, in states 2 / 2b; at 8 he would also show in 4b,
-- 4.6 yd from the deck wizard), deck 1024 (179).
-- Per spawn, template untouched: the template (faction 16, NOT_SELECTABLE, no AIName -> AggressorAI) would aggro a player
-- who can't target it back. unit_flags 0x02008300 = the template's 0x02008000 + IMMUNE_TO_PC | IMMUNE_TO_NPC
-- (Creature::canStartAttack returns at IMMUNE_TO_NPC; IMMUNE_TO_PC blocks the player side). Addons as TDB 12.1's per-spawn
-- rows instead of Legion's template addon (stand state 7 + 54219): cabin 391020 standing, channelling Arcane Channeling
-- 54219; deck 391061 standing with Permanent Feign Death (Root) 31261 (spell_creature_permanent_feign_death), the dead captor.
DELETE FROM `creature_addon` WHERE `guid` IN (146995305, 146995306);
DELETE FROM `creature` WHERE `guid` IN (146995305, 146995306);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`,`isActive`) VALUES
(146995305,36621,648,4720,4784,1,4,'',0,1,990.57,3848.94,3.31269,0.942478,120,0,0,1,0,0,0,33588992,0,0),
(146995306,36621,648,4720,4784,1,1024,'',0,1,987.875,3845.26,3.31339,3.9968,120,0,0,1,0,0,0,33588992,0,0);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(146995305,0,0,0,1,0,'54219'),
(146995306,0,0,0,1,0,'31261');
