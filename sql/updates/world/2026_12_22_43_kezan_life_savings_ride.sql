-- Kezan: Life Savings (14126) - "Okay, Sassy, I'm ready to go." makes Sassy drive the player to the Trade Prince's yacht in the
-- Hot Rod; a Rope Ladder in the water and the Last Chance Yacht Boarding Mortar on the dock put a player who fell in or walked
-- there on the deck. (Sassy's "We gotta finish up here..." text from 447 on is 2026_12_24_23.)
--
-- Legion: Sassy 34668 uses menu 10547 (text 14590 "Hey there, boss...") with no option (the option exists only on menu 12494,
-- which no creature uses); nothing starts the Hot Rod (37676 VehicleId 0, no script, no accessory, no texts for 37680); the
-- Rope Ladder 201791 is not spawned; 92629 (mortar 207355) is a bare SCRIPT_EFFECT with no script. The yacht's deck can't be
-- reached on foot (the 2010-12-08 hotfix added the ladder and the mortar for that), so 14126 can't be handed in.
-- Sourced: menu 10547 = Sassy's menu in TDB 4.4.2 and 12.1 (creature_template_gossip); option text BroadcastText 37228; 7.3.5 DB2 spells 70319 -> 70321 (SUMMON 37676, SummonProperties 1621 = vehicle,
-- ride 66724 "Sassy's Driving" seat 1), 70330 knockback, 70389 / 92629 ladder and
-- mortar covers, 70390 Rope Ladder jump; Sassy's ride lines BT 37256-37259; the ladder spot TDB 4.4.2 / 12.1 guid 223087.
-- Ours (MoP): Vehicle 592 for 37676 (MoP is its only witness: TDB 4.4.2 and 12.1 have VehicleId 0;
-- 592's seats fit - 6986 driver, 7006 passenger with CAN_CONTROL in 7.3.5), the C++ ride (npc_life_savings_hot_rod), the knockback targets, 70390's destination
-- (LoA's own spell_target_position, no TDB row), the mortar using the ladder's jump.
-- Ours too: the negative NEAR_CREATURE gate below. Legion rows kept: Sassy's smart_scripts 0-16 (new rows use 17/18); menu 10547
-- text 14590.

-- The option, only while Life Savings is complete (it completes on accept: StartItem 49866 is its objective), and only at the
-- KTC Headquarters copy: the yacht copy (KP's 2026_12_22_54, same entry and menu) stands 8 yd from the Trade Prince 35222 (the
-- quest ender on the deck), the HQ copy 41 yd from the only other one near (189842, on the HQ balcony 15 yd higher). Legion's
-- CONDITION_OBJECT_ENTRY has no guid parameter (MoP picks the spawn by guid); this negative NEAR_CREATURE on the player is ours.
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10547 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10547,0,0,'Okay, Sassy, I''m ready to go.',37228,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10547 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10547,0,0,0,28,0,14126,0,0,0,0,'','Sassy Hardwrench: "Okay, Sassy, I''m ready to go." while Life Savings is complete'),
(15,10547,0,0,0,29,0,35222,20,0,1,0,'','Sassy Hardwrench: "Okay, Sassy, I''m ready to go." not on the yacht (no Trade Prince Gallywix within 20 yd)');

-- The option makes Sassy force the player to summon the Hot Rod (70319 -> 70321). Source-22 condition too: sGossipSelect runs
-- before the menu check (runtime-ai, Arathi).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34668 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=34668 AND `source_type`=0 AND `id` IN (17,18);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34668,0,17,18,'',62,0,100,0,10547,0,0,0,0,11,70319,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Gossip Option 0 Selected - Cast Life Savings: Force Cast Summon the Hot Rod on Invoker'),
(34668,0,18,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - Linked - Close Gossip');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=18 AND `SourceEntry`=34668 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,18,34668,0,0,28,0,14126,0,0,0,0,'','Sassy Hardwrench: the Hot Rod only while Life Savings is complete'),
(22,18,34668,0,0,29,0,35222,20,0,1,0,'','Sassy Hardwrench: the Hot Rod not on the yacht (no Trade Prince Gallywix within 20 yd)');

-- 70321 summons the car at a nearby Sassy; 70330 knocks over only the crowd on the route (Kezan Citizens, the dock's Villa Mooks).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (70321,70330);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,70321,0,0,31,0,3,34668,0,0,0,'','Life Savings: Summon the Hot Rod - at Sassy Hardwrench'),
(13,1,70330,0,0,31,0,3,35063,0,0,0,'','Life Savings: Hot Rod - Knockback - Kezan Citizen'),
(13,1,70330,0,1,31,0,3,35075,0,0,0,'','Life Savings: Hot Rod - Knockback - Kezan Citizen'),
(13,1,70330,0,2,31,0,3,49218,0,0,0,'','Life Savings: Hot Rod - Knockback - Villa Mook (dock)');

-- The car: a vehicle (a VehicleId 0 summon seats nobody), its C++ AI, Sassy at the wheel. Legion seats an accessory only through
-- the vehicle's spellclick (Vehicle::InstallAccessory -> HandleSpellClick): the click row stays, limited to the Sassy accessory.
UPDATE `creature_template` SET `VehicleId`=592, `AIName`='', `ScriptName`='npc_life_savings_hot_rod' WHERE `entry`=37676;
DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura`=37676;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`,`accessory_entry`,`seat_id`,`offsetX`,`offsetY`,`offsetZ`,`offsetO`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(37676,37680,0,0,0,0,0,1,'Hot Rod - Sassy Hardwrench',6,30000);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=37676;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(37676,46598,1,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=37676;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,37676,46598,0,0,31,0,3,37680,0,0,0,'','Hot Rod: only the Sassy accessory boards by click (the player boards through 70321''s ride spell)');

-- Sassy at the wheel (37680): BroadcastText 37256-37259 (Text1 = female). Spoken to the rider only by the C++ (whisper type or a
-- per-player send: Legion has no per-row text range).
DELETE FROM `creature_text` WHERE `CreatureID`=37680 AND `GroupID` IN (0,1,2,3);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(37680,0,0,'We''ll have to go around.',12,0,100,0,0,0,37257,0,0,0,'Sassy Hardwrench (Hot Rod) - Life Savings ride, the Kaja''Cola balloon'),
(37680,1,0,'OUT OF THE WAY!',14,0,100,0,0,0,37258,0,0,0,'Sassy Hardwrench (Hot Rod) - Life Savings ride'),
(37680,2,0,'Here we are, safe and... OH NO! We''ve been double-crossed!',12,0,100,0,0,0,37259,0,0,0,'Sassy Hardwrench (Hot Rod) - Life Savings ride, on the deck'),
(37680,3,0,'Hang on! I''m putting the pedal to the metal!!!',12,0,100,0,0,0,37256,0,0,0,'Sassy Hardwrench (Hot Rod) - Life Savings ride, setting off');

-- Chip (to a female) / Candy (to a male) on the deck; group 3 is free on both. Said by the yacht copies KP's 2026_12_22_54 spawns
-- (146993303 Chip, 146993309 Candy), to the arriving player only (the C++ sends it to him).
DELETE FROM `creature_text` WHERE `CreatureID` IN (35053,35054) AND `GroupID`=3;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35053,3,0,'We''re through, $n! I''m with Chip now.',12,0,100,0,0,0,49306,0,0,0,'Candy Cane - Life Savings, to a male player on the yacht'),
(35054,3,0,'We''re through, $n! I''m with Candy now.',12,0,100,0,0,0,49307,0,0,0,'Chip Endale - Life Savings, to a female player on the yacht');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (70330,70389,92629);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70330,'spell_life_savings_hot_rod_knockback'),
(70389,'spell_life_savings_yacht_boarding'),
(92629,'spell_life_savings_yacht_boarding');

-- 70390 "Life Savings: Rope Ladder" (JUMP_DEST to DEST_DB): the deck (LoA's row; no TDB row: ours).
DELETE FROM `spell_target_position` WHERE `id`=70390;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(70390,648,-7861.07,1831.74,8.12,0);

-- The Rope Ladder 201791 in the water beside the yacht (TDB guid 223087) is spawned by KP's 2026_12_22_54 (guid 25951521,
-- 384 layer): not here, or two ladders stand on one spot.
