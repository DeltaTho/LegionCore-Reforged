-- Hillsbrad Foothills, Ruins of Southshore: Kingslayer Orkus is found drowning in the shallows (*Gurgle* HELP! *Gurgle*
-- 28345), the player talks him ashore, he calls Kasha, who collapses on the beach; once Kasha Will Fly Again 28354 is
-- rewarded the healed Kasha circles over the shore until she flies the player to Purgation Isle.
-- Legion before: one standing Orkus 48218 (guid 250828) and one standing Kasha 48217 (guid 250829) for every stage, no
-- gossip rows for his menu 12430 (template already points at it), no texts, no SmartAI rows; 28345 had no objectives and
-- SpecialFlags 0, so it completed on accept.
-- Sourced: warcraft.wiki.gg quest 28345 (option "Explain to Orkus that he is standing in shallow water." 48606, his
-- "I will not survive!" 48604 as gossip text, the player's "Your feet are touching the ground, Orkus..." 48605, Orkus 48601,
-- 48602 "Kasha! Come to me!", Kasha "flies to shore, but collapses when landing", 48603 "KASHA! NO!!"); quest AreaDescription
-- "Orkus Safely Escorted Out of the Water" (event objective); Wowhead pin of 48218 in the water at (-924.1, -571.5); spell1
-- 89662 Drowning (permanent visual aura); the healed Kasha's spawn, path and Apply Quest Invis Zone 2 89276 (LoA/sniff) with
-- Detect 89277 next to it in the DB2; broadcast texts 48601-48606, 48669/48670, 48687-48689 (all in hotfixes_legion, frFR too).
-- Ours (as on MoP, which the user played): the phases and their quest bounds, the swap from the drowning Orkus to the one
-- ashore, every timing, the summoned Kasha's flight. The rescue itself is C++ (zone_hillsbrad_purgation.cpp,
-- npc_hillsbrad_kingslayer_orkus_southshore): MoP played it in per-spawn SmartAI, but its credit (CALL_AREAEXPLOREDOREVENTHAPPENS)
-- never refreshes the phases in Legion (Player::AreaExploredOrEventHappens sets the status itself and never reaches
-- SetQuestStatus for a quest without objectives), and SmartAI's COMPLETE_QUEST does not check that the player still has the quest.
-- Translated: MoP phase_area + conditions 26 (phases 186/187/200) -> Legion phase_definitions zone 267 entries 20-22 with
-- the same Phase ids (unused in world_legion) and source-23 conditions; QUESTSTATE 47 -> 8/9/14/28 with ElseGroups;
-- per-spawn movement override -> creature_template_movement (Ground 1, Flight 1: flies only while in the air, so the
-- collapsed Kasha keeps her gravity; Creature.cpp UpdateMovementFlags); TextRange 5 has no Legion column.

-- 1. Phases (zone 267 entries 20-22, reserved for scope B; phasemask 0 = phase ids only, flags 16 as Legion's rows)
DELETE FROM `phase_definitions` WHERE `zoneId` = 267 AND `entry` IN (20, 21, 22);
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(267, 20, 0, '186', 0, 0, 0, 16, 'Hillsbrad Foothills - Kingslayer Orkus drowning off Southshore until *Gurgle* HELP! *Gurgle* is complete'),
(267, 21, 0, '187', 0, 0, 0, 16, 'Hillsbrad Foothills - Kingslayer Orkus ashore at Southshore once *Gurgle* HELP! *Gurgle* is complete'),
(267, 22, 0, '200', 0, 0, 0, 16, 'Hillsbrad Foothills - collapsed Kasha from *Gurgle* HELP! *Gurgle* complete until Kasha Will Fly Again is rewarded');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 267 AND `SourceEntry` IN (20, 21, 22);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 267, 20, 0, 0, 14, 0, 28345, 0, 0, 0, 0, '', 'Drowning Orkus - *Gurgle* HELP! *Gurgle* not taken'),
(23, 267, 20, 0, 1, 9, 0, 28345, 0, 0, 0, 0, '', 'Drowning Orkus - *Gurgle* HELP! *Gurgle* in progress'),
(23, 267, 21, 0, 0, 28, 0, 28345, 0, 0, 0, 0, '', 'Orkus ashore - *Gurgle* HELP! *Gurgle* complete'),
(23, 267, 21, 0, 1, 8, 0, 28345, 0, 0, 0, 0, '', 'Orkus ashore - *Gurgle* HELP! *Gurgle* rewarded'),
(23, 267, 22, 0, 0, 28, 0, 28345, 0, 0, 0, 0, '', 'Collapsed Kasha - *Gurgle* HELP! *Gurgle* complete'),
(23, 267, 22, 0, 0, 8, 0, 28354, 0, 0, 1, 0, '', 'Collapsed Kasha - Kasha Will Fly Again not rewarded'),
(23, 267, 22, 0, 1, 8, 0, 28345, 0, 0, 0, 0, '', 'Collapsed Kasha - *Gurgle* HELP! *Gurgle* rewarded'),
(23, 267, 22, 0, 1, 8, 0, 28354, 0, 0, 1, 0, '', 'Collapsed Kasha - Kasha Will Fly Again not rewarded');

