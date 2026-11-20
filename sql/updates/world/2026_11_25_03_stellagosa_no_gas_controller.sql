-- Azsuna, Their Dying Breath (42271): Stellagosa 90900, summoned by the reward spell 180542 (SummonProperties 3323), is
-- invisible.
-- Legion: creature_template 90900 has ScriptName npc_gas_controller (Heart of Fear, boss_vizier_zorlok.cpp:340), whose
-- constructor sets display 11686 (invisible) and REACT_PASSIVE. heart_of_fear.h:36 uses 90900 as NPC_GAS_CONTROLLER, an id
-- that is Stellagosa in 7.x; Legion spawns one 90900 in Heart of Fear (creature 201599, map 1009) for it, but Zor'lok's only
-- calls into the controller are commented out (boss_vizier_zorlok.cpp:122-129), so it does nothing there.
-- Sourced: TDB 12.1 creature_template 90900 'Stellagosa', ScriptName '' and AIName '', creature_template_model 61799
-- probability 1 (VerifiedBuild 69497), no creature spawn of 90900 anywhere, no smart_scripts; TrinityCore master has no
-- script for her.
-- Legion rows overwritten or removed:
-- - creature_template 90900 ScriptName 'npc_gas_controller' -> ''.
-- - creature 201599 (90900 in Heart of Fear, the dead gas controller; no addon, pool, event or formation): without the script
--   it would show Stellagosa's dragon model in Zor'lok's room.
UPDATE `creature_template` SET `ScriptName`='' WHERE `entry`=90900 AND `ScriptName`='npc_gas_controller';
DELETE FROM `creature` WHERE `guid`=201599 AND `id`=90900;
