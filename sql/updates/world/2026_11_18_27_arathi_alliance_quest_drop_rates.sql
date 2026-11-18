-- Arathi Highlands: Stromgarde Badges and the Witherbark tusks and medicine pouches drop for players on the quest most of the
-- time, instead of one badge in ten kills. Legion-only.
-- Legion: Stromgarde Badge 4506 (Stromgarde Badges 26095, 7 needed) at 7.9 / 10.6 / 8.3 % from the Syndicate Prowler, Conjuror
-- and Magus (29 spawns; the Syndicate Thieves 24477 use the Prowler's loot 2588), Witherbark Tusk 4503 and Witherbark Medicine
-- Pouch 4522 (Worth Its Weight in Gold 26035: 10 and 4 needed) at 40 %.
-- Sourced: TDB 4.4.2 and 12.1.0 creature_loot_template: badges 80 % (1-2), tusks and pouches 80 % (75 % on 51631/51633).
-- Legion's decimals look like Wowhead's displayed rates and may be 7.x numbers; no dated source settles it. The user's
-- drop-rate rule (the correct rate when certain, otherwise the less grindy value) takes the TDB values.
-- The rows keep QuestRequired, MinCount and MaxCount as Legion has them.
-- Overwrites Legion rows: creature_loot_template Chance of (2588|2590|2591, 4506), (2552-2558, 4503), (2555, 4522),
-- (51631|51633, 4503), (51633, 4522).
UPDATE `creature_loot_template` SET `Chance`=80 WHERE `Item`=4506 AND `Entry` IN (2588,2590,2591);
UPDATE `creature_loot_template` SET `Chance`=80 WHERE `Item`=4503 AND `Entry` IN (2552,2553,2554,2555,2556,2557,2558);
UPDATE `creature_loot_template` SET `Chance`=80 WHERE `Item`=4522 AND `Entry`=2555;
UPDATE `creature_loot_template` SET `Chance`=75 WHERE `Item` IN (4503,4522) AND `Entry` IN (51631,51633);
