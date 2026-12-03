-- Kezan: Foreman Dampwick, the Defiant Trolls and Slinky Sharpshiv say their real lines (KA1 Legion-only LO-1..LO-3; row 61).
--
-- 1. Foreman Dampwick (34872): Legion's six groups are a machine translation back from French with BroadcastTextID 0
--    ("It is always pleasant to receive a gift from the hand of the second in person", "Chief, tell Chipie I'll kick him...").
--    TDB 4.4.2 / 12.1 carry the same garble. The 7.3.5 broadcast texts exist (hotfixes_legion.broadcast_text): 43949, 43950,
--    43952, 49017, 49038, 35907, 35911. Group 5 (his timer line, SmartAI id 6 every 45-245 s): Legion has a 50 % yell
--    "Useless! You are simply useless! I fear that we are all obligate to throw you into the Maelstrom!" - the garble of
--    BT 35911 "Worthless! You're all just worthless! ..." (kept, with its real text and BT) - and a 50 % say "You want us go
--    bash bad trolls?" (BT 40218 "You wants us go bash bad trolls?" is a troll/brute voice, not his: removed). MoP gives
--    BT 35907 "You! Yes, you! Get back to work!" (yell), from the same block of overseer lines 35906-35912: it takes the
--    second 50 %. Ours: the pair (no source names the speaker of the block; 35911 is the line Legion's row was made from).
UPDATE `creature_text` SET `Text` = 'Always nice to get a gift hand delivered by the second-in-command. I''ll unwrap this right now!', `BroadcastTextID` = 43949 WHERE `CreatureID` = 34872 AND `GroupID` = 0 AND `ID` = 0;
UPDATE `creature_text` SET `Text` = 'OUCH!', `BroadcastTextID` = 43950 WHERE `CreatureID` = 34872 AND `GroupID` = 1 AND `ID` = 0;
UPDATE `creature_text` SET `Text` = 'Okay, okay! I got the message!', `BroadcastTextID` = 43952 WHERE `CreatureID` = 34872 AND `GroupID` = 2 AND `ID` = 0;
UPDATE `creature_text` SET `Text` = 'Boss, tell Sassy that I''ll get her more Kaja''Cola just as soon as production resumes.', `BroadcastTextID` = 49017 WHERE `CreatureID` = 34872 AND `GroupID` = 3 AND `ID` = 0;
UPDATE `creature_text` SET `Text` = 'I can''t believe the nerve of those trolls. Rebelling after all that I''ve done for them!', `BroadcastTextID` = 49038 WHERE `CreatureID` = 34872 AND `GroupID` = 4 AND `ID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 34872 AND `GroupID` = 5;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34872, 5, 0, 'Worthless! You''re all just worthless! I''m afraid we''re going to have dump you all into the Maelstrom!', 14, 0, 50, 22, 0, 0, 35911, 0, 0, 0, 'Foreman Dampwick - timer yell at the trolls'),
(34872, 5, 1, 'You! Yes, you! Get back to work!', 14, 0, 50, 22, 0, 0, 35907, 0, 0, 0, 'Foreman Dampwick - timer yell at the trolls');

-- 2. Defiant Troll (34830): npc_deffiant_troll (kezan.cpp ~117) says a random group 0-7 on the shock; group 2 is missing in
--    Legion, so one shock in eight is silent. The eighth line of the set (TDB 4.4.2 / MoP group 0 id 6) is BT 40312; emote 5 as
--    Legion's other seven.
DELETE FROM `creature_text` WHERE `CreatureID` = 34830 AND `GroupID` = 2;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34830, 2, 0, 'Work was bettah in da Undermine!', 12, 0, 100, 5, 0, 0, 40312, 0, 0, 0, 'Defiant Troll - shocked by the belt (14069)');

-- 3. Slinky Sharpshiv (34693): her cap line (group 0) is keyed on accepting 14115, which Sassy gives, so it is never said;
--    she gives 14123 Waltz Right In (creature_queststarter), and BT 49035 is that quest's line (wiki "On accept"; MoP row 61).
--    The text was a garble ("I'll address the CAP ... Do just well warning avoid pigs!").
UPDATE `smart_scripts` SET `event_param1` = 14123, `comment` = 'Slinky Sharpshiv - On Quest ''Waltz Right In'' Taken - Say Line 0' WHERE `entryorguid` = 34693 AND `source_type` = 0 AND `id` = 3 AND `event_type` = 19 AND `event_param1` = 14115;
UPDATE `creature_text` SET `Text` = 'I''ll set the cap to auto-activate once you''re at the villa. Just make sure you avoid those pigs!', `BroadcastTextID` = 49035 WHERE `CreatureID` = 34693 AND `GroupID` = 0 AND `ID` = 0;
