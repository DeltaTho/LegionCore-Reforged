-- The Hidden Clutch: Dr. Hieronymus Blam points and talks as he hands over Rhea's Last Egg for The Egg Lives On 27859.
--
-- Legion's quest_offer_reward 27859 has the sniffed text but no emotes (Emote1-4 0); both TDBs (4.4.2 and 12.1) have
-- Emote1 25 (point), Emote2 1 (talk), Emote3 1 (talk), no delays. Sourced: both TDBs. Legion-only fix (no MoP commit).
-- The rest of 27859 matches both TDBs: Blam 46664 starts and ends it, no objectives, RewardItem 63194 Rhea's Last Egg
-- (QuestPackage 18592 -> 63194), the empty description and the Gift's log text (retail's own, comment 2012-06-26).

UPDATE `quest_offer_reward` SET `Emote1` = 25, `Emote2` = 1, `Emote3` = 1, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 27859;
