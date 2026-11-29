-- Hillsbrad Foothills: the end of Stormpike Apocalypse (28616) no longer disconnects the player. Its end spell Cancel Cinematic
-- 91607 force-casts Despawn All Summons 91606, whose effect 0 (SCRIPT_EFFECT, area entry 22/7, radius index 28 = 50000 yd; 7.3.5
-- DB2 = 5.4.8) has no condition in any source and no handler, so it hit every unit on the loaded part of the continent; past 255
-- targets the SpellGo threw in the player's update and the player was dropped (smoke 2026-11-28, internal notes smoke-fixes.md
-- Z2). Goes with spell_hillsbrad_scene_despawn_all_summons (zone_hillsbrad_scene.cpp): effect 0 hits only the player's own scene
-- camera and the actors it summoned. Bound also to the other scene end triggers of the same name, which hit every unit within
-- 99 yd (90749 March of the Stormpike, 91357 Matters of Loyalty) or the caster's visibility range (89982 Stormpike Rendezvous,
-- radius none) and are just as unhandled: they get the same filter.
-- Legion before this file: no spell_script_names row for 89982, 90749, 91357 or 91606 (new rows; nothing is overwritten).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (89982,90749,91357,91606) AND `ScriptName`='spell_hillsbrad_scene_despawn_all_summons';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(89982,'spell_hillsbrad_scene_despawn_all_summons'),
(90749,'spell_hillsbrad_scene_despawn_all_summons'),
(91357,'spell_hillsbrad_scene_despawn_all_summons'),
(91606,'spell_hillsbrad_scene_despawn_all_summons');
