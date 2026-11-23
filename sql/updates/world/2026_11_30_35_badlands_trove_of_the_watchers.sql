-- Badlands, Tomb of the Watchers: the Trove of the Watchers 206374 stands at the south end of the central chamber.
--
-- Legion before: no spawn of 206374 anywhere (and none in either TDB: retail spawned the chest when the second defender fell).
--   The chest is the ender of The Titans' Trove 27912 / 27913 and the starter of Return to Blam 27794 / 27888, so both factions'
--   chains stopped there, and with them the Horde's New Kargath 27889 (PrevQuestID 27888 in Legion) and, once 2026_11_30_32 lands,
--   the Alliance's Into the Dragon's Mouth 27826.
-- What the player sees now: the chest at the Wowhead pin (50.3, 53.2), always there (MoP ruling G1, option b: the "appears when
--   the second defender falls" of the quest text is not built; a phased copy is an option for the orchestrator, see the dossier).
--   It keeps its sniffed GO_FLAG_INTERACT_COND (flags 4, both TDBs and Legion): it can be clicked only by a player it has a quest
--   for, once the core change of the dossier's event brief E-T (TrinityCore's QUESTGIVER case of GameObject::ActivateToQuest and
--   LoadGameObjectForQuests) is in. WITHOUT THAT CORE CHANGE THE CHEST CANNOT BE USED BY ANYONE BUT A GM: then ship the fallback
--   line at the end instead (flags 0: everyone can open it; a player with nothing to do there gets the empty quest window).
-- Sourced: the position (mop_world spawn 183829 = Wowhead pin; orientation and rotation as there), the flag (TDB 4.4.2 / 12.1.0
--   gameobject_template_addon flags 4). Ours: the static spawn, respawn 120 s.
-- Legion rows overwritten: none (new guid 25948300, free).

DELETE FROM `gameobject` WHERE `guid` = 25948300;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `AiID`, `state`, `isActive`, `personal_size`) VALUES
(25948300, 206374, 0, 3, 5526, 1, 1, '', -6944.58, -3445.47, 197.649, 6.23083, 0, 0, -0.0261765, 0.999657, 120, 255, 0, 1, 0, 0);

-- Fallback only if the ActivateToQuest core change is not taken:
-- UPDATE `gameobject_template` SET `flags` = 0 WHERE `entry` = 206374;
