-- Gilneas, 26706 "Endgame": Tobias signals, a hippogryph carries the player to a static Orc Gunship above Keel Harbor,
-- Lorna's party boards it, Korm Bonegrind appears in the furnace room, the ship blows and a wyvern flies the player back.
-- MoP's final state (fork 38c50133 #479/#506, 3a018924, 68a526c8, 8f88be79, 87f6fd5f, 073ed82d). Deck frame and crew
-- positions = MoP's = Legion's own sniffed rows. Scripts in gilneas_endgame.cpp (same commit).

-- Quest: TDB 4.4.2 and 12.1.0 have QuestType 2; Legion's 0 made the quest auto-complete at Lorna (no event).
UPDATE `quest_template` SET `QuestType` = 2 WHERE `ID` = 26706;
-- Wowhead quest series: Endgame follows They Have Allies, But So Do We (Legion and TDB have no PrevQuestID).
UPDATE `quest_template_addon` SET `PrevQuestID` = 24681 WHERE `ID` = 26706;

-- Vehicles: Legion's 43751 (hippogryph flight) and 43713 (escape wyvern) have VehicleId 0, so 81877 / 81779 summon
-- them without seating the player. 7.3.5 Vehicle 641 / 983 exist (MoP values).
UPDATE `creature_template` SET `VehicleId` = 641, `AIName` = '', `ScriptName` = 'npc_hippogryph' WHERE `entry` = 43751;
UPDATE `creature_template` SET `VehicleId` = 983, `AIName` = '', `ScriptName` = 'npc_wyvern_endgame' WHERE `entry` = 43713;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_tobias_mistmantle_endgame' WHERE `entry` = 43749;
-- The flyers keep flying after they drop the rider (Creature::UpdateMovementFlags clears flight on a creature without a
-- Flight row once no player moves it): ground + disable gravity in the air. Legion has no row for either.
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (43751, 43713);
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`) VALUES
(43751, 1, 0, 1, 0, 0),
(43713, 1, 0, 1, 0, 0);
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_lorna_crowley_endgame' WHERE `entry` = 43566;
-- Korm stays out of the fight until Lorna's furnace beat (TDB 4.4.2 unit_flags 768; Legion 0).
UPDATE `creature_template` SET `unit_flags` = 768 WHERE `entry` = 43567;
-- The deck crew's immunities, as TDB 4.4.2 (Legion 0 on all four): Lorna runs the boarding and must not be killed by the
-- grunts (IMMUNE_TO_NPC 512); the sharpshooters are not player targets (IMMUNE_TO_PC 256); the Admiral and the Navigator
-- are the party's prisoners (768).
UPDATE `creature_template` SET `unit_flags` = 512 WHERE `entry` = 43566;
UPDATE `creature_template` SET `unit_flags` = 256 WHERE `entry` = 43703;
UPDATE `creature_template` SET `unit_flags` = 768 WHERE `entry` IN (43764, 43767);

-- Lorna 43727: on accepting 26706, Tobias says a waiting line (fork 38c50133 2026_10_04_39; Legion has no SmartAI on 43727).
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 43727;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 43727 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43727, 0, 0, 0, 19, 0, 100, 0, 26706, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 43749, 60, 0, 0, 0, 0, 0, 'Lorna Crowley - On Quest 26706 Accept - Tobias Mistmantle says a waiting line');

-- Hippogryph 43747 keeps Legion's sniffed spellclick 81877 (= TDB); only players on 26706 can click it.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 43747 AND `SourceEntry` = 81877;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 43747, 81877, 0, 0, 9, 0, 26706, 0, 0, 0, 0, '', 'Hippogryph - spellclick only while Endgame is taken');
DELETE FROM `spell_script_names` WHERE `spell_id` = 81877 AND `ScriptName` = 'spell_gilneas_summon_hippogryph';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (81877, 'spell_gilneas_summon_hippogryph');

-- The ship is there only while Endgame is taken (retail: the gunship flies in and is destroyed). Phase spell 74096
-- (aura 261, mask 0x2000000 = phasing.md's C2 reservation) from 26706 incomplete/complete until it is rewarded
-- (quest_end_status 43 = statuses the aura stays in, as 70695). The ship, its crew, Korm, the ropes and the explosives
-- move from Legion's 0x400000 (74093, 24681 rewarded, never ends) to 0x2000000, so the ship is gone after the turn-in.
DELETE FROM `spell_area` WHERE `spell` = 74096 AND `area` = 4714;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(74096, 4714, 26706, 26706, 0, 0, 0, 0, 2, 1, 10, 43);

-- Legion's transports row 24 (204423 "Orc Gunship", labelled "Boost Experience Horde Gunship", added by the update
-- 2026_02_26_boost_experience_transports for the Boost Experience map 1557) spawns for everyone on map 654: its TaxiPath
-- 2337 has all four nodes on 654, so TransportMgr treats it as a continent transport, parked at -1442 3215 z51, 42 yd
-- under the static ship, its hull (with collision) over Korm's furnace spot. Map 1557 can't get it from this row (instance
-- transports come from templates whose path is on that map), no TDB has it, and nothing else uses entry 204423 or guid 24.
DELETE FROM `transports` WHERE `guid` = 24 AND `entry` = 204423;

-- Static gunship (MoP 800100 after 073ed82d: type 14 map object; a WMO display on another type crashes the client).
-- Display 8253 is in Legion's vmaps/GameObjectModels.dtree (WMO), so the deck has server-side collision.
DELETE FROM `gameobject_template` WHERE `entry` = 800100;
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `size`, `VerifiedBuild`) VALUES (800100, 14, 8253, 'Orc Gunship', 1, 0);
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25926250 AND 25926253;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(25926250, 800100, 654, 4714, 4714, 1, 33554432, '', -1465.76, 3251.48, 93.84, 2.14335, 0, 0, 0.878003, 0.478655, 7200, 255, 1);
-- Legion's three Incendiary Explosives 204458 (47205-47207) hang mid-air where the moving ship was sniffed
-- (-1003 2385 z119.6, phaseMask 191 = the phase id typed into the mask): moved into the furnace room, deck phase.
UPDATE `gameobject` SET `position_x` = -1494.8164, `position_y` = 3296.5706, `position_z` = 104.2867, `orientation` = 2.14335, `rotation2` = 0.878003, `rotation3` = 0.478655, `phaseMask` = 33554432 WHERE `guid` = 47205 AND `id` = 204458;
UPDATE `gameobject` SET `position_x` = -1493.0065, `position_y` = 3297.7837, `position_z` = 104.2948, `orientation` = 2.14335, `rotation2` = 0.878003, `rotation3` = 0.478655, `phaseMask` = 33554432 WHERE `guid` = 47206 AND `id` = 204458;
UPDATE `gameobject` SET `position_x` = -1496.3229, `position_y` = 3294.965, `position_z` = 104.2769, `orientation` = 2.14335, `rotation2` = 0.878003, `rotation3` = 0.478655, `phaseMask` = 33554432 WHERE `guid` = 47207 AND `id` = 204458;
-- The two top-deck ropes (47147, 47208; phaseMask 191 -> deck phase) take the player to the rafters.
UPDATE `gameobject` SET `phaseMask` = 33554432 WHERE `guid` IN (47147, 47208) AND `id` = 204428;
UPDATE `gameobject_template` SET `ScriptName` = 'go_gilneas_gunship_rope' WHERE `entry` = 204428;

-- Korm (149789, mid-air at -962 2307 z120.6 where the moving ship was sniffed) to the furnace room (ShatterCore/MoP).
UPDATE `creature` SET `position_x` = -1436.3203, `position_y` = 3229.6905, `position_z` = 105.4304, `orientation` = 3.18799, `MovementType` = 0, `spawndist` = 0, `spawntimesecs` = 120, `phaseMask` = 33554432 WHERE `guid` = 149789 AND `id` = 43567;
-- Legion's deck spawns that match MoP's within 3.5 yd stay, in the Endgame phase; standing still, grunts respawn in 120 s (MoP).
UPDATE `creature` SET `phaseMask` = 33554432, `MovementType` = 0, `spawndist` = 0 WHERE `map` = 654 AND `guid` IN (149805, 149795, 149810, 149799, 149802, 149801, 149800, 149809, 149803, 149804, 149797, 149808, 149792, 149791, 149790, 149798, 149796, 149806, 149811, 149813, 149812, 149807, 149814, 149794, 149793);
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `id` = 42141 AND `guid` IN (149806, 149811, 149813, 149812);
-- Navigator 149786 floats at the flight end (-872 1666 z104.6, sniffed mid-flight): onto the deck (MoP 223310).
UPDATE `creature` SET `position_x` = -1492.48, `position_y` = 3297.94, `position_z` = 124.019, `orientation` = 4.90097, `MovementType` = 0, `spawndist` = 0, `phaseMask` = 33554432 WHERE `guid` = 149786 AND `id` = 43767;
-- Legion spawns of these entries left in mid-air by the moving-ship sniff, removed: 149787 (43764 at -876 1667 z105), 149788 (43793 at -997 2323 z144).
DELETE FROM `creature` WHERE `guid` IN (149787, 149788);
-- The rest of MoP's deck crew, which Legion lacks (Lorna 43566 has no Legion spawn at all).
DELETE FROM `creature` WHERE `guid` BETWEEN 146931600 AND 146931625;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146931600, 43791, 654, 4714, 4714, 1, 33554432, '', -1499.84, 3248.22, 103.942, 0.450382, 300, 0, 0),
(146931601, 43791, 654, 4714, 4714, 1, 33554432, '', -1442.63, 3269.33, 103.259, 3.67924, 300, 0, 0),
(146931602, 43703, 654, 4714, 4714, 1, 33554432, '', -1448.75, 3274.17, 183.791, 3.67924, 300, 0, 0),
(146931603, 43703, 654, 4714, 4714, 1, 33554432, '', -1492.13, 3247.8, 183.788, 0.659822, 300, 0, 0),
(146931604, 42141, 654, 4714, 4714, 1, 33554432, '', -1450.46, 3274.05, 183.789, 0.101316, 120, 0, 0),
(146931605, 42141, 654, 4714, 4714, 1, 33554432, '', -1493.51, 3249.3, 183.778, 5.79109, 120, 0, 0),
(146931606, 42141, 654, 4714, 4714, 1, 33554432, '', -1474.49, 3248.86, 178.72, 5.00569, 120, 0, 0),
(146931607, 42141, 654, 4714, 4714, 1, 33554432, '', -1459.93, 3260.24, 179.101, 5.00569, 120, 0, 0),
(146931608, 42141, 654, 4714, 4714, 1, 33554432, '', -1487.04, 3237.9, 183.829, 5.00569, 120, 0, 0),
(146931609, 42141, 654, 4714, 4714, 1, 33554432, '', -1480.53, 3283.47, 104.216, 5.00569, 120, 0, 0),
(146931610, 42141, 654, 4714, 4714, 1, 33554432, '', -1497.27, 3256.49, 129.571, 2.14335, 120, 0, 0),
(146931611, 42141, 654, 4714, 4714, 1, 33554432, '', -1472.57, 3232.76, 103.475, 2.14335, 120, 0, 0),
(146931612, 42141, 654, 4714, 4714, 1, 33554432, '', -1483.17, 3243.47, 103.081, 2.14335, 120, 0, 0),
(146931613, 42141, 654, 4714, 4714, 1, 33554432, '', -1458.74, 3273.7, 103.502, 2.14335, 120, 0, 0),
(146931614, 42141, 654, 4714, 4714, 1, 33554432, '', -1490.18, 3278.72, 104.102, 5.63401, 120, 0, 0),
(146931615, 42141, 654, 4714, 4714, 1, 33554432, '', -1447.29, 3209.93, 106.266, 2.14335, 120, 0, 0),
(146931616, 42141, 654, 4714, 4714, 1, 33554432, '', -1455.52, 3237.28, 100.673, 2.14335, 120, 0, 0),
(146931617, 42141, 654, 4714, 4714, 1, 33554432, '', -1443.07, 3252.09, 103.442, 2.14335, 120, 0, 0),
(146931618, 42141, 654, 4714, 4714, 1, 33554432, '', -1459.69, 3282.16, 129.533, 2.14335, 120, 0, 0),
(146931619, 42141, 654, 4714, 4714, 1, 33554432, '', -1483.85, 3237.61, 128.319, 2.14335, 120, 0, 0),
(146931620, 42141, 654, 4714, 4714, 1, 33554432, '', -1472.57, 3236.51, 127.826, 2.14335, 120, 0, 0),
(146931621, 42141, 654, 4714, 4714, 1, 33554432, '', -1446.6, 3249.2, 127.773, 2.14335, 120, 0, 0),
(146931622, 43566, 654, 4714, 4714, 1, 33554432, '', -1469.53, 3257.18, 178.637, 2.14335, 300, 0, 0),
(146931623, 43703, 654, 4714, 4714, 1, 33554432, '', -1469.15, 3249.14, 178.637, 2.14335, 300, 0, 0),
(146931624, 43651, 654, 4714, 4714, 1, 33554432, '', -1471.44, 3252.87, 178.637, 2.19571, 300, 0, 0),
(146931625, 43651, 654, 4714, 4714, 1, 33554432, '', -1436.34, 3255.14, 183.869, 2.19571, 300, 0, 0);

-- Texts. Legion's 43566 rows are nine copies of GroupID 3 / ID 0 (English and German mixed): a random one of them
-- would play for every beat. Replaced by the TDB groups 0-6 with Legion's BroadcastTextIDs, plus MoP's group 7 "Attack!".
-- Legion's SpellID 94504 / 94505 (Play Gilneas Finale C / D: music) on the rappel and downstairs lines are kept.
DELETE FROM `creature_text` WHERE `CreatureID` = 43566;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `SpellID`, `comment`) VALUES
(43566, 0, 0, 'Secure the rafters!', 14, 0, 100, 0, 0, 19688, 43697, 0, 'Lorna Crowley - Endgame boarding'),
(43566, 1, 0, 'I want two sharpshooters to stay behind and cover the deck.  Everyone else, use the ropes to rappel down.  Let''s give them hell!', 14, 0, 100, 0, 0, 19689, 43698, 94504, 'Lorna Crowley - Endgame boarding'),
(43566, 2, 0, 'Hands up, greenskins!  My men will give you your new bearing.  You try anything funny and we''ll fill you with lead.', 14, 0, 100, 0, 0, 19690, 43817, 0, 'Lorna Crowley - Endgame boarding'),
(43566, 3, 0, 'The rest of you, follow me downstairs!', 14, 0, 100, 0, 0, 19691, 43818, 94505, 'Lorna Crowley - Endgame boarding'),
(43566, 4, 0, 'We''ve got the explosives  in the furnace room.  Just hold them off now!', 12, 0, 100, 0, 0, 19692, 43699, 0, 'Lorna Crowley - Endgame boarding'),
(43566, 5, 0, 'That''s... one big orc.', 12, 0, 100, 0, 0, 19693, 44221, 0, 'Lorna Crowley - Endgame boarding'),
(43566, 6, 0, 'It''s about to blow, jump on the Wyverns!', 14, 0, 100, 0, 0, 19694, 44222, 0, 'Lorna Crowley - Endgame boarding'),
(43566, 7, 0, 'Attack!', 14, 0, 100, 0, 0, 0, 0, 0, 'Lorna Crowley - Endgame boarding');
DELETE FROM `creature_text` WHERE `CreatureID` = 43767 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `comment`) VALUES (43767, 0, 0, 'Dabu?', 12, 1, 100, 0, 0, 0, 0, 'Navigator - Hands up, greenskins');
-- Tobias: Legion has only group 3 "Hop on a hippogryph" (BT 43814). Groups 0-2 as MoP (BTs 43815/43816/43837-43840, 43813).
DELETE FROM `creature_text` WHERE `CreatureID` = 43749;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextId`, `comment`) VALUES
(43749, 0, 0, 'We must wait for the right time to strike!', 12, 0, 100, 0, 0, 0, 43815, 'Tobias Mistmantle - Endgame'),
(43749, 0, 1, 'We must bide our time.  They won''t know what hit them.', 12, 0, 100, 0, 0, 0, 43816, 'Tobias Mistmantle - Endgame'),
(43749, 0, 2, 'We''ll set flight once everyone is ready.', 12, 0, 100, 0, 0, 0, 43837, 'Tobias Mistmantle - Endgame'),
(43749, 0, 3, 'Patience, friends.  We will strike soon.', 12, 0, 100, 0, 0, 0, 43838, 'Tobias Mistmantle - Endgame'),
(43749, 0, 4, 'Hold your horses, friend.  We''ll hit them when we''re all ready.', 12, 0, 100, 0, 0, 0, 43839, 'Tobias Mistmantle - Endgame'),
(43749, 0, 5, 'Let''s give everyone time to gather.  We''ll need a handful of people to come with us.', 12, 0, 100, 0, 0, 0, 43840, 'Tobias Mistmantle - Endgame'),
(43749, 1, 0, 'Hop on a hippogryph, now''s our chance!', 12, 0, 100, 0, 0, 16419, 43814, 'Tobias Mistmantle - Endgame'),
(43749, 2, 0, 'Time to go!', 12, 0, 100, 0, 0, 0, 43813, 'Tobias Mistmantle - Endgame');
