-- Hillsbrad Foothills, the Sludge Fields: once Burnside Must Fall (28235) was rewarded, the 34 Sludge Guards (47786) holding the
-- lines against the risen vanished, and only the dead Sludge Guards (47871: Permanent Feign Death on retail, TDB 1210 and MoP)
-- were left at the entrance. Legion had put the living ones in phase 5001 (phase_definitions 267/6: NOT rewarded 28235), a
-- Legion choice with no source. Retail (TDB 1210, TDB 442) and MoP spawn them in no phase, so the battle goes on through the
-- finale and after it; do the same.
UPDATE `creature` SET `PhaseId` = '' WHERE `id` = 47786 AND `PhaseId` = '5001';
