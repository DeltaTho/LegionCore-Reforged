-- Swamp of Sorrows: Breyk (Stonard's wind rider master), Hekkru (Stonard's stable master) and Joanna Blueheart (Marshtide Watch)
-- greet with their own menu instead of the bare "Greetings, $N".
-- Legion (read 2026-11-22): creature_template.gossip_menu_id 0 on 6026, 10049 and 46676, although their menus are in world_legion:
-- 6944 (npc_text 7778, broadcast 10753; options: flight, and three quest-gated flights with source-15 conditions), 9821 (npc_text
-- 13584, broadcast 30361; stable, vendor and battle-pet options for Hekkru's flags 1/128/4194304), 12155 (npc_text 17091,
-- broadcast 46928, no options). The realm-wide 2026_11_28_10..12 passes took only TDB-confirmed creatures.
-- Sourced: Breyk 6944 = TDB 12.1.0 creature_template_gossip (6026, 6944, build 48676). Hekkru 9821 and Joanna 12155 = mop_world
-- (TDB 12.1.0 has the menus, 12155 text 17091 at build 45745, but no creature_template_gossip row for either creature).
-- Hand-off H-4 from scope C. Same guard as the realm-wide passes: a replay or an earlier setter wins.
-- Legion rows overwritten: creature_template.gossip_menu_id 0 -> 6944 / 9821 / 12155 on 6026 / 10049 / 46676.
UPDATE `creature_template` SET `gossip_menu_id`=6944 WHERE `entry`=6026 AND `gossip_menu_id`=0; -- Breyk (npc_text 7778)
UPDATE `creature_template` SET `gossip_menu_id`=9821 WHERE `entry`=10049 AND `gossip_menu_id`=0; -- Hekkru (npc_text 13584)
UPDATE `creature_template` SET `gossip_menu_id`=12155 WHERE `entry`=46676 AND `gossip_menu_id`=0; -- Joanna Blueheart (npc_text 17091)
-- Hekkru's third option on menu 9821 ("I'd like to heal and revive my battle pets", OptionNpc 0) needs a gossip-select handler:
-- 69 of the 70 other creatures on menu 9821 carry the same SmartAI row (e.g. Sylista 9977, 9981: event 62 menu 9821 option 2 ->
-- action 85 INVOKER_CAST 133994 Revive Battle Pets, target 7). Hekkru had no AI (his list holds only 125801 Heal Battle Pets, no
-- combat spell; SmartAI no longer reads it) and no row: copied from 9977. Overwritten: creature_template 10049 AIName '' -> SmartAI.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=10049 AND `AIName`='' AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=10049 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10049,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hekkru - On gossip 9821 option 2 - Invoker cast Revive Battle Pets');
