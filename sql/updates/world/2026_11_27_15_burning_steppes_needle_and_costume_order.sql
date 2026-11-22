-- Burning Steppes: A Needle in a Hellhole 28254 / 28427 only after Chiselgrip 28184 / 28426; A Perfect Costume 28202-28205 /
-- 28428-28431 only after the Needle (wiki previous quests; 48001 2010-11-29 [+14], [+5]; Eitrigg 48568 2011-03-08 [+11]).
-- Before: Legion's addon rows of all ten quests had PrevQuestID 0, so both were offered from the start.
-- Only these PrevQuestID columns change (UPDATEs on Legion's existing addon rows).
-- Ported-From: MoP 5.4.8 97eb16e1 (the ordering part).
UPDATE `quest_template_addon` SET `PrevQuestID`=28184 WHERE `ID`=28254;
UPDATE `quest_template_addon` SET `PrevQuestID`=28426 WHERE `ID`=28427;
UPDATE `quest_template_addon` SET `PrevQuestID`=28254 WHERE `ID` IN (28202,28203,28204,28205);
UPDATE `quest_template_addon` SET `PrevQuestID`=28427 WHERE `ID` IN (28428,28429,28430,28431);
