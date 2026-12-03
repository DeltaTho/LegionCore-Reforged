-- Kezan, The Great Bank Heist (14122): the vault answers a wrong tool with "Incorrect!" and explains the tool belt in its
-- intro, as retail. Goes with the vault script change (event brief KB2-B1); harmless without it.
--
-- Legion: 35486 group 10 (said on a wrong tool by npc_hack_bank_controller, TEXT_WRONG) is "Error!" with no broadcast text;
-- the intro skips "Use what is called for in your Goblin All-In-1-Der Belt below to crack open the vault!" (BroadcastText
-- 35567), which MoP and both TDBs have as the second intro line.
-- Sourced: BroadcastText 35704 "Incorrect!", 35567 (hotfixes_legion broadcast_text); TDB 4.4.2 / 12.1.0 creature_text 35486.
-- Overwrites Legion's 35486 group 10 (text, broadcast text). Group 13 is new (the brief says it after group 0). The frFR
-- creature_text_locale row of group 10 ("Erreur !") stays: with a broadcast text set, the client's text is used.
UPDATE `creature_text` SET `Text` = 'Incorrect!', `BroadcastTextID` = 35704 WHERE `CreatureID` = 35486 AND `GroupID` = 10 AND `ID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 35486 AND `GroupID` = 13;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35486, 13, 0, 'Use what is called for in your Goblin All-In-1-Der Belt below to crack open the vault!', 42, 0, 100, 0, 0, 0, 35567, 0, 0, 0, 'First Bank of Kezan Vault - intro 2');
