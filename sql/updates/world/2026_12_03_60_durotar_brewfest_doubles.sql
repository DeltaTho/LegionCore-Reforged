-- Durotar, Brewfest: Gor the Enforcer, Shin Stonepillar, Kraka and two Mature Swine no longer stand twice while Brewfest runs.
--
-- A Brewfest-tied copy (game_event 24, respawn 180) of five permanent spawns: Gor 39379 guid 340461 and Shin 39380 guid 340462
-- stand exactly on 79163 / 79164 (two quest givers on one spot during Brewfest); Kraka 40949 guid 340482 stands 8.5 yd from
-- Kraka 79416; Mature Swine 42504 guids 340479 and 340490 stand 0.3 yd from swine 79944 / 79933. The permanent spawns are
-- the ones both TDBs have (one Gor, one Shin, one Kraka). Delete the copies. No addon, path, guid SmartAI, formation or pool
-- uses them.

DELETE FROM `game_event_creature` WHERE `guid` IN (340461, 340462, 340482, 340479, 340490);
DELETE FROM `creature_addon` WHERE `guid` IN (340461, 340462, 340482, 340479, 340490);
DELETE FROM `creature` WHERE (`id` = 39379 AND `guid` = 340461) OR (`id` = 39380 AND `guid` = 340462) OR (`id` = 40949 AND `guid` = 340482)
  OR (`id` = 42504 AND `guid` IN (340479, 340490));
