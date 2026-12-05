-- Northern Barrens, Counterattack! (4021): a player with the quest can start the battle again by asking Regthar Deathgate
-- "Where is Warlord Krom'zar?"; accepting the quest starts it as before. One battle runs at a time: accepting or asking while
-- it runs does nothing, and after it Regthar yells "The Kolkar invaders are retreating!" when the last Kolkar leave
-- (250 s after Krom'zar comes) and takes a new start 70 s later (was: 2 hours, and the start question did not exist).
-- Sourced: both TDBs start the waves from menu 1882 "Where is Warlord Krom'zar?" (BroadcastText 4793) in idle phase only;
-- the Kolkar retreat at the end (Wowhead comments 2005-2008, 2025: "an orc said 'The Kolkar are retreating!'");
-- BroadcastText 8897. Ours: Regthar yells it (no source names the speaker), the 250 s + 70 s timing (as the MoP fix), the
-- reset after an evade only when no event Kolkar Stormseer is alive within 250 yd.
-- Legion had merged the 4021 option into "I need the Seal of Awakening." (menu 21253 option 0, the Legion quest 47883
-- option): its 4021 branch (ElseGroup 0: quest 4021 taken + a phase-mask check commented as "does not have item") moves to
-- a new option 1 with the menu-1882 wording; option 0 and its 47883 branch stay as they are.

-- The question: menu 21253 option 1 for a player on the quest without Krom'zar's banner piece.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 21253 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(21253, 1, 0, 'Where is Warlord Krom''zar?', 4793, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 21253 AND `SourceEntry` = 0 AND `ElseGroup` = 0 AND
    ((`ConditionTypeOrReference` = 9 AND `ConditionValue1` = 4021) OR (`ConditionTypeOrReference` = 26 AND `ConditionValue1` = 11227));
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 21253 AND `SourceEntry` = 1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 3389 AND `SourceId` = 0 AND `SourceGroup` IN (5, 10);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 21253, 1, 0, 0, 9, 0, 4021, 0, 0, 0, 0, '', 'Regthar Deathgate - Where is Warlord Krom''zar? - Counterattack! taken'),
(15, 21253, 1, 0, 0, 2, 0, 11227, 1, 0, 1, 0, '', 'Regthar Deathgate - Where is Warlord Krom''zar? - no Piece of Krom''zar''s Banner'),
(22, 5, 3389, 0, 0, 9, 0, 4021, 0, 0, 0, 0, '', 'Regthar Deathgate - start the battle from the question only for a player on Counterattack!'),
(22, 10, 3389, 0, 0, 29, 1, 9523, 250, 0, 1, 0, '', 'Regthar Deathgate - idle again after an evade only when no Kolkar Stormseer of the battle is alive');

-- Regthar: accept (phase 1) and the question (phase 1) start one battle and move him to phase 2; the list moves him to 4 and
-- back to 1. Replaces Legion's ids 2-5 and 7 (exact keys below).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 19 AND `action_type` = 22;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` = 3 AND `event_type` IN (19, 61) AND `action_type` = 80;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` = 4 AND `event_type` = 62 AND `action_type` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` = 5 AND `event_type` IN (62, 61) AND `action_type` IN (80, 22);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` = 7 AND `event_type` = 20 AND `action_type` = 22;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` IN (6, 8, 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(3389, 0, 2, 3, '', 19, 1, 100, 0, 4021, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - On Quest Counterattack! Accepted (phase 1) - Set Event Phase 2'),
(3389, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 338900, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - Linked - Run Counterattack! battle (338900)'),
(3389, 0, 4, 5, '', 62, 1, 100, 0, 21253, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - On Gossip Option 1 Selected (phase 1) - Say Line 0'),
(3389, 0, 5, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - Linked - Set Event Phase 2'),
(3389, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 338900, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - Linked - Run Counterattack! battle (338900)'),
(3389, 0, 8, 0, '', 62, 0, 100, 0, 21253, 1, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - On Gossip Option 1 Selected - Close Gossip'),
(3389, 0, 9, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - On Reset (evade, respawn) - Set Event Phase 1 when no battle runs');

-- The end of the battle: the retreat yell when the last Kolkar time out, then idle (replaces Legion's 2-hour row 27).
DELETE FROM `creature_text` WHERE `CreatureID` = 3389 AND `GroupID` = 2;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3389, 2, 0, 'The Kolkar invaders are retreating!', 14, 0, 100, 0, 0, 0, 8897, 0, 0, 0, 'Regthar Deathgate - Counterattack! battle ends');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 338900 AND `source_type` = 9 AND `id` = 27 AND `action_type` IN (22, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 338900 AND `source_type` = 9 AND `id` = 28;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(338900, 9, 27, 0, '', 0, 0, 100, 0, 230000, 230000, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - Counterattack! - Yell Line 2 (the Kolkar retreat) when the last Kolkar time out'),
(338900, 9, 28, 0, '', 0, 0, 100, 0, 70000, 70000, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Regthar Deathgate - Counterattack! - Set Event Phase 1 (a new battle can start)');
