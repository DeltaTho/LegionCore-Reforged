-- Swamp of Sorrows, Bogpaddle: Swampshore tails, Silversnap ice and Swampstrider drumsticks drop at the sourced rates.
--
-- What was wrong in Legion [V world_legion]: Intact Swampshore Tail 61633 (Maliciously Delicious 27587) dropped at 52.6 % from
--   Swampshore Makrura 45809; Stolen Silversnap Ice 61356 (Drinks on the Rocks 27592) at 94.0 % from Silt Crawlers 922;
--   Swampstrider Drumstick 62043 (Tastes Like Strider 27663) at 88.9 % from Swampstriders 45825.
-- What the player sees now: tails at 75 %, ice and drumsticks from every kill.
-- Sourced: tail rate 75 in TDB 12.1.0 and 4.4.2 (Wowhead 54.8 %, comments "40-50 %": the less grindy sourced value); ice and
--   drumsticks 100 in both TDBs (comment 27592 2011-01-23 [+8]); Legion's rates look Wowhead-derived.
-- Already Legion's (no row): the Stray Land Mines' 120 s respawn and the Swampstriders' faction 14 (MoP fixed its own).
-- Legion rows overwritten (reason): creature_loot_template 45809 / 61633 Chance 52.6089 -> 75, 922 / 61356 93.9763 -> 100,
--   45825 / 62043 88.8612 -> 100 (the sourced rates). Nothing deleted.
-- Idempotent: absolute UPDATEs.

UPDATE `creature_loot_template` SET `Chance` = 75 WHERE `Entry` = 45809 AND `Item` = 61633;
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE (`Entry`, `Item`) IN ((922, 61356), (45825, 62043));
