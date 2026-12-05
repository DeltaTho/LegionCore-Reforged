-- Northern Barrens: Plainstrider Menace (844) is offered by Sergra Darkthorn and Halga Bloodeye to every Horde player at
-- the Crossroads and Far Watch, and talking to Halga no longer pushes "Sergra Darkthorn" (860) into the quest log.
-- Legion made 844 require 860 (844's PrevQuestID and 860's NextQuestID), a level-10 handoff that only follows Mulgore's
-- 861 The Hunter's Way, so most players never got 844. Halga's SmartAI (34258 id 2) added 860 on every gossip hello with
-- OFFER_QUEST direct-add, which skips every prerequisite. 860 stays a breadcrumb from Halga to Sergra for players who did
-- 861 (TDB 12.1: BreadcrumbForQuestId 844, RewardNextQuest 844): it closes once 844 is taken, and Sergra offers 844 at its
-- turn-in.

UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=844 AND `PrevQuestID` IN (0,860);
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID`=860 AND `NextQuestID` IN (0,844);
UPDATE `quest_template` SET `RewardNextQuest`=844 WHERE `ID`=860 AND `RewardNextQuest` IN (0,844);
-- Halga: On Gossip Hello - Offer Quest 860 (direct add). Rows 0-1 (caravan ride 1) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid`=34258 AND `source_type`=0 AND `id`=2 AND `event_type`=64 AND `action_type`=7 AND `action_param1`=860;
