-- The Lost Isles: no Goblin Zombies on the volcano path at the crash site. 7 static Goblin Zombies 38816 (1343-1448,
-- 1521-1652; 4 in phase 170, 3 at mask 1) had no TDB 12.1 / 4.4.2 spawn: 38816 is the target of 72938 "Summon Goblin Zombie -
-- Oostan Ost". The zombie field of 24942 is 38753 (339 spawns). No addon, formation, pool, event, linked respawn or SmartAI
-- row names these guids.
DELETE FROM `creature` WHERE `id` = 38816 AND `guid` IN (190560, 190561, 190562, 190563, 190564, 190565, 190566);