-- 2. The quest waits for the rescue
UPDATE `quest_template_addon` SET `SpecialFlags` = 2 WHERE `ID` = 28345;

-- 3. Spawns. Legion's Orkus 250828 becomes the one ashore (phase 187, kneeling, turned to Kasha) and Legion's Kasha 250829
-- the collapsed one (phase 200, lying dead); both keep Legion's spots. New: the drowning Orkus at the Wowhead pin (phase
-- 186, Drowning) and the healed Kasha over the water (Apply Quest Invis Zone 2, LoA's sniffed path at z 17).
UPDATE `creature` SET `PhaseId` = '187', `orientation` = 3.534 WHERE `guid` = 250828 AND `id` = 48218;
UPDATE `creature` SET `PhaseId` = '200' WHERE `guid` = 250829 AND `id` = 48217;
DELETE FROM `creature` WHERE `guid` IN (146950200, 146950201);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146950200, 48218, 0, 267, 271, 1, 1, '186', -924.1, -571.5, -0.86, 4.32813, 300, 0, 0),
(146950201, 48217, 0, 267, 271, 1, 1, '', -922.184, -551.329, 17.0515, 2.29906, 300, 0, 2);
DELETE FROM `creature_addon` WHERE `guid` IN (250828, 250829, 146950200, 146950201);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(250828, 0, 0, 8, 1, 0, ''),                  -- kneeling (stand state 8)
(250829, 0, 0, 7, 1, 0, ''),                  -- lying dead (stand state 7)
(146950200, 0, 0, 0, 1, 0, '89662'),          -- Drowning
(146950201, 146950201, 0, 50331648, 1, 0, '89276'); -- anim tier 3 (fly), Apply Quest Invis Zone 2
DELETE FROM `waypoint_data` WHERE `id` = 146950201;
INSERT INTO `waypoint_data` (`id`, `point`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `delay_chance`, `move_type`, `speed`, `action`, `action_chance`, `entry`, `wpguid`) VALUES
(146950201, 1, -919.512, -564.376, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 2, -919.121, -563.456, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 3, -923.639, -568.269, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 4, -918.149, -558.248, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 5, -926.958, -548.03, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 6, -935.049, -558.08, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 7, -923.639, -568.269, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(146950201, 8, -918.149, -558.248, 17.0515, 0, 0, 0, 0, 0, 0, 100, 0, 0);
-- Kasha flies while in the air (the healed one, the one Orkus calls) and stands on the ground (the collapsed one)
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 48217;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(48217, 1, 0, 1, 0, 0, NULL);
-- The healed Kasha is seen from Kasha Will Fly Again rewarded until The Road to Purgation is complete (status masks as
-- TrinityCore: start 64 = rewarded, end 9 = none or in progress)
DELETE FROM `spell_area` WHERE `spell` = 89277;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(89277, 271, 28354, 28375, 0, 0, 0, 0, 2, 1, 64, 9);

-- 4. Gossip 12430 (both Orkuses of the Southshore shore): his drowning text, the Purgation texts, and the rescue option (the
-- ride option 0 comes with its SmartAI rows in 2026_11_16_28).
-- npc_text ids as on MoP (free in Legion; 17474 is a guess at the retail id, 17475/17476 inferred from the id order).
DELETE FROM `npc_text` WHERE `ID` IN (17474, 17475, 17476);
INSERT INTO `npc_text` (`ID`, `Probability0`, `BroadcastTextID0`, `VerifiedBuild`) VALUES
(17474, 1, 48604, 0),
(17475, 1, 48687, 0),
(17476, 1, 48688, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 12430 AND `TextID` IN (17474, 17475, 17476);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(12430, 17474), (12430, 17475), (12430, 17476);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12430 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12430, 1, 0, 'Explain to Orkus that he is standing in shallow water.|TInterface\\GossipFrame\\GOSSIPGOSSIPICON.blp:32|t', 48606, 0, 0, 0, 0, NULL, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 12430 AND `SourceEntry` IN (17474, 17475, 17476);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12430 AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 12430, 17474, 0, 0, 14, 0, 28345, 0, 0, 0, 0, '', 'Kingslayer Orkus: "I will not survive!" while *Gurgle* HELP! *Gurgle* is not taken'),
(14, 12430, 17474, 0, 1, 9, 0, 28345, 0, 0, 0, 0, '', 'Kingslayer Orkus: "I will not survive!" while *Gurgle* HELP! *Gurgle* is in progress'),
(14, 12430, 17475, 0, 0, 9, 0, 28375, 0, 0, 0, 0, '', 'Kingslayer Orkus: "Will you accompany Orkus" while The Road to Purgation is in progress'),
(14, 12430, 17476, 0, 0, 28, 0, 28345, 0, 0, 0, 0, '', 'Kingslayer Orkus: "I will not leave Kasha''s side" once ashore (complete) ...'),
(14, 12430, 17476, 0, 0, 9, 0, 28375, 0, 0, 1, 0, '', '... and The Road to Purgation not in progress'),
(14, 12430, 17476, 0, 1, 8, 0, 28345, 0, 0, 0, 0, '', 'Kingslayer Orkus: "I will not leave Kasha''s side" once ashore (rewarded) ...'),
(14, 12430, 17476, 0, 1, 9, 0, 28375, 0, 0, 1, 0, '', '... and The Road to Purgation not in progress'),
(15, 12430, 1, 0, 0, 9, 0, 28345, 0, 0, 0, 0, '', 'Kingslayer Orkus: "Explain to Orkus..." while *Gurgle* HELP! *Gurgle* is in progress');

-- 5. His lines (types from Wowhead's quotes). Group 3 is the player's line, said by the player (as SmartAI's SIMPLE_TALK on a
-- player does). Legion's creature_text has no TextRange: the player's line and Orkus' lines reach every player in range who
-- shares the phase, i.e. bystanders who also see the drowning Orkus (phase 186) watch the rescue with its lines.
DELETE FROM `creature_text` WHERE `CreatureID` = 48218 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48218, 0, 0, 'Oh... OH! YES! Orkus has regained his senses! The foul human mage must have cursed Orkus'' mind. Quickly we must get to shore! Kasha is hurt!', 12, 0, 100, 0, 0, 0, 48601, 0, 0, 0, 'Kingslayer Orkus - *Gurgle* HELP! *Gurgle*: rescued'),
(48218, 1, 0, 'Kasha! Come to me! I am fine!', 14, 0, 100, 0, 0, 0, 48602, 0, 0, 0, 'Kingslayer Orkus - *Gurgle* HELP! *Gurgle*: ashore, calls Kasha'),
(48218, 2, 0, 'KASHA! NO!!', 14, 0, 100, 0, 0, 0, 48603, 0, 0, 0, 'Kingslayer Orkus - *Gurgle* HELP! *Gurgle*: Kasha collapses'),
(48218, 3, 0, 'Your feet are touching the ground, Orkus. This is shallow water. Just stand up and walk to shore.', 12, 0, 100, 0, 0, 0, 48605, 0, 0, 0, 'Kingslayer Orkus - *Gurgle* HELP! *Gurgle*: the player''s line (said by the player)');

-- 6. Orkus runs both his spawns' C++ AI (derived from SmartAI: his entry's rows 2-5 keep running): the drowning one plays the
-- rescue, the one ashore the Stormpike Rendezvous scene (2026_11_16_27). The healed and the collapsed Kasha need no script.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_hillsbrad_kingslayer_orkus_southshore' WHERE `entry` = 48218;

