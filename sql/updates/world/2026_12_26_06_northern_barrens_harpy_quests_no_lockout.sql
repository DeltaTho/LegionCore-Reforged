-- Northern Barrens: taking Serena Bloodfeather (876) after only one of Harpy Raiders (867) / Harpy Lieutenants (875) no
-- longer locks the player out of the other one.
-- Both carried RewardNextQuest 876. Legion's core refuses any quest whose RewardNextQuest is already taken or done
-- (Player::SatisfyQuestNextChain), so a player who handed in one, accepted the 876 window and came back found the other
-- gone for good. With RewardNextQuest 0 that check is skipped (NextQuestIdChain 0 returns true). 876 still opens after
-- either quest (867's and 875's NextQuestID 876 plus 876's PrevQuestID 875 stay) and Darsok lists it at once; only the
-- window that opened by itself at the turn-in is gone.

UPDATE `quest_template` SET `RewardNextQuest`=0 WHERE `ID` IN (867,875) AND `RewardNextQuest` IN (0,876);
