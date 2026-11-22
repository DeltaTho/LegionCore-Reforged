-- Swamp of Sorrows: the Harborage (Alliance) and Splinterspear Junction (Horde) quests are offered in their order.
-- Avuun offers The Purespring after Secrets of the Mire, Breath of Mist after Prayerblossom and Remember the Light after The
-- Purespring; Neeka offers The Purespring and Last Regrets after both Prayerblossom and Secrets of the Mire, and With Dying
-- Breath after both of those. Sourced: wiki "previous" fields of each quest; Wowhead 27911 2011-01-01 [+4] (offered only at the
-- end of Neeka's chain). Ours (MoP user ruling Q7): Remember the Light needs The Purespring only, not Breath of Mist as well
-- (the one first-hand account, 27904 2011-03-06, played the scene before Breath of Mist).
-- Encoding: a negative ExclusiveGroup on the rewarded previous quest = every member of that group rewarded
-- (Player::SatisfyQuestPreviousQuest, Player.cpp:19986-20019). Only PrevQuestID / ExclusiveGroup are written: 27911's
-- NextQuestID 27916 and 24913's SourceSpellID (section 64) are untouched. Legion had 0 in both columns for all eight rows.
INSERT INTO `quest_template_addon` (`ID`, `PrevQuestID`, `ExclusiveGroup`) VALUES
(27902, 27876, 0),       -- The Purespring (A) after Secrets of the Mire
(27904, 27875, 0),       -- Breath of Mist after Prayerblossom
(24913, 27902, 0),       -- Remember the Light after The Purespring
(27907, 0, -27907),      -- Prayerblossom (H)       \ both needed for
(27908, 0, -27907),      -- Secrets of the Mire (H) / 27909 and 27910
(27909, 27907, -27909),  -- The Purespring (H)      \ both needed for
(27910, 27907, -27909),  -- Last Regrets            / 27911
(27911, 27909, 0)        -- With Dying Breath
ON DUPLICATE KEY UPDATE `PrevQuestID` = VALUES(`PrevQuestID`), `ExclusiveGroup` = VALUES(`ExclusiveGroup`);
