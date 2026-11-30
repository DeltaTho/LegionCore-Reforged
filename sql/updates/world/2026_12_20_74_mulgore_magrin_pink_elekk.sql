-- Mulgore, Bloodhoof Village: Magrin Rivermane tells his Dark Portal story (<Keep Listening>) instead of opening an empty shop;
-- during Brewfest a Mulgore Pink Elekk hit with the Elekk Dispersion Ray counts for Pink Elekks On Parade (11120) and fades.
-- Legion today: Magrin 6776 npcflag 131 (gossip, questgiver, vendor) with gossip_menu_id 0, no npc_vendor row and no quest: a
-- click opens nothing useful. Mulgore Pink Elekk 23529 (Horde quest 11120 objective) has AIName '' and no SmartAI row, so the ray
-- gives no credit; the Alliance elekks 23507/23527/23528 of 11118 have Legion's own rows (spell hit 41985 -> kill credit,
-- despawn 2 s).
-- Sourced: TDB 4.4.2 Magrin gossip_menu_id 8090 (8090 "<Keep Listening>" -> 8089, both in world_legion with npc_text 10003 /
-- 10004, broadcast texts 17896-17898); TDB 12.1 npcflag 2 and no vendor rows; TDB 12.1 smart_scripts 23529 (spell hit 'Elekk
-- Dispersion Ray - Kill Credit' 44654 -> kill credit 23529 to the invoker, despawn); spell 41985 triggers 44654 (identical in
-- 5.4.8 and 7.3.5, spell_diff). MoP (Magrin).
-- Ours: npcflag 1 only (no quest starts or ends at Magrin in world_legion); the elekk rows copy Legion's own Alliance pattern
-- (41985, 2000 ms) rather than TDB's 44654.
-- Overwrites: creature_template 6776 npcflag 131 -> 1, gossip_menu_id 0 -> 8090; creature_template 23529 AIName '' -> SmartAI.
-- Left as Legion has them: 23529 faction 32 (TDB 35; neither is hostile to a player team) and its template aura 36440 (drunk-only
-- visibility, as TDB).
UPDATE `creature_template` SET `npcflag`=1, `gossip_menu_id`=8090 WHERE `entry`=6776;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=23529;
DELETE FROM `smart_scripts` WHERE `entryorguid`=23529 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(23529,0,0,1,8,0,100,0,41985,0,0,0,33,23529,0,0,0,0,0,7,0,0,0,0,0,0,0,'Mulgore Pink Elekk - On Spellhit Elekk Dispersion Ray - Kill Credit'),
(23529,0,1,0,61,0,100,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Mulgore Pink Elekk - Linked - Despawn in 2 s');
