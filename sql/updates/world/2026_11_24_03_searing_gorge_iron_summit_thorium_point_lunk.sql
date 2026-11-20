-- Searing Gorge, Lunk 47429: the Iron Summit Lunk (quest-invisible through his template aura 80852, which Legion already has, but
-- seen by nobody since no spell_area row gives See Quest Invis 10 88475) shows while Deceit 28033 is held, while Rendan's
-- Weakness 28034 is still to be taken after Deceit, and to holders of Lunk Like Your Style 28053; a second Lunk stands on
-- Thorium Point's upper deck once From Whence He Came 28062 and Spider Rider 27959 are rewarded, with Lunk Like Your Style,
-- which now needs 28062. Until now Deceit could not be handed in and Rendan's Weakness was never offered.
-- Sourced: the 80852 / 88475 / 88582 pair and the areas the detections are bound to (7.3.5 DB2: AreaGroup 2812 = 5628, 2818 =
-- 1446); Lunk at Thorium Point after the finale and only after Spider Rider (Wowhead 28053 2011-03-27 [+22] and reply, wiki 28053,
-- Wowhead pin 38.8,26.0).
-- Ours: the spell_area windows (MoP 326d8fb7 / 96887333, less MoP's Thorium Point row for 28053 in the log: Legion re-checks only
-- the rows keyed on the changed quest, so that row would hide the deck Lunk at 28053's turn-in until the next area change, and
-- nobody can hold 28053 without the 28062 + 27959 row fitting), the spawn point (MoP's, on the deck floor near Overseer Oilfist,
-- whose Legion spawn 178313 stands at MoP's coordinates).
-- Lunk Like Your Style also needs Spider Rider rewarded (an accept condition, MoP's): only a Lunk the player can see offers it, but
-- a group mate could share it with a player who has not done 27959.
-- Legion rows overwritten: quest_template_addon 28053 PrevQuestID 0 -> 28062. New: spell_area 88475/5628 x3, 88582/1446 x1,
-- creature 146967000, conditions 19/0/28053 QUESTREWARDED 27959. Idempotent.

DELETE FROM `spell_area` WHERE `spell`=88475 AND `area`=5628;
DELETE FROM `spell_area` WHERE `spell`=88582 AND `area`=1446;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88475,5628,28033,0,0,0,0,0,2,1,10,0),       -- Deceit in the log (no objectives: COMPLETE)
(88475,5628,28034,28033,0,0,0,0,2,1,1,64),   -- Rendan's Weakness not taken, Deceit rewarded (also after an abandon)
(88475,5628,28053,0,0,0,0,0,2,1,10,0),       -- Lunk Like Your Style in the log
(88582,1446,28062,27959,0,0,0,0,2,1,64,64);  -- From Whence He Came and Spider Rider rewarded

DELETE FROM `creature` WHERE `guid`=146967000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`dynamicflags`) VALUES
(146967000,47429,0,51,1446,1,1,'',0,0,-6481.0,-1189.0,325.7,2.3,300,0,0,0,0,0,0,0,0,0);

UPDATE `quest_template_addon` SET `PrevQuestID`=28062 WHERE `ID`=28053;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=28053 AND `SourceId`=0 AND `ConditionTypeOrReference`=8 AND `ConditionValue1`=27959;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28053,0,0,8,0,27959,0,0,0,0,'','Lunk Like Your Style - only after Spider Rider');
