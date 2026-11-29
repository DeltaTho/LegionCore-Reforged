-- Durotar, Bladefist Bay: Message for Garrosh (25267, goblins). "Take my battleworg. Hurry, little goblin": taking the quest on the
-- dock gives the goblin a mount to ride to Grommash Hold.
-- Legion: nothing cast the quest's accept spell, so the goblin walked (the quest is complete on accept: the SI:7 Emblem is the
-- objective; Legion's ender in Grommash Hold is High Overlord Saurfang 14720, the 7.0 ender - Garrosh 39605 has no spawn).
-- 7.3.5 data (spell_diff): 74032 "Message For Saurfang: Quest Accept" FORCE_CASTs 74031 "Message For Saurfang: Summon Raptor"
-- (SUMMON 86883 Raptor, SummonProperties 827 = Control 4 vehicle, value 74030 = CONTROL_VEHICLE); 5.4.8 summoned the Battleworg
-- 39611 to Garrosh instead. Legion's FORCE_CAST makes the goblin cast 74031 at the giver (EffectForceCast sets the giver as the unit
-- target; SelectImplicitNearbyTargets falls back to it), so the raptor appears at the Loyalist and the goblin is seated on it
-- (EffectSummonType SUMMON_CATEGORY_VEHICLE casts the ride spell on the summon). The ride is vehicle 802's seat 7836 (CAN_CONTROL,
-- CAN_ENTER_OR_EXIT, no ALLOWS_INTERACTION): the goblin steers, has a Leave button, and gets off to hand in; Legion removes a vehicle
-- minion when its rider leaves it.
-- Ours: VehicleId 802 on the Raptor 86883 (Legion 0, TDB 12.1.0 0: unsniffed; Legion drops a vehicle summon whose template has
-- VehicleId 0, so without it the raptor would stand there riderless). 802 is the 5.4.8 Battleworg's vehicle the same spell family used.
-- Both loyalists cast it: the Kor'kron Loyalist 39609 (unphased in Legion) and the Darkspear Loyalist 86884 (7.x, Legion-intro
-- phases 7553/7554 only); both are 25267's starters in Legion. Which one a levelling goblin should meet is scope F's call (the
-- 5.4 / post-Siege layer).
-- Not ported: MoP's own gossip option "Use my wolf to reach Garrosh" (LoA's addition, in no TDB; Legion's menu 11245 has no option).
-- Ported-From: MoP 5.4.8 bf434052.
UPDATE `creature_template` SET `VehicleId` = 802 WHERE `entry` = 86883 AND `VehicleId` IN (0, 802);
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (39609, 86884) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (39609, 86884) AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39609, 0, 0, 0, '', 19, 0, 100, 0, 25267, 0, 0, 0, 0, 11, 74032, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kor''kron Loyalist - On Message for Garrosh accepted - Cast Quest Accept on the goblin (force-casts Summon Raptor: he rides)'),
(86884, 0, 0, 0, '', 19, 0, 100, 0, 25267, 0, 0, 0, 0, 11, 74032, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Darkspear Loyalist - On Message for Garrosh accepted - Cast Quest Accept on the goblin (force-casts Summon Raptor: he rides)');

-- A way back on (ours, no source; review walk W6): a goblin who gets off early (Leave; the raptor is a vehicle minion and goes)
-- may ask the Kor'kron Loyalist for another while the quest is in his log, incomplete or complete but not handed in (the quest
-- completes as soon as he holds the SI:7 Emblem). The option casts the same Quest Accept spell. The Darkspear Loyalist 86884
-- (Legion-intro phases) has no gossip menu in Legion and gets none here.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11245 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`,
 `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11245, 0, 0, 'I need a mount to reach Grommash Hold.', 0, 0, 0, 0, 0, '', 0, 0);
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 11245 AND `OptionID` = 0 AND `Locale` = 'frFR';
INSERT INTO `gossip_menu_option_locale` (`MenuID`, `OptionID`, `Locale`, `OptionText`, `BoxText`) VALUES
(11245, 0, 'frFR', 'Il me faut une monture pour rejoindre le fort Grommash.', '');
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` = 39609 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39609, 0, 1, 2, '', 62, 0, 100, 0, 11245, 0, 0, 0, 0, 11, 74032, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kor''kron Loyalist - On Gossip Select (another mount) - Cast Quest Accept on the goblin'),
(39609, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kor''kron Loyalist - Linked To Id 1 - Close Gossip');
-- The option (source 15) and, because SmartAI hears the selection before the core checks it against the menu, its event (source 22,
-- SourceGroup = id + 1): 25267 in the log, incomplete (9 QUESTTAKEN) or complete (28 QUEST_COMPLETE)
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11245 AND `SourceEntry` = 0)
 OR (`SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` = 39609 AND `SourceId` = 0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11245, 0, 0, 0, 9, 0, 25267, 0, 0, 0, 0, '', 'Kor''kron Loyalist - another mount: Message for Garrosh incomplete'),
(15, 11245, 0, 0, 1, 28, 0, 25267, 0, 0, 0, 0, '', 'Kor''kron Loyalist - another mount: or complete, not handed in'),
(22, 2, 39609, 0, 0, 9, 0, 25267, 0, 0, 0, 0, '', 'Kor''kron Loyalist - another mount: Message for Garrosh incomplete'),
(22, 2, 39609, 0, 1, 28, 0, 25267, 0, 0, 0, 0, '', 'Kor''kron Loyalist - another mount: or complete, not handed in');
