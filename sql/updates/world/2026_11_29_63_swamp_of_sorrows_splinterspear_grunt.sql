-- Swamp of Sorrows, Splinterspear Junction: the Stonard Grunt on the tower top asks Neeka Bloodscar about Helgrum every few
-- minutes, she sends him back to his post, he salutes (driven by npc_neeka_bloodscar, which finds the grunt; entry 866 keeps its
-- own AI and abilities). Sourced: Wowhead npc 47041 2010-11-26 [+13] (the exchange; bt 47809-47811 / 47813-47815 quoted). Ours:
-- bt 47808 / 47812 (the fourth of each set, next to them by id), the timing, any answer to any question. The rows carry the
-- broadcast texts' language (Orcish) and emotes (6 question, 1 talk). Legion had no creature_text for 866 and none for 47041 group 1.
DELETE FROM `creature_text` WHERE (`CreatureID` = 866 AND `GroupID` = 0) OR (`CreatureID` = 47041 AND `GroupID` = 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(866, 0, 0, 'Is there anything we can do to help?', 12, 1, 100, 6, 0, 0, 47808, 0, 0, 0, 'Stonard Grunt - asks Neeka (Splinterspear tower)'),
(866, 0, 1, 'Is there anything my troops or I can do?', 12, 1, 100, 6, 0, 0, 47809, 0, 0, 0, 'Stonard Grunt - asks Neeka (Splinterspear tower)'),
(866, 0, 2, 'Are you sure there is nothing more we can do Neeka?', 12, 1, 100, 6, 0, 0, 47810, 0, 0, 0, 'Stonard Grunt - asks Neeka (Splinterspear tower)'),
(866, 0, 3, 'Is there nothing we can do for Helgrum?', 12, 1, 100, 6, 0, 0, 47811, 0, 0, 0, 'Stonard Grunt - asks Neeka (Splinterspear tower)'),
(47041, 1, 0, 'Stand your posts and keep any Alliance filth from us.', 12, 1, 100, 1, 0, 0, 47812, 0, 0, 0, 'Neeka Bloodscar - answers the grunt'),
(47041, 1, 1, 'Stand your ground and keep alert for any Alliance that may try to attack.', 12, 1, 100, 1, 0, 0, 47813, 0, 0, 0, 'Neeka Bloodscar - answers the grunt'),
(47041, 1, 2, 'Watch for any more Alliance.  We will make them suffer should they try to attack again.', 12, 1, 100, 1, 0, 0, 47814, 0, 0, 0, 'Neeka Bloodscar - answers the grunt'),
(47041, 1, 3, 'Make sure you are all on guard for any more Alliance attacks.', 12, 1, 100, 1, 0, 0, 47815, 0, 0, 0, 'Neeka Bloodscar - answers the grunt');
