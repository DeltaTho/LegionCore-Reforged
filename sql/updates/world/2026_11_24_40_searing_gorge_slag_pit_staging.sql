-- Searing Gorge: the Thorium Brotherhood leaders move into the Slag Pit for the Cauldron chain, and Taskmaster Scrange can be
-- seen again.
--
-- Legion before this file: Scrange 14626 carried Generic Quest Invisibility 4 (82343, type 12) on his template and nothing in
-- zone 51 let a player see it, so the ender of Kill 'em With Sleep Deprivation 28057 and giver of Twisted Twilight Ties 28060
-- (and of 27977 / 27982, ender of 7728 / 7729) was invisible to everyone: the chain stopped at 28057. Nobody stood in the
-- Slag Pit: every Cauldron hand-in and pick-up was at Thorium Point or at the Iron Summit (Rendan), and 28054-28056 and 28061
-- were offered before their story.
--
-- What the player sees now: on accepting Operation: Stir the Cauldron 28052, Oilfist, Hansel and Evonice vanish from Thorium
-- Point and Rendan from the Iron Summit (Scrange stays at Thorium Point, walking his beat); in the Slag Pit Rendan waits at the
-- entrance, Scrange and Hansel stand on Maltorius' balcony, Evonice with three lookouts on the landing above Obsidion's room,
-- Oilfist with four lookouts by the flamewraiths. Abandoning 28052 brings the Thorium Point set back; handing in From Whence He
-- Came 28062 swaps them back for good. Slavery is Bad / Sweet, Horrible Freedom / Rise, Obsidion come only after 28052, Minions
-- of Calcinder only after 28060.
--
-- Sourced: 82343 on the five leaders and Scrange's aura-less spawn addon and 10-node beat (both TDBs, TDB 359697 / path
-- 28775760); the detections 88516 (type 12) / 88514 (type 9, the one Maltorius 14621 and Arkkus 47460 carry in Legion's own
-- template addons) and 60921 (type 9) [7.3.5 DB2, area group 2804 = zone 51]; the window (Wowhead 28052 2010-12-02, 28064
-- 2014-07-09, 28054 2010-12-24); x/y from the Wowhead pins (MoP research); four lookouts with Oilfist (wiki 28060); the
-- per-place gossip texts 17267-17270 (TDB gossip_menu; npc_text rows already in Legion). Rendan starts 28054-28056 only and
-- Evonice starts 28057 only: Legion already has exactly that (no starter rows touched).
-- Ours: the spell_area windows (no TDB has them), heights and facings, three lookouts with Evonice, the gossip text conditions
-- by area (Legion's OBJECT_ENTRY condition has no spawn-guid value: the copies are told apart by AREAID on the creature),
-- PrevQuestID 28052 on 28054-28056 and 28060 on 28061.
--
-- Ships with 2026_11_24_31 (the Thorium Point leaders' template aura 82343 and their detection 88516 outside the window).
-- Legion rows overwritten (each named): creature 178303 (Scrange) MovementType 1 / spawndist 7 -> his sniffed beat; creature_template 14625 gossip_menu_id
-- 0 -> 12293 (UWOW left the menu off; its text 17268 is already in gossip_menu 12293); quest_template_addon PrevQuestID 0 on
-- 28054 / 28055 / 28056 / 28061. Nothing is deleted that this file did not insert.
-- Idempotent: DELETE + INSERT of own keys, absolute UPDATEs.

-- Scrange's Thorium Point spawn: visible (a spawn addon without the template's aura) and on his beat
DELETE FROM `creature_addon` WHERE `guid` = 178303;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(178303,1783030,0,65536,1,0,'');
UPDATE `creature` SET `position_x` = -6530.74, `position_y` = -1157.38, `position_z` = 310.341, `orientation` = 4.42393,
  `spawndist` = 0, `MovementType` = 2, `currentwaypoint` = 0 WHERE `guid` = 178303 AND `id` = 14626;
DELETE FROM `waypoint_data` WHERE `id` = 1783030;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`delay_chance`,`move_type`,`speed`,`action`,`action_chance`,`entry`,`wpguid`) VALUES
(1783030,1,-6530.74,-1157.38,310.341,0,0,0,0,0,0,100,0,0),
(1783030,2,-6525.14,-1152.18,310.716,0,0,0,0,0,0,100,0,0),
(1783030,3,-6520.41,-1145.16,311.402,0,0,0,0,0,0,100,0,0),
(1783030,4,-6517.87,-1136.6,311.201,0,0,0,0,0,0,100,0,0),
(1783030,5,-6521.16,-1127.48,310.482,0,0,0,0,0,0,100,0,0),
(1783030,6,-6527.23,-1120.95,310.645,0,0,0,0,0,0,100,0,0),
(1783030,7,-6521.16,-1127.48,310.482,0,0,0,0,0,0,100,0,0),
(1783030,8,-6517.87,-1136.6,311.201,0,0,0,0,0,0,100,0,0),
(1783030,9,-6520.41,-1145.16,311.402,0,0,0,0,0,0,100,0,0),
(1783030,10,-6525.14,-1152.18,310.716,0,0,0,0,0,0,100,0,0);

