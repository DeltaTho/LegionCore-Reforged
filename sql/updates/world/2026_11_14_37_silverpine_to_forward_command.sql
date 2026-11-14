-- To Forsaken Forward Command (27290): Sylvanas at the Sepulcher says "Arthura will escort you to Forward Command. Tell me when
-- you are ready and I will send you on your way." but had nothing to tell her. 7.3.5 has the flight: Flight of the Val'kyr
-- (84695, SPELL_EFFECT 28 with SummonProperties 488, a vehicle summon) summons Arthura (45318) at a database destination and
-- seats the player through its ride aura (84691, which also gives the client phase 274). Legion lacked all three things this
-- needs: an option to choose (Sylvanas 44365 had no gossip menu), Arthura's VehicleId (1100, MoP and both world databases;
-- without it the summon is dropped as no vehicle) and the destination (no spell_target_position: the summon would land on the
-- player). No sniff has the option, its text or the flight path; the option's text and the path are ours (MoP 986_43).
-- Sylvanas 44365's AI (the option's handler, sGossipSelect(player, 11823, 1): close the menu and, with the quest incomplete or
-- complete, the player alive, not on a vehicle or taxi and within 40 yd of the destination, cast 84695 on the player) belongs to
-- the north section's script of 44365; this file gives the data and the flight (npc_silverpine_arthura_forward_command).
-- The option is shown while the quest is in the log (it has no objectives, so it is complete as soon as it is accepted) and only
-- in The Sepulcher (area 228): the same Sylvanas also stands at Forsaken High Command. MoP keyed it on her MoP spawn guid.
UPDATE `creature_template` SET `gossip_menu_id`=11823 WHERE `entry`=44365;
UPDATE `creature_template` SET `VehicleId`=1100, `AIName`='', `ScriptName`='npc_silverpine_arthura_forward_command' WHERE `entry`=45318;
DELETE FROM `spell_target_position` WHERE `id`=84695;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(84695, 0, 505.193, 1574.03, 132.098, 0);
DELETE FROM `spell_script_names` WHERE `spell_id`=84695 AND `ScriptName`='spell_silverpine_flight_of_the_valkyr_forward_command';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84695, 'spell_silverpine_flight_of_the_valkyr_forward_command');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11823 AND `OptionID`=1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `OptionBroadcastTextID`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11823, 1, 0, 'I am ready to go to Forsaken Forward Command.', 0, 0, 0, 0, '', 0, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11823 AND `SourceEntry`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11823, 1, 0, 0, 9, 0, 27290, 0, 0, 0, 0, '', 'Lady Sylvanas Windrunner - Forward Command option while To Forsaken Forward Command is in progress'),
(15, 11823, 1, 0, 0, 23, 0, 228, 0, 0, 0, 0, '', 'Lady Sylvanas Windrunner - Forward Command option only at the Sepulcher'),
(15, 11823, 1, 0, 1, 28, 0, 27290, 0, 0, 0, 0, '', 'Lady Sylvanas Windrunner - Forward Command option while To Forsaken Forward Command is complete'),
(15, 11823, 1, 0, 1, 23, 0, 228, 0, 0, 0, 0, '', 'Lady Sylvanas Windrunner - Forward Command option only at the Sepulcher');
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID`=11823 AND `OptionID`=1 AND `Locale`='frFR';
INSERT INTO `gossip_menu_option_locale` (`MenuID`, `OptionID`, `Locale`, `OptionText`, `BoxText`) VALUES
(11823, 1, 'frFR', 'Je suis prêt à partir pour le Poste de commandement avancé des Réprouvés.', '');
