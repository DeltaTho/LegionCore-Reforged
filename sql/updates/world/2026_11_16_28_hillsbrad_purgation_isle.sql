-- Hillsbrad Foothills: The Road to Purgation 28375 (Kasha flies the player and Orkus to Purgation Isle), They Will Never
-- Expect This... 28397 (Orkus goes with the player on the isle) and Heroes of the Horde! 28400 (the event Orkus leads the
-- player to the Stormpike camp, Kasha carries the player and the dying Orkus to Tarren Mill), and Kasha at every stage.
-- Legion before: nothing of it. 28375 has SpecialFlags 2 and nothing credits it; its ender and 28397's giver/ender, Orkus
-- 48470, and 28400's giver 48503 are summons in 7.3.5 (Summon Orkus 90132 / 90205) with no spawn and nothing summoning
-- them; the landed Kasha 48471 and the Tarren Mill Kasha 48576 have no spawn; Kasha 48467/48504's templates have VehicleId
-- 0, so Summon Kasha 90123/90278 would seat nobody. The chain stopped at 28375.
-- 7.3.5 DB2 (same as 5.4.8): 90123 Summon Kasha (48467, SummonProperties 3038, ride 90122 = control vehicle + quest
-- invisibility 4 on the rider + phase 348), Vehicle 1329 (seat 9109 CAN_CONTROL = Orkus, 9110 passenger = player); 90130
-- Purgation Isle Summon Controller I (area group 2852 = area 896; dummy + 30 s periodic Orkus Broadcast 90129), 90132
-- Summon Orkus 48470 (SummonProperties 3045, ally guardian); 90206 Controller II (area group 2822 = zone 267), 90205 Summon
-- Orkus 48503 (3081, personal); 90278 Summon Kasha 48504 (3079, personal), Vehicle 1332 (9114 CAN_CONTROL, 9115 passenger);
-- 90115/90117 Detect/Apply Quest Invis Zone 4 (landed Kasha), 90116/90119 Zone 5 (Tarren Mill Kasha); 82061 Commanding
-- Shout (+2500 health). Lines: broadcast_text 48671, 48675, 48698-48719, 48744-48803, 48757-48759 (hotfixes_legion, frFR too).
-- Scripts: zone_hillsbrad_purgation.cpp (C++). Ported-From: b179e298 (986_73), ad710e94, bfadb4bd, 2bb9385b, 21ce4a00,
-- 9a074565, 9ad31cde, 17b0a4a9, 7436a1fe (landed Kasha stays put).
-- The Kasha flights credit through CompleteQuest (the scene base's CreditSceneQuest), so the spell_area rows below follow at
-- once (Legion's AreaExploredOrEventHappens alone never re-checks them for a quest without objectives); the perched Kasha's
-- detection 90116 is taken off again by the script until the flying Kasha has settled on the roof (as MoP showed it).
-- Legion keeps: the actors' and Kashas' factions (48485/48507/48508/48515 faction 1802: hostile to Orkus' 29 and to Horde
-- players, as MoP's 1216/2173; 48504/48576 faction 1801), levels and the Battle Master's plans drop (64307, 99.9%).

-- 1. The Road to Purgation: Orkus' option (gossip 12430 option 0, "I am ready for Purgation Isle." 48689, while 28375 is in
-- progress; the menu's texts are in 2026_11_16_25) has the player cast Summon Kasha
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12430 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12430, 0, 0, 'I am ready for Purgation Isle.', 48689, 0, 0, 0, 0, NULL, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12430 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12430, 0, 0, 0, 9, 0, 28375, 0, 0, 0, 0, '', 'Kingslayer Orkus: ride option while The Road to Purgation is in progress');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 48218 AND `source_type` = 0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48218, 0, 2, 3, '', 62, 0, 100, 0, 12430, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Gossip Option 0 Selected - Close Gossip'),
(48218, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 90123, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - Linked - Invoker Cast ''Summon Kasha'' (The Road to Purgation)');
-- Summon Kasha's spots: on the beach beside Orkus (90123) and in the sky north-east of the Stormpike camp (90278). Ours.
DELETE FROM `spell_target_position` WHERE `id` IN (90123, 90278);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(90123, 0, -923.0, -583.5, 3.2, 2.0),
(90278, 0, -1270.0, 575.0, 130.0, 3.9);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (90122, 90123, 90130, 90206);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(90122, 'spell_hillsbrad_ride_to_purgation'),
(90122, 'spell_hillsbrad_scene_camera_ride'),
(90123, 'spell_hillsbrad_summon_kasha_road_to_purgation'),
(90130, 'spell_hillsbrad_purgation_isle_summon_controller'),
(90206, 'spell_hillsbrad_purgation_isle_summon_controller_heroes');
UPDATE `creature_template` SET `VehicleId` = 1329, `AIName` = '', `ScriptName` = 'npc_hillsbrad_kasha_road_to_purgation' WHERE `entry` = 48467;
UPDATE `creature_template` SET `VehicleId` = 1332, `AIName` = '', `ScriptName` = 'npc_hillsbrad_kasha_heroes' WHERE `entry` = 48504;
UPDATE `creature_template` SET `gossip_menu_id` = 0, `AIName` = '', `ScriptName` = 'npc_hillsbrad_orkus_purgation_isle' WHERE `entry` = 48470;
UPDATE `creature_template` SET `gossip_menu_id` = 12440, `AIName` = '', `ScriptName` = 'npc_hillsbrad_orkus_heroes' WHERE `entry` = 48503;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_hillsbrad_purgation_actor' WHERE `entry` IN (48485, 48507, 48508, 48515);

-- 2. Kasha at each stage (Apply Quest Invis on the spawn, Detect through spell_area; status masks as TrinityCore):
--   landed on Purgation Isle (area 896) from 28375 complete until 28400 is complete; perched over Cromush in Tarren Mill
--   (area 272) from 28400 complete on. Both spawns are LoA's (no TDB has a Kasha): the landed one waits where the Road to
--   Purgation flight comes down (ours, stays put), the perched one on the roof above Cromush.
DELETE FROM `creature` WHERE `guid` IN (146950202, 146950203);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146950202, 48471, 0, 267, 896, 1, 1, '', -1234.18, 424.323, 3.01344, 1.72788, 300, 0, 0),
(146950203, 48576, 0, 267, 272, 1, 1, '', -21.1076, -933.026, 71.5233, 0.380397, 300, 0, 0);
DELETE FROM `creature_addon` WHERE `guid` IN (146950202, 146950203);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(146950202, 0, 0, 0, 1, 0, '90117'),
(146950203, 0, 0, 50331648, 1, 455, '90119');
DELETE FROM `spell_area` WHERE `spell` IN (90115, 90116, 90130, 90206);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(90115, 896, 28375, 28400, 0, 0, 0, 0, 2, 1, 66, 9),
-- 3. The two Orkuses: Controller I on Purgation Isle from 28375 complete until 28397 is rewarded (the companion 48470);
--    Controller II in Hillsbrad from 28397 rewarded until 28400 is complete (the event Orkus 48503). Ours (no TDB has them).
(90130, 896, 28375, 28397, 0, 0, 0, 0, 2, 1, 66, 11),
(90206, 267, 28397, 28400, 0, 0, 0, 0, 2, 1, 64, 9),
(90116, 272, 28400, 0, 0, 0, 0, 0, 2, 1, 66, 0);

-- 4. Heroes of the Horde! gossip of the event Orkus (menu 12440, unused id between Ruberick's and Harrison Jones' menus;
-- npc_text 17492 as on MoP, free in Legion): "Are you ready?" 48758 and "I'm ready, Orkus. Let's do this!" 48759, while
-- 28400 is in progress and only on Purgation Isle (the script checks the same). 28400's only starter is 48503 (2026_11_16_20).
DELETE FROM `npc_text` WHERE `ID` = 17492;
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES
(17492, 1, 48758, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 12440 AND `TextID` = 17492;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES (12440, 17492);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12440 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12440, 0, 0, 'I''m ready, Orkus. Let''s do this!', 48759, 0, 0, 0, 0, NULL, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 12440 AND `SourceEntry` = 17492;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12440 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 12440, 17492, 0, 0, 9, 0, 28400, 0, 0, 0, 0, '', 'Kingslayer Orkus: "Are you ready?" while Heroes of the Horde! is in progress'),
(15, 12440, 0, 0, 0, 9, 0, 28400, 0, 0, 0, 0, '', 'Kingslayer Orkus: start option while Heroes of the Horde! is in progress'),
(15, 12440, 0, 0, 0, 23, 0, 896, 0, 0, 0, 0, '', 'Kingslayer Orkus: start option only on Purgation Isle');

-- 5. Lines. Legion's creature_text has no TextRange: the scripts send the lines of the player's own Orkus, Vanndar and of
-- Cromush to that player only (TalkToPlayer, zone_hillsbrad_scene.h); Cromush's groups 20-26 (scope C uses group 10).
DELETE FROM `creature_text` WHERE `CreatureID` = 48470 AND `GroupID` IN (0, 1, 2);
DELETE FROM `creature_text` WHERE `CreatureID` = 48503 AND `GroupID` BETWEEN 0 AND 16;
DELETE FROM `creature_text` WHERE `CreatureID` = 48508 AND `GroupID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 48545 AND `GroupID` BETWEEN 20 AND 26;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48470, 0, 0, 'TO PURGATION ISLE, KASHA! RIDE LIKE THUNDER!', 14, 0, 100, 0, 0, 0, 48671, 0, 0, 0, 'Kingslayer Orkus - The Road to Purgation, take-off'),
(48470, 1, 0, '|cFFFFFFFF$n, Orkus and Kasha flew off to Purgation Isle...|r', 42, 0, 100, 0, 0, 0, 48675, 0, 0, 0, 'Kingslayer Orkus - The Road to Purgation, to the rider'),
(48470, 2, 0, 'This place reeks of evil. It must be purged!', 12, 0, 100, 0, 0, 0, 48698, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 1, 'Worgen and dwarves working together... What has this world come to?', 12, 0, 100, 0, 0, 0, 48702, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 2, 'I am sorry that I called you puny, $n. When we first met I thought you just another one of Darthalia''s pawns.', 12, 0, 100, 0, 0, 0, 48705, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 3, '$n, you and I are friends.', 12, 0, 100, 0, 0, 0, 48706, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 4, 'Garrosh Hellscream: great warchief or greatest warchief?', 12, 0, 100, 0, 0, 0, 48708, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 5, 'Don''t get me wrong, $n, I like Thrall. He was a strong leader, but I don''t think he was cut out to lead the Horde. Not in a time of war!', 12, 0, 100, 0, 0, 0, 48709, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 6, 'Did I ever tell you about the time I met Varok Saurfang? I asked him to sign my massive pectoral muscles. He backhanded me instead, which is why I sometimes forget things now. It was totally worth it.', 12, 0, 100, 0, 0, 0, 48710, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 7, 'Varian Wrynn... I saw him fight once at Dire Maul. He killed five feral scar yetis with his bare hands. Pretty good for a human, no?', 12, 0, 100, 0, 0, 0, 48711, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 8, 'I wasn''t there, but I heard that Sylvanas died in Silverpine and that her precious val''kyr resurrected her at the cost of their own lives. Know anything about it?', 12, 0, 100, 0, 0, 0, 48712, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 9, 'If Ivar Bloodfang is here, where is Darius Crowley?', 12, 0, 100, 0, 0, 0, 48713, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 10, 'I liked the worgen better when they were a disorganized mess that you''d run into in small packs. This new Gilnean worgen alliance is much more difficult to deal with.', 12, 0, 100, 0, 0, 0, 48714, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 11, '$n, just between you and me, I never saw the fall of the Lich King. And... well... I''ve never been to Ulduar. I... well... I am a dungeon explorer. Yes. I prefer exploring dungeons with allies. The pay is excellent and the risk is low.', 12, 0, 100, 0, 0, 0, 48715, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 12, 'Hillsbrad has changed. Back in my day Hillsbrad was a place of constant battle. The humans and dwarves of Southshore would constantly attack the Horde at Tarren Mill. There were days when you could look out past the intersection at Darrow Hill and see a thousand people battling. Glory days, $n - they''ll pass you by.', 12, 0, 100, 0, 0, 0, 48716, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 13, 'I found Kasha in Icecrown. She was injured and dying. I managed to carry her back to the Shadow Vault where the death knights helped nurse her back to health. We are now the best of friends.', 12, 0, 100, 0, 0, 0, 48717, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 14, 'I have heard tale of the Maelstrom itself opening up, threatening to devour the world. Could you imagine such a thing?', 12, 0, 100, 0, 0, 0, 48718, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48470, 2, 15, 'If we stop these dwarves and worgen we will be celebrated as great heroes of the Horde!', 12, 0, 100, 0, 0, 0, 48719, 0, 0, 0, 'Kingslayer Orkus - Purgation Isle companion, Orkus Broadcast'),
(48503, 0, 0, 'STOP! GET DOWN, $n!', 12, 0, 100, 0, 0, 0, 48744, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, at the camp'),
(48503, 1, 0, 'Look there, near the map table! The Stormpike Battle Master holds the Alliance battle plans!', 12, 0, 100, 0, 0, 0, 48747, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!'),
(48503, 2, 0, 'CAREFUL! Vanndar, Balinda and Bloodfang are right there also.', 12, 0, 100, 0, 0, 0, 48745, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!'),
(48503, 3, 0, ' I... I have a plan of my own.', 12, 0, 100, 0, 0, 0, 48752, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!'),
(48503, 4, 0, 'I will kill the guard at the table and then I will draw the attention of the trio.', 12, 0, 100, 0, 0, 0, 48753, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!'),
(48503, 5, 0, 'While I have them distracted you get the plans from the guard''s corpse. I will call Kasha to pick you up as soon as I see you get the plans.', 12, 0, 100, 0, 0, 0, 48754, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!'),
(48503, 6, 0, 'Do not worry about Orkus, $n. I... I will be fine.', 12, 0, 100, 0, 0, 0, 48755, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!'),
(48503, 7, 0, 'CAN YOU SMELL WHAT THE LOK''TAR IS COOKIN''?!', 14, 0, 100, 0, 0, 0, 48764, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, attacks'),
(48503, 8, 0, 'GET THE PLANS AND GO!', 14, 0, 100, 0, 0, 0, 48765, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, Battle Master dead'),
(48503, 9, 0, 'KASHA, GET $P OUT OF HERE!', 14, 0, 100, 0, 0, 0, 48769, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, player has the plans'),
(48503, 10, 0, 'FORGET ABOUT ME, KASHA! GO!', 14, 0, 100, 0, 0, 0, 48771, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, Kasha comes for him'),
(48503, 11, 0, 'K... Kasha... you... came back for me...', 12, 0, 100, 0, 0, 0, 48772, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, flight'),
(48503, 12, 0, 'I... I never knew anyone like you. You saved me, $p. More than once. I... I know it''s selfish, but I have something to ask of you.', 12, 0, 100, 0, 0, 0, 48773, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, flight'),
(48503, 13, 0, ' Please take care of Kasha. Make sure she finds a cold place to live.', 12, 0, 100, 0, 0, 0, 48779, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, flight'),
(48503, 14, 0, 'You are the best friend that Orkus has ever had, $p. *Orkus coughs*', 12, 0, 100, 0, 0, 0, 48778, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, flight'),
(48503, 15, 0, 'Somewhere safe...', 12, 0, 100, 0, 0, 0, 48774, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, last words'),
(48503, 16, 0, 'Tell me when you are ready and we will go!|TInterface\\GossipFrame\\GOSSIPGOSSIPICON.blp:32|t', 12, 0, 100, 0, 0, 0, 48757, 0, 0, 0, 'Kingslayer Orkus - Heroes of the Horde!, waits for the player''s word'),
(48508, 0, 0, 'There''s no gettin'' away this time, orc! You''ve sung your last lok''tar!', 14, 0, 100, 0, 0, 0, 48788, 0, 0, 0, 'Vanndar Stormpike - Heroes of the Horde!'),
(48545, 20, 0, 'What happened? What have you got in your hands there?', 12, 0, 100, 0, 0, 0, 48797, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!, Kasha lands'),
(48545, 21, 0, '%s reads the Alliance battle plan.', 16, 0, 100, 0, 0, 0, 48798, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!'),
(48545, 22, 0, 'He... He died to get this here?', 12, 0, 100, 0, 0, 0, 48799, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!'),
(48545, 23, 0, '%s lifts Orkus'' lifeless body up.', 16, 0, 100, 0, 0, 0, 48800, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!'),
(48545, 24, 0, 'Do not mourn Orkus. He died with honor... with pride. He died a hero of the Horde.', 12, 0, 100, 0, 0, 0, 48801, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!'),
(48545, 25, 0, 'From Lordaeron to Kalimdor, they will know his name and they will sing songs of glory, praising the fallen champion of the Horde.', 12, 0, 100, 0, 0, 0, 48802, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!'),
(48545, 26, 0, 'Know that what you did will save hundreds, maybe thousands of lives. You are also a true hero of the Horde, $n.', 12, 0, 100, 0, 0, 0, 48803, 0, 0, 0, 'High Warlord Cromush - Heroes of the Horde!');
