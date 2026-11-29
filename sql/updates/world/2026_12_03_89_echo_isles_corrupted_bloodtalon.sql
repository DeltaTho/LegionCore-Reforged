-- Echo Isles, Mercy for the Lost: the Corrupted Bloodtalons are neutral (yellow) as the sources say, not hostile, and offer no
-- empty quest-giver menu. Sourced: TDB 12.1.0 creature_template 37961 faction 2200, npcflag 0; Wowhead 24624 2011-01-16 [+5]
-- ("neutral"). Legion had faction 14 (monster) and npcflag 2 on the template. The quest still asks the player to kill 8.
UPDATE `creature_template` SET `faction` = 2200, `npcflag` = 0 WHERE `entry` = 37961;
