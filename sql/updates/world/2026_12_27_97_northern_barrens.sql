-- Northern Barrens: To Track a Thief (869) ends with its own text.
-- The hand-in read "You got rid of the raptors!" and the progress text asked "Do you have those heads, $N?": both are
-- leftovers of the classic quest that held id 869 (VerifiedBuild 0). The quest is completed by finding the raptor
-- village on Thorn Hill (area trigger objective) and leads into The Stolen Silver (14067), where the raptors are killed.
-- Sourced: quest_offer_reward 869 of TDB 12.1 and TDB 4.4.2, both sniffed at build 30706.
-- Own choice: the progress row is removed rather than rewritten. Both TDBs still carry the same unverified "heads"
-- line, so there is no sniffed progress text, and the quest has nothing to bring.

UPDATE `quest_offer_reward` SET `RewardText`='Before you lies an entire community of raptors, ducking in and out of hovels, snarling at one another, and working together to construct primitive huts. Collections of shiny things surround their nests. Mystery solved!', `VerifiedBuild`=30706 WHERE `ID`=869;

DELETE FROM `quest_request_items` WHERE `ID`=869 AND `CompletionText`='Do you have those heads, $N?';
