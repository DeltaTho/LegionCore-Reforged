-- Western Plaguelands, the Menders' Stead: one Menders' Stead breadcrumb per character, Zen'Kiki and the Cultists after A Different
-- Approach and Return to the Stead, and Gahrron's Withering Cauldron after Hearthglen.
--  * Sourced: ExclusiveGroup 26952 on The Menders' Stead 26952 (Horde, Garush), 27175 (Alliance, Pureheart) and 27233 (Alliance,
--    Thurman Grant) in both TDBs (4.4.2, 12.1.0). Legion had 0: an Alliance character could take and hand in both 27175 and 27233.
--    A New Era for the Plaguelands 26999 keeps its starters: each breadcrumb's NextQuestID 26999 puts it in 26999's prevQuests
--    (QuestData.cpp ~1131-1143), any one rewarded opens 26999 (Player::SatisfyQuestPreviousQuest), and a positive group passes there.
--  * Sourced (Wowhead comments, MoP research evidence\quest_26955.md and quest_27053.md): 26955 comes after Zen'Kiki's two quests and
--    the cauldron run ("Once that quest is complete, this one will open up"); 27053 after An Audience with the Highlord 27002 or
--    Memories from a Lost Past 27017. Legion had no gate on either: Adrine Towhide offered 26953 and 26955 together, Kaartish 27053
--    at the first visit.
--  * Ours: 26955 = PrevQuestID 26954 + a condition on 27057 rewarded; 27053 = 27002 or 27017 rewarded.
-- Ported-From: MoP 5.4.8 68c611fe (DB/Quest: Allow one Menders' Stead breadcrumb and offer the cauldron and Zen'Kiki and the Cultists in order)
UPDATE `quest_template_addon` SET `ExclusiveGroup` = 26952 WHERE `ID` IN (26952, 27175, 27233);
UPDATE `quest_template_addon` SET `PrevQuestID` = 26954 WHERE `ID` = 26955;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (26955, 27053);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26955,0,0,8,0,27057,0,0,0,0,'','Zen''Kiki and the Cultists needs Return to the Stead rewarded'),
(19,0,27053,0,0,8,0,27002,0,0,0,0,'','Gahrron''s Withering Cauldron needs An Audience with the Highlord rewarded'),
(19,0,27053,0,1,8,0,27017,0,0,0,0,'','Gahrron''s Withering Cauldron needs Memories from a Lost Past rewarded');
