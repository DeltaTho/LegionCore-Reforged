-- Hillsbrad Foothills: the Ferocious and Cave Yetis drop The Heart of the Matter's heart and the Hill Stags Stagwiches' meat every time.
-- Quest drops of The Heart of the Matter 28484 and Stagwiches 28489 (Yetimus' horn is already 100 in Legion).
-- Sourced: TDB 4.4.2 and 12.1.0 Chance 100 QuestRequired 1 (Ferocious Yeti heart, stag meat). Cave Yeti's heart row exists in
-- Legion (as on MoP; item 64380 lists both yetis); no source gives its rate, 100 follows the user's MoP report (8def6994).
-- Legion had 41.4 / 57.5 / 86.5 (Wowhead-style rates that count kills without the quest, so they are lower bounds).
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=48628 AND `Item`=64380 AND `Reference`=0;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=2248 AND `Item`=64380 AND `Reference`=0;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=48184 AND `Item`=64410 AND `Reference`=0;
