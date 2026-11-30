-- Mulgore, The Restless Earth (14491): the Agitated Earth Spirits are neutral until drummed, walk up to the drummer and
-- either calm down (green, gone, +1) or are displeased and attack. Needs npc_agitated_earth_spirit (zone_mulgore.cpp) in the
-- same landing: without it the spirits have no script.
-- Sourced: faction 190 (neutral) on 36845 in TDB 12.1.0, 4.4.2 and MoP (Legion 14 = red, aggressive: every spirit attacked
-- whoever walked past); boss emote "The spirit is displeased and attacks!" (broadcast text 36715, MoP creature_text);
-- Wowhead 2011-11-17 jtbalogh (it comes to you and stops), 2013-08-20 Veradas (calm: turns green and disappears;
-- displeased: chases, then turns green and disappears), 2011-10-13 Darnag (an attacked spirit gives no credit).
-- Rock Barrage 81305 as both TDBs (4.5-5.5 s, then 18.5-21.5 s), cast by the script.
-- Spawns: TDB 12.1.0 (= 4.4.2) has 34 distinct spirit spots, all idle; Legion has 12, every one on a TDB spot (6 wander
-- 7 yd, kept). Added: the 22 spots with no Legion spirit within 6 yd (idle, respawn 120 as the TDB).
-- Removes Legion: smart_scripts 36845/0 ids 0-4 (spell hit 69453 -> credit 36872 at once on every drum + face + despawn
-- 3.5 s; Rock Barrage on aggro and every 6.8-9.8 s): replaced by the script, which keeps the credit but adds the walk-up,
-- the displeased branch and the TDB Rock Barrage timers.
-- Overwrites Legion: creature_template 36845 faction 14 -> 190, AIName SmartAI -> '', ScriptName '' ->
-- npc_agitated_earth_spirit.
-- Removes Legion: spirit 94187 (-1979.98,380.51,186.22; = TDB 12.1 294271) stands on the mesa top south-west of the digsite,
-- some 50 yd above the floor (z 134-135; the ground drops 186 -> 135 within 13 yd towards the dig): a spirit that must walk
-- up to its drummer can't come down the cliff, so a drum on it gives nothing (before this file it credited at once). The
-- floor below already has Legion's 94201 (-1975.7,413.4) and the TDB spots added here; no addon, pool, event, formation or
-- guid SmartAI rows on it. Ours.
UPDATE `creature_template` SET `faction`=190, `AIName`='', `ScriptName`='npc_agitated_earth_spirit' WHERE `entry`=36845;
DELETE FROM `smart_scripts` WHERE `entryorguid`=36845 AND `source_type`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=36845 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36845,0,0,'The spirit is displeased and attacks!',41,0,100,0,0,0,36715,0,0,0,'Agitated Earth Spirit - displeased');
DELETE FROM `creature` WHERE `guid`=94187 AND `id`=36845;
DELETE FROM `creature` WHERE `guid` BETWEEN 146990600 AND 146990621;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`dynamicflags`) VALUES
(146990600,36845,1,215,404,1,1,'',0,0,-1955.76,431.465,134.183,3.90212,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294232
(146990601,36845,1,215,404,1,1,'',0,0,-1988.8,427.852,133.75,0.435981,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294233
(146990602,36845,1,215,404,1,1,'',0,0,-1967.93,448.965,133.731,0.296905,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294234
(146990603,36845,1,215,404,1,1,'',0,0,-1952.14,452.077,133.715,5.4647,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294236
(146990604,36845,1,215,404,1,1,'',0,0,-1997.28,436.845,134.019,3.82415,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294237
(146990605,36845,1,215,404,1,1,'',0,0,-1915.64,448.711,134.495,5.88643,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294238
(146990606,36845,1,215,404,1,1,'',0,0,-1996.47,420.522,133.604,0.863834,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294245
(146990607,36845,1,215,404,1,1,'',0,0,-1926.02,426.082,133.715,0.589164,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294253
(146990608,36845,1,215,404,1,1,'',0,0,-1906.69,427.092,134.745,0.0110421,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294254
(146990609,36845,1,215,404,1,1,'',0,0,-1948.97,428.751,133.903,3.51403,120,0,0,1,0,0,0,0,0), -- TDB 12.1 294255
(146990610,36845,1,215,404,1,1,'',0,0,-1946.22,453.359,133.715,4.52005,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366199
(146990611,36845,1,215,404,1,1,'',0,0,-1924.12,444.791,133.715,6.08198,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366201
(146990612,36845,1,215,404,1,1,'',0,0,-1993.3,439.554,133.715,4.93002,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366202
(146990613,36845,1,215,404,1,1,'',0,0,-1971.27,453.882,133.715,5.50202,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366207
(146990614,36845,1,215,404,1,1,'',0,0,-1965.1,449.392,134.128,6.22201,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366208
(146990615,36845,1,215,404,1,1,'',0,0,-1929.02,410.665,133.872,2.0186,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366217
(146990616,36845,1,215,404,1,1,'',0,0,-1934.02,427.029,133.715,6.10519,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366218
(146990617,36845,1,215,404,1,1,'',0,0,-1930.63,435.761,133.715,3.45489,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366220
(146990618,36845,1,215,404,1,1,'',0,0,-1911.79,422.422,133.715,4.56067,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366221
(146990619,36845,1,215,404,1,1,'',0,0,-1931.68,422.543,133.715,3.30132,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366226
(146990620,36845,1,215,404,1,1,'',0,0,-1943.47,412.306,134.665,3.49966,120,0,0,1,0,0,0,0,0), -- TDB 12.1 366231
(146990621,36845,1,215,404,1,1,'',0,0,-1957.52,408.744,134.534,2.84192,120,0,0,1,0,0,0,0,0); -- TDB 12.1 366233
