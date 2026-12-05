-- Northern Barrens: Darsok Swiftdagger offers Harpy Raiders (867) and Harpy Lieutenants (875) side by side to every Horde
-- player, without either breadcrumb; either one opens Serena Bloodfeather (876), which pops up at the turn-in.
-- Legion made 867 require 28877 or 29094 rewarded (867's PrevQuestID and both breadcrumbs' NextQuestID 867) and 875
-- require 867. The breadcrumbs keep closing once 867 is taken (their RewardNextQuest 867). 876 already accepts 867 or 875
-- (its PrevQuestID 875 plus both quests' NextQuestID 876): unchanged.

UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=867 AND `PrevQuestID` IN (0,28877);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=875 AND `PrevQuestID` IN (0,867);
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (28877,29094) AND `NextQuestID` IN (0,867);
