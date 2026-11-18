-- Arathi Highlands: Goggle Boggle (26050) waits for the escort. The quest stays open until Professor Phizzlethorpe is back from
-- the rune stone cave and has handed the goggles to Doctor Draxlegauge (npc_professor_phizzlethorpe calls GroupEventHappens there),
-- instead of being complete the moment it is accepted.
-- Legion before: 26050 has no quest_objectives row and SpecialFlags 0, so Player::CanCompleteQuest is true on accept and the
-- player could hand in to Draxlegauge while the Professor walked off alone.
-- Ours (as MoP 9e8332d1): the event flag; neither TDB has it, the quest's objective is the escort. Lands with the script change
-- of the same commit (without it a logout mid-escort left the Professor stuck without quest flags).
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 2 WHERE `ID` = 26050;

-- His lines as both TDBs have them: the second aggro line (said at random with Legion's "Help!!! Get these things off me..."),
-- and the BroadcastTextIDs Legion lacks on groups 2 and 8 (847, 889): with them the client gets Blizzard's text and its locales
-- (the emote reads "hands the glowing goggles" instead of "hands one glowing goggles"). Legion's frFR rows for groups 2 and 8
-- stay in creature_text_locale; the core prefers the broadcast text's frFR once the ID is set.
UPDATE `creature_text` SET `BroadcastTextID` = 847 WHERE `CreatureID` = 2768 AND `GroupID` = 2 AND `ID` = 0;
UPDATE `creature_text` SET `BroadcastTextID` = 889 WHERE `CreatureID` = 2768 AND `GroupID` = 8 AND `ID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 2768 AND `GroupID` = 4 AND `ID` = 1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2768,4,1,'Help!! I told you this place was cursed!',12,0,100,0,0,0,858,0,0,0,'Professor Phizzlethorpe - SAY_AGGRO');
