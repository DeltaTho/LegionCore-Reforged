-- Northern Barrens, Drag it Out of Them (13961): a player already dragging a Hogtied Razormane cannot throw the Grol'dom
-- Net, so he never nets a pillager he cannot pound.
-- Before (2026_12_26_70, walk W5 W8): the net's conditions checked only the target (34503) and the quest in progress.
-- npc_nb_razormane_pillager's CanPound refuses a player who has "Dragging a Razormane" 65601 (one prisoner at a time), so a
-- pillager netted by such a player turned green and lay stunned with no <Pound this chump.> for him, and other players
-- could pound it only once he was 50 yd away or grouped with them; otherwise it lay there for the net's 300 s.
-- Now (ours): a third condition on spell 65580: the caster must not have 65601 (effect 0, APPLY_AURA DUMMY in 7.3.5).
-- Adds one conditions row; 2026_12_26_70's two rows stay.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 65580 AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` = 65601;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 65580, 0, 0, 1, 0, 65601, 0, 0, 1, 0, '', 'Grol''dom Net - caster is not already dragging a Razormane');
