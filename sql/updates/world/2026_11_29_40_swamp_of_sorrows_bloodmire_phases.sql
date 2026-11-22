-- Swamp of Sorrows, the Battle of the Bloodmire and the assault on Stonard: the battle's stages shown per player by quest state.
--
-- What was wrong in Legion: every spawn of zone 8 has phaseMask 1 and the zone has no phase_definitions, so all three stages
-- stand at once for everyone: the stage-III Marshtide Invaders and Stonard Defenders stand inside the normal Stonard among
-- the level-60 Stonard Grunts (who fight the invaders and every Alliance player of the assault), the stage-II ogres,
-- warlocks, mages, knights and corpses stand for players who have not reached that stage, and the normal Stonard never
-- empties during the assault.
--
-- Sourced (MoP research S3 0.1, Wowhead notes and comments of 27795, 27843, 27845, 27849, 27851, 27854-27857, wiki The
-- Bloodmire): stage I (footmen against warriors, kodos, steeds, peons, peasants) from arrival; stage II (ogres, knights,
-- warlocks, mages, corpses "now litter the ground") while Tides of Darkness, Reinforcements Denied or Marking the Fallen is
-- held; stage III while Assault on Stonard, Cutting Supply or We're Under Attack! is held: "the Bloodmire is empty and
-- Stonard is besieged by Marshtide Invaders ... the normal NPCs of Stonard are not visible, including the flight master";
-- after the hand-in "everything reverted". Dispatch Commander Ruag stays (met upstairs in the inn during the assault, 27849
-- 2011-11-27 [+12]), as do the spirit healers, the wildlife and the whole of Marshtide Watch.
--
-- Ours (the encoding, Legion's mask model as settled for zone 46 in the Burning Steppes port): server phasemask bits, no
-- phase ids, so nothing leaks into summons (a summon copies its summoner's mask: a player's summons carry 0x1 and are seen
-- by everyone; a warlock's imp and portal carry the stage-II bit and are seen exactly by stage-II players). Each definition
-- mask carries 0x1, so no player loses the unphased world; staged spawns carry their bit alone.
-- Flags 0: PhaseMgr sends the client the flags of the last active definition with non-zero flags (PhaseMgr.cpp:384-385);
-- 16 would turn its usual 0x08 into 0x18 while these are active (as settled for zone 46 in the Burning Steppes port).
--   0x10000000  base Stonard (area 75): while no stage-III quest is in the log
--   0x80000000  stage I of the Bloodmire (area 5460): while no stage-II or stage-III quest is in the log
--   0x20000000  stage II: while a stage-II quest is in the log ("in the log" = QUESTTAKEN (incomplete) or QUEST_COMPLETE)
--   0x40000000  stage III: while a stage-III quest is in the log
-- Stage II replaces stage I (MoP's ruling Q1, after its walk of the battle, then tested by the user on MoP): stage-I and
-- stage-II creatures carry different bits and would not see each other, so an additive stage II put the ogres, knights and
-- corpses among live footmen and warriors that ignored them. 7.3.5's PhaseXPhaseGroup (526 = {169, 304}, no group holding
-- 302) was read as "additive" at first; that is an inference about which phase the stage-I fighters were in, not a source.
-- Each stage fights within itself. Stonard's guards and the stage-III pairs share no bit and never fight; the stage-I armies
-- no longer see Stonard's guards (another area, they never meet). GMs (.gm on) see everything.
-- Restore: phaseMask 1 on these spawns and the delete of definitions 8/10-13 and their conditions.

DELETE FROM `phase_definitions` WHERE `zoneId`=8 AND `entry` IN (10,11,12,13);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(8,10,268435457,'',0,0,0,0,'Swamp of Sorrows - normal Stonard (0x10000000) while no assault quest is in the log'),
(8,11,536870913,'',0,0,0,0,'Swamp of Sorrows - the Bloodmire stage II (0x20000000) while Tides of Darkness, Reinforcements Denied or Marking the Fallen is in the log'),
(8,12,1073741825,'',0,0,0,0,'Swamp of Sorrows - the Bloodmire stage III, Stonard besieged (0x40000000) while Assault on Stonard, Cutting Supply or We''re Under Attack! is in the log'),
(8,13,2147483649,'',0,0,0,0,'Swamp of Sorrows - the Bloodmire stage I (0x80000000) while no stage-II or stage-III quest is in the log');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=8 AND `SourceEntry` IN (10,11,12,13);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,8,10,0,0,9,0,27849,0,0,1,0,'','Normal Stonard - Assault on Stonard not in progress'),
(23,8,10,0,0,28,0,27849,0,0,1,0,'','Normal Stonard - Assault on Stonard not complete'),
(23,8,10,0,0,9,0,27851,0,0,1,0,'','Normal Stonard - Cutting Supply not in progress'),
(23,8,10,0,0,28,0,27851,0,0,1,0,'','Normal Stonard - Cutting Supply not complete'),
(23,8,10,0,0,9,0,27857,0,0,1,0,'','Normal Stonard - We''re Under Attack! not in progress'),
(23,8,10,0,0,28,0,27857,0,0,1,0,'','Normal Stonard - We''re Under Attack! not complete'),
(23,8,11,0,0,9,0,27795,0,0,0,0,'','Bloodmire stage II - Tides of Darkness (A) in progress'),
(23,8,11,0,1,28,0,27795,0,0,0,0,'','Bloodmire stage II - Tides of Darkness (A) complete'),
(23,8,11,0,2,9,0,27843,0,0,0,0,'','Bloodmire stage II - Reinforcements Denied (A) in progress'),
(23,8,11,0,3,28,0,27843,0,0,0,0,'','Bloodmire stage II - Reinforcements Denied (A) complete'),
(23,8,11,0,4,9,0,27845,0,0,0,0,'','Bloodmire stage II - Marking the Fallen (A) in progress'),
(23,8,11,0,5,28,0,27845,0,0,0,0,'','Bloodmire stage II - Marking the Fallen (A) complete'),
(23,8,11,0,6,9,0,27854,0,0,0,0,'','Bloodmire stage II - Tides of Darkness (H) in progress'),
(23,8,11,0,7,28,0,27854,0,0,0,0,'','Bloodmire stage II - Tides of Darkness (H) complete'),
(23,8,11,0,8,9,0,27855,0,0,0,0,'','Bloodmire stage II - Reinforcements Denied (H) in progress'),
(23,8,11,0,9,28,0,27855,0,0,0,0,'','Bloodmire stage II - Reinforcements Denied (H) complete'),
(23,8,11,0,10,9,0,27856,0,0,0,0,'','Bloodmire stage II - Marking the Fallen (H) in progress'),
(23,8,11,0,11,28,0,27856,0,0,0,0,'','Bloodmire stage II - Marking the Fallen (H) complete'),
(23,8,12,0,0,9,0,27849,0,0,0,0,'','Bloodmire stage III - Assault on Stonard in progress'),
(23,8,12,0,1,28,0,27849,0,0,0,0,'','Bloodmire stage III - Assault on Stonard complete'),
(23,8,12,0,2,9,0,27851,0,0,0,0,'','Bloodmire stage III - Cutting Supply in progress'),
(23,8,12,0,3,28,0,27851,0,0,0,0,'','Bloodmire stage III - Cutting Supply complete'),
(23,8,12,0,4,9,0,27857,0,0,0,0,'','Bloodmire stage III - We''re Under Attack! in progress'),
(23,8,12,0,5,28,0,27857,0,0,0,0,'','Bloodmire stage III - We''re Under Attack! complete'),
(23,8,13,0,0,9,0,27795,0,0,1,0,'','Bloodmire stage I - Tides of Darkness (A) not in progress'),
(23,8,13,0,0,28,0,27795,0,0,1,0,'','Bloodmire stage I - Tides of Darkness (A) not complete'),
(23,8,13,0,0,9,0,27843,0,0,1,0,'','Bloodmire stage I - Reinforcements Denied (A) not in progress'),
(23,8,13,0,0,28,0,27843,0,0,1,0,'','Bloodmire stage I - Reinforcements Denied (A) not complete'),
(23,8,13,0,0,9,0,27845,0,0,1,0,'','Bloodmire stage I - Marking the Fallen (A) not in progress'),
(23,8,13,0,0,28,0,27845,0,0,1,0,'','Bloodmire stage I - Marking the Fallen (A) not complete'),
(23,8,13,0,0,9,0,27854,0,0,1,0,'','Bloodmire stage I - Tides of Darkness (H) not in progress'),
(23,8,13,0,0,28,0,27854,0,0,1,0,'','Bloodmire stage I - Tides of Darkness (H) not complete'),
(23,8,13,0,0,9,0,27855,0,0,1,0,'','Bloodmire stage I - Reinforcements Denied (H) not in progress'),
(23,8,13,0,0,28,0,27855,0,0,1,0,'','Bloodmire stage I - Reinforcements Denied (H) not complete'),
(23,8,13,0,0,9,0,27856,0,0,1,0,'','Bloodmire stage I - Marking the Fallen (H) not in progress'),
(23,8,13,0,0,28,0,27856,0,0,1,0,'','Bloodmire stage I - Marking the Fallen (H) not complete'),
(23,8,13,0,0,9,0,27849,0,0,1,0,'','Bloodmire stage I - Assault on Stonard not in progress'),
(23,8,13,0,0,28,0,27849,0,0,1,0,'','Bloodmire stage I - Assault on Stonard not complete'),
(23,8,13,0,0,9,0,27851,0,0,1,0,'','Bloodmire stage I - Cutting Supply not in progress'),
(23,8,13,0,0,28,0,27851,0,0,1,0,'','Bloodmire stage I - Cutting Supply not complete'),
(23,8,13,0,0,9,0,27857,0,0,1,0,'','Bloodmire stage I - We''re Under Attack! not in progress'),
(23,8,13,0,0,28,0,27857,0,0,1,0,'','Bloodmire stage I - We''re Under Attack! not complete');

-- Normal Stonard (area 75): 46 spawns of these entries (guards, trainers, vendors, flight master, innkeeper, peons). Ruag
-- 7623, the spirit healers, the wildlife, the holiday NPCs and the Ore Heap Bunny are not listed and stay phaseMask 1.
UPDATE `creature` SET `phaseMask`=268435456 WHERE `map`=0 AND `zoneId`=8 AND `areaId`=75 AND `id` IN
 (864,866,980,981,982,983,984,985,986,987,988,989,1386,3622,5416,5546,5547,5591,6026,6930,8176,8177,10049,12807,17109,27705,46486,51918);
-- Stage I of the Bloodmire (area 5460): 93 spawns, the static riders of the kodos (46749) and steeds (46841) included. The
-- garrison of Marshtide Watch (area 5459) and its six-knight parade stay phaseMask 1.
UPDATE `creature` SET `phaseMask`=2147483648 WHERE `map`=0 AND `zoneId`=8 AND `areaId`=5460 AND `id` IN (46164,46166,46486,46487,46748,46749,46840,46841);
-- Stage II: ogres, warlocks, mages, the fallen (55 spawns, one mage in area 74) and the seven knights of the Bloodmire.
UPDATE `creature` SET `phaseMask`=536870912 WHERE `map`=0 AND `zoneId`=8 AND `id` IN (46765,46770,46775,46881,46882);
UPDATE `creature` SET `phaseMask`=536870912 WHERE `map`=0 AND `zoneId`=8 AND `areaId`=5460 AND `id`=46414;
-- Stage III: invaders and defenders (31 spawns) and the nine Stonard Supplies.
UPDATE `creature` SET `phaseMask`=1073741824 WHERE `map`=0 AND `zoneId`=8 AND `id` IN (46869,46870);
UPDATE `gameobject` SET `phaseMask`=1073741824 WHERE `map`=0 AND `zoneId`=8 AND `id`=206391;
