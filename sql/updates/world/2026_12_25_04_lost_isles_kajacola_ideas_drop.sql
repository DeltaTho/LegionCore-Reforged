-- The Lost Isles: Kaja'Cola Gives You IDEAS! (TM) (25110) - the New & Improved Kaja'Cola Zero-One the quest asks for comes from
-- the glowing Kaja'Cola cans and now and then from Brute Overseers, for a player on the quest.
--
-- Legion: item 52483 (the quest's only objective, 1 needed) is a normal drop for anyone: 7.3-7.8 % from the cans 202552-202554
-- and 5.5 % from Brute Overseer 39193 (sniff statistics of mixed players), so a player on 25110 opens about 13 cans for one.
-- Wowhead 25110 (2010-12/2011): "the Kaja'Cola are scattered all over the place. I found one for this quest not far from
-- Greely... Also the Brutes drop them occasionally"; "the very first Brute Overseer I killed... dropped the Kaja'cola".
-- Sourced: Brute Overseer 39193 drops 52483 at 75 % to quest holders in TDB 4.4.2 and 12.1.0 (and MoP). The cans:
-- MoP gives 52483 at 100 % to quest holders (its own, from the comments above; TDB has only 52484 there). Legion's own sniffed
-- rates back it [inferred]: on each can 52484 (quest-only, for Morale Boost 25122) 92.2-92.7 % and 52483 7.3-7.8 % add up to
-- 100 %, i.e. every opener got one of the two, the one his quest needed. quest_drop_rates.py lists these as Legion non-quest
-- rows (2026_12_25_03 leaves them alone).
-- Overwrites Legion's gameobject_loot_template 202552/202553/202554 item 52483 (Chance 7.3175 / 7.7865 / 7.5953, QuestRequired 0)
-- and creature_loot_template 39193 item 52483 (5.4592, QuestRequired 0) -> quest-only at MoP's rate. Nobody else needs 52483.
UPDATE `gameobject_loot_template` SET `Chance` = 100, `QuestRequired` = 1 WHERE `Entry` IN (202552,202553,202554) AND `Item` = 52483 AND `Reference` = 0;
UPDATE `creature_loot_template` SET `Chance` = 75, `QuestRequired` = 1 WHERE `Entry` = 39193 AND `Item` = 52483 AND `Reference` = 0;
