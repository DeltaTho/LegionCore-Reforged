-- Searing Gorge, They Build a Better Bullet 28030: a Dark Iron Marksman drops two to six Dark Iron Bullets, as a Lookout does.
-- Legion before [V]: Marksman 8338 dropped 2-19 bullets 62916 (100 %, QuestRequired), a range no source has (the crates 206659 give
-- 11-19); the Lookout 8566 already 2-6.
-- Sourced: Wowhead MoP Classic item 62916 "Dropped by": Marksman and Lookout both 2-6, evenly spread (MoP 89bbf00e, the user's
-- play-test report there).
-- Replaces: creature_loot_template (8338, 62916) MaxCount 19 (-> 6); MinCount was 2 already, Chance kept.
UPDATE `creature_loot_template` SET `MinCount`=2, `MaxCount`=6 WHERE `Entry`=8338 AND `Item`=62916;
