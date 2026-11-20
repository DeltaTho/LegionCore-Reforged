-- Three of the same templates also took the tamed pet's faction 35 (friendly to everyone), so the wild spawns cannot be attacked.
-- Sourced: TDB 4.4.2 and 12.1 creature_template.faction agree (sniffed rows): The Beast 14, Spawn of Uvuros 16, Icepaw Bear 1990;
-- all three exist in 7.3.5 FactionTemplate. Each is meant to be fought: The Beast is a Blackrock Spire boss (TDB boss_the_beast),
-- Spawn of Uvuros and Icepaw Bear have Legion's own creature and skinning loot, and Icepaw Bear's own SmartAI rows set faction 35
-- only on a spell hit (62105) and set hostile 16 on reset (idle: AIName is empty).
-- Guarded on the current value 35; re-running is a no-op.
-- Legion rows overwritten: creature_template.faction of 10430, 21108, 29319 (35 -> below). Nothing removed.
UPDATE `creature_template` SET `faction`=14 WHERE `entry`=10430 AND `faction`=35; -- The Beast
UPDATE `creature_template` SET `faction`=16 WHERE `entry`=21108 AND `faction`=35; -- Spawn of Uvuros
UPDATE `creature_template` SET `faction`=1990 WHERE `entry`=29319 AND `faction`=35; -- Icepaw Bear
