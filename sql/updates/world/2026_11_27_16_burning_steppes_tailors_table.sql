-- Burning Steppes, A Perfect Costume 28202-28205 / 28428-28431: the recipe puzzle at the Tailor's Table 206947 and Thelaron
-- Direneedle 48001 moves to C++ (zone_burning_steppes_hovel.cpp: go_burning_steppes_tailors_table,
-- npc_burning_steppes_thelaron_direneedle; event brief E1 in internal notes B-*.md).
-- Before: "Investigate the hides." at the table gave the costume credit at once and closed the window (smart_scripts 206947
-- ids 0-1), the hides/mud/thread menus were never reached (every ActionMenuID 0), and Thelaron handed a new disguise to anyone
-- without one at any time (smart_scripts 48001 ids 0-1 on the custom menu 48001, no broadcast text).
-- 1. Removed: those four smart_scripts rows; the eight source-15 conditions of option 12371/0 ("only with a costume quest in the
--    log"), which the script's own eligibility contains and which would hide the option from a player remaking a lost
--    disguise. Thelaron's menu 48001, its option and its condition stay, unused by the script.
-- 2. The table's menus chain hides -> mud -> thread -> "You have gathered your supplies..." (12375, text 17387).
-- 3. Thelaron's three missing reaction lines (Legion has 48236 / 48235 / 48239 / 48241 in groups 0 / 2 / 4 / 5; the script uses
--    those groups and these three: 1 = 48237 too much hide, 3 = 48238 not enough mud, 6 = 48240 too much thread). The lines carry
--    their BroadcastTextID, so every locale comes from the broadcast text.
-- Ships with the C++ commit (the ScriptNames).
-- Ported-From: MoP 5.4.8 97eb16e1, 91f8deef.

-- 1
DELETE FROM `smart_scripts` WHERE (`entryorguid`=48001 AND `source_type`=0 AND `id` IN (0,1)) OR (`entryorguid`=206947 AND `source_type`=1 AND `id` IN (0,1));
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_burning_steppes_thelaron_direneedle' WHERE `entry`=48001;
UPDATE `gameobject_template` SET `AIName`='', `ScriptName`='go_burning_steppes_tailors_table' WHERE `entry`=206947;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12371 AND `SourceEntry`=0;

-- 2
UPDATE `gossip_menu_option` SET `ActionMenuID`=12372 WHERE `MenuID`=12371 AND `OptionID`=0;
UPDATE `gossip_menu_option` SET `ActionMenuID`=12373 WHERE `MenuID`=12372 AND `OptionID` IN (0,1,2,3);
UPDATE `gossip_menu_option` SET `ActionMenuID`=12374 WHERE `MenuID`=12373 AND `OptionID` IN (0,1,2,3);
UPDATE `gossip_menu_option` SET `ActionMenuID`=12375 WHERE `MenuID`=12374 AND `OptionID` IN (0,1,2,3);

-- 3
DELETE FROM `creature_text` WHERE `CreatureID`=48001 AND `GroupID` IN (1,3,6);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48001,1,0,'You''ve brought me way too much worg-hide, $n!',12,0,100,0,0,0,48237,0,0,0,'Thelaron Direneedle - A Perfect Costume - too much hide'),
(48001,3,0,'We''re going to need more mud to properly color your disguise.',12,0,100,0,0,0,48238,0,0,0,'Thelaron Direneedle - A Perfect Costume - not enough mud'),
(48001,6,0,'Ach!  Everything else looks good, but there''s too much thread!',12,0,100,0,0,0,48240,0,0,0,'Thelaron Direneedle - A Perfect Costume - too much thread');
