-- Azshara, 14392 Farewell, Minnow: Azuregos 36676 stays on his spot instead of flying at the Mistwing Ravagers below.
-- File 2026_12_29_62 gave him faction 2110 (TDB 12.1, 4.4.2 and MoP), which is hostile to the ravagers' faction 14
-- (2110 EnemyGroup 8, 14 FactionGroup 8). With no script he gets AggressorAI, and a level 88 dragon's aggro range
-- (Creature::GetAttackDistance: bounding radius 15 + combat reach 17 + 25 for the level gap, about 55 yd) takes in the
-- ravager 99573 wandering 43-48 yd from him. IMMUNE_TO_NPC (0x200, UnitDefines.h:144) makes Creature::canStartAttack
-- refuse every NPC (Creature.cpp:2634). Ours: TDB 12.1 has unit_flags 64 for him, no 0x200; it is the smallest change that
-- keeps the sourced faction. Players are not affected.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 0x200 WHERE `entry` = 36676;
