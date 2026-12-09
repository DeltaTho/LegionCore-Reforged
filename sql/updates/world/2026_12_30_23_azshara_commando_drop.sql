-- Azshara (Legion port, scope C3), Commando Drop 24434: the stone's texts, the reward scene, the way back to Valormok.
-- MoP (2026_12_16_65) and (2026_12_17_96), in Legion's schema. Legion had none of it: 36918 without menu,
-- AI or spell_target_position rows, menus 10852 / 10844 without gossip_menu rows (npc_text 15063 and 15036 exist).
-- Sources as on MoP (wiki "Upon completion" notes, DBC 69588-69598, broadcast texts 36738-36743, 36756-36758); positions,
-- timing and the immune squad are MoP's own design. Texts copied from 5.4.8 broadcast_text.

-- 1. Texts and menus. QUESTSTATE (MoP type 47) does not exist in Legion: "in the log" is QUESTTAKEN 9 or QUEST_COMPLETE 28.
DELETE FROM `npc_text` WHERE `ID` IN (15064, 15065);
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (15064,1,36738,0),(15065,1,36740,0);
DELETE FROM `gossip_menu` WHERE (`MenuID` = 10853 AND `TextID` IN (15064, 15065)) OR (`MenuID` = 10852 AND `TextID` = 15063) OR (`MenuID` = 10844 AND `TextID` = 15036);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10853,15064),(10853,15065),(10852,15063),(10844,15036);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10853;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10853,0,0,'<Use the stone to teleport back to Valormok.>',36739,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14, 15) AND `SourceGroup` = 10853;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10853,15064,0,0,9,0,24434,0,0,1,0,'','Lorekeeper''s Summoning Stone - plain text unless Commando Drop is in the log (not in progress)'),
(14,10853,15064,0,0,28,0,24434,0,0,1,0,'','Lorekeeper''s Summoning Stone - plain text unless Commando Drop is in the log (not complete)'),
(14,10853,15065,0,0,9,0,24434,0,0,0,0,'','Lorekeeper''s Summoning Stone - refocus text while Commando Drop is in progress'),
(14,10853,15065,0,1,28,0,24434,0,0,0,0,'','Lorekeeper''s Summoning Stone - refocus text while Commando Drop is complete'),
(15,10853,0,0,0,8,0,24434,0,0,0,0,'','Lorekeeper''s Summoning Stone - teleport option after Commando Drop');

-- 2. The stone as MoP and both TDBs: menu 10853, immune to PC and NPC (0x300; Legion 0), speed_run 1.
UPDATE `creature_template` SET `gossip_menu_id` = 10853, `unit_flags` = `unit_flags` | 768, `speed_run` = 1, `AIName` = 'SmartAI' WHERE `entry` = 36918;

-- 3. Destinations (TARGET_DEST_DB; Legion's table has no effIndex column).
DELETE FROM `spell_target_position` WHERE `id` IN (69588,69589,69594,69595,69596,69597,69598);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(69588,1,3007.36,-4138.36,101.55,0.524),
(69589,1,2810.0,-3951.4,96.47,3.4),
(69594,1,2805.3,-3950.6,95.81,0.0),
(69595,1,2805.3,-3952.6,95.77,0.0),
(69596,1,2805.3,-3954.6,95.75,0.0),
(69597,1,2805.3,-3956.6,95.74,0.0),
(69598,1,2805.3,-3958.6,95.74,0.0);

-- 4. Lines.
DELETE FROM `creature_text` WHERE `CreatureID` IN (36924,36926,36928,36930);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36924,0,0,'Well done, $n! Now then, let me assemble the team...',12,0,100,0,0,0,36741,0,0,0,'Andorel''s Image - Commando Drop reward 1'),
(36924,1,0,'Very good. Whatever it is you boys do... Do a lot of it.',12,0,100,0,0,0,36742,0,0,0,'Andorel''s Image - Commando Drop reward 2'),
(36924,2,0,'Don''t forget, $n - you can now use the summoning stone to port yourself back to my location in Valormok! ',12,0,100,0,0,0,36743,0,0,0,'Andorel''s Image - Commando Drop reward 3'),
(36926,0,0,'Boom, baby!',12,0,100,0,0,0,36758,0,0,0,'Ticker - Commando Drop'),
(36928,0,0,'Okay, form it up! If it moves, shoot it. If it shoots... Move it!',12,0,100,0,0,0,36756,0,0,0,'Patch - Commando Drop'),
(36930,0,0,'Gassed up and good to go.',12,0,100,0,0,0,36757,0,0,0,'Grit - Commando Drop');

