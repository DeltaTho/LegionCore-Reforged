-- Northern Barrens, Counterattack! (4021): the static Warlord Krom'zar (guid 388323, wandering at the battlefield, 300 s) is
-- removed. Neither TDB (12.1 retail, 4.4.2) spawns him and mop_world deleted its copy (265894): he comes only in Regthar's
-- battle (list 338900). Standing there he let the banner (11227, from his death spell 13965) be had without the event and
-- made two Krom'zars during it. No creature_addon, formation, pool, game_event, linked_respawn, idle-chat, movement-override
-- or guid SmartAI rows exist for him (checked); his template's SmartAI (9456) stays for the summoned Krom'zar.
DELETE FROM `creature` WHERE `guid` = 388323 AND `id` = 9456;

-- Second behaviour in this file: Verog the Dervish (851). Verog's Head (5023) drops from Verog (3395) every time, as on
-- mop_world (3395/5023 ChanceOrQuestChance -100); Legion had 92.028 %. Quest drops follow MoP where higher (plan ruling 10);
-- the zone's rate file (2026_12_26_10) misses him because he is a summon, not a zone spawn.
UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 3395 AND `Item` = 5023 AND `QuestRequired` = 1 AND `Chance` < 100;
