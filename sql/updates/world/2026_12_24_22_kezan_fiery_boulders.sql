-- Kezan, A Bazillion Macaroons?! (14120) .. 447 (14125): fiery boulders fall around the player while Mount Kajaro erupts
-- (KB2-B3, cosmetic; kezan.cpp namespace KezanBoulders: player_kezan_bazillion_boulders summons the bunny, private to him,
-- and npc_kezan_bazillion_boulder_caster drops the boulder visual).
-- Sourced: 7.3.5 spells 70473 "A Bazillion Macaroons?!: Summon Fiery Boulder Caster" (-> 37748) and 70472 "...: Fiery
-- Boulder" (its visual); nothing in Legion's data summons 37748 (no spawn, no SmartAI, no spell user). Ours: the script.
-- Overwrites 37748 ScriptName '' (no AIName, no rows). Idempotent.
UPDATE `creature_template` SET `ScriptName` = 'npc_kezan_bazillion_boulder_caster' WHERE `entry` = 37748;
