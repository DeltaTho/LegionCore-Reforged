-- Tirisfal Glades: Ever So Lonely - a captured Vile Fin leaves once its player no longer has the quest to do
-- Legion's captured Puddlejumper (38923) and Minor Oracle (39078) despawn only when they come within 5 yd of Sedrick
-- (his data set) or end their follow at him; one that trailed behind, or a second capture, followed its player for good,
-- even after the quest was handed in or abandoned. Ours (no source describes it; it keeps the sourced hand-in at Sedrick):
-- whenever its summoner moves in its sight (out of combat line-of-sight event, every 2 s at most) and has Ever So Lonely
-- (24974) neither in progress nor complete-but-not-handed-in, the murloc despawns. Conditions (source 22, group id+1):
-- invoker (target 0) not QUESTTAKEN 24974 and not QUEST_COMPLETE 24974, and the murloc (target 1) CREATED_BY the invoker
-- (relation 5: every summon's creator is the casting player, SpellEffects.cpp), so other players and NPCs never trigger it.
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 38923 AND `source_type` = 0 AND `id` = 5) OR (`entryorguid` = 39078 AND `source_type` = 0 AND `id` = 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38923, 0, 5, 0, '', 10, 0, 100, 0, 1, 40, 2000, 2000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Puddlejumper - OOC LOS of its summoner without Ever So Lonely to do - Despawn'),
(39078, 0, 4, 0, '', 10, 0, 100, 0, 1, 40, 2000, 2000, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Vile Fin Minor Oracle - OOC LOS of its summoner without Ever So Lonely to do - Despawn');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND ((`SourceGroup` = 6 AND `SourceEntry` = 38923) OR (`SourceGroup` = 5 AND `SourceEntry` = 39078)) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 6, 38923, 0, 0, 9, 0, 24974, 0, 0, 1, 0, '', 'Captured Vile Fin Puddlejumper - invoker does not have Ever So Lonely in progress'),
(22, 6, 38923, 0, 0, 28, 0, 24974, 0, 0, 1, 0, '', 'Captured Vile Fin Puddlejumper - invoker does not have Ever So Lonely complete'),
(22, 6, 38923, 0, 0, 33, 1, 0, 5, 0, 0, 0, '', 'Captured Vile Fin Puddlejumper - created by the invoker'),
(22, 5, 39078, 0, 0, 9, 0, 24974, 0, 0, 1, 0, '', 'Captured Vile Fin Minor Oracle - invoker does not have Ever So Lonely in progress'),
(22, 5, 39078, 0, 0, 28, 0, 24974, 0, 0, 1, 0, '', 'Captured Vile Fin Minor Oracle - invoker does not have Ever So Lonely complete'),
(22, 5, 39078, 0, 0, 33, 1, 0, 5, 0, 0, 0, '', 'Captured Vile Fin Minor Oracle - created by the invoker');
