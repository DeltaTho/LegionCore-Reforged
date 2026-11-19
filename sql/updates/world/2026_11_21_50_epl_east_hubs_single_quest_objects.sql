-- Eastern Plaguelands: the three one-of-a-kind quest objects of the east hubs always hold their quest item: Gidwin's Prayer
-- Book (Impatience, 27488), Augustus' Receipt Book (27534) and the Flesh Giant Foot's scrapings (Counter-Plague Research,
-- 27531). Each is a single spawn with a 120 s respawn; Legion's chances (97.2-97.6 %, Wowhead-style rates) leave about one
-- player in forty with an empty object and a two-minute wait.
-- Sourced: one object, one item (both TDBs give each object one quest item; comments describe a single book / foot). Ours:
--   100 % (the user's drop-rate rule, MoP STATE report 7). The objects are clickable only for a player on the quest
--   (gameobject_template questItem1 = the item, GameObject::ActivateToQuest, GameObject.cpp:1397-1410): unchanged.
-- Overwrites: gameobject_loot_template 34714 / 61318 Chance 97.5929, 14625 / 15884 Chance 97.1459, 34718 / 61366 Chance
--   97.3235 -> 100 (count, QuestRequired, group kept).
UPDATE `gameobject_loot_template` SET `Chance`=100 WHERE (`Entry`=34714 AND `Item`=61318) OR (`Entry`=14625 AND `Item`=15884) OR (`Entry`=34718 AND `Item`=61366);
-- Duskwing's fur (Duskwing, Oh How I Hate Thee..., 27523): one Duskwing, 120 s respawn; Chance 95.5561 -> 100 (same rule).
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=11897 AND `Item`=15850;
