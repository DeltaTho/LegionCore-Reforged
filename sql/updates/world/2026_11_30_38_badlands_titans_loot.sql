-- Badlands, Angor Fortress / Hammertoe's Digsite: a Dark Iron Head from every Shadowforge dwarf for The Morons' League 27877, and
-- the Engraved Tablets of Golganneth always in Angor's Coffer.
--
-- * Dark Iron Head 62650 (15 needed): Legion drops it at 22.4 % (Tunneler 2739), 21.9 % (Darkweaver 2740), 37.6 % (Chanter 2742)
--   and 49.7 % (Warrior 2743), quest-only. Now 100 % on all four, still quest-only (QuestRequired 1) and one per kill. The retail
--   rate is not known (Wowhead's 5.5-9.3 % counts every kill of these old-world mobs); the user's ruling for Badlands
--   (2026-11-16, MoP 6209d6d6): every kill drops one. Ported-From 6209d6d6.
-- * Engraved Tablets of Golganneth 62509 (The Good Stuff 27824 / Forcible Acquisition 27878): Legion's chest loot 35357 of
--   Angor's Coffer 206388 gives it at 99.06 %, so a player now and then opens an empty coffer and waits up to two minutes for the
--   respawn. Now 100 % (the one quest item of the one coffer; MoP and the TDB-era data give it always). Legion-only.
-- Legion rows overwritten: creature_loot_template Chance of item 62650 for 2739, 2740, 2742, 2743 (the only rows holding the
--   item); gameobject_loot_template Chance of 35357 / 62509 (loot id used only by 206388).

UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Item` = 62650 AND `Entry` IN (2739, 2740, 2742, 2743);
UPDATE `gameobject_loot_template` SET `Chance` = 100 WHERE `Entry` = 35357 AND `Item` = 62509;
