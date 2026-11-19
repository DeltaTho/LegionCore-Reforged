-- Eastern Plaguelands, Light's Hope Chapel: Duke Nicholas Zverenhoff 11039's classic Scourgestone turn-ins are retired.
--  * 5508 Corruptor's Scourgestones, 5509 Invader's Scourgestones and 5510 Minion's Scourgestones have no starter (ender only,
--    Duke 11039), are auto-complete (QuestType 0), repeatable (SpecialFlags 1), have no prerequisite and no objective rows here.
--    Player::GetQuestDialogStatus shows a blue repeatable "?" for such a quest whenever CanTakeQuest passes (level 50+), but
--    PrepareQuestMenu never lists an ender-only quest that is not in the log: a marker over the Duke that leads to nothing.
--  * Sourced: 7.3.5's own quest data flags all three QUEST_FLAGS_UNAVAILABLE (0x4000, Flags 16648); TDB 12.1.0 disables them as
--    "Deprecated quest"; Legion already disables their sibling 5503 Argent Dawn Commission the same way.
-- Inserted only (no Legion row removed): disables sourceType 1 for 5508-5510.
DELETE FROM `disables` WHERE `sourceType`=1 AND `entry` IN (5508,5509,5510);
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES
(1,5508,0,'','','Deprecated quest: Corruptor''s Scourgestones'),
(1,5509,0,'','','Deprecated quest: Invader''s Scourgestones'),
(1,5510,0,'','','Deprecated quest: Minion''s Scourgestones');
