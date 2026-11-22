-- Swamp of Sorrows, Mostly Harmless 27536: a Stray Land Mine explodes under a player who runs onto it, not under one who loots
-- it carefully from the edge. Ships with the C++ commit (go_bogpaddle_stray_land_mine, npc_bogpaddle_land_mine_explosion_bunny,
-- spell_bogpaddle_land_mine_detonation in zone_swamp_of_sorrows_bogpaddle.cpp).
--
-- What was wrong in Legion [V world_legion, GameObject.cpp 575-680 and 1473-1520]: no mine ever exploded. The armed trap
--   205547 (85452 -> Explosion Bunny 45842 -> 85445 Detonation) is never spawned, the core fires environmental traps only from
--   spawned ones, and 45842 has no AI (summoned, it would not cast). The chest's linked trap (205545 Data7 = 205547) would, once a
--   trap stands there, fire on every opening (TriggeringLinkedGameObject searches around the chest): the careful looter too.
-- What the player sees now: running or riding within about 5.2 yd of a mine (centre to centre) sets it off (knockback, fire
--   damage to him and his pets within 7 yd; other players are spared), the mine is gone until it respawns (120 s); stopping when the cog lights up
--   (about 8.9 yd) and looting from there is safe.
-- Sourced: the wiki note of 27536 ("Do not carelessly run over the landmines! They will explode. Carefully walk up to them and
--   right-click as soon as the cog lights up."); comments 2012-08-16 [+4], 2010-12-24 reply [+2], 2012-03-19 [+4], 2011-01-23
--   [+2], 2011-07-07 [+2], 2011-09-23 [+2]; the trap template and its spells (7.3.5 DB2 = MoP DBC).
-- Ours: a trap spawned on each of Legion's 19 mines (gameobject guids 1389-1430, 1702, 1704, 1713, in that order; no TDB spawns
--   one), the one-shot trap (Data4 charges 1), Data8 1 (server-only on other cores; Legion does nothing with it: the trap is
--   invisible because its display is 0), no linked trap on the chest. The radius stays the template's 5: Legion's trap radius is
--   Data2 * 2/3 = 3.33 yd (GameObject.cpp ~601), and its range check adds both objects' sizes, about 5.2 yd centre to centre;
--   the loot reach is about 8.9 yd (GameObject::GetInteractionDistance with the model's box), so the band between is safe.
-- Legion rows overwritten (reason): gameobject_template 205545 Data7 205547 -> 0 (the linked trap would blow up every looter),
--   ScriptName; 205547 Data4 0 -> 1 (a type-0 trap re-fires every 4 s), Data8 0 -> 1 (no effect in Legion);
--   creature_template 45842 ScriptName.
--   Nothing deleted outside this file's own guids (25947001-25947019).
-- Ported-From: MoP 5.4.8 b424fe48 "Scripts/SwampOfSorrows: Make the Stray Land Mines explode under a careless player, not under a
--   careful looter".
-- Idempotent: absolute UPDATEs, DELETE + INSERT.

DELETE FROM `gameobject` WHERE `guid` BETWEEN 25947001 AND 25947019;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(25947001, 205547, 0, 8, 8, 1, 1, '', -9848.73, -3907.06, 17.385, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947002, 205547, 0, 8, 8, 1, 1, '', -9919.27, -3842.72, 22.1676, 2.65289, 0, 0, 0, 1, 120, 0, 1),
(25947003, 205547, 0, 8, 8, 1, 1, '', -9838.81, -3957.11, 21.9247, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947004, 205547, 0, 8, 300, 1, 1, '', -9789.04, -4082.38, 3.20602, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947005, 205547, 0, 8, 300, 1, 1, '', -9787.59, -4039.01, 19.7078, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947006, 205547, 0, 8, 300, 1, 1, '', -9800.46, -4116.68, -0.376234, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947007, 205547, 0, 8, 8, 1, 1, '', -9924.54, -3934.79, 17.3741, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947008, 205547, 0, 8, 8, 1, 1, '', -9902.76, -4016.6, 22.9735, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947009, 205547, 0, 8, 8, 1, 1, '', -9861.95, -4011.64, 21.9713, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947010, 205547, 0, 8, 8, 1, 1, '', -9914.43, -4050.56, 17.3741, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947011, 205547, 0, 8, 8, 1, 1, '', -9983.17, -4049.89, 23.7919, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947012, 205547, 0, 8, 8, 1, 1, '', -9943.79, -4131.04, 23.6227, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947013, 205547, 0, 8, 300, 1, 1, '', -9959.33, -4186.53, 23.2012, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947014, 205547, 0, 8, 8, 1, 1, '', -10016.2, -4172.39, 21.7682, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947015, 205547, 0, 8, 8, 1, 1, '', -10055, -4080.11, 23.6496, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947016, 205547, 0, 8, 8, 1, 1, '', -10024.5, -4030.46, 17.3741, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947017, 205547, 0, 8, 1778, 1, 1, '', -10181.8, -4086.56, 21.7547, 4.01426, 0, 0, 0, 1, 120, 0, 1),
(25947018, 205547, 0, 8, 1778, 1, 1, '', -10140, -4051.5, 22.0306, 3.73501, 0, 0, 0, 1, 120, 0, 1),
(25947019, 205547, 0, 8, 300, 1, 1, '', -9850.08, -4085.52, 21.7225, 4.01426, 0, 0, 0, 1, 120, 0, 1);

UPDATE `gameobject_template` SET `Data7` = 0, `AIName` = '', `ScriptName` = 'go_bogpaddle_stray_land_mine' WHERE `entry` = 205545;
UPDATE `gameobject_template` SET `Data4` = 1, `Data8` = 1 WHERE `entry` = 205547;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_bogpaddle_land_mine_explosion_bunny' WHERE `entry` = 45842;

DELETE FROM `spell_script_names` WHERE `spell_id` = 85445 AND `ScriptName` = 'spell_bogpaddle_land_mine_detonation';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(85445, 'spell_bogpaddle_land_mine_detonation');
