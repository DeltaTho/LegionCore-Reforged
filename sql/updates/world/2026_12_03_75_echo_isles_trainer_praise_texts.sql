-- Echo Isles: the class trainers' "Not bad, $n. Not bad." (The Basics: Hitting Things complete) and "Well done, $n!" (Proving Pit
-- complete), said by player_echo_isles_trainer_praise (zone_echo_isles_rides.cpp, event brief H E1).
-- Sourced: TrinityCore master zone_durotar.cpp quest_the_basics_hitting_things / quest_proving_pit (Talk group 0 / 1 to the player
-- from the class trainer within 50 yd on QUEST_STATUS_COMPLETE); broadcast texts 37928 / 37898 (hotfixes_legion broadcast_text);
-- TDB 4.4.2 / 12.1.0 creature_text on these nine trainers; warcraft.wiki.gg The Basics: Hitting Things (hunter), Notes.
-- None of the nine had groups 0 or 1. Zabrax's German group-3 timer line (63310 group 3) is left as it is.
DELETE FROM `creature_text` WHERE `CreatureID` IN (38037, 38242, 38243, 38244, 38245, 38246, 38247, 42618, 63310) AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38037, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Nortet - The Basics: Hitting Things complete'),
(38037, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Nortet - Proving Pit complete'),
(38242, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Nekali - The Basics: Hitting Things complete'),
(38242, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Nekali - Proving Pit complete'),
(38243, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Zen''tabra - The Basics: Hitting Things complete'),
(38243, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Zen''tabra - Proving Pit complete'),
(38244, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Legati - The Basics: Hitting Things complete'),
(38244, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Legati - Proving Pit complete'),
(38245, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Tunari - The Basics: Hitting Things complete'),
(38245, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Tunari - Proving Pit complete'),
(38246, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Soratha - The Basics: Hitting Things complete'),
(38246, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Soratha - Proving Pit complete'),
(38247, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Ortezza - The Basics: Hitting Things complete'),
(38247, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Ortezza - Proving Pit complete'),
(42618, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Voldreka - The Basics: Hitting Things complete'),
(42618, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Voldreka - Proving Pit complete'),
(63310, 0, 0, 'Not bad, $n. Not bad.', 12, 0, 100, 0, 0, 0, 37928, 0, 0, 0, 'Zabrax - The Basics: Hitting Things complete'),
(63310, 1, 0, 'Well done, $n!', 12, 0, 100, 0, 0, 0, 37898, 0, 0, 0, 'Zabrax - Proving Pit complete');
