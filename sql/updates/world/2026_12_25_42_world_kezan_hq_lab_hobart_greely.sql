-- Kezan: Hobart Grapplehammer and Assistant Greely in the KTC HQ lab can be talked to, and Greely answers Hobart's lab chatter.
-- Legion before: Hobart 48494 recites his 22 Micro Mechachicken lines every ~6 min (Legion's SmartAI ids 0-21 = TDB) to
-- nobody: Greely 48496 had 3 of her 15 lines (under other group numbers, used by nothing) and no talk rows. Neither had a
-- gossip menu (gossip_menu_id 0, Greely npcflag 0), though their npc_text rows 17538 / 17537 (BT 49136 / 49135) are in Legion.
-- Now, from TDB 12.1 (= MoP's rows for the chatter):
--   Greely's 15 texts (groups 0-14, TDB emotes and BroadcastTextIDs; group 12 gets BT 49130 "Hobart's jaw hits the ground.",
--   the 7.3.5 broadcast of that line, as MoP has it; TDB leaves it 0) and her 15 UPDATE talk rows on TDB's timers, which
--   interleave with Hobart's (same 355 s cycle; both spawn with the grid), plus the gossip-hello random emote (as Hobart's 22).
--   Menus: Hobart 12467 -> 17538 (TDB = MoP), Greely 12466 -> 17537 and npcflag 1 (TDB; MoP's 12479 -> 17556 "Don't worry
--   about Hobart, boss. He's just having a bit of a breakdown" is the Lost Isles line, not the KTC HQ one).
-- Replaces Legion's creature_text 48496 groups 0-2 (BT 49106 / 49109 / 49105: the same lines as TDB groups 3 / 4 / 2, no row
-- or script talks them; lost_isles.cpp's Greely is 38124). Keeps Legion's Greely SmartAI id 0 (80264, anim replacement set 61,
-- once on spawn) and Legion's static spawn (TDB wanders her 10 yd). Overwrites creature_template 48496 npcflag 0 -> 1 and
-- gossip_menu_id 0 -> 12466, 48494 gossip_menu_id 0 -> 12467.
UPDATE `creature_template` SET `gossip_menu_id`=12467 WHERE `entry`=48494;
UPDATE `creature_template` SET `npcflag`=1, `gossip_menu_id`=12466, `AIName`='SmartAI' WHERE `entry`=48496;
DELETE FROM `gossip_menu` WHERE (`MenuID`=12467 AND `TextID`=17538) OR (`MenuID`=12466 AND `TextID`=17537);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES
(12467,17538),
(12466,17537);
DELETE FROM `creature_text` WHERE `CreatureID`=48496 AND `GroupID` BETWEEN 0 AND 14;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48496,0,0,'You don''t have to yell, Hobart, I''m standing right here. Sheesh!',12,0,100,6,0,0,49102,0,0,0,'Assistant Greely - lab chatter'),
(48496,1,0,'There. One Micro Mechachicken. I''ll never understand how you come up with these names.',12,0,100,1,0,0,49103,0,0,0,'Assistant Greely - lab chatter'),
(48496,2,0,'Greely sighs and rolls her eyes.',16,0,100,0,0,0,49105,0,0,0,'Assistant Greely - lab chatter'),
(48496,3,0,'Yes, Doctor Grapplehammer.',12,0,100,1,0,0,49106,0,0,0,'Assistant Greely - lab chatter'),
(48496,4,0,'The assistant shakes her head.',16,0,100,0,0,0,49109,0,0,0,'Assistant Greely - lab chatter'),
(48496,5,0,'Greely coughs.',16,0,100,0,0,0,49113,0,0,0,'Assistant Greely - lab chatter'),
(48496,6,0,'Um, Hobart, you''re at the controls.',12,0,100,1,0,0,49114,0,0,0,'Assistant Greely - lab chatter'),
(48496,7,0,'Ya think? Hobart, the Micro Mechachicken is destabilizing. It''s expanding!',12,0,100,1,0,0,49121,0,0,0,'Assistant Greely - lab chatter'),
(48496,8,0,'It''s the one on the far right! Hurry, Hobart! It''s going to eggsplode!',14,0,100,5,0,0,49123,0,0,0,'Assistant Greely - lab chatter'),
(48496,9,0,'WHAT?!!!',14,0,100,5,0,0,49126,0,0,0,'Assistant Greely - lab chatter'),
(48496,10,0,'We''re still alive, Doctor Grapplehammer, despite your best efforts.',12,0,100,1,0,0,49128,0,0,0,'Assistant Greely - lab chatter'),
(48496,11,0,'Is that egg on your face?',12,0,100,1,0,0,49131,0,0,0,'Assistant Greely - lab chatter'),
(48496,12,0,'Hobart''s jaw hits the ground.',16,0,100,0,0,0,49130,0,0,0,'Assistant Greely - lab chatter'),
(48496,13,0,'Now what''s this about you ''always loved me'', Grapplehammer?',12,0,100,1,0,0,49132,0,0,0,'Assistant Greely - lab chatter'),
(48496,14,0,'We can both agree on that, doctor.',12,0,100,1,0,0,49134,0,0,0,'Assistant Greely - lab chatter');
DELETE FROM `smart_scripts` WHERE `entryorguid`=48496 AND `source_type`=0 AND `id` BETWEEN 1 AND 16;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48496,0,1,0,'',60,0,100,0,10000,10000,365000,365000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 0'),
(48496,0,2,0,'',60,0,100,0,20000,20000,375000,375000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 1'),
(48496,0,3,0,'',60,0,100,0,27000,27000,382000,382000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 2'),
(48496,0,4,0,'',60,0,100,0,35000,35000,390000,390000,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 3'),
(48496,0,5,0,'',60,0,100,0,55000,55000,410000,410000,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 4'),
(48496,0,6,0,'',60,0,100,0,95000,95000,450000,450000,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 5'),
(48496,0,7,0,'',60,0,100,0,100000,100000,455000,455000,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 6'),
(48496,0,8,0,'',60,0,100,0,155000,155000,510000,510000,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 7'),
(48496,0,9,0,'',60,0,100,0,175000,175000,530000,530000,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 8'),
(48496,0,10,0,'',60,0,100,0,195000,195000,550000,550000,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 9'),
(48496,0,11,0,'',60,0,100,0,220000,220000,575000,575000,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 10'),
(48496,0,12,0,'',60,0,100,0,245000,245000,600000,600000,0,1,11,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 11'),
(48496,0,13,0,'',60,0,100,0,250000,250000,605000,605000,0,1,12,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 12'),
(48496,0,14,0,'',60,0,100,0,260000,260000,615000,615000,0,1,13,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 13'),
(48496,0,15,0,'',60,0,100,0,280000,280000,635000,635000,0,1,14,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Update - Say Line 14'),
(48496,0,16,0,'',64,0,100,0,0,0,0,0,0,10,1,3,5,6,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Gossip Hello - Play Random Emote (1, 3, 5, 6)');
