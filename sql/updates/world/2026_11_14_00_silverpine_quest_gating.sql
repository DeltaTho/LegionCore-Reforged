-- Silverpine Forest: the quest givers of Forsaken High Command, the Forsaken Rear Guard, Fenris Isle and the Sepulcher offer their
-- quests in story order. Legion had no previous quest on most of them, so a player arriving at High Command was offered The Gilneas
-- Liberation Front, Agony Abounds, Guts and Gore and Dangerous Intentions before The Warchief Cometh, and the Rear Guard and
-- Sepulcher givers offered their later quests early.
-- Sourced: MoP b179e298 986_10 (warcraft.wiki.gg storyline); every link below agrees with both TDBs (4.4.2, 12.1.0).
-- Dangerous Intentions (27039) is gated as both TDBs gate it (user decision 2026-11-14): The Gilneas Liberation Front, Agony
-- Abounds and Iterating Upon Success form exclusive group -26989 pointing at it, so it needs all three (Legion's
-- Player::SatisfyQuestPreviousQuest: a negative group needs every member rewarded; NextQuestID adds the quest as a previous one).
-- Overwrites Legion's quest_template_addon: PrevQuestID 0 of 26989, 26992, 26995, 27073, 27082, 27095, 27097, 27180, 27226, 27231,
-- 27195, 27290; NextQuestID 0 / ExclusiveGroup 0 of 26989, 26992, 26998, 27088, 27094 and ExclusiveGroup 0 of 27093.
-- 27093 already needs Steel Thunder in Legion (kept); it
-- now also needs Give 'em Hell!. 28568 is left alone (no giver in 7.3.5: the Undercity board carries Legion breadcrumbs only).

-- Forsaken High Command: Agony Abounds, Guts and Gore and The Gilneas Liberation Front come after The Warchief Cometh
UPDATE `quest_template_addon` SET `PrevQuestID` = 26965 WHERE `ID` IN (26989, 26992, 26995);
-- Dangerous Intentions needs The Gilneas Liberation Front, Agony Abounds and Iterating Upon Success
UPDATE `quest_template_addon` SET `NextQuestID` = 27039, `ExclusiveGroup` = -26989 WHERE `ID` IN (26989, 26992, 26998);

-- Forsaken Rear Guard: Give 'em Hell! and Playing Dirty come after The Warchief's Fleet
UPDATE `quest_template_addon` SET `PrevQuestID` = 27065 WHERE `ID` IN (27073, 27082);
-- Skitterweb Menace (and Lost in the Darkness, already gated on it) need Steel Thunder; both also need Give 'em Hell! below
UPDATE `quest_template_addon` SET `PrevQuestID` = 27069 WHERE `ID` IN (27093, 27095);
-- Orcs are in Order needs It's Only Poisonous if You Ingest It, Lost in the Darkness and Deeper into Darkness (both TDBs' exclusive
-- group -27094, user decision 2026-11-14; Legion needed Lost in the Darkness only, through its PrevQuestID 27093, kept)
UPDATE `quest_template_addon` SET `NextQuestID` = 27096, `ExclusiveGroup` = -27094 WHERE `ID` IN (27088, 27093, 27094);
-- Rise, Forsaken comes after Orcs are in Order
UPDATE `quest_template_addon` SET `PrevQuestID` = 27096 WHERE `ID` = 27097;
-- Honor the Dead, Hair of the Dog and Reinforcements from Fenris come after Lordaeron
UPDATE `quest_template_addon` SET `PrevQuestID` = 27098 WHERE `ID` IN (27180, 27226, 27231);
-- Nowhere to Run comes after Cornered and Crushed!
UPDATE `quest_template_addon` SET `PrevQuestID` = 27194 WHERE `ID` = 27195;
-- To Forsaken Forward Command needs Honor the Dead, Hair of the Dog, The Waters Run Red... and Nowhere to Run
-- (Legion's NextQuestID 27342 on 27290 belongs to the Forward Command chain and is left alone)
UPDATE `quest_template_addon` SET `PrevQuestID` = 27180 WHERE `ID` = 27290;

-- Condition source 19 (QUEST_ACCEPT) and type 8 (QUESTREWARDED) mean the same in Legion (ConditionMgr.h:153, ConditionMgr.cpp:156)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceId` = 0 AND `ConditionTypeOrReference` = 8
  AND ((`SourceEntry` IN (27093, 27095) AND `ConditionValue1` = 27073) OR (`SourceEntry` = 27290 AND `ConditionValue1` IN (27226, 27232, 27195)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 27093, 0, 0, 8, 0, 27073, 0, 0, 0, 0, '', 'Lost in the Darkness requires Give ''em Hell!'),
(19, 0, 27095, 0, 0, 8, 0, 27073, 0, 0, 0, 0, '', 'Skitterweb Menace requires Give ''em Hell!'),
(19, 0, 27290, 0, 0, 8, 0, 27226, 0, 0, 0, 0, '', 'To Forsaken Forward Command requires Hair of the Dog'),
(19, 0, 27290, 0, 0, 8, 0, 27232, 0, 0, 0, 0, '', 'To Forsaken Forward Command requires The Waters Run Red...'),
(19, 0, 27290, 0, 0, 8, 0, 27195, 0, 0, 0, 0, '', 'To Forsaken Forward Command requires Nowhere to Run');
