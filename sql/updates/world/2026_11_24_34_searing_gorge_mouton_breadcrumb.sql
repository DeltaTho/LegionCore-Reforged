-- Searing Gorge -> Burning Steppes: Overseer Oilfist's Mouton Flamestar breadcrumbs (28514 Alliance, 28515 Horde) are optional:
-- Mouton offers Done Nothing Wrong (28172 / 28417) without them, and a breadcrumb is no longer offered once its Done Nothing
-- Wrong is held or done.
-- Legion before [V]: 28514 / 28515 NextQuestID 28172 / 28417 and 28172 / 28417 PrevQuestID 28514 / 28515, so Mouton offered Done
-- Nothing Wrong, Burning Steppes' entry quest at Flamestar Post, only to a player who had taken and handed in Oilfist's breadcrumb.
-- Sourced: wiki quest boxes (Done Nothing Wrong: previous = Mouton Flamestar, optional); Wowhead 28172 2010-11-25, 28417
-- 2010-11-26 "no pre-requisite"; 28514 2011-08-16 (Done Nothing Wrong held: Mouton Flamestar no longer offered); as cited by MoP
-- 1104af92.
-- Ours (MoP 1104af92): the closing conditions. MoP wrote them as QUESTSTATE 47 mask 1 ("neither held nor rewarded"); Legion's 47
-- is TERRAIN_SWAP, so they are QUEST_NONE 14 here (GetQuestStatus returns REWARDED for a rewarded quest, so NONE means neither).
-- Only the Searing Gorge breadcrumb half of 1104af92: the rest of Burning Steppes' chain gates belongs to a Burning Steppes port.
-- Replaces: quest_template_addon NextQuestID 28172 / 28417 of 28514 / 28515 (-> 0) and PrevQuestID 28514 / 28515 of 28172 / 28417
-- (-> 0). No source-19 rows existed.
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (28514,28515);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (28172,28417);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (28514,28515);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28514,0,0,14,0,28172,0,0,0,0,'','Mouton Flamestar (A) - only while Done Nothing Wrong is neither held nor rewarded'),
(19,0,28515,0,0,14,0,28417,0,0,0,0,'','Mouton Flamestar (H) - only while Done Nothing Wrong is neither held nor rewarded');
