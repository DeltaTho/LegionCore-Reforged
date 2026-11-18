-- Arathi Highlands: the Galen's Fall quest items drop for players on the quest as often as the TrinityCore data has them:
-- Bloodstone Amulets (First Blood 26022) and Sigil Fragments (Sigil of Thoradin 26031) at 80 %, the Sigil of Strom (26030),
-- Valorcall's Sigil of Arathor (26032) and Trol'kalar in Trollbane's Tomb (26033) always.
-- Legion: Bloodstone Amulet 4495 at 27.0/36.6/36.9 % (Highwayman 2586, Pathstalker 2587, Mercenary 2589: 10 needed), Sigil
-- Fragment 4450 at 35 % x2-4 (2583-2585: 5 needed), Sigil of Strom 4440 at 50 % (2588/2590/2591; the Syndicate Thieves 24477 use
-- loot 2588), Sigil of Arathor 4458 at 94.7 % (one patrolling NPC, 120 s respawn), Sheathed Trol'kalar 56804 at 99.2 % in the
-- tomb's loot 203450 (a 0.8 % empty tomb costs a two-minute wait). The decimals look like Wowhead percentages.
-- Sourced: TDB 4.4.2 and 12.1.0 creature/gameobject_loot_template: 4495 and 4450 at 80 %, 4440, 4458 and 56804 at 100 %.
-- The user's drop-rate rule: the correct rate when certain, otherwise the less grindy value. No 7.x source settles these, so
-- the TDB values (the less grindy ones) are used. For 4440 a Cataclysm-era Wowhead comment on 26030 calls the rate "low to
-- medium", but the same comment speaks of drops "at a max of x4", which fits the fragments of 26031, not the single sigil: not
-- certain either, so 100 %.
-- Overwrites Legion rows: creature_loot_template Chance of (2586|2587|2589, 4495), (2583|2584|2585, 4450), (2588|2590|2591,
-- 4440), (2612, 4458); gameobject_loot_template Chance of (203450, 56804). QuestRequired and counts unchanged.
UPDATE `creature_loot_template` SET `Chance`=80 WHERE `Entry` IN (2586,2587,2589) AND `Item`=4495;
UPDATE `creature_loot_template` SET `Chance`=80 WHERE `Entry` IN (2583,2584,2585) AND `Item`=4450;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry` IN (2588,2590,2591) AND `Item`=4440;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=2612 AND `Item`=4458;
UPDATE `gameobject_loot_template` SET `Chance`=100 WHERE `Entry`=203450 AND `Item`=56804;
