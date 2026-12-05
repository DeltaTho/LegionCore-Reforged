-- Northern Barrens, Counterattack! (4021): the static Warlord Krom'zar (guid 388323, wandering at the battlefield, 300 s) is
-- removed. Neither TDB (12.1 retail, 4.4.2) spawns him and mop_world deleted its copy (265894): he comes only in Regthar's
-- battle (list 338900). Standing there he let the banner (11227, from his death spell 13965) be had without the event and
-- made two Krom'zars during it. No creature_addon, formation, pool, game_event, linked_respawn, idle-chat, movement-override
-- or guid SmartAI rows exist for him (checked); his template's SmartAI (9456) stays for the summoned Krom'zar.
DELETE FROM `creature` WHERE `guid` = 388323 AND `id` = 9456;
