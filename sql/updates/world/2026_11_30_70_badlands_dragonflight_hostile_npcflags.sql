-- Badlands: the hostile dragonflight of The Wrath of a Dragonflight, Their Hunt Continues and The Sorrow and the Fury no longer
-- carry quest-giver / gossip flags.
--
-- Legion (read 2026-11-22): npcflag 3 (gossip + quest giver) on Kalaran the Annihilator 46859, General Jirakka 46860, Nyxondra 46861
--   and Moldarr 46938; npcflag 2 (quest giver) on the Darkflight Soldier 46915, Nyxondra's Broodling 46916 and the Darkflight
--   Flameblade 46917. All are hostile (factions 103 / 16) and none starts or ends a quest, has a gossip menu (gossip_menu_id 0) or a
--   spellclick row: the flags offered nothing, and a gossip cursor showed over mobs to be killed.
-- Sourced: npcflag 0 on all seven in both TDBs (4.4.2 build 57294 and 12.1.0 build 69497) and on MoP; the Shadowspeaker 46918
--   already has 0 in Legion.
-- Hand-off H-3 of scope F (the entries' smart_scripts are F's 2026_11_30_80): only npcflag is touched here. Kalaran 46859 is
--   scope E's own quest mob with the same fault and the same sources.
-- Legion rows overwritten: creature_template.npcflag 3 -> 0 on 46859, 46860, 46861, 46938; 2 -> 0 on 46915, 46916, 46917.

UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` IN (46859, 46860, 46861, 46915, 46916, 46917, 46938);
