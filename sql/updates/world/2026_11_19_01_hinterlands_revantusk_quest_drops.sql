-- The Hinterlands, Revantusk quests: each quest item drops every time from the creature or object that holds it.
-- Legion: Gammerita 7977 drops Katoom's Best Lure 19023 (Gammerita, Mon! 26210, one needed, single spawn) at 52.68 %, The Direglob
-- 42592 the Direglob Sample 58082 (Prime Slime 26283, single spawn) at 81.92 %, Saltwater Snapjaw 2505 the Snapjaw Gizzard 58867
-- (Alliance Snapjaws, Lad! 26485, 8 needed) at 24.70 %; the Pupellyverbos Port 3900 (loot 1743) and Ooze-Coated Supply Crate 57989
-- (loot 30067) objects at 99.17 / 99.14 %. These decimals are Wowhead-style rates (they count looters without the quest), not
-- sniffed rates.
-- Sourced: TDB 4.4.2 and 12.1.0 creature_loot_template / gameobject_loot_template: 19023 100, 58082 100, 58867 75 (quest-required),
-- 3900 100, 57989 100; MoP eb994385 (58867 at 75).
-- Overwrites Legion rows: Chance of creature_loot_template (7977,19023), (42592,58082), (2505,58867) and gameobject_loot_template
-- (1743,3900), (30067,57989). QuestRequired stays 1.
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=7977 AND `Item`=19023;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=42592 AND `Item`=58082;
UPDATE `creature_loot_template` SET `Chance`=75 WHERE `Entry`=2505 AND `Item`=58867;
UPDATE `gameobject_loot_template` SET `Chance`=100 WHERE `Entry`=1743 AND `Item`=3900;
UPDATE `gameobject_loot_template` SET `Chance`=100 WHERE `Entry`=30067 AND `Item`=57989;
