-- Badlands: the zone's three stable masters (Greth at New Kargath, Deedee Dropbolt at Fuselight, Katrina Lyons at
-- Fuselight-by-the-Sea) greet with their own menu and heal and revive battle pets.
-- Legion (read 2026-11-22): creature_template.gossip_menu_id 0 on 10058, 48055, 48095 although menu 9821 (npc_text 13584; options
--   0 stable, 1 vendor, 2 heal and revive battle pets for a fee) is in world_legion and carried by 71 other templates, so they greet
--   with the default text and menu 0's service options and offer no battle-pet healing. The realm-wide passes 2026_11_28_10..12
--   left them out (option 2 needs a gossip-select row). npcflag 4194433 (gossip, vendor, stable) and one npc_vendor row each are
--   Legion's and stay.
-- Sourced: TDB 12.1.0 creature_template_gossip (48055, 9821); mop_world 9821 on all three (Greth and Katrina are not in TDB 12.1's
--   creature_template_gossip); the option-2 row copied from Sylista 9977 (as SoS 2026_11_29_87 did for Hekkru 10049). Their
--   creature_template_spell lists hold only Heal Battle Pets 125801 (no combat spell; SmartAI no longer reads the list).
-- Enums by name, same numbers in Legion: event GOSSIP_SELECT 62 (menu, option); action INVOKER_CAST 85 (133994 Revive Battle Pets);
--   target ACTION_INVOKER 7.
-- Legion rows overwritten: creature_template.gossip_menu_id 0 -> 9821 and AIName '' -> 'SmartAI' on 10058, 48055, 48095 (no
--   ScriptName, no smart_scripts rows before).
UPDATE `creature_template` SET `gossip_menu_id`=9821 WHERE `entry` IN (10058,48055,48095) AND `gossip_menu_id`=0;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (10058,48055,48095) AND `AIName`='' AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (10058,48055,48095) AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10058,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Greth - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(48055,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Deedee Dropbolt - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(48095,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Katrina Lyons - On gossip 9821 option 2 - Invoker cast Revive Battle Pets');
