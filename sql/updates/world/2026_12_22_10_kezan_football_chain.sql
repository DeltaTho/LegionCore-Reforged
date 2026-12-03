-- Kezan (KA2, MoP ledger 52): Necessary Roughness (24502) is handed in from the quest log, and only one
-- "Fourth and Goal" can ever be offered.
--
-- Legion: 24502 Flags 0, so after the eighth shark the player has to leave the shredder and walk to the Coach.
-- Sourced: TDB 4.4.2 and 12.1.0 24502 Flags 0x190000 (0x10000 = QUEST_FLAGS_AUTOCOMPLETE, the log turn-in); Wowhead 24502
-- 2010-12-07 [+10] ("complete button in the tracker"); wiki Notes ("Fourth and Goal starts automatically"). With the flag
-- the log turn-in offers RewardNextQuest 24503 from the player (QuestHandler.cpp ~486-505, Player::GetNextQuest
-- HighGuid::Player branch). Only 0x10000 is added: 0x80000 / 0x100000 are not needed for this (the Coach offers 24502 at
-- the 24488 hand-in as before).
-- Legion's chain is kept (24502 -> 24503 -> 24520; MoP's switch to 28414 is MoP's own). The Coach stays a starter of
-- 24503, as a fallback for a player who closes the popup (TDB gives that role to 28414).
-- 24503 / 28414: TDB 4.4.2 and 12.1.0 ExclusiveGroup 24503 on both; Legion 0. Today 28414 (PrevQuestID 24503) is kept
-- away only by RewardNextQuest 24520 being in the log (Player::SatisfyQuestNextChain); a player who abandons 24520 is
-- offered a second Fourth and Goal (28414) by the Coach. The exclusive group closes that.
-- Side effect (review S-KA): Coach Crosscheck 37106's SmartAI id 1 (24502 rewarded: shark aura 65050) and id 2 (24503
-- accepted: the footbomb boss emote, group 0) are creature quest events; they no longer fire when 24502 is handed in from the
-- tracker and 24503 is taken from the pop-up (the Coach is neither ender nor giver then). Id 1 goes with KA2 draft 16 (the
-- 65050 toggle is removed there); the emote moves to C-K2's E2 OnQuestAccept(24503).
UPDATE `quest_template` SET `Flags` = `Flags` | 0x10000 WHERE `ID` = 24502;
UPDATE `quest_template_addon` SET `ExclusiveGroup` = 24503 WHERE `ID` IN (24503, 28414);
