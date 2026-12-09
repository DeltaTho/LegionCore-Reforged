-- Azshara B6 draft 95 (Legion): The Blackmaw Doublecross (14435) - Ungarl 36618. Legion's menus 36618 / 36561 / 36571 stay
-- (they carry frFR rows). Fixed: only the middle closing line (36571/1) credited; the other two closed the window and did nothing.
-- Added: the second reply (broadcast 36564) on a menu of its own, the last first-page line goes straight to the last page.
DELETE FROM `npc_text` WHERE `ID` = 365640;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`,`VerifiedBuild`) VALUES (365640, 1, 36564, 0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 36564;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (36564, 365640);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 36564;
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 36564;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`)
SELECT 36564,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild` FROM `gossip_menu_option` WHERE `MenuID` = 36561;
INSERT INTO `gossip_menu_option_locale` (`MenuID`,`OptionID`,`Locale`,`OptionText`,`BoxText`)
SELECT 36564,`OptionID`,`Locale`,`OptionText`,`BoxText` FROM `gossip_menu_option_locale` WHERE `MenuID` = 36561;
UPDATE `gossip_menu_option` SET `ActionMenuID` = 36564 WHERE `MenuID` = 36618 AND `OptionID` = 1;
UPDATE `gossip_menu_option` SET `ActionMenuID` = 36571 WHERE `MenuID` = 36618 AND `OptionID` = 2;
UPDATE `gossip_menu_option` SET `OptionText` = '<Yank out his belly piercing.>', `OptionBroadcastTextID` = 36575 WHERE `MenuID` = 36571 AND `OptionID` = 2;
-- The yell was keyed to the Arcane Construct (36599 group 1); Ungarl's row 7 (On Aggro - Say Line 1) had no text.
DELETE FROM `creature_text` WHERE (`CreatureID` = 36599 AND `GroupID` = 1) OR (`CreatureID` = 36618 AND `GroupID` = 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(36618,1,0,'Warriors - the Alliance filth have betrayed us! Slay them!',14,0,100,0,0,0,36576,0,0,0,'Ungarl - negotiations sabotaged');
-- ids 0-6 replaced; 7 (aggro yell) and 8 (gossip hello line) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36618 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4, 5, 6, 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36618,0,0,3,'',62,0,100,0,36571,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - On Gossip Select 36571/0 - Close Gossip'),
(36618,0,1,3,'',62,0,100,0,36571,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - On Gossip Select 36571/1 - Close Gossip'),
(36618,0,2,3,'',62,0,100,0,36571,2,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - On Gossip Select 36571/2 - Close Gossip'),
(36618,0,3,4,'',61,0,100,0,0,0,0,0,0,33,36625,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - Linked - Quest Credit Negotiations Sabotaged (speaker)'),
(36618,0,4,5,'',61,0,100,0,0,0,0,0,0,33,36625,0,0,0,0,0,17,0,15,0,0,0,0,0,0,'Ungarl - Linked - Quest Credit Negotiations Sabotaged (players within 15 yd, as 69064)'),
(36618,0,5,6,'',61,0,100,0,0,0,0,0,0,28,69059,0,0,0,0,0,17,0,15,0,0,0,0,0,0,'Ungarl - Linked - Remove Friend of the Blackmaw (players within 15 yd, as 69064)'),
(36618,0,6,9,'',61,0,100,0,0,0,0,0,0,28,69054,0,0,0,0,0,17,0,15,0,0,0,0,0,0,'Ungarl - Linked - Remove Ambassador Disguise (players within 15 yd)'),
(36618,0,9,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - Linked - Attack the speaker (row 7 yells on aggro)');
UPDATE `creature` SET `spawntimesecs` = 60 WHERE `id` = 36618 AND `map` = 1;
