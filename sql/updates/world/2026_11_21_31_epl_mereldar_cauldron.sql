-- Eastern Plaguelands, Just a Drop in the Bucket (27454): the Mereldar Plague Cauldron.
--
-- Before: the quest has no objective and SpecialFlags 0, so Legion completed it the moment it was accepted
-- (Player::CanCompleteQuest); the cauldron (questgiver object, gossip 12043) showed a classic page that Legion keeps under that
-- id ("Where he left off?", npc_text 3305) and had no script.
--
-- What the player should see, sourced (comments 2010-11-27 [+191] with replies, 2010-11-30 [+42] [+25], 2010-11-29 [+8],
-- 2010-12-01 [+8], 2011-08-06 [+21]; the wiki; DB2; TDB 12.1 gossip_menu 12043 -> 16873 "The cauldron bubbles violently.",
-- 12044 -> 16874 "Nothing seems to happen ..."):
--  * The quest completes at the cauldron (SpecialFlags 2: the event credit below).
--  * The options are there only in the Death Cultist Disguise 85141 while the quest is incomplete ("Once you use the disguise,
--    you can interact with the cauldron", wiki).
--  * One drop -> page 2 -> "Do nothing. Betina said only one drop was needed." (broadcast 45727): quiet completion.
--  * An entire flask: 85172 "Cosmetic - Cauldron Explosion (AOE)", a 2 s stun on every unit within 20 yd of its caster.
--  * All 12 flasks: 85173 "Cosmetic - BIG Cauldron Explosion (AOE)", knockback 300/300 within 20 yd of its caster ("into the
--    lake", "nearly as far as Corin's Crossing"). Any of the three completes the quest.
-- Ours (MoP's design): the caster is the Generic Bunny - PRK (Large AOI) 44775 standing in the cauldron (Legion spawn 127383, 1.8 yd
-- from it, already standing still), found as the closest 44775 within 5 yd of the cauldron (no guid; entry 44775 has spawns in
-- many zones, so its template stays untouched), so the blast is centred on the cauldron; conditions keep 44775 out of its own
-- blast (Legion's CONDITION_OBJECT_ENTRY has no guid parameter: any 44775 there is a bunny anyway); triggered casts.
-- Replaced Legion rows: gossip_menu 12043 -> 3305 and 12044 -> 3306, gossip_menu_option 12043/0 "Where he left off?" and 12044/0
-- "Why not destroy them with the combined might of the Aspects?" with their frFR locale rows (classic menus under these ids,
-- used by nothing else in Legion).

UPDATE `quest_template_addon` SET `SpecialFlags` = 2 WHERE `ID` = 27454;

UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 205485;

DELETE FROM `gossip_menu` WHERE `MenuID` IN (12043, 12044);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
(12043, 16873),
(12044, 16874);

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (12043, 12044);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` IN (12043, 12044);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12043, 0, 0, 'Put in a drop of liquid, as Betina requested.', 45720, 12044, 0, 0, 0, '', 0, 0),
(12043, 1, 0, 'Throw in an entire flask.', 45721, 0, 0, 0, 0, '', 0, 0),
(12043, 2, 0, 'Throw in all 12 flasks.', 45722, 0, 0, 0, 0, '', 0, 0),
(12044, 0, 0, 'Do nothing.  Betina said only one drop was needed.', 45727, 0, 0, 0, 0, '', 0, 0),
(12044, 1, 0, 'Throw in an entire flask.', 45721, 0, 0, 0, 0, '', 0, 0),
(12044, 2, 0, 'Throw in all 12 flasks.', 45722, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (12043, 12044);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12043, 0, 0, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - only while Just a Drop in the Bucket is incomplete'),
(15, 12043, 0, 0, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - needs the Death Cultist Disguise'),
(15, 12043, 1, 0, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - only while Just a Drop in the Bucket is incomplete'),
(15, 12043, 1, 0, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - needs the Death Cultist Disguise'),
(15, 12043, 2, 0, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - only while Just a Drop in the Bucket is incomplete'),
(15, 12043, 2, 0, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - needs the Death Cultist Disguise');

-- The gossip-select rows carry the options' conditions too: the AI's select event runs before the menu check.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 205485 AND `SourceId` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 205485, 1, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12044/0 do nothing: quest incomplete (the select event runs before the menu check)'),
(22, 1, 205485, 1, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12044/0 do nothing: in the Death Cultist Disguise'),
(22, 3, 205485, 1, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12043/1 flask: quest incomplete (the select event runs before the menu check)'),
(22, 3, 205485, 1, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12043/1 flask: in the Death Cultist Disguise'),
(22, 6, 205485, 1, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12043/2 12 flasks: quest incomplete (the select event runs before the menu check)'),
(22, 6, 205485, 1, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12043/2 12 flasks: in the Death Cultist Disguise'),
(22, 9, 205485, 1, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12044/1 flask: quest incomplete (the select event runs before the menu check)'),
(22, 9, 205485, 1, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12044/1 flask: in the Death Cultist Disguise'),
(22, 12, 205485, 1, 0, 9, 0, 27454, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12044/2 12 flasks: quest incomplete (the select event runs before the menu check)'),
(22, 12, 205485, 1, 0, 1, 0, 85141, 0, 0, 0, 0, '', 'Mereldar Plague Cauldron - 12044/2 12 flasks: in the Death Cultist Disguise');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (85172, 85173);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 85172, 0, 0, 31, 0, 3, 44775, 0, 1, 0, '', 'Cosmetic - Cauldron Explosion (AOE) - not the cauldron bunny that casts it'),
(13, 1, 85173, 0, 0, 31, 0, 3, 44775, 0, 1, 0, '', 'Cosmetic - BIG Cauldron Explosion (AOE) - not the cauldron bunny that casts it');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 205485 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(205485, 1, 0, 1, '', 62, 0, 100, 0, 12044, 0, 0, 0, 0, 15, 27454, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - On Gossip 12044/0 (do nothing) - Quest Credit'),
(205485, 1, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Close Gossip'),
(205485, 1, 2, 3, '', 62, 0, 100, 0, 12043, 1, 0, 0, 0, 15, 27454, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - On Gossip 12043/1 (flask) - Quest Credit'),
(205485, 1, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 86, 85172, 2, 19, 44775, 5, 0, 19, 44775, 5, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Cauldron Bunny Casts Cosmetic - Cauldron Explosion (AOE)'),
(205485, 1, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Close Gossip'),
(205485, 1, 5, 6, '', 62, 0, 100, 0, 12043, 2, 0, 0, 0, 15, 27454, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - On Gossip 12043/2 (12 flasks) - Quest Credit'),
(205485, 1, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 86, 85173, 2, 19, 44775, 5, 0, 19, 44775, 5, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Cauldron Bunny Casts Cosmetic - BIG Cauldron Explosion (AOE)'),
(205485, 1, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Close Gossip'),
(205485, 1, 8, 9, '', 62, 0, 100, 0, 12044, 1, 0, 0, 0, 15, 27454, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - On Gossip 12044/1 (flask) - Quest Credit'),
(205485, 1, 9, 10, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 86, 85172, 2, 19, 44775, 5, 0, 19, 44775, 5, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Cauldron Bunny Casts Cosmetic - Cauldron Explosion (AOE)'),
(205485, 1, 10, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Close Gossip'),
(205485, 1, 11, 12, '', 62, 0, 100, 0, 12044, 2, 0, 0, 0, 15, 27454, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - On Gossip 12044/2 (12 flasks) - Quest Credit'),
(205485, 1, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 86, 85173, 2, 19, 44775, 5, 0, 19, 44775, 5, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Cauldron Bunny Casts Cosmetic - BIG Cauldron Explosion (AOE)'),
(205485, 1, 13, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Mereldar Plague Cauldron - Linked - Close Gossip');
