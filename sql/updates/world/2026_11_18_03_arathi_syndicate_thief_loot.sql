-- Arathi Highlands: Syndicate Thieves (24477, Stromgarde Keep) drop and can be pickpocketed for the Syndicate Prowler's loot,
-- Sigil of Strom included, instead of the sigil alone.
-- Legion: lootid 24477, whose only row is Sigil of Strom 4440 at 50 % (quest-required); pickpocketloot 0. So for Sigil of Strom
-- (26030) the thieves already count, at the Prowler's rate: this file changes their other loot, not the quest.
-- Sourced: TDB 4.4.2 and 12.1.0 creature_template_difficulty give 24477 LootID 2588 and PickPocketLootID 2588 (MoP ff94992f).
-- Legion's 2588 tables: 33 loot rows (4440 Sigil of Strom and 4506 Stromgarde Badge, both quest-required) and 6 pickpocket
-- rows, used by the 12 Prowlers today: the thieves now also drop Stromgarde Badges for Alliance players on 26095, as in the TDB.
-- Overwrites Legion rows: creature_template 24477 lootid 24477 -> 2588, pickpocketloot 0 -> 2588. Removes Legion's
-- creature_loot_template 24477/4440, which nothing else uses (no other template has lootid 24477) and which 2588 replaces.
UPDATE `creature_template` SET `lootid`=2588, `pickpocketloot`=2588 WHERE `entry`=24477;
DELETE FROM `creature_loot_template` WHERE `entry`=24477 AND `item`=4440;
