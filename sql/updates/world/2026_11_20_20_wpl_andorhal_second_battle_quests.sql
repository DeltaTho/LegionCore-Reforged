-- Western Plaguelands: each faction's second battle for Andorhal is offered only after its lead-in chain, and its quests in order.
-- Until now Derrington, Damion Steel, Koltira, Jearl Donald and Sylvanas (Horde) and Durnt Brightfalcon, Thassarian, Lang
-- Loosegrip and Thurman Grant (Alliance) offered every second-battle quest at once, during the first battle; Ace in the Hole and
-- The Reckoning could be taken before Lindsay Ravensun, Revealed.
-- Sourced (Wowhead comments, MoP research evidence/quest_<id>.md; neither TDB links these quests):
--   27083 after Combat Training 26938 and The Menders' Stead 26952 ("need to have completed Combat Training and The Menders'
--   Stead"); 27084/27085/27086 after 27083; 27087 after both 27084 and 27086 (Wowhead series); 27089 after 27087; 27144 after
--   27090 ("After you complete Andorhal, Once and For All, she'll offer you it"). Alliance: 27197 after Combat Training 27174
--   ("Indirect follow-up of the Uther's Blessing chain, ending with Combat Training"); 27198/27199 after 27197 and 27205 after
--   both ("you have to complete both Supporting the Troops and Ashes to Ashes"); 27204 needs 27202 as well as 27201.
-- Ours: 27202's PrevQuestID 27205 (the same step as 27201); the negative groups -27084, -27198, -27201 (every member needed).
-- Legion keeps its own NextQuestID 27087 on 27084/27086 and 27201 on 27205; only the columns named below change.
-- Overwrites quest_template_addon (Legion values all 0 before): PrevQuestID on 27083, 27084, 27085, 27086, 27089, 27144, 27197,
-- 27198, 27199, 27202; NextQuestID on 27198/27199 (27205) and 27202 (27204); ExclusiveGroup on 27084, 27086, 27198, 27199, 27201,
-- 27202. Inserts one conditions row (source 19, 27083). Removes none. Scope A's 2026_11_20_01/_02 depend on this file (a
-- second-battle quest taken during the first battle would end the first battle's phase 259 and camp 172 too early).
UPDATE `quest_template_addon` SET `PrevQuestID`=26938 WHERE `ID`=27083;
UPDATE `quest_template_addon` SET `PrevQuestID`=27083, `NextQuestID`=27087, `ExclusiveGroup`=-27084 WHERE `ID` IN (27084,27086);
UPDATE `quest_template_addon` SET `PrevQuestID`=27083 WHERE `ID`=27085;
UPDATE `quest_template_addon` SET `PrevQuestID`=27087 WHERE `ID`=27089;
UPDATE `quest_template_addon` SET `PrevQuestID`=27090 WHERE `ID`=27144;
UPDATE `quest_template_addon` SET `PrevQuestID`=27174 WHERE `ID`=27197;
UPDATE `quest_template_addon` SET `PrevQuestID`=27197, `NextQuestID`=27205, `ExclusiveGroup`=-27198 WHERE `ID` IN (27198,27199);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-27201 WHERE `ID`=27201;
UPDATE `quest_template_addon` SET `PrevQuestID`=27205, `NextQuestID`=27204, `ExclusiveGroup`=-27201 WHERE `ID`=27202;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27083 AND `ConditionTypeOrReference`=8 AND `ConditionValue1`=26952;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27083,0,0,8,0,26952,0,0,0,0,'','The Battle Resumes! (Horde) needs The Menders'' Stead rewarded');
