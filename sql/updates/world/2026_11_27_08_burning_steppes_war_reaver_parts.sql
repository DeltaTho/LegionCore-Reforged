-- Burning Steppes, Scrapped Golems (28226): the salvage options of a War Reaver Parts pile (206971-206974) show only to a player
-- with Scrapped Golems in progress; others see the pile's text alone and cannot take the part (and make it vanish) from under a
-- quest holder.
-- Legion before [V]: menus 12382-12385 options 0/1 had no conditions; SmartGameObjectAI rows (206971..206974, source 1, ids 0 and 3,
-- GOSSIP_SELECT) give the item to anyone, close the gossip and despawn the pile. The core does read the object's PlayerCondition
-- (Data10 11083) when the pile is used (GameObject::Use type 2, GameObject.cpp ~1673; the open-lock path does not read it), but
-- 11083 is not in 7.3.5's PlayerCondition.db2, so it passes.
-- Ours (as MoP dd587b8f): "quest holders only" (what 11083 presumably required; not readable in 7.3.5 data) and its encoding as
-- conditions. sGossipSelect runs before the menu check (port-traps, Arathi), so the SmartAI rows are gated too.
-- Also: an option is hidden once its part is at the quest's count (3 Sieves 63336, Pistons 63333, Gearshafts 63335; 1 Stone Power
-- Core 63334; bank counted), so a full holder does not pick it, fail to get the item and lose the pile (Legion's despawn runs
-- after a failed ADD_ITEM too). Ours.
-- Legion rows: none removed or overwritten (conditions added; no source-15 / source-22 rows existed for these menus / objects).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (12382,12383,12384,12385) AND `SourceEntry` IN (0,1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (1,4) AND `SourceEntry` IN (206971,206972,206973,206974) AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12382,0,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts AB - salvage option only with Scrapped Golems in progress'),
(15,12382,1,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts AB - salvage option only with Scrapped Golems in progress'),
(15,12383,0,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts AC - salvage option only with Scrapped Golems in progress'),
(15,12383,1,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts AC - salvage option only with Scrapped Golems in progress'),
(15,12384,0,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts AD - salvage option only with Scrapped Golems in progress'),
(15,12384,1,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts AD - salvage option only with Scrapped Golems in progress'),
(15,12385,0,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts BC - salvage option only with Scrapped Golems in progress'),
(15,12385,1,0,0,9,0,28226,0,0,0,0,'','War Reaver Parts BC - salvage option only with Scrapped Golems in progress'),
(22,1,206971,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts AB - salvage only with Scrapped Golems in progress'),
(22,4,206971,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts AB - salvage only with Scrapped Golems in progress'),
(22,1,206972,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts AC - salvage only with Scrapped Golems in progress'),
(22,4,206972,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts AC - salvage only with Scrapped Golems in progress'),
(22,1,206973,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts AD - salvage only with Scrapped Golems in progress'),
(22,4,206973,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts AD - salvage only with Scrapped Golems in progress'),
(22,1,206974,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts BC - salvage only with Scrapped Golems in progress'),
(22,4,206974,1,0,9,0,28226,0,0,0,0,'','War Reaver Parts BC - salvage only with Scrapped Golems in progress'),
(15,12382,0,0,0,2,0,63336,3,1,1,0,'','War Reaver Parts 206971 - option 0 only while fewer than 3 Flux Exhaust Sieve held'),
(22,1,206971,1,0,2,0,63336,3,1,1,0,'','War Reaver Parts 206971 - option 0 only while fewer than 3 Flux Exhaust Sieve held'),
(15,12382,1,0,0,2,0,63333,3,1,1,0,'','War Reaver Parts 206971 - option 1 only while fewer than 3 Obsidian Piston held'),
(22,4,206971,1,0,2,0,63333,3,1,1,0,'','War Reaver Parts 206971 - option 1 only while fewer than 3 Obsidian Piston held'),
(15,12383,0,0,0,2,0,63336,3,1,1,0,'','War Reaver Parts 206972 - option 0 only while fewer than 3 Flux Exhaust Sieve held'),
(22,1,206972,1,0,2,0,63336,3,1,1,0,'','War Reaver Parts 206972 - option 0 only while fewer than 3 Flux Exhaust Sieve held'),
(15,12383,1,0,0,2,0,63335,3,1,1,0,'','War Reaver Parts 206972 - option 1 only while fewer than 3 Thorium Gearshaft held'),
(22,4,206972,1,0,2,0,63335,3,1,1,0,'','War Reaver Parts 206972 - option 1 only while fewer than 3 Thorium Gearshaft held'),
(15,12384,0,0,0,2,0,63336,3,1,1,0,'','War Reaver Parts 206973 - option 0 only while fewer than 3 Flux Exhaust Sieve held'),
(22,1,206973,1,0,2,0,63336,3,1,1,0,'','War Reaver Parts 206973 - option 0 only while fewer than 3 Flux Exhaust Sieve held'),
(15,12384,1,0,0,2,0,63334,1,1,1,0,'','War Reaver Parts 206973 - option 1 only while fewer than 1 Stone Power Core held'),
(22,4,206973,1,0,2,0,63334,1,1,1,0,'','War Reaver Parts 206973 - option 1 only while fewer than 1 Stone Power Core held'),
(15,12385,0,0,0,2,0,63333,3,1,1,0,'','War Reaver Parts 206974 - option 0 only while fewer than 3 Obsidian Piston held'),
(22,1,206974,1,0,2,0,63333,3,1,1,0,'','War Reaver Parts 206974 - option 0 only while fewer than 3 Obsidian Piston held'),
(15,12385,1,0,0,2,0,63335,3,1,1,0,'','War Reaver Parts 206974 - option 1 only while fewer than 3 Thorium Gearshaft held'),
(22,4,206974,1,0,2,0,63335,3,1,1,0,'','War Reaver Parts 206974 - option 1 only while fewer than 3 Thorium Gearshaft held');
