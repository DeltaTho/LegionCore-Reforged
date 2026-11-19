-- Acherus: The Ebon Hold (area 4281): the Scourge attack a death knight sees from Taking Back Acherus 13165 until Where Kings
-- Walk 13188 / Warchief's Blessing 13189 is rewarded, and the normal hold.
-- Legion's mechanism (verified): spell_area 58354 Chapter V (area 4281, 13165 status 74 .. 13188/13189 status 11) puts aura
-- 261 misc 256 / phase 177 on the death knight: his server mask becomes 256 alone (phase_definitions zone 139 masks are all
-- 0), so he sees the mask-256 attack and none of the mask-1 hold. Legion already has the attack whole and the normal hold clean
-- (no attack knights in mask 1, no mask-384 doubles, one teleporter pair per state, the hold's Spirit Healer). What is left:
-- 1. Koltira and Thassarian of the attack are the Light's Hope battle's entries 29199 / 29200 (spawns 154511 / 154512, mask
--    256, kneeling, no weapons: equipment_id 0). Sourced: TDB 4.4.2 and 12.1.0 put 31088 / 31089 on these spots (1.2 yd) in
--    phase 177 with equipment 1; AzerothCore the same; MoP 2758e123 step 3. Legion rows overwritten: creature 154511 / 154512
--    id 29199 -> 31088, 29200 -> 31089, equipment_id 0 -> 1 (positions, mask, 30 s respawn kept).
UPDATE `creature` SET `id`=31088, `equipment_id`=1 WHERE `guid`=154511 AND `id` IN (29199,31088);
UPDATE `creature` SET `id`=31089, `equipment_id`=1 WHERE `guid`=154512 AND `id` IN (29200,31089);
-- 2. The six Scourge Necromancers 31096 of the attack are missing (Legion has no spawn of 31096 anywhere). Sourced: both TDBs,
--    phase 177, these six spots, 300 s; AzerothCore five of them in its attack mask; MoP 2758e123 step 4. They count for 13166
--    (KillCredit1 31100, Legion's creature_template_wdb) and fight with the TDB's rows below (Legion's 31096 is SmartAI with
--    no rows). Insert-only.
DELETE FROM `creature` WHERE `guid` BETWEEN 146965800 AND 146965805;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(146965800,31096,0,139,4281,1,256,'',0,0,2494.64,-5557.88,420.727,4.11898,300,0,0,0,0,0),
(146965801,31096,0,139,4281,1,256,'',0,0,2505.21,-5575.11,420.727,3.26377,300,0,0,0,0,0),
(146965802,31096,0,139,4281,1,256,'',0,0,2478.43,-5638.82,420.727,1.8326,300,0,0,0,0,0),
(146965803,31096,0,139,4281,1,256,'',0,0,2441.48,-5548.26,420.727,4.72984,300,0,0,0,0,0),
(146965804,31096,0,139,4281,1,256,'',0,0,2495.76,-5628.14,420.644,2.62007,300,0,0,0,0,0),
(146965805,31096,0,139,4281,1,256,'',0,0,2425.18,-5559.38,420.727,5.65487,300,0,0,0,0,0);
-- 3. The attack's SmartAI. 31096 (no rows today) gets the TDB's four rows. 31095 Val'kyr row 0 and 31098 Abomination rows 0-1
--    are replaced: 31095 row 0 casts Touch of the Val'kyr with target NONE on an in-combat timer (no invoker: never casts);
--    31098 row 0 Scourge Hook repeats every update while a target is 8-40 yd away (TDB: once per fight, flag 1) and row 1 Cleave
--    has NOT_REPEATABLE (UWOW's conversion; TDB repeats it every 7-9 s). Sourced: TDB 12.1.0 = 4.4.2 rows; Cleave 15496 is a
--    single-target enemy spell (implicit target 6), so its TDB target SELF becomes the victim (port-traps 5: a self-targeted
--    enemy spell hits the caster in Legion). Legion rows replaced: smart_scripts 31095 id 0, 31098 ids 0-1 (reasons above).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (31095,31096,31098) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=31095 AND `id`=0) OR (`entryorguid`=31096 AND `id` BETWEEN 0 AND 3) OR (`entryorguid`=31098 AND `id` IN (0,1)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(31095,0,0,0,'',0,0,100,0,5000,7000,7000,9000,0,11,57547,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Val''kyr Battle-maiden - In Combat - Cast ''Touch of the Val''kyr'''),
(31096,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,20298,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Necromancer - In Combat - Cast ''Shadow Bolt'''),
(31096,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Scourge Necromancer - Between 0-15% Health - Flee For Assist (No Repeat)'),
(31096,0,2,0,'',0,0,100,0,7000,8000,20000,25000,0,11,51337,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Necromancer - In Combat - Cast ''Shadowflame'''),
(31096,0,3,0,'',0,0,100,0,4000,4000,12000,16000,0,11,51338,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Necromancer - In Combat - Cast ''Shadowflame'''),
(31098,0,0,0,'',9,0,100,1,8,40,0,0,0,11,50335,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Terrifying Abomination - Within 8-40 Range - Cast ''Scourge Hook'' (No Repeat)'),
(31098,0,1,0,'',9,0,100,0,0,5,7000,9000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Terrifying Abomination - Within 0-5 Range - Cast ''Cleave''');
-- 4. The attack's Knights of the Ebon Blade cannot be attacked by the death knight (IMMUNE_TO_PC beside IMMUNE_TO_NPC: a
--    backdrop). Legion: template 31094 unit_flags 33280 (0x8200). Sourced: both TDBs' template 768 (0x300); MoP 2758e123 step 6.
--    31094 is spawned only in Acherus (23, mask 256). Legion row overwritten: creature_template 31094 unit_flags 33280 -> 33536.
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|256 WHERE `entry`=31094;
-- 5. The hold's Highlord's Nemesis Trainer 54344 (Legion's 7.x spawn 128053; TDBs and MoP keep the WotLK 32547 there instead)
--    has no script: it fights back and dies like a mob. Ours: npc_training_dummy (npcs_special.cpp, entry-agnostic: passive,
--    no damage, credit for the class spells), as 32547 and 66 other dummies have it. 54344 is spawned only here.
--    Legion row overwritten: creature_template 54344 ScriptName '' -> 'npc_training_dummy'.
UPDATE `creature_template` SET `ScriptName`='npc_training_dummy' WHERE `entry`=54344 AND `ScriptName`='';
-- 6. The fourth runeforge (spell focus 190557, focus 1552 of the rune spells, e.g. 53343 in 7.3.5's
--    SpellCastingRequirements) at 2411.87 -5626.11 is missing; Legion has the other three. Sourced: both TDBs (phases 169 and
--    175), AzerothCore (mask 1); MoP 2758e123 step 8. Insert-only.
DELETE FROM `gameobject` WHERE `guid`=25944400;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`AiID`,`state`,`isActive`,`personal_size`) VALUES
(25944400,190557,0,139,4281,1,1,'',2411.87,-5626.11,420.644,0.296705,0,0,0.147809,0.989016,120,0,0,1,0,0);
-- 7. A death knight who dies in the attack (mask 256) sees no Spirit Healer: the hold's one (145932) is mask 1. Ours: mask 257
--    (both states), as MoP's 2758e123 step 8; the TDBs put it in phase 169 only (they phase by id, where Legion's mask
--    replaces). Legion row overwritten: creature 145932 phaseMask 1 -> 257.
UPDATE `creature` SET `phaseMask`=257 WHERE `guid`=145932 AND `id`=6491;
