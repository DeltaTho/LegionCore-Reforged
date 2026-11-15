-- Gilneas: Leader of the Pack (14386) - when the player hands the quest in to Lord Godfrey the quake starts and Melinda
-- Hammond cries "What's happening?!" (BT 36633), Godfrey yells "Hold your positions, men!" (BT 36632).
-- Source: TDB 4.4.2 smart_scripts 36290 id 0 (quest 14386 rewarded -> script 3629000: Melinda 255676 say 0 at 100 ms,
-- Godfrey say 0). The script's phase changes (cast 68483, unaura 68482) and the reward cast are Legion's spell_area rows
-- and quest reward already. Legion has the two lines only in groups 3 (Melinda's group 3 also holds BT 125106 "What trickery
-- is this?!", a later line), so each gets group 0 with its BroadcastText (localized from the BT: no locale rows needed).
DELETE FROM `creature_text` WHERE `CreatureID` IN (36290, 36291) AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(36290, 0, 0, 'Hold your positions, men!', 14, 0, 100, 0, 0, 0, 36632, 0, 0, 0, 'Lord Godfrey - 14386 rewarded'),
(36291, 0, 0, 'What''s happening?!', 12, 0, 100, 0, 0, 0, 36633, 0, 0, 0, 'Melinda Hammond - 14386 rewarded');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36290;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36290 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36290, 0, 0, 0, '', 20, 0, 100, 0, 14386, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 36291, 40, 0, 0, 0, 0, 0, 0, 'Lord Godfrey - On Quest Leader of the Pack Rewarded - Melinda Hammond Say 0'),
(36290, 0, 1, 0, '', 20, 0, 100, 0, 14386, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Lord Godfrey - On Quest Leader of the Pack Rewarded - Say 0');
