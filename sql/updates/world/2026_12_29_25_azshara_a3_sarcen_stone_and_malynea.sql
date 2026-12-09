-- Azshara (A3): Mystery of the Sarcen Stone (14216): the memorial exchange after the turn-in (PORT of MoP), and
-- Malynea Skyreaver's lore gossip and the two givers' spots (Legion-only).
-- Clubnik's faction is already 2159 in Legion (MoP's second fix): nothing to do.
-- Sourced: Wowhead quest 14216 2010-11-25, npc 35087 2010-11-25 and 2011-09-11 (gossip transcript), npc 35088 2010-12-11;
-- wiki Mystery_of_the_Sarcen_Stone "On complete"; broadcast texts 36494-36498. Ours (MoP's): the gaps, the 60 s guard.

DELETE FROM `creature_text` WHERE (`CreatureID` = 35087 AND `GroupID` IN (0, 1)) OR (`CreatureID` = 35088 AND `GroupID` IN (0, 1, 2));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35087, 0, 0, 'Did you hear that, Clubnik? Those that died defending Lake Mennar are heroes. Their selfless actions may have even saved this entire world! A memorial should be erected.', 12, 0, 100, 1, 0, 0, 36494, 0, 0, 0, 'Malynea Skyreaver - 14216 rewarded'),
(35087, 1, 0, 'Clubnik? I hope you die. In a fire.', 12, 0, 100, 1, 0, 0, 36495, 0, 0, 0, 'Malynea Skyreaver - 14216 rewarded'),
(35088, 0, 0, 'Sure I hear ya.', 12, 0, 100, 0, 0, 0, 36496, 0, 0, 0, 'Custer Clubnik - 14216 rewarded'),
(35088, 1, 0, 'Howsabout a ... Memorial  Fuel Depot?', 12, 0, 100, 0, 0, 0, 36497, 0, 0, 0, 'Custer Clubnik - 14216 rewarded'),
(35088, 2, 0, 'It''ll be very tasteful!', 12, 0, 100, 0, 0, 0, 36498, 0, 0, 0, 'Custer Clubnik - 14216 rewarded');
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 35087 AND `source_type` = 0 AND `id` = 0) OR (`entryorguid` = 3508700 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35087, 0, 0, 0, '', 20, 0, 100, 0, 14216, 60000, 60000, 0, 0, 80, 3508700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Malynea Skyreaver - On Reward Mystery of the Sarcen Stone - Run Script'),
(3508700, 9, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Malynea Skyreaver - Script - Say memorial'),
(3508700, 9, 1, 0, '', 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 35088, 25, 0, 0, 0, 0, 0, 0, 'Malynea Skyreaver - Script - Clubnik: Sure I hear ya'),
(3508700, 9, 2, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 19, 35088, 25, 0, 0, 0, 0, 0, 0, 'Malynea Skyreaver - Script - Clubnik: Memorial Fuel Depot'),
(3508700, 9, 3, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 19, 35088, 25, 0, 0, 0, 0, 0, 0, 'Malynea Skyreaver - Script - Clubnik: very tasteful'),
(3508700, 9, 4, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Malynea Skyreaver - Script - Say I hope you die');

-- Malynea opened on the last page of her own story (menu 10647) and no option led anywhere (ActionMenuID 0 on all six):
-- first page 10641, each option to the next page
UPDATE `creature_template` SET `gossip_menu_id` = 10641, `AIName` = 'SmartAI' WHERE `entry` = 35087 AND `ScriptName` = '';
UPDATE `gossip_menu_option` SET `ActionMenuID` = `MenuID` + 1 WHERE `MenuID` BETWEEN 10641 AND 10646 AND `OptionID` = 0 AND `ActionMenuID` = 0;

-- Malynea and Clubnik stood about 10 yd from their sniffed spots (TDB 12.1 and 4.4.2 agree; MoP 241577 / 241578 face Clubnik another way)
UPDATE `creature` SET `position_x` = 2922.03, `position_y` = -5009.6, `position_z` = 125.952, `orientation` = 2.0071 WHERE `guid` = 250492 AND `id` = 35087;
UPDATE `creature` SET `position_x` = 2915.09, `position_y` = -5011.9, `position_z` = 125.745, `orientation` = 0.802851 WHERE `guid` = 250497 AND `id` = 35088;
