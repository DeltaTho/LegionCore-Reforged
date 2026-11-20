-- Searing Gorge: Kill 'em With Sleep Deprivation 28057 / Look at the Size of It! 28058 - pillows come back quickly, and taking
-- one wakes the bunk hall: two gangs of Sleepy Dark Iron Workers, then Chambermaid Pillaclencher with her Ornate Pillow.
--
-- Legion before this file: 16 Dark Iron Pillows 179828 at 300 s for 16 needed (a group of three needed 48 loots; the same 16
-- spots as MoP before its fix); ten Sleepy Dark Iron Workers 14635 (178870-178879) wandering in the bunk hall at all times;
-- Chambermaid Pillaclencher 14636 (179072) always there; two Ornate Pillows 179832 always there (56244 by her, 55619 in the
-- far bunk room), free for anyone at any time. The pillow's lootedEvent 8540 has no event_scripts row and nothing runs the
-- event.
--
-- What the player sees now: 28 pillows that respawn in 30 s; no sleepy gang or Chambermaid until a pillow is taken. 5 minutes
-- after the first pillow a gang appears in the bunk hall ("Our pillas! Someone has stolen our pillas!") and paces the hall,
-- attacking whoever it meets; 5 minutes later a second gang ("We'll not let this act of madness go unpunished!"); 5 minutes
-- later the Chambermaid in the curved hall ("Thieves! Scallywags! ..."), who stays 10 minutes out of combat. When she dies her
-- Ornate Pillow lies at her body for 5 minutes, and every player who has not taken Look at the Size of It! and does not hold
-- the starter gets Chambermaid Pillaclencher's Pillow 62933 by clicking it (no loot window).
-- Sourced: the 12 TDB 4.4.2 pillow spots (TDB 225650-225673) and 30 s, the trigger and the 5/10/15 minute timeline, the yells
-- (BroadcastText 9799 / 9800 / 9810), "about 12" workers who pace the hall, the multi-use pillow at her body (Wowhead 28057
-- 2011-12-30 [+2], 2010-12-27 [+62], 2009-12-24 [+14], 2011-03-18 [+15]; 28058 2011-02-27 [+4]); her abilities Pillow Fight
-- 23416 / Smother 23417 (Legion's creature_template_spell has 23417). Ours: the generator object, counts, timings, the gate.
-- The C++ (zone_searing_gorge_cauldron.cpp, event brief in the dossier): go_searing_gorge_dark_iron_pillow (179828),
-- go_searing_gorge_pillow_event_generator (179829), npc_searing_gorge_sleepy_worker (14635), go_searing_gorge_ornate_pillow
-- (179832: hands out 62933 and returns true from GossipHello, so no loot window: Legion's SmartGameObjectAI::GossipHello always
-- returns false, MoP's SEND_GOSSIP_MENU trick does not stop the loot in Legion).
-- Legion rows removed or overwritten (each named): gameobject spawntimesecs 300 -> 30 on the 16 pillows (56159 56161 56162
-- 56205 56206 56208 56209 56217 56218 56235 56236 56238 56239 56240 56245 56246); creature 178870-178879 (static sleepy gang:
-- neither TDB spawns 14635, the sources make them the event's summons) and 179072 (static Chambermaid: the event's last stage);
-- gameobject 55619 and 56244 (static Ornate Pillows: summoned at her body); gameobject_template ScriptName '' on 179828 /
-- 179829 / 179832; creature_template 14635 ScriptName '' -> the script, 14636 AIName '' -> SmartAI (her two spells become rows,
-- SmartAI ignores creature_template_spell). Kept: Legion's creature_text 14635 group 0 (9800, the second gang's yell); group 1
-- (9799) is added. The 179832 loot rows stay (the script never opens the loot).
-- Idempotent: DELETE + INSERT of own keys, absolute UPDATEs.

-- Pillows: the 12 TDB spots Legion lacks, and 30 s on all
UPDATE `gameobject` SET `spawntimesecs` = 30 WHERE `id` = 179828;
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25945000 AND 25945012;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25945000,179828,0,51,1443,1,1,'',-6569.39,-1335.83,210.199,2.33874,0,0,0.920505,0.390732,30,100,1),
(25945001,179828,0,51,1443,1,1,'',-6527.64,-1340.23,212.095,1.83259,0,0,0.793352,0.608764,30,100,1),
(25945002,179828,0,51,1443,1,1,'',-6518.91,-1364.86,210.541,5.65487,0,0,0.309015,-0.951057,30,100,1),
(25945003,179828,0,51,1443,1,1,'',-6572.96,-1327.58,212.095,3.56047,0,0,0.978148,-0.207911,30,100,1),
(25945004,179828,0,51,1443,1,1,'',-6570.39,-1332.69,212.095,5.37562,0,0,0.438369,-0.898795,30,100,1),
(25945005,179828,0,51,1443,1,1,'',-6554.68,-1351.74,212.682,2.14675,0,0,0.878816,0.477161,30,100,1),
(25945006,179828,0,51,1443,1,1,'',-6562.07,-1344.44,212.619,1.25664,0,0,0.587786,0.809016,30,100,1),
(25945007,179828,0,51,1443,1,1,'',-6554.33,-1313.80,210.260,5.28835,0,0,0.477158,-0.878818,30,100,1),
(25945008,179828,0,51,1443,1,1,'',-6551.14,-1354.85,210.421,4.36332,0,0,0.819153,-0.573575,30,100,1),
(25945009,179828,0,51,1443,1,1,'',-6531.65,-1337.63,210.180,4.39823,0,0,0.809017,-0.587785,30,100,1),
(25945010,179828,0,51,1443,1,1,'',-6508.78,-1365.26,212.859,0.645772,0,0,0.317305,0.948324,30,100,1),
(25945011,179828,0,51,1443,1,1,'',-6528.76,-1363.60,212.657,2.61799,0,0,0.965925,0.258821,30,100,1),
-- the event's generator (Dark Iron Pillow Event Generator, displayId 0), one spawn in the middle of the bunk hall (ours)
(25945012,179829,0,51,1443,1,1,'',-6541.0,-1348.0,208.9,0,0,0,0,1,0,100,1);

UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_searing_gorge_dark_iron_pillow' WHERE `entry` = 179828;
UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_searing_gorge_pillow_event_generator' WHERE `entry` = 179829;
UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_searing_gorge_ornate_pillow' WHERE `entry` = 179832;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_searing_gorge_sleepy_worker' WHERE `entry` = 14635;

-- the first gang's yell (Legion's group 0, 9800, is the second gang's and stays)
DELETE FROM `creature_text` WHERE `CreatureID` = 14635 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(14635,1,0,'Our pillas! Someone has stolen our pillas!',14,0,100,0,0,0,9799,0,0,0,'Sleepy Dark Iron Worker - first gang');

-- the static event actors go
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 178870 AND 178879 OR `guid` = 179072;
DELETE FROM `creature` WHERE `id` = 14635 AND `guid` BETWEEN 178870 AND 178879;
DELETE FROM `creature` WHERE `id` = 14636 AND `guid` = 179072;
DELETE FROM `gameobject` WHERE `id` = 179832 AND `guid` IN (55619,56244);

-- the Chambermaid: her two spells, and the Ornate Pillow at her body for 5 minutes (not owned by her: SUMMON_GO with a
-- despawn time gives an unowned object, Object.cpp ~3084, so it outlives her corpse)
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 14636;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14636 AND `source_type` = 0 AND `id` BETWEEN 0 AND 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14636,0,0,0,'',4,0,100,1,0,0,0,0,0,11,23416,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Chambermaid Pillaclencher - On Aggro - Cast Pillow Fight (No Repeat)'),
(14636,0,1,0,'',0,0,100,0,4000,4500,14000,16500,0,11,23417,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Chambermaid Pillaclencher - In Combat - Cast Smother'),
(14636,0,2,0,'',6,0,100,0,0,0,0,0,0,50,179832,300,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chambermaid Pillaclencher - On Death - Summon Ornate Pillow (5 min, not owned)');