-- Slag Pit copies: Oilfist 146967400, Scrange 146967401, Hansel 146967402, Evonice 146967403, Rendan 146967404, Oilfist's
-- lookouts 146967405-146967408, Evonice's 146967409-146967411 (model and equipment from the Thorium Point / Iron Summit rows)
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 146967400 AND 146967411;
DELETE FROM `creature` WHERE `guid` BETWEEN 146967400 AND 146967411;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`)
SELECT 146967400,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6683.1,-1434.1,169.0,5.40,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178313
UNION ALL SELECT 146967401,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6611.7,-1269.0,208.74,2.11,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178303
UNION ALL SELECT 146967402,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6614.7,-1264.5,208.74,2.11,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178312
UNION ALL SELECT 146967403,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6522.4,-1295.7,200.95,0.60,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178305
UNION ALL SELECT 146967404,`id`,`map`,51,246,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6867.68,-1232.95,176.788,1.19178,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178167
UNION ALL SELECT 146967405,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6686.1,-1435.2,169.72,5.40,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306
UNION ALL SELECT 146967406,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6681.4,-1431.4,168.33,5.40,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306
UNION ALL SELECT 146967407,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6681.1,-1428.6,167.71,5.40,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306
UNION ALL SELECT 146967408,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6679.0,-1433.5,167.24,5.40,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306
UNION ALL SELECT 146967409,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6521.5,-1298.7,200.95,0.60,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306
UNION ALL SELECT 146967410,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6524.9,-1293.8,200.95,0.60,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306
UNION ALL SELECT 146967411,`id`,`map`,51,1443,`spawnMask`,`phaseMask`,'',`modelid`,`equipment_id`,-6525.3,-1297.7,200.94,0.60,300,0,0,0,0,0,0,0,0,0 FROM `creature` WHERE `guid` = 178306;
-- spawn addons: the template addon's bytes (Legion: a guid addon replaces the template addon whole), aura 60921 (type 9)
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(146967400,0,0,65536,1,0,'60921'),
(146967401,0,0,65536,1,0,'60921'),
(146967402,0,0,65536,1,0,'60921'),
(146967403,0,0,65536,1,0,'60921'),
(146967404,0,0,65536,1,0,'60921'),
(146967405,0,0,0,257,0,'60921'),
(146967406,0,0,0,257,0,'60921'),
(146967407,0,0,0,257,0,'60921'),
(146967408,0,0,0,257,0,'60921'),
(146967409,0,0,0,257,0,'60921'),
(146967410,0,0,0,257,0,'60921'),
(146967411,0,0,0,257,0,'60921');

-- The players' detection of the Slag Pit set (type 9) inside the window (28052 taken .. 28062 rewarded); the Thorium Point /
-- Iron Summit set (type 12, 88516) outside it is 2026_11_24_31. Status sets as Legion's SpellArea::IsFitToRequirements reads
-- them (the statuses the quest must be in): 74 = incomplete | complete | rewarded, 11 = none | complete | incomplete. One row
-- keyed on both quests, so SetQuestUpdate re-checks it on a change of either.
DELETE FROM `spell_area` WHERE `spell` = 88514 AND `area` = 51;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88514,51,28052,28062,0,0,0,0,2,1,74,11);

-- Each copy greets with its own text (Legion: the last matching text is shown, so the conditions exclude each other; the
-- copies are told apart by the area they stand in, ConditionTarget 1 = the creature: Thorium Point is area 1446)
UPDATE `creature_template` SET `gossip_menu_id` = 12293 WHERE `entry` = 14625;
DELETE FROM `gossip_menu` WHERE `MenuID` = 12293 AND `TextID` IN (17269,17270);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (12293,17269),(12293,17270);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` IN (12293,5966);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12293,17268,0,0,23,1,1446,0,0,0,0,'','Overseer Oilfist - welcome text at Thorium Point ...'),
(14,12293,17268,0,0,8,0,28064,0,0,1,0,'','Overseer Oilfist - ... until Welcome to the Brotherhood is rewarded'),
(14,12293,17269,0,0,23,1,1446,0,0,1,0,'','Overseer Oilfist - Slag Pit text away from Thorium Point'),
(14,12293,17270,0,0,23,1,1446,0,0,0,0,'','Overseer Oilfist - after-chain text at Thorium Point ...'),
(14,12293,17270,0,0,8,0,28064,0,0,0,0,'','Overseer Oilfist - ... once Welcome to the Brotherhood is rewarded'),
(14,5966,7120,0,0,23,1,1446,0,0,0,0,'','Taskmaster Scrange - Thorium Point text at Thorium Point'),
(14,5966,17267,0,0,23,1,1446,0,0,1,0,'','Taskmaster Scrange - Slag Pit text away from Thorium Point');

-- The Slag Pit quests in order (row 35): 28054-28056 after 28052, 28061 after 28060
UPDATE `quest_template_addon` SET `PrevQuestID` = 28052 WHERE `ID` IN (28054,28055,28056);
UPDATE `quest_template_addon` SET `PrevQuestID` = 28060 WHERE `ID` = 28061;