-- 7. Kasha Will Fly Again 28354 turned in: Orkus feeds Kasha the blossoms. Not on MoP (its audit left "<name> has brought you
-- mudsnout blossom, Kasha..." as a lead with no text id). Sourced: broadcast_text 48669 (say) and 48670 (emote), both 7.3.5
-- (hotfixes_legion), the first quoted for 48218 by Wowhead. Ours: when (at the turn-in; the collapsed Kasha gives way to the
-- healed one ~100 ms later, when the reward refreshes the phases and spell_area). Only the Orkus ashore is a turn-in for 28354
-- while these rows can fire (the drowning one is seen only before 28345 is done); his C++ AI does not override sQuestReward.
DELETE FROM `creature_text` WHERE `CreatureID` = 48218 AND `GroupID` IN (4, 5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48218, 4, 0, '$n has brought you mudsnout blossom, Kasha. Eat it and you will be healed.', 12, 0, 100, 0, 0, 0, 48669, 0, 0, 0, 'Kingslayer Orkus - Kasha Will Fly Again turned in'),
(48218, 5, 0, '%s feeds Kasha the mudsnout blossoms.', 16, 0, 100, 0, 0, 0, 48670, 0, 0, 0, 'Kingslayer Orkus - Kasha Will Fly Again turned in');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 48218 AND `source_type` = 0 AND `id` IN (4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48218, 0, 4, 5, '', 20, 0, 100, 0, 28354, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - On Quest ''Kasha Will Fly Again'' Rewarded - Say Line 4'),
(48218, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Kingslayer Orkus - Linked - Emote Line 5 (feeds Kasha)');
