-- Western Plaguelands: Thurman Grant waits at the Writhing Haunt from The Writhing Haunt (27172) on (This Is Our Army 27173, Combat
-- Training 27174) and stands at Chillwind Camp only until then; Lindsay Ravensun stands at the Charred Outpost only for
-- Strange New Faces, When Death is Not Enough and Combat Training.
-- Before (Legion):
--  * Thurman 45165 had one spawn, at Chillwind Camp (955.5, -1419.6), next to Commander Ashlam Valorfist. The Writhing Haunt ("Bring
--    the Battered Weapons and Armor to Thurman Grant at the Writhing Haunt", across the river) was handed in on the spot, and This
--    Is Our Army / Combat Training were offered there; their sniffed turn-in areas (quest_poi 27172 / 27174, VerifiedBuild 23877)
--    lie at the Writhing Haunt (1524, -1917 / -1914).
--  * Lindsay 44466 stood both in Andorhal (137912) and at the Charred Outpost (369015) for everyone, both offering 26937/26938.
-- Sourced: the quest texts and 7.x turn-in areas above; MoP keeps a Thurman at the Writhing Haunt (its spawn 317148, an LoA import:
-- TDB 4.4.2 and 12.1.0 spawn only the Chillwind one, the sniffs never caught the phased one); Phase DB2 7.3.5 ids 183, 184, 188
-- ("Quest Zone-Specific", flags 0), MoP's ids for the same three states.
-- Ours (scope A's zone stage model, R\dossiers\A-andorhal-first.md section 0: phasemask 0, one Phase id per state, flags 16,
-- spawns by creature.PhaseId): the Writhing Haunt spawn on the MoP spot (1512.75, -1898.19, 59.76, 21 yd from the turn-in point);
--   183 Thurman at Chillwind: The Writhing Haunt never taken, or A Mighty Hunger in the log;
--   184 Thurman at the Writhing Haunt: The Writhing Haunt taken (or done) and The Battle Resumes! (A) 27197 never taken, or 27173 /
--       27174 in the log, or Alas, Andorhal 27206 rewarded. The 27197 end and the 27206 return come from scope B (its
--       2026_11_20_28, moved here so entry 33 has one owner; this file deletes and rewrites all conditions of 32-34): from 27197 on
--       Thurman stands at B's second Alliance camp in Andorhal (phase 179, 2026_11_20_27), and after 27206 he is back at the Writhing
--       Haunt, where he still offers The Menders' Stead 27233. Needs B's 2026_11_20_27 (the Andorhal Thurman) in the same build.
--   188 Lindsay at the Charred Outpost: Strange New Faces taken (or later) and Combat Training (H) not rewarded (A's key).
-- "In the log" is QUESTTAKEN 9 (incomplete only in Legion) or QUEST_COMPLETE 28.
-- Landing: entry 34 (188) lands in the same build as scope A's 2026_11_20_02 (Lindsay 170 in Andorhal, entry 12); scope B adds
-- the Andorhal Thurman (MoP 179, its entry 24, 2026_11_20_27). Before A's 2026_11_20_02 the Andorhal Lindsay 137912 is unphased,
-- so every state has a Lindsay; with B's 179, every state has a Thurman (183, then 184, then 179 during the second battle, then 184).
-- Legion rows changed: creature 137584 (the Chillwind Thurman) PhaseId '' -> '183', creature 369015 (the outpost Lindsay) PhaseId
-- '' -> '188'. New: creature 146962821.
DELETE FROM `phase_definitions` WHERE `zoneId`=28 AND `entry` IN (32,33,34);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(28,32,0,'183',0,0,0,16,'Thurman Grant at Chillwind Camp (until The Writhing Haunt)'),
(28,33,0,'184',0,0,0,16,'Thurman Grant at the Writhing Haunt (from The Writhing Haunt, not during the second battle)'),
(28,34,0,'188',0,0,0,16,'Lindsay Ravensun at the Charred Outpost (Strange New Faces until Combat Training)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=28 AND `SourceEntry` IN (32,33,34);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,28,32,0,0,14,0,27172,0,0,0,0,'','Thurman at Chillwind: The Writhing Haunt not taken'),
(23,28,32,0,1,9,0,27167,0,0,0,0,'','Thurman at Chillwind: A Mighty Hunger in progress'),
(23,28,32,0,2,28,0,27167,0,0,0,0,'','Thurman at Chillwind: A Mighty Hunger complete'),
(23,28,33,0,0,14,0,27172,0,0,1,0,'','Thurman at the Writhing Haunt: The Writhing Haunt taken'),
(23,28,33,0,0,14,0,27197,0,0,0,0,'','Thurman at the Writhing Haunt: The Battle Resumes! (A) not taken'),
(23,28,33,0,1,9,0,27173,0,0,0,0,'','Thurman at the Writhing Haunt: This Is Our Army in progress'),
(23,28,33,0,2,28,0,27173,0,0,0,0,'','Thurman at the Writhing Haunt: This Is Our Army complete'),
(23,28,33,0,3,9,0,27174,0,0,0,0,'','Thurman at the Writhing Haunt: Combat Training (A) in progress'),
(23,28,33,0,4,28,0,27174,0,0,0,0,'','Thurman at the Writhing Haunt: Combat Training (A) complete'),
(23,28,33,0,5,8,0,27206,0,0,0,0,'','Thurman at the Writhing Haunt: back after Alas, Andorhal'),
(23,28,34,0,0,14,0,26979,0,0,1,0,'','Lindsay at the Charred Outpost: Strange New Faces taken'),
(23,28,34,0,0,8,0,26938,0,0,1,0,'','Lindsay at the Charred Outpost: Combat Training (H) not rewarded');
UPDATE `creature` SET `PhaseId`='183' WHERE `guid`=137584 AND `id`=45165;
UPDATE `creature` SET `PhaseId`='188' WHERE `guid`=369015 AND `id`=44466;
DELETE FROM `creature` WHERE `guid`=146962821;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(146962821,45165,0,28,202,1,1,'184',0,0,1512.75,-1898.19,59.763,1.759,120,0,0,1,0,0);
