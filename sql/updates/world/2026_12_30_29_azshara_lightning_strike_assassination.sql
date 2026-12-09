-- Azshara: Lightning Strike Assassination (14464). Slinky Sharpshiv takes the player up the outside of the northern tower in
-- three stages, fights Captain Grunwald beside him, arms a barrel, and glides down with him hanging under her parachute while
-- the tower top blows up (npc_azshara_slinky_sharpshiv, npc_azshara_tower_seat, player_azshara_tower_login in
-- zone_azshara.cpp). This file is her lines, her menu, the seats' flags and scripts, the rappel and parachute spells' targets
-- and the barrel's spot. Legion had none of it: no menu, AI, text or conditions; Grunwald could only be reached on foot.
-- Not ported: Grunwald's MoP flags_extra NO_PLAYER_DAMAGE_REQ (0x400000 is EVENT_LOOT here); the script makes the runner
-- his loot recipient and gives him the player-damage share Legion's loot needs (Creature::IsDamageEnoughForLootingAndReward).
-- Locales: lines 0-3, the menu text and the option carry broadcast texts (client-localised); lines 4-6 are MoP's own, English
-- only (no frFR rows exist for 36729 or menu 10846).

-- 1. Slinky's lines (5.4.8 broadcast_text 36641, 36645-36647, female text; 4-6 are MoP's own).
DELETE FROM `creature_text` WHERE `CreatureID` = 36729;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36729,0,0,'Follow my lead, $n!',12,0,100,0,0,0,36641,0,0,0,'Slinky Sharpshiv - 14464 accepted'),
(36729,1,0,'Grab the Captain''s head - I''m arming the explosives.',12,0,100,0,0,0,36645,0,0,0,'Slinky Sharpshiv - Grunwald dead'),
(36729,2,0,'Okay, this place is set to blow. Let''s get out of here!',12,0,100,0,0,0,36646,0,0,0,'Slinky Sharpshiv - explosives placed'),
(36729,3,0,'Hop on!',12,0,100,0,0,0,36647,0,0,0,'Slinky Sharpshiv - parachute ready'),
(36729,4,0,'Not yet, $n. The Captain isn''t at his post. Stay close - we go up the moment he''s back.',12,0,100,0,0,0,0,0,0,0,'Slinky Sharpshiv - MoP own: Grunwald is dead, the run waits'),
(36729,5,0,'One at a time, $n. I''ll be right with you.',15,0,100,0,0,0,0,0,0,0,'Slinky Sharpshiv - MoP own: another runner is waiting'),
(36729,6,0,'That''s it for this run, $n. Come and see me at the bottom when you want another go.',12,0,100,0,0,0,0,0,0,0,'Slinky Sharpshiv - MoP own: the run is given up');

-- 2. Gossip.
DELETE FROM `npc_text` WHERE `ID` = 15018;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (15018,1,36643,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10846;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10846,15018);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10846;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10846,0,0,'I''m ready, Slinky. Let''s do this.',36644,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10846 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10846,0,0,0,9,0,14464,0,0,0,0,'','Slinky - "I''m ready" needs Lightning Strike Assassination incomplete'),
(15,10846,0,0,0,2,0,49540,1,0,1,0,'','Slinky - "I''m ready" hidden once Grunwald''s Head is in the bags');
UPDATE `creature_template` SET `gossip_menu_id` = 10846, `ScriptName` = 'npc_azshara_slinky_sharpshiv' WHERE `entry` = 36729;

-- 3. The tower seats and the two GrappleBunnies: not selectable and immune as TDB 12.1 = 4.4.2 = MoP (0x2000300; Legion 0;
--    F2 H-13), no gravity for the six seats, the scripts on the player's three. Their invisible display is forced by F2's
--    2026_12_30_66 (36716 has only the invisible one).
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 33555200 WHERE `entry` IN (36707,36738,36716,36718,36720,36753,36754,36755);
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (36716,36718,36720,36753,36754,36755);
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`) VALUES
(36716,0,0,1,0,0),
(36718,0,0,1,0,0),
(36720,0,0,1,0,0),
(36753,0,0,1,0,0),
(36754,0,0,1,0,0),
(36755,0,0,1,0,0);
-- 36755 (Slinky's last seat) too: Legion asks a leaving passenger's exit spot of the vehicle's AI only, so her roof spot is its.
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_tower_seat' WHERE `entry` IN (36716,36718,36720,36755);

-- 4. Rappel Up Building 69213-69215 and Geronimo! 69282 are TARGET_UNIT_NEARBY_ENTRY: each names its target.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (69213,69214,69215,69282);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69213,0,0,31,0,3,36716,0,0,0,'','Rappel Up Building (1) - Tower Scaling Vehicle Seat 01'),
(13,1,69214,0,0,31,0,3,36718,0,0,0,'','Rappel Up Building (2) - Tower Scaling Vehicle Seat 02'),
(13,1,69215,0,0,31,0,3,36720,0,0,0,'','Rappel Up Building (3) - Tower Scaling Vehicle Seat 03'),
(13,1,69282,0,0,31,0,3,36729,0,0,0,'','Geronimo! - seat the clicker on Slinky Sharpshiv');

-- 5. Arm Explosives 69265: where the barrel goes (the roof of the northern tower; MoP's own spot).
DELETE FROM `spell_target_position` WHERE `id` = 69265;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES (69265,1,2868.7,-4022.0,179.861,0);

-- 6. Sharpshiv's Parachute 36761: clicked with Geronimo! (the script gives it the spellclick flag when the rider may leave);
--    unit_flags as both TDBs (0x2000200 minus NOT_SELECTABLE, which would refuse the click: MoP has 0).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36761;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES (36761,69282,1,0,0);
