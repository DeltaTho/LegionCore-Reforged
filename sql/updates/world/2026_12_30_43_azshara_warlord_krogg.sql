-- Azshara, Warlord Krogg 42641 (Where Is My Warfleet? 26324, Ready the Ground Troops 26374): his greeting fits the
-- player, and he addresses the Axebite Warriors.
-- world_legion: gossip_menu_id 0 (the sniffed menu 11668 and its three texts 16319-16321 exist, unused), no texts, no
-- AI, and the spawn wandered 7 yd (both TDBs: static).
-- Sourced: Wowhead 2010-11-27 and reply (a low-level character is told to continue his training, a level 80 one is a
-- fellow veteran of Northrend), 2011-06-29 (he "occasionally strides over to the group" of Axebite Warriors "and
-- delivers an inspirational speech", five lines quoted, some chosen at random); broadcast texts 42642-42654: thirteen
-- lines in five runs of one emote each. Ours: the level 80 cut, 16321 ("A soldier could get into a lot of trouble in a
-- town like this.") while Ready the Ground Troops is in the log, the times, the spot of the speech, the roar.

UPDATE `creature_template` SET `gossip_menu_id` = 11668, `AIName` = 'SmartAI' WHERE `entry` = 42641;
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `guid` = 101116 AND `id` = 42641;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11668 AND `SourceEntry` IN (16319, 16320, 16321);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11668,16319,0,0,27,0,80,2,0,0,0,'','Warlord Krogg: "continue your training" below level 80'),
(14,11668,16319,0,0,9,0,26374,0,0,1,0,'','Warlord Krogg: ... and Ready the Ground Troops not in the log'),
(14,11668,16320,0,0,27,0,80,3,0,0,0,'','Warlord Krogg: veteran greeting at level 80 or higher'),
(14,11668,16320,0,0,9,0,26374,0,0,1,0,'','Warlord Krogg: ... and Ready the Ground Troops not in the log'),
(14,11668,16321,0,0,9,0,26374,0,0,0,0,'','Warlord Krogg: AWOL text while Ready the Ground Troops is in the log');

-- Every 4-6 minutes out of combat he walks from his post to the front of the two ranks of warriors (x 3532-3536,
-- y -6667..-6684, facing west), speaks one line of each of the five runs, the warriors roar, and he walks back.
-- "Face as spawned" is a position row: a gossip hello resets the home position (NPCHandler.cpp HandleGossipHelloOpcode).
-- A gossip hello does not stop the walk: Unit::PauseMovement pauses slot 0 (his idle generator) and stops the unit only
-- when slot 0 is the current one; the point move runs in the active slot. So MoP's resume script and its two repeated
-- "move back" rows are not needed. The roar targets Axebite Warriors 42647 within 30 yd (target 11 is
-- CREATURE_DISTANCE in Legion: entry, maxDist; SmartScriptMgr.h).
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 42641 AND `source_type` = 0) OR (`entryorguid` = 4264100 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
  `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
  `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42641,0,0,0,'',1,0,100,0, 120000,180000,240000,360000,0, 80,4264100,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - Out of Combat - Run Script (speech to the Axebite Warriors)'),
(4264100,9,0,0,'',0,0,100,0, 0,0,0,0,0, 59,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Walk'),
(4264100,9,1,0,'',0,0,100,0, 0,0,0,0,0, 69,1,0,0,0,0,0, 8,0,0,0,0, 3527.5,-6675.5,96.5,0,'Warlord Krogg - On Script - Move to the front of the warriors'),
(4264100,9,2,0,'',0,0,100,0, 9000,9000,0,0,0, 66,0,0,0,0,0,0, 8,0,0,0,0, 0,0,0,0.05,'Warlord Krogg - On Script - Face the warriors'),
(4264100,9,3,0,'',0,0,100,0, 1000,1000,0,0,0, 1,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 0'),
(4264100,9,4,0,'',0,0,100,0, 6000,6000,0,0,0, 1,1,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 1'),
(4264100,9,5,0,'',0,0,100,0, 6000,6000,0,0,0, 1,2,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 2'),
(4264100,9,6,0,'',0,0,100,0, 6000,6000,0,0,0, 1,3,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 3'),
(4264100,9,7,0,'',0,0,100,0, 5000,5000,0,0,0, 1,4,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 4'),
(4264100,9,8,0,'',0,0,100,0, 2000,2000,0,0,0, 5,15,0,0,0,0,0, 11,42647,30,0,0, 0,0,0,0,'Warlord Krogg - On Script - Axebite Warriors roar'),
(4264100,9,9,0,'',0,0,100,0, 4000,4000,0,0,0, 69,2,0,0,0,0,0, 8,0,0,0,0, 3528.52,-6690.45,96.3599,0,'Warlord Krogg - On Script - Move back to his post'),
(4264100,9,10,0,'',0,0,100,0, 9000,9000,0,0,0, 66,0,0,0,0,0,0, 8,0,0,0,0, 0,0,0,2.49582,'Warlord Krogg - On Script - Face as spawned');

-- The speech: one line of each run, as quoted. world_legion had no texts for 42641.
DELETE FROM `creature_text` WHERE `CreatureID` = 42641;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42641,0,0,'Warriors. You''ve fought hard in the frozen wastes. Your courage is to be tested again.',12,0,100,1,0,0,42642,0,0,0,'Warlord Krogg - speech 1'),
(42641,0,1,'My warriors! You have already proven your valor. This is why the Warchief has selected you.',12,0,100,1,0,0,42643,0,0,0,'Warlord Krogg - speech 1'),
(42641,0,2,'Heroes of the Horde! Are you ready to create history?',12,0,100,1,0,0,42644,0,0,0,'Warlord Krogg - speech 1'),
(42641,1,0,'We embark soon for distant shores, to hurl ourselves at the enemy homeland.',12,0,100,274,0,0,42645,0,0,0,'Warlord Krogg - speech 2'),
(42641,1,1,'Our enemy, cloaked in shadow, seeks to unmake our world. We will not lose another home.',12,0,100,274,0,0,42646,0,0,0,'Warlord Krogg - speech 2'),
(42641,1,2,'Our destination is the Twilight Highlands. We strike at the beating heart of our enemy.',12,0,100,274,0,0,42647,0,0,0,'Warlord Krogg - speech 2'),
(42641,2,0,'We assemble an enormous fleet: land, sea, and air. We are legion!',12,0,100,5,0,0,42648,0,0,0,'Warlord Krogg - speech 3'),
(42641,2,1,'When our fury is unleashed, our enemies will cower!',12,0,100,5,0,0,42649,0,0,0,'Warlord Krogg - speech 3'),
(42641,2,2,'Our wrath will paint the highlands red  - or whatever color our enemies bleed!',12,0,100,5,0,0,42650,0,0,0,'Warlord Krogg - speech 3'),
(42641,3,0,'The eyes of Hellscream are upon you.',12,0,100,25,0,0,42651,0,0,0,'Warlord Krogg - speech 4'),
(42641,4,0,'Let''s see some spirit. Strike! Strike! Strike!',12,0,100,15,0,0,42652,0,0,0,'Warlord Krogg - speech 5'),
(42641,4,1,'Show me what you''ve got!',12,0,100,15,0,0,42653,0,0,0,'Warlord Krogg - speech 5'),
(42641,4,2,'Now. Show me your fury. Show me!',12,0,100,15,0,0,42654,0,0,0,'Warlord Krogg - speech 5');
