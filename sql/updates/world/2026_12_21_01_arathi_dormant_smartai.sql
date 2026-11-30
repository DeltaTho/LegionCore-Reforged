-- Arathi Highlands (zone 45) and every other ported Eastern Kingdoms zone with a Summer Scorchling (Hinterlands 47, Western
-- Plaguelands 28, Badlands 3, Burning Steppes 46, Swamp of Sorrows 8): dormant SmartAI templates
-- (internal notes ported-zones-ek.md). Arathi's only dormant template is shared by those zones, so it is fixed here once.
--   26401 Summer Scorchling  FIX+ENABLE  sources: Legion's own proximity credit (as Legion's Horde twin 26520, which runs it);
--                                        TDB 12.1 = TDB 4.4.2 for the incense show (SPELLHIT 47104 -> list 2640100, texts 0-10).
-- Midsummer only (all 48 spawns are game_event 1). Legion gives "Incense for the Summer Scorchlings" (11964) SpecialFlags 2
-- plus the incense item objective, so the event credit is needed and only these rows give it: with AIName '' the Alliance
-- quest could not be completed at any scorchling (Arathi dossier D, L6). Fixes before switching on:
--   - row 0 credited the Horde quest 11966 at the Alliance scorchling: removed (11966 is credited and ended at 26520);
--   - row 1 (11964, players within 10 yd, every 0.5 s out of combat) is kept, re-inserted with an English comment;
--   - TDB's show added: the turn-in reward spell 47107 makes the player cast 47104 on the nearest 26401 (conditions 13/1/47104
--     already target it); the scorchling thanks the player, devours the incense, grows (47114), boasts, summons a Wisp of
--     Ragnaros (47120, 60 s), shrinks and says it was jesting. TDB's event_flags 512 on the SPELLHIT row is out of Legion's
--     range (rows above 0x1FF are skipped): 0 here. Texts carry TDB's broadcast text ids (all in hotfixes_legion.broadcast_text).
-- Guarded: rows by key (DELETE + INSERT), AIName only when '' and no ScriptName.

DELETE FROM `smart_scripts` WHERE `entryorguid` = 26401 AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
  `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`,
  `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`,
  `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(26401, 0, 1, 0, '', 1, 0, 100, 0, 100, 500, 500, 500, 0, 15, 11964, 0, 0, 0, 0, 0, 18, 10, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - OOC - Quest Credit ''Incense for the Summer Scorchlings'' (players within 10 yd)'),
(26401, 0, 2, 0, '', 8, 0, 100, 0, 47104, 0, 0, 0, 0, 80, 2640100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Spellhit ''Summer Scorchling Gets Incense'' - Run Script');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 2640100 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
  `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`,
  `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`,
  `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(2640100, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 0'),
(2640100, 9, 1, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 1'),
(2640100, 9, 2, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 2'),
(2640100, 9, 4, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 5, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 3'),
(2640100, 9, 6, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 7, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 4'),
(2640100, 9, 8, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 5'),
(2640100, 9, 9, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 10, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 11, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 6'),
(2640100, 9, 12, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 13, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Scorchling Grow'''),
(2640100, 9, 14, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 47120, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Cast ''Summon Wisp of Ragnaros'''),
(2640100, 9, 15, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 7'),
(2640100, 9, 16, 0, '', 0, 0, 100, 0, 3000, 3000, 0, 0, 0, 28, 47114, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Remove Aura ''Scorchling Grow'''),
(2640100, 9, 17, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 8'),
(2640100, 9, 18, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 9'),
(2640100, 9, 19, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Summer Scorchling - On Script - Say Line 10');

DELETE FROM `creature_text` WHERE `CreatureID` = 26401;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`,
  `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(26401, 0, 0, 'Thank you again, $n, for this delectable incense.', 12, 0, 100, 0, 0, 0, 25699, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 1, 0, '%s devours the incense.  It''s ravenous!', 16, 0, 100, 0, 0, 0, 25717, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 2, 0, 'So good! So packed with energy!', 12, 0, 100, 0, 0, 0, 25718, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 3, 0, 'It has everything a growing scorchling needs!', 12, 0, 100, 0, 0, 0, 25719, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 4, 0, 'I can feel the power SURGING within me!', 12, 0, 100, 0, 0, 0, 25730, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 5, 0, '%s bellows with laughter!', 16, 0, 100, 0, 0, 0, 25720, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 6, 0, 'Now! Finally! Our plans can take effect!', 12, 0, 100, 0, 0, 0, 25721, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 7, 0, 'KNEEL, LITTLE MORTAL! KNEEL BEFORE THE MIGHT OF THE HERALD OF RAGNAROS!', 12, 0, 100, 0, 0, 0, 25722, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 8, 0, 'YOU WILL ALL PERISH IN FLAMES!', 12, 0, 100, 0, 0, 0, 25723, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 9, 0, '%s blinks...', 16, 0, 100, 0, 0, 0, 25724, 0, 0, 0, 'Summer Scorchling - incense'),
(26401, 10, 0, 'Ah. I was merely jesting...', 12, 0, 100, 0, 0, 0, 25725, 0, 0, 0, 'Summer Scorchling - incense');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 26401 AND `AIName` = '' AND `ScriptName` = '';
