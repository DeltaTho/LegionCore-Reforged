-- Eastern Plaguelands: two template details of Light's Hope Chapel's Argent Calls.
--  * Noxious Assassin 45692 (Argent Call: The Noxious Glade 27465) carried 8734 Blackfathom Channeling, a blue channel glow, on its
--    template addon. Sourced: neither TDB has it (template or any of the 24 cultist spawns); Skullmage 45691 has no aura in Legion
--    already. The Chattering Swarm half of the MoP fix is Legion's already (45683 VehicleId 0, no static swarm spawned).
--  * Argent Warden 45698 (Argent Call: The Trial of the Crypt 27464) had npcflag 2 (quest giver) and dynamicflags 4 (lootable) on
--    its template: a living, hostile warden showed the loot sparkle and a quest-giver flag. Sourced: TDB 4.4.2 npcflag 0; a
--    summoned trial add has no quests and no loot.
-- Legion rows overwritten: creature_template_addon 45692 auras '8734' -> ''; creature_template 45698 npcflag 2 -> 0,
-- dynamicflags 4 -> 0.
-- Ported-from: MoP 5.4.8 b358b953 (the aura); LEGION-ONLY (the warden flags).
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=45692 AND `auras`='8734';
UPDATE `creature_template` SET `npcflag`=0, `dynamicflags`=0 WHERE `entry`=45698;
