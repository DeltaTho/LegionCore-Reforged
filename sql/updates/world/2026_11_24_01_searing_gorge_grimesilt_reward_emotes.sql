-- Searing Gorge: the Grimesilt Dig Site's and Rendan's quest givers play their reward emotes again (talk, exclamation, question,
-- and the second and third emotes where the sniff has them).
-- Sourced: quest_offer_reward Emote1-3 of TDB 12.1.0 (retail, post-8.0) and TDB 4.4.2, which agree (MoP f30d1e91 ported Emote1).
-- Legion has 0 in all emote columns of these eight rows; its reward texts are already complete. Overwrites only Emote1-3 of
-- these eight rows (EmoteDelays stay 0, as in both TDBs). Idempotent.

UPDATE `quest_offer_reward` SET `Emote1`=6, `Emote2`=0, `Emote3`=0 WHERE `ID` IN (27956,27965);
UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=0, `Emote3`=0 WHERE `ID` IN (27958,27964);
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=1, `Emote3`=0 WHERE `ID` IN (27961,27962);
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=6, `Emote3`=0 WHERE `ID`=27963;
UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=25, `Emote3`=10 WHERE `ID`=28034;