-- 5. The squad cannot be drawn into a fight: immune from the template, so before anything sees the summon (MoP:
--    the SmartAI flag came after the Lorekeeper beside the mark had already attacked). Summoned by 69594-69598 only, no spawns.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 768 WHERE `entry` IN (36926,36927,36928,36929,36930);

-- 6. Scripts. Removes: smart_scripts 36930/0/0-1 (Lob Fire 69375 on close, Flamethrower 69359: combat rows of a Grit that
--    is only ever this immune, passive cameo; they never ran, AIName was '').
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36924,36926,36927,36928,36929,36930);
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND `entryorguid` IN (36918,36924,36926,36927,36928,36929,36930)) OR (`source_type` = 9 AND `entryorguid` = 3692400);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36918,0,0,0,20,0,100,0,24434,0,0,0,0,11,69590,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lorekeeper''s Summoning Stone - On Quest ''Commando Drop'' Rewarded - Cast ''Force Player to Summon Andorel'' on Invoker'),
(36918,0,1,2,62,0,100,0,10853,0,0,0,0,11,69588,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lorekeeper''s Summoning Stone - On Gossip Option 0 Selected - Cast ''Teleport to Valormok'' on Invoker'),
(36918,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lorekeeper''s Summoning Stone - Linked - Close Gossip'),
(36924,0,0,1,54,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Andorel''s Image - On Just Summoned - Face Summoner'),
(36924,0,1,0,61,0,100,0,0,0,0,0,0,80,3692400,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Linked - Run Script (timer always)'),
(3692400,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Say Line 0 (to summoner)'),
(3692400,9,1,0,0,0,100,0,3000,3000,0,0,0,11,69594,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Ticker'''),
(3692400,9,2,0,0,0,100,0,0,0,0,0,0,11,69595,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Volt'''),
(3692400,9,3,0,0,0,100,0,0,0,0,0,0,11,69596,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Patch'''),
(3692400,9,4,0,0,0,100,0,0,0,0,0,0,11,69597,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Newt'''),
(3692400,9,5,0,0,0,100,0,0,0,0,0,0,11,69598,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Grit'''),
(3692400,9,6,0,0,0,100,0,2000,2000,0,0,0,84,0,0,0,0,0,0,19,36926,20,0,0,0,0,0,0,'Andorel''s Image - Script - Ticker Says Line 0'),
(3692400,9,7,0,0,0,100,0,3000,3000,0,0,0,84,0,0,0,0,0,0,19,36928,20,0,0,0,0,0,0,'Andorel''s Image - Script - Patch Says Line 0'),
(3692400,9,8,0,0,0,100,0,3000,3000,0,0,0,84,0,0,0,0,0,0,19,36930,20,0,0,0,0,0,0,'Andorel''s Image - Script - Grit Says Line 0'),
(3692400,9,9,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Say Line 1'),
(3692400,9,10,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Say Line 2 (to summoner)'),
(3692400,9,11,0,0,0,100,0,8000,8000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Despawn Self'),
(36926,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ticker - On Just Summoned - Set Passive'),
(36926,0,1,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ticker - Linked - Despawn after 23 s'),
(36927,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volt - On Just Summoned - Set Passive'),
(36927,0,1,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volt - Linked - Despawn after 23 s'),
(36928,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Patch - On Just Summoned - Set Passive'),
(36928,0,1,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Patch - Linked - Despawn after 23 s'),
(36929,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Newt - On Just Summoned - Set Passive'),
(36929,0,1,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Newt - Linked - Despawn after 23 s'),
(36930,0,0,1,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grit - On Just Summoned - Set Passive'),
(36930,0,1,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grit - Linked - Despawn after 23 s');

-- 7. The teleport row (event id 1) fires on a gossip select even for a hidden option (sGossipSelect runs before the menu
--    check): the same gate as the source-15 option condition, as source 22 (SourceGroup = event id + 1).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` = 36918 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,36918,0,0,8,0,24434,0,0,0,0,'','Lorekeeper''s Summoning Stone - the teleport row fires only for a player who has been rewarded Commando Drop');
