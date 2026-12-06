-- Lost Isles, Weed Whacker (14236): the Weed Whacker aura (68212) and its buff (68824) stay until the quest is turned in.
-- spell_area held them only while the quest was incomplete (quest_start_status 8 = 1 << QUEST_STATUS_INCOMPLETE 3), so the
-- 100th plant completed the quest and stripped the aura, leaving the player among the plants (the user's report, 2026-12-06).
-- Now incomplete or complete (8 | 1 << QUEST_STATUS_COMPLETE 1 = 10); removed once rewarded. Was quest_start_status 8.
UPDATE `spell_area` SET `quest_start_status` = 10 WHERE `spell` IN (68212, 68824) AND `area` = 4720 AND `quest_start` = 14236;
