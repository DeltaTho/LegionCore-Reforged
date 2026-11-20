-- Searing Gorge, Dig-Boss Dinwhisker 27964: no Dinwhisker at first; about a dozen Dark Iron Footmen / Excavators killed by players
-- in Searing Gorge (they stand only at the dig, in the Cauldron's east end) bring him riding in on his black ram from the west end,
-- yelling, and he circles the dig counter-clockwise; when he dies,
-- each player there on the quest gets his own Dark Ember on the ground (C++ npc_sg_dig_boss_dinwhisker, the kill counter and the
-- ember trigger: brief E1, same commit).
-- Sourced: Wowhead 27964 / 47271 comments (2010-11-24 [+184] [+131], 2011-01-11 [+13], 2012-12-28, 2013-04-11 reply [+11],
-- 2010-11-28 [+8]), wiki notes (west end, counter-clockwise), the ram (mount 2784, both TDBs), Legion's own sniffed text row
-- (47271 group 3: the arrival yell 141 ms after he appears: he is summoned), TDB 12.1.0 (no Dinwhisker and no ember spawned).
-- Ours: the count 12, the loop's points (on his Wowhead pins, MoP 00b7efde), 5 minutes out of combat before he leaves, the
-- per-player embers (40 yd, 2 minutes), the ember's loot at 100 % (each player's ember is his only one).
-- Legion rows removed: creature 179148 and 179149 (two static Dinwhiskers, a doubled layer at the old TC spot: he must arrive),
-- gameobject 56249 and 56250 (two static Dark Embers anyone loots without him), creature_loot_template 47271 / 62806 (96 %,
-- the killer's only: the ember is the ground object's loot, gameobject_loot_template 206573, which stays, its chance 99.3 -> 100).
-- Legion rows overwritten: creature_template_addon 47271 mount 0 -> 2784; creature_template 47271 ScriptName '' -> the C++ AI
-- (it keeps Charge and Battle Shout and the aggro yell, as Legion's generic AI did); creature_template 47275 / 47276 AIName '' ->
-- SmartAI, ScriptName '' -> npc_sg_dig_site_dwarf (a SmartAI that counts their deaths, pets' kills included; their ability rows
-- are section D's 2026_11_24_69, which must land with this file: without rows these two would cast nothing). New: waypoint_data
-- 4727100. Idempotent.

DELETE FROM `creature` WHERE `guid` IN (179148,179149) AND `id`=47271;
DELETE FROM `gameobject` WHERE `guid` IN (56249,56250) AND `id`=206573;
DELETE FROM `creature_loot_template` WHERE `entry`=47271 AND `item`=62806;

UPDATE `gameobject_loot_template` SET `Chance`=100 WHERE `Entry`=206573 AND `Item`=62806;

UPDATE `creature_template_addon` SET `mount`=2784 WHERE `entry`=47271;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_dig_boss_dinwhisker' WHERE `entry`=47271;
-- The dig's dwarves: their deaths bring him (SmartAI kept for their own rows)
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='npc_sg_dig_site_dwarf' WHERE `entry` IN (47275,47276);

-- His aggro line plays from the C++ AI (group 1, BT 50365, Legion's row); the arrival line needs a group the AI can say
DELETE FROM `creature_text` WHERE `CreatureID`=47271 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47271,0,0,'What in hell''s name is going on out here?',14,0,100,0,0,0,47398,0,0,0,'Dig-Boss Dinwhisker - arrives');

-- The loop, counter-clockwise from the west end (MoP's points)
DELETE FROM `waypoint_data` WHERE `id`=4727100;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_type`,`action`,`action_chance`) VALUES
(4727100,1,-6772.4,-1492.1,180.7,0,0,0,0,100),
(4727100,2,-6781.3,-1532.3,192.3,0,0,0,0,100),
(4727100,3,-6793.2,-1554.6,192.4,0,0,0,0,100),
(4727100,4,-6808.1,-1572.4,195.0,0,0,0,0,100),
(4727100,5,-6808.1,-1594.7,194.9,0,0,0,0,100),
(4727100,6,-6796.1,-1612.6,189.7,0,0,0,0,100),
(4727100,7,-6787.2,-1634.9,191.9,0,0,0,0,100),
(4727100,8,-6766.4,-1648.3,191.9,0,0,0,0,100),
(4727100,9,-6745.6,-1634.9,191.9,0,0,0,0,100),
(4727100,10,-6733.7,-1617.0,192.7,0,0,0,0,100),
(4727100,11,-6730.7,-1599.2,192.4,0,0,0,0,100),
(4727100,12,-6745.6,-1568.0,194.7,0,0,0,0,100),
(4727100,13,-6745.6,-1541.2,195.3,0,0,0,0,100),
(4727100,14,-6742.6,-1514.4,191.1,0,0,0,0,100),
(4727100,15,-6766.4,-1509.9,186.1,0,0,0,0,100);
