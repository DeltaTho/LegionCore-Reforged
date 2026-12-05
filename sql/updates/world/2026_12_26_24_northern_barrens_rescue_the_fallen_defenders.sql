-- Northern Barrens / Ashenvale border: Rescue the Fallen! (13613) - the Wounded Mor'shan Defenders kneel, stand when healed and
-- run back toward the ramparts.
-- Legion before: the template addon put every defender in stand state 7 (UNIT_STAND_STATE_DEAD: lying as if dead); the salve
-- removed bytes mask 7, he said his line and vanished 3 s later where he lay; the three defenders kneeling beside Dinah as
-- props took the salve too; the Wounded Waypoint Bunnies 33267 in the field showed their visible model at random.
-- Now: the defenders kneel (both TDBs: template addon StandState 8); the salve (still once per defender: event flag
-- NOT_REPEATABLE, Legion's) credits, he stands (bytes mask 8 removed), says one of Legion's four lines, runs to the nearest
-- Wounded Waypoint Bunny and is gone after 8 s; the three beside Dinah stay props (no credit within 15 yd of Dinah 33263); the
-- bunnies use their invisible model 19595.
-- Removed / overwritten Legion rows (reason):
--   creature_template_addon 33266 bytes1 7 -> 8 (kneel, both TDBs).
--   smart_scripts (33266,0,2) REMOVE_UNIT_FIELD_BYTES_1 7 -> 8 (the stand state it removes is now 8);
--   (33266,0,3) FORCE_DESPAWN 3000 -> SET_RUN 1 linked to the new rows 4 (MOVE_TO_POS at the closest 33267 within 200 yd) and
--   5 (FORCE_DESPAWN 8000).
--   creature 86347 86352 86404 86405 86411 86412 86414 86417 (33267) modelid 0 -> 19595 (lint L11: ChooseDisplayId picked
--   16480, the visible one, at random).
-- Kept: rows 0-1 (credit to the salve's caster, Legion's four texts BT 33419 / 73018 / 143151 / 33422), condition 13/1/62644
-- (only 33266 is hit), all 16 defender spawns.
-- Sourced: kneeling (both TDBs); the field defenders as the quest's targets (quest text "still in the field of battle";
-- comment 2011-10-31 "the true quest NPCs are OUTSIDE of the barrier"); the invisible bunny model (lint L11).
-- Ours (as MoP 292f3aa6): the run to the nearest Wounded Waypoint Bunny ("return to the ramparts for treatment"), the 8 s life,
-- Dinah's three as props.

UPDATE `creature_template_addon` SET `bytes1`=8 WHERE `entry`=33266;

UPDATE `smart_scripts` SET `action_param1`=8 WHERE `entryorguid`=33266 AND `source_type`=0 AND `id`=2 AND `action_type`=91;
UPDATE `smart_scripts` SET `link`=4, `action_type`=59, `action_param1`=1, `comment`='Wounded Mor''shan Defender - Linked - Set Run'
WHERE `entryorguid`=33266 AND `source_type`=0 AND `id`=3;

DELETE FROM `smart_scripts` WHERE `entryorguid`=33266 AND `source_type`=0 AND `id` IN (4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33266,0,4,5,'',61,0,100,1,0,0,0,0,0,69,1,0,0,0,0,0,19,33267,200,0,0,0,0,0,0,'Wounded Mor''shan Defender - Linked - Move To Closest Wounded Waypoint Bunny'),
(33266,0,5,0,'',61,0,100,1,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - Linked - Despawn In 8 s');

-- The three kneeling beside Dinah are props: the salve event (id 0 -> SourceGroup 1) needs no Dinah 33263 within 15 yd of
-- the defender (NEAR_CREATURE 29 on ConditionTarget 1 = the defender, negated)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=33266 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,33266,0,0,29,1,33263,15,0,1,0,'','Wounded Mor''shan Defender - the three beside Dinah are props, no salve credit');

UPDATE `creature` SET `modelid`=19595 WHERE `id`=33267 AND `guid` IN (86347,86352,86404,86405,86411,86412,86414,86417);
