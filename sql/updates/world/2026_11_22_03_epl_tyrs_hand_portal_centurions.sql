-- Eastern Plaguelands, Victory From Within (27612): Argent Centurions come through each Argent Portal when it is opened.
-- Before (Legion): the portals give their credit (UWOW's rows 205876/205877 id 0: On Gossip Hello -> kill credit 46103 /
-- 46102, reached through HandleGameobjectReportUse -> SmartGameObjectAI::GossipHello, SpellHandler.cpp ~197) and nothing
-- else; their type-22 spell is 0 (the MoP rows' 85891/85892 do not exist in 7.3.5). Nothing summons 46138.
-- Note: Legion's spawns carry the two entries the other way round from MoP's: 205877 (103665) stands in the Hall of Arms at
-- 1745,-5455 and credits 46102 (Hall of Arms), 205876 (103666) in the Library Wing at 1796,-5427 and credits 46103; Legion's
-- quest_poi 27612 points the Hall of Arms objective at 1745,-5456 and the Library Wing one at 1796,-5426. Consistent; kept.
-- Sourced: "Opening a portal releases Argent Centurions", "about 8 troops from both portals", they stand in the room "for a
-- brief time" and do not help (warcraft.wiki.gg notes; Wowhead comments 2011-05-01, 2012-07-05); three of 46138's Wowhead pins
-- lie on the two portals.
-- Ours (as MoP, user-tested): four per portal, 20 s, one set at a time per portal, only for a player with the quest in the
-- log; the spots; the mechanism. A gameobject's summons get no phase in Legion either (WorldObject::SummonCreature passes a
-- summoner only when it is a Unit; Map::SummonCreature copies phase mask and ids from that unit), so the two credit bunnies
-- of the quest, 46102 "Hall of Arms Credit" and 46103 "Library Wing Credit" (invisible model 11686, spawned nowhere in
-- Legion or either TDB), stand at their portals in the battle phase 287 (file _01), unselectable, and do the summoning: their
-- summons are born in 287. The portal's new row 1 tells its bunny (SET_DATA; the closest-creature search finds a phased
-- bunny, grid searchers ignore phase ids); the bunny's data-set row carries the 20 s cooldown. Requires file _01 (phase 287
-- and the centurion template without the feign-death aura).
-- Legion rows changed: creature_template 46102/46103 AIName '' -> SmartAI. UWOW's credit rows (id 0) stay as they are.
-- Ported-From: MoP 5.4.8 a48d4a8c "DB/GameObject: Argent Centurions come through the Argent Portals"

DELETE FROM `creature` WHERE `guid` IN (146965214, 146965215);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`) VALUES
(146965214, 46102, 0, 139, 2266, 1, 1, '287', 0, 0, 1745.0, -5455.4, 83.4, 0, 300, 0, 0, 0, 0, 0, 0, 0, 33555200, 0, 0, 0, 0, 0, 0, 0, 0, 0), -- Hall of Arms portal 103665; not selectable, immune
(146965215, 46103, 0, 139, 2266, 1, 1, '287', 0, 0, 1795.9, -5426.9, 90.8, 0, 300, 0, 0, 0, 0, 0, 0, 0, 33555200, 0, 0, 0, 0, 0, 0, 0, 0, 0); -- Library Wing portal 103666

DELETE FROM `smart_scripts` WHERE `source_type` = 1 AND `entryorguid` IN (205876, 205877) AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(205877,1,1,0,'',64,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,46102,15,0,0,0,0,0,0,'Argent Portal (Hall of Arms) - On Gossip Hello (quest in log) - Set Data 1 1 on Hall of Arms Credit'),
(205876,1,1,0,'',64,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,46103,15,0,0,0,0,0,0,'Argent Portal (Library Wing) - On Gossip Hello (quest in log) - Set Data 1 1 on Library Wing Credit');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` IN (205876, 205877) AND `SourceId` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 205877, 1, 0, 9, 0, 27612, 0, 0, 0, 0, '', 'Argent Portal (Hall of Arms) - centurions only with Victory From Within in the log (incomplete)'),
(22, 2, 205877, 1, 1, 28, 0, 27612, 0, 0, 0, 0, '', 'Argent Portal (Hall of Arms) - centurions only with Victory From Within in the log (complete)'),
(22, 2, 205876, 1, 0, 9, 0, 27612, 0, 0, 0, 0, '', 'Argent Portal (Library Wing) - centurions only with Victory From Within in the log (incomplete)'),
(22, 2, 205876, 1, 1, 28, 0, 27612, 0, 0, 0, 0, '', 'Argent Portal (Library Wing) - centurions only with Victory From Within in the log (complete)');

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` IN (46102, 46103);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (46102, 46103);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46102,0,0,1,'',38,0,100,0,1,1,20000,20000,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1750.0,-5455.4,82.6,0,'Hall of Arms Credit - On Data Set 1 1 (20 s cooldown) - Summon Argent Centurion'),
(46102,0,1,2,'',61,0,100,0,0,0,0,0,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1740.0,-5455.4,82.4,3.14159,'Hall of Arms Credit - Link - Summon Argent Centurion'),
(46102,0,2,3,'',61,0,100,0,0,0,0,0,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1745.0,-5450.4,82.4,1.5708,'Hall of Arms Credit - Link - Summon Argent Centurion'),
(46102,0,3,0,'',61,0,100,0,0,0,0,0,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1745.0,-5460.4,82.4,4.71239,'Hall of Arms Credit - Link - Summon Argent Centurion'),
(46103,0,0,1,'',38,0,100,0,1,1,20000,20000,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1801.3,-5426.9,89.8,0,'Library Wing Credit - On Data Set 1 1 (20 s cooldown) - Summon Argent Centurion'),
(46103,0,1,2,'',61,0,100,0,0,0,0,0,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1790.3,-5426.9,89.8,3.14159,'Library Wing Credit - Link - Summon Argent Centurion'),
(46103,0,2,3,'',61,0,100,0,0,0,0,0,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1795.9,-5420.4,89.8,1.5708,'Library Wing Credit - Link - Summon Argent Centurion'),
(46103,0,3,0,'',61,0,100,0,0,0,0,0,0,12,46138,3,20000,0,0,0,8,0,0,0,0,1795.9,-5432.9,89.8,4.71239,'Library Wing Credit - Link - Summon Argent Centurion');
