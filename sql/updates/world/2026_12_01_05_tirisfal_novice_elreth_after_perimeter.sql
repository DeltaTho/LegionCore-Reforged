-- Deathknell: the 14 class quests removed in 7.0.3 lose their quest givers, and Novice Elreth follows Scourge on our Perimeter again
-- Retail 7.3.5 (internal notes class-quests-7.3.5.md): the class letters and practice quests were removed in 7.0.3, and Shadow Priest
-- Sarvis (1569) handed on Novice Elreth (28651) as the follow-up of Scourge on our Perimeter (26801; 7.0.3.22522 sniff in TrinityCore
-- 2016_08_28_02_world.sql, RewardNextQuest 28651). The `disables` rows of the 14 quests (master 8b5a6328, 2026_11_22_12) stay: all 14
-- were checked present with a SELECT on world_legion on 2026-11-28 and are not touched here.

-- Starter rows of 3095-3099, 24962, 31146 (1569) and 24964 (38911), 24965 (2124), 24966 (2123), 24967 (2122), 24968 (2126),
-- 24969 (2119), 31147 (63272): 14 rows, the only starter rows of these quests (no gameobject, item or area starters). TrinityCore
-- 2017_01_26_00_world.sql deleted the same rows (it missed (1569, 31146), which TDB 12.1 does not have either).
DELETE FROM `creature_queststarter` WHERE `quest` IN (3095,3096,3097,3098,3099,24962,24964,24965,24966,24967,24968,24969,31146,31147);
-- Ender rows: 2119 (3095, 24969), 2122 (3096, 24967), 2123 (3097, 24966), 2124 (3098, 24965), 2126 (3099, 24968), 38911 (24962, 24964),
-- 63272 (31146, 31147): 14 rows, the only ender rows of these quests (no gameobject or areatrigger enders).
DELETE FROM `creature_questender` WHERE `quest` IN (3095,3096,3097,3098,3099,24962,24964,24965,24966,24967,24968,24969,31146,31147);

-- Novice Elreth needs Scourge on our Perimeter (TDB 4.4.2 and 12.1, TrinityCore 1e0a51e131). Reverts statement 1 of
-- 2026_11_13_02_tirisfal_novice_elreth_order.sql (PrevQuestID 0, which left the disabled class quests as the only gate: Legion's
-- QuestDataStore::LoadQuests skips a disabled quest's links, so 28651 had no gate at all). That file's 26800 NextQuestID 28653 is kept.
-- Overwrites quest_template_addon 28651 PrevQuestID 0 -> 26801.
UPDATE `quest_template_addon` SET `PrevQuestID` = 26801 WHERE `ID` = 28651;
-- Sarvis offers Novice Elreth when Scourge on our Perimeter is handed in (7.0.3 sniff). Overwrites quest_template 26801 RewardNextQuest 0 -> 28651.
UPDATE `quest_template` SET `RewardNextQuest` = 28651 WHERE `ID` = 26801;
-- Legion's Player::GetNextQuest offers a RewardNextQuest only if the quest giver starts it, and HandleQuestgiverAcceptQuest refuses a quest
-- the giver does not start (object->hasQuest), so Sarvis needs a starter row of 28651 for the follow-up to appear and be accepted.
-- Whether retail Sarvis also listed 28651 in his gossip is not established. The trainers' own 28651 starter rows are left alone.
DELETE FROM `creature_queststarter` WHERE `id` = 1569 AND `quest` = 28651;
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(1569, 28651);
