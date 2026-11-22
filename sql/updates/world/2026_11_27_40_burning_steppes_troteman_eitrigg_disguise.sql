-- Burning Steppes: Colonel Troteman / Eitrigg hand out the Blackrock Disguise for the deliveries, and Troteman reminds you of it.
--
-- What was wrong in Legion: Placing the Pawns 28326 / 28449 gave nothing (the retail reward spell 89249 is server-side, not in
-- the 7.3.5 DB2), so a player whose disguise was destroyed by Enough Damage For One Day reached the deliveries without one and
-- the Blackrock commanders were hostile; nobody offered a new disguise although the deliveries' own text says "Speak with
-- Colonel Troteman / Eitrigg if you need a new Blackrock Disguise"; Eitrigg 48569 had gossip_menu_id 0, so his menu 12447
-- never showed; Troteman's "Don't forget that disguise!" was never said.
--
-- What the player sees now:
--   * Placing the Pawns handed in at Troteman / Eitrigg: a Blackrock Disguise 63357 is put in his bags, if he has none (bags or
--     bank).
--   * While a delivery of his faction is in the log (all three are complete from the accept: their only objective is the package
--     given at the start) and he has no disguise: Troteman / Eitrigg offer "I need a new Blackrock Disguise."; choosing it puts
--     one in his bags and closes the window.
--   * Alliance: on accepting A Delivery for Xi'lun 28319, Troteman says "Don't forget that disguise!" (BT 48782). No Horde line
--     is known (MoP R-18).
--   * Eitrigg shows his greeting (menu 12447, npc_text 17504 "The Blackrock orcs are my kin...", as mop_world), and so does Ariok at
--     Flame Crest 48565 (menu 12448, npc_text 17505 "I serve my father and respect his plan...", as mop_world; his spawn is scope
--     F's). Neither TDB has a Horde sniff of these copies; the Alliance copies 48306 / 48307 already carry the sniffed 12435 / 12434.
-- Sourced: wiki 28326 / 28449 notes ("On complete ... the Blackrock Disguise is found"; "should something happen to it, talk to
--   Troteman / Eitrigg. He has another."); the deliveries' LogDescription; comment 28317 2011-04-03 [+2]; BT 48782 (wiki).
-- Ours: the mechanism (SmartAI ADD_ITEM), the option text (no TDB has an option on 12434 / 12447, no broadcast text found) and
--   its frFR copy; the reminder said to everyone in range (Troteman is one public NPC in Legion; MoP's TextRange 5 was for its
--   per-player staging).
-- Legion translation: MoP's condition type 47 QUESTSTATE (mask 10, "in the log") does not exist in Legion (47 is TERRAIN_SWAP):
--   it is written as QUESTTAKEN 9 (incomplete) or QUEST_COMPLETE 28, one else-group each. The option's conditions are repeated
--   on the GOSSIP_SELECT row (source 22), because Legion runs sGossipSelect before it checks the menu (port-traps, Arathi).
--   OptionNpc 0 (None) needs UNIT_NPC_FLAG_GOSSIP (GossipMenu::GetRequiredNpcFlagForOption, GossipDef.cpp ~258-271): 48307 / 48569 have
--   npcflag 15, which includes it, so the option shows. The menu rows
--   also require the NPC to be 48307 / 48569 (CONDITION_OBJECT_ENTRY on target 1, the gossip source): menus 12434 / 12447 are
--   the Chiselgrip copies' menus too in mop_world (48110 / 48568, scope BC's templates), where the click would find no SmartAI row.
-- Depends on scope B's disguise (item 63357 -> aura 89261 working in Legion). Scope F: 48307 / 48569 now run SmartAI (ids 0-3 /
--   0-2 here); a C++ script for them must derive from SmartAI or carry these behaviours.
-- Ported-From: MoP 5.4.8 9bc2b360 (disguise on Placing the Pawns, Troteman's line), 24e45b71 (the new-disguise option).
-- Legion rows removed or overwritten: creature_template.AIName of 48307 and 48569 ('' -> SmartAI; neither has
--   creature_template_spell rows or smart_scripts), creature_template.gossip_menu_id of 48569 (0 -> 12447) and 48565 (0 -> 12448).
--   No row deleted.
-- Idempotent: DELETE + INSERT, absolute UPDATEs.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (48307, 48569) AND `ScriptName` = '';
UPDATE `creature_template` SET `gossip_menu_id` = 12447 WHERE `entry` = 48569;
UPDATE `creature_template` SET `gossip_menu_id` = 12448 WHERE `entry` = 48565;

DELETE FROM `creature_text` WHERE `CreatureID` = 48307 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48307, 0, 0, 'Don''t forget that disguise!', 12, 0, 100, 0, 0, 0, 48782, 0, 0, 0, 'Colonel Troteman - A Delivery for Xi''lun accepted');

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (12434, 12447) AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12434, 0, 0, 'I need a new Blackrock Disguise.', 0, 0, 0, 0, 0, '', 0, 0),
(12447, 0, 0, 'I need a new Blackrock Disguise.', 0, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` IN (12434, 12447) AND `OptionID` = 0 AND `Locale` = 'frFR';
INSERT INTO `gossip_menu_option_locale` (`MenuID`, `OptionID`, `Locale`, `OptionText`, `BoxText`) VALUES
(12434, 0, 'frFR', 'Il me faut un nouveau déguisement Rochenoire.', ''),
(12447, 0, 'frFR', 'Il me faut un nouveau déguisement Rochenoire.', '');

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 48307 AND `id` BETWEEN 0 AND 3) OR (`entryorguid` = 48569 AND `id` BETWEEN 0 AND 2));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48307, 0, 0, 0, '', 19, 0, 100, 0, 28319, 0, 0, 0, 0,  1,     0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - On A Delivery for Xi''lun accepted - Say 0'),
(48307, 0, 1, 0, '', 20, 0, 100, 0, 28326, 0, 0, 0, 0, 56, 63357, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - On Placing the Pawns rewarded - Add Blackrock Disguise (if none held)'),
(48307, 0, 2, 3, '', 62, 0, 100, 0, 12434, 0, 0, 0, 0, 56, 63357, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - On Gossip Option 0 - Add Blackrock Disguise'),
(48307, 0, 3, 0, '', 61, 0, 100, 0,     0, 0, 0, 0, 0, 72,     0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Colonel Troteman - Linked - Close Gossip'),
(48569, 0, 0, 0, '', 20, 0, 100, 0, 28449, 0, 0, 0, 0, 56, 63357, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Eitrigg - On Placing the Pawns rewarded - Add Blackrock Disguise (if none held)'),
(48569, 0, 1, 2, '', 62, 0, 100, 0, 12447, 0, 0, 0, 0, 56, 63357, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Eitrigg - On Gossip Option 0 - Add Blackrock Disguise'),
(48569, 0, 2, 0, '', 61, 0, 100, 0,     0, 0, 0, 0, 0, 72,     0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Eitrigg - Linked - Close Gossip');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (12434, 12447) AND `SourceEntry` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND ((`SourceEntry` = 48307 AND `SourceGroup` IN (2, 3)) OR (`SourceEntry` = 48569 AND `SourceGroup` IN (1, 2))) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
-- Placing the Pawns: only if the player has no disguise (bags or bank)
(22, 2, 48307, 0, 0,  2, 0, 63357, 1, 1, 1, 0, '', 'Colonel Troteman - Placing the Pawns disguise only if none held'),
(22, 1, 48569, 0, 0,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - Placing the Pawns disguise only if none held'),
-- the option (menu, shown only on the Morgan's Vigil / Flame Crest copy: the menus may be shared with the Chiselgrip copies, whose
-- click would do nothing) and its SmartAI row (gossip select): a delivery of his faction in the log, and no disguise held
(15, 12434, 0, 0, 0,  9, 0, 28317, 0, 0, 0, 0, '', 'Troteman - new disguise: A Delivery for Thorg''izog taken'),
(15, 12434, 0, 0, 0,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - new disguise: none held'),
(15, 12434, 0, 0, 0, 31, 1, 3, 48307, 0, 0, 0, '', 'Troteman - new disguise: only on 48307'),
(15, 12434, 0, 0, 1, 28, 0, 28317, 0, 0, 0, 0, '', 'Troteman - new disguise: or A Delivery for Thorg''izog complete'),
(15, 12434, 0, 0, 1,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - new disguise: none held'),
(15, 12434, 0, 0, 1, 31, 1, 3, 48307, 0, 0, 0, '', 'Troteman - new disguise: only on 48307'),
(15, 12434, 0, 0, 2,  9, 0, 28318, 0, 0, 0, 0, '', 'Troteman - new disguise: or A Delivery for Neeralak taken'),
(15, 12434, 0, 0, 2,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - new disguise: none held'),
(15, 12434, 0, 0, 2, 31, 1, 3, 48307, 0, 0, 0, '', 'Troteman - new disguise: only on 48307'),
(15, 12434, 0, 0, 3, 28, 0, 28318, 0, 0, 0, 0, '', 'Troteman - new disguise: or A Delivery for Neeralak complete'),
(15, 12434, 0, 0, 3,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - new disguise: none held'),
(15, 12434, 0, 0, 3, 31, 1, 3, 48307, 0, 0, 0, '', 'Troteman - new disguise: only on 48307'),
(15, 12434, 0, 0, 4,  9, 0, 28319, 0, 0, 0, 0, '', 'Troteman - new disguise: or A Delivery for Xi''lun taken'),
(15, 12434, 0, 0, 4,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - new disguise: none held'),
(15, 12434, 0, 0, 4, 31, 1, 3, 48307, 0, 0, 0, '', 'Troteman - new disguise: only on 48307'),
(15, 12434, 0, 0, 5, 28, 0, 28319, 0, 0, 0, 0, '', 'Troteman - new disguise: or A Delivery for Xi''lun complete'),
(15, 12434, 0, 0, 5,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - new disguise: none held'),
(15, 12434, 0, 0, 5, 31, 1, 3, 48307, 0, 0, 0, '', 'Troteman - new disguise: only on 48307'),
(22, 3, 48307, 0, 0,  9, 0, 28317, 0, 0, 0, 0, '', 'Troteman - gossip select: A Delivery for Thorg''izog taken'),
(22, 3, 48307, 0, 0,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - gossip select: none held'),
(22, 3, 48307, 0, 1, 28, 0, 28317, 0, 0, 0, 0, '', 'Troteman - gossip select: or A Delivery for Thorg''izog complete'),
(22, 3, 48307, 0, 1,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - gossip select: none held'),
(22, 3, 48307, 0, 2,  9, 0, 28318, 0, 0, 0, 0, '', 'Troteman - gossip select: or A Delivery for Neeralak taken'),
(22, 3, 48307, 0, 2,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - gossip select: none held'),
(22, 3, 48307, 0, 3, 28, 0, 28318, 0, 0, 0, 0, '', 'Troteman - gossip select: or A Delivery for Neeralak complete'),
(22, 3, 48307, 0, 3,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - gossip select: none held'),
(22, 3, 48307, 0, 4,  9, 0, 28319, 0, 0, 0, 0, '', 'Troteman - gossip select: or A Delivery for Xi''lun taken'),
(22, 3, 48307, 0, 4,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - gossip select: none held'),
(22, 3, 48307, 0, 5, 28, 0, 28319, 0, 0, 0, 0, '', 'Troteman - gossip select: or A Delivery for Xi''lun complete'),
(22, 3, 48307, 0, 5,  2, 0, 63357, 1, 1, 1, 0, '', 'Troteman - gossip select: none held'),
(15, 12447, 0, 0, 0,  9, 0, 28450, 0, 0, 0, 0, '', 'Eitrigg - new disguise: A Delivery for Thorg''izog taken'),
(15, 12447, 0, 0, 0,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - new disguise: none held'),
(15, 12447, 0, 0, 0, 31, 1, 3, 48569, 0, 0, 0, '', 'Eitrigg - new disguise: only on 48569'),
(15, 12447, 0, 0, 1, 28, 0, 28450, 0, 0, 0, 0, '', 'Eitrigg - new disguise: or A Delivery for Thorg''izog complete'),
(15, 12447, 0, 0, 1,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - new disguise: none held'),
(15, 12447, 0, 0, 1, 31, 1, 3, 48569, 0, 0, 0, '', 'Eitrigg - new disguise: only on 48569'),
(15, 12447, 0, 0, 2,  9, 0, 28451, 0, 0, 0, 0, '', 'Eitrigg - new disguise: or A Delivery for Neeralak taken'),
(15, 12447, 0, 0, 2,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - new disguise: none held'),
(15, 12447, 0, 0, 2, 31, 1, 3, 48569, 0, 0, 0, '', 'Eitrigg - new disguise: only on 48569'),
(15, 12447, 0, 0, 3, 28, 0, 28451, 0, 0, 0, 0, '', 'Eitrigg - new disguise: or A Delivery for Neeralak complete'),
(15, 12447, 0, 0, 3,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - new disguise: none held'),
(15, 12447, 0, 0, 3, 31, 1, 3, 48569, 0, 0, 0, '', 'Eitrigg - new disguise: only on 48569'),
(15, 12447, 0, 0, 4,  9, 0, 28452, 0, 0, 0, 0, '', 'Eitrigg - new disguise: or A Delivery for Xi''lun taken'),
(15, 12447, 0, 0, 4,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - new disguise: none held'),
(15, 12447, 0, 0, 4, 31, 1, 3, 48569, 0, 0, 0, '', 'Eitrigg - new disguise: only on 48569'),
(15, 12447, 0, 0, 5, 28, 0, 28452, 0, 0, 0, 0, '', 'Eitrigg - new disguise: or A Delivery for Xi''lun complete'),
(15, 12447, 0, 0, 5,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - new disguise: none held'),
(15, 12447, 0, 0, 5, 31, 1, 3, 48569, 0, 0, 0, '', 'Eitrigg - new disguise: only on 48569'),
(22, 2, 48569, 0, 0,  9, 0, 28450, 0, 0, 0, 0, '', 'Eitrigg - gossip select: A Delivery for Thorg''izog taken'),
(22, 2, 48569, 0, 0,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - gossip select: none held'),
(22, 2, 48569, 0, 1, 28, 0, 28450, 0, 0, 0, 0, '', 'Eitrigg - gossip select: or A Delivery for Thorg''izog complete'),
(22, 2, 48569, 0, 1,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - gossip select: none held'),
(22, 2, 48569, 0, 2,  9, 0, 28451, 0, 0, 0, 0, '', 'Eitrigg - gossip select: or A Delivery for Neeralak taken'),
(22, 2, 48569, 0, 2,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - gossip select: none held'),
(22, 2, 48569, 0, 3, 28, 0, 28451, 0, 0, 0, 0, '', 'Eitrigg - gossip select: or A Delivery for Neeralak complete'),
(22, 2, 48569, 0, 3,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - gossip select: none held'),
(22, 2, 48569, 0, 4,  9, 0, 28452, 0, 0, 0, 0, '', 'Eitrigg - gossip select: or A Delivery for Xi''lun taken'),
(22, 2, 48569, 0, 4,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - gossip select: none held'),
(22, 2, 48569, 0, 5, 28, 0, 28452, 0, 0, 0, 0, '', 'Eitrigg - gossip select: or A Delivery for Xi''lun complete'),
(22, 2, 48569, 0, 5,  2, 0, 63357, 1, 1, 1, 0, '', 'Eitrigg - gossip select: none held');
