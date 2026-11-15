-- Gilneas City: the Last Stand cinematic plays once
-- The 14222 reward played movie 21 twice: the reward spell 93477 (learn 94293 + PLAY_MOVIE 21; the player casts it on
-- himself, Player::RewardQuest) and Crowley 35566's SmartAI id 2 (PLAY_MOVIE 21). Id 2 is the event row of the link chain
-- (ids 3-5: remove 76642, cast 72799, cast 94293); a row with action 0 is rejected by the SmartAI loader, which would cut
-- the chain, so id 2 instead removes 76642 from the invoker (the same harmless action id 3 repeats).
UPDATE `smart_scripts` SET `action_type`=28, `action_param1`=76642, `comment`='Lord Darius Crowley - On Quest 14222 Rewarded - Remove Aura 76642 (link start; RewardSpell 93477 plays movie 21)'
 WHERE `entryorguid`=35566 AND `source_type`=0 AND `id`=2 AND `event_type`=20 AND `action_type`=68 AND `action_param1`=21;
