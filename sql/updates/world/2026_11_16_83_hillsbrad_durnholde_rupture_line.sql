-- Hillsbrad Foothills, Durnholde Keep: Teracula's Rupture Line (Teracula, 28644) breaks the ground towards his target, and spikes
-- of earth erupt along the line 2 s later; a player who steps aside is not hit.
-- Legion before this file: 89932 has only two dummy effects and no script, so the cast did nothing. spell_durnholde_rupture_line
-- casts the spikes (89933, a missile with a fixed 2 s delay that lands 89936) for Teracula only; the other casters of 89932
-- (47226, 71188) keep their current behaviour. Insert-only.
DELETE FROM `spell_script_names` WHERE `spell_id`=89932 AND `ScriptName`='spell_durnholde_rupture_line';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (89932,'spell_durnholde_rupture_line');
