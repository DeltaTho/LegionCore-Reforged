-- Gilneas: 12 creatures that stood twice on one spot now stand once (lesson sweep, L16b).
-- Each extra spawn is 0.1-3.1 yd from a twin of the same entry and phase, where TDB 12.1 has one spawn; the kept twin is the
-- one nearest (or exactly on) the TDB spawn. Deleted: Sheep 148177 (keep 148179); City Guards 149753, 149751 (keep 148452,
-- 148457, the TDB spawns); Bloodfang Worgen 148540, 148604 (keep 148621, 148568); Bloodfang Rippers 148688, 148698 (keep
-- 148712); Mountain Horses 149286, 149303, 149304 (keep 149375, 149372); Brown Stag 149633 (keep 149632); Orc Raider 149830
-- (keep 148092). Left alone: the Gilnean Crow pair 149386/149387 (TDB has two crows 3 yd apart there).
-- Checked on world_legion 2026-11-30: no deleted guid has a creature_addon, pool, game_event, formation, linked_respawn,
-- guid-keyed smart_scripts (own or as target) or condition row; no src file names them.
DELETE FROM `creature` WHERE `guid` IN (148177) AND `id`=1933;
DELETE FROM `creature` WHERE `guid` IN (149753,149751) AND `id`=34916;
DELETE FROM `creature` WHERE `guid` IN (148540,148604) AND `id`=35118;
DELETE FROM `creature` WHERE `guid` IN (148688,148698) AND `id`=35505;
DELETE FROM `creature` WHERE `guid` IN (149286,149303,149304) AND `id`=36540;
DELETE FROM `creature` WHERE `guid` IN (149633) AND `id`=37786;
DELETE FROM `creature` WHERE `guid` IN (149830) AND `id`=37916;
